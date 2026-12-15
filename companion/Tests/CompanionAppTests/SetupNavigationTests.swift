import XCTest
import AppKit
import SwiftUI
import Security
@testable import CompanionCore
@testable import CodexProjectRouter

@MainActor final class SetupNavigationTests: XCTestCase {
    private var native: NavigationSecurity!
    var root: URL!, backend: NavigationBackend!, router: RouterController!, setup: AccountSetupController!, store: SetupWorkspaceStore!, navigation: SetupNavigation!
    override func setUp() async throws {
        root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches/setup-navigation-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        backend = NavigationBackend(root: root)
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        native = NavigationSecurity()
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Companion"), browseHome: root)
        store = SetupWorkspaceStore(root: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { .keepWorking })
    }
    override func tearDown() async throws {
        navigation = nil; setup = nil; router = nil; store = nil; backend = nil
        try FileManager.default.removeItem(at: root)
    }
    func testFailedFirstSetupOffersConditionalPrerequisiteHelpAndRecheck() async throws {
        await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }; await host.settle()
        backend.previewError = .commandFailed
        await navigation.beginNewSetup(); await host.settle()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertTrue(navigation.showsCodexPrerequisiteGuidance)
        XCTAssertEqual(navigation.error, CompanionError.commandFailed.rawValue)
        XCTAssertTrue(host.text.contains(CompanionError.commandFailed.rawValue))
        XCTAssertTrue(host.text.contains("If Codex"))
        XCTAssertNotNil(host.find("setup-recheck-prerequisite"))
        let allocated = try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("setups").path)
        backend.previewError = nil
        guard host.find("setup-recheck-prerequisite") != nil else { return }
        try host.press("setup-recheck-prerequisite"); await host.settle()
        XCTAssertEqual(navigation.presentation, .welcome)
        XCTAssertFalse(navigation.showsCodexPrerequisiteGuidance)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: root.appendingPathComponent("setups").path), allocated)
        try host.press("entry-create"); await host.settle()
        XCTAssertEqual(navigation.flow?.step, .codexKey)
        XCTAssertTrue(host.text.contains("Codex not set up yet?"))
        XCTAssertNil(try store.loadDraft()); XCTAssertEqual(native.creates, 0)
        XCTAssertEqual(backend.commits, 0); XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testPrerequisiteHelpNeverOverridesRecoveryPrivateStateOrRememberedSelection() async throws {
        backend.previewError = .privateState
        await navigation.beginNewSetup()
        XCTAssertFalse(navigation.showsCodexPrerequisiteGuidance)
        backend.previewError = nil; backend.inspectionError = .privateState
        await navigation.refreshEntry()
        XCTAssertFalse(navigation.showsCodexPrerequisiteGuidance)
        backend.inspectionError = nil; backend.recovery = true
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertFalse(navigation.showsCodexPrerequisiteGuidance)
        backend.recovery = false; backend.mutationRequiresReconciliation = true
        await navigation.refreshEntry()
        XCTAssertFalse(navigation.showsCodexPrerequisiteGuidance)
        let rememberedRoot = root.appendingPathComponent("remembered")
        try FileManager.default.createDirectory(at: rememberedRoot, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        let rememberedBackend = NavigationBackend(root: rememberedRoot)
        let rememberedRouter = RouterController(backend: rememberedBackend, store: PrivateStore(directory: rememberedRoot.appendingPathComponent("companion")), browseHome: rememberedRoot)
        await rememberedRouter.selectConfiguration(rememberedBackend.config)
        rememberedBackend.previewError = .commandFailed
        let rememberedSetup = AccountSetupController(router: rememberedRouter, backend: rememberedBackend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Companion"), browseHome: rememberedRoot)
        let remembered = SetupNavigation(router: rememberedRouter, setup: rememberedSetup, workspace: SetupWorkspaceStore(root: rememberedRoot))
        await remembered.refreshEntry()
        XCTAssertEqual(rememberedRouter.selectedConfiguration, rememberedBackend.config)
        XCTAssertFalse(remembered.showsCodexPrerequisiteGuidance)
        let host = NativeProjectHost(ControlsView(controller: rememberedRouter, navigation: QuitGuidanceNavigation(), accountSetup: rememberedSetup, setupNavigation: remembered))
        defer { host.close() }; await host.settle()
        XCTAssertNil(host.find("setup-recheck-prerequisite")); XCTAssertNil(remembered.flow)
        XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.commits, 0)
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testWelcomeExplainsAPIOnlySupportAndStorageWithoutBrowse() async throws {
        await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle()
        XCTAssertEqual(navigation.presentation, .welcome)
        XCTAssertNil(host.find("entry-browse"))
        XCTAssertNotNil(host.find("entry-create"))
        for message in [
            "Codex must already work with a supported API service, using its API address and an API key. This app can choose between API connections, such as a personal API connection and a work API connection. It cannot use ChatGPT subscription sign-in as a connection or mix it with API connections across projects.",
            "Creating and saving a setup does not start the router or change Codex's connection. You choose when to do that later.",
            "Your Project Router configuration will be saved in its own folder inside:",
            "The configuration stores your named connections, references to their keys, and project assignments. API keys themselves stay in macOS Keychain.",
            "Open an existing setup…", "Choose a different save location…"
        ] { XCTAssertTrue(host.text.contains(message), "Missing welcome explanation: \(message)") }
        XCTAssertEqual(native.defaultReads, 0)
        XCTAssertEqual(native.creates, 0)
        XCTAssertEqual(backend.starts, 0)
        XCTAssertEqual(backend.controls, 0)
        XCTAssertEqual(backend.commits, 0)
        XCTAssertNil(navigation.destination)
    }
    func testWelcomeShowsWorkspaceSaveParentWithoutAllocatingDestination() async throws {
        func scrollView(in view: NSView) -> NSScrollView? {
            if let scroll = view as? NSScrollView { return scroll }
            return view.subviews.lazy.compactMap { scrollView(in: $0) }.first
        }
        let names = ["another-user", "A different home with spaces 開発 " + String(repeating: "long-location-", count: 8)]
        for (index, name) in names.enumerated() {
            let fixtureRoot = root.appendingPathComponent(name)
            try FileManager.default.createDirectory(at: fixtureRoot, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            let fixtureBackend = NavigationBackend(root: fixtureRoot), fixtureSecurity = NavigationSecurity()
            let fixtureRouter = RouterController(backend: fixtureBackend, store: PrivateStore(directory: fixtureRoot.appendingPathComponent("companion")), browseHome: fixtureRoot)
            let fixtureSetup = AccountSetupController(router: fixtureRouter, backend: fixtureBackend, keychain: KeychainStore(security: fixtureSecurity, companionPath: "/Synthetic.app/Companion"), browseHome: fixtureRoot)
            let fixtureNavigation = SetupNavigation(router: fixtureRouter, setup: fixtureSetup, workspace: SetupWorkspaceStore(root: fixtureRoot))
            await fixtureNavigation.refreshEntry()
            let host = NativeProjectHost(ControlsView(controller: fixtureRouter, navigation: QuitGuidanceNavigation(), accountSetup: fixtureSetup, setupNavigation: fixtureNavigation))
            defer { host.close() }
            await host.settle()
            let expectedParent = fixtureRoot.path + "/setups"
            XCTAssertTrue(host.text.contains(expectedParent), "Welcome must display the injected workspace's default parent")
            XCTAssertFalse(FileManager.default.fileExists(atPath: expectedParent))
            XCTAssertNil(fixtureNavigation.destination)
            XCTAssertEqual(fixtureBackend.commits, 0); XCTAssertEqual(fixtureBackend.starts, 0); XCTAssertEqual(fixtureBackend.controls, 0)
            XCTAssertEqual(fixtureSecurity.defaultReads, 0); XCTAssertEqual(fixtureSecurity.creates, 0)
            guard host.text.contains(expectedParent) else { continue }
            let content = try XCTUnwrap(host.window.contentView)
            let scroll = try XCTUnwrap(scrollView(in: content)), document = try XCTUnwrap(scroll.documentView)
            for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
                host.window.appearance = try XCTUnwrap(NSAppearance(named: appearance))
                for size in [NSSize(width: 600, height: 560), NSSize(width: 800, height: 820)] {
                    host.window.setContentSize(size); await host.settle()
                    let clip = scroll.contentView
                    clip.scroll(to: NSPoint(x: 0, y: document.isFlipped ? max(0, document.bounds.maxY - clip.bounds.height) : document.bounds.minY))
                    scroll.reflectScrolledClipView(clip); await host.settle()
                    let path = try XCTUnwrap(host.elements().first { $0.accessibilityValue() as? String == expectedParent || $0.accessibilityLabel() == expectedParent })
                    let viewport = host.window.convertToScreen(clip.convert(clip.bounds, to: nil)), frame = path.accessibilityFrame()
                    XCTAssertGreaterThan(frame.width, 0)
                    XCTAssertGreaterThanOrEqual(frame.minX, viewport.minX - 1)
                    XCTAssertLessThanOrEqual(frame.maxX, viewport.maxX + 1)
                    XCTAssertTrue(viewport.contains(frame), "The complete path must be reachable in the existing scroll view")
                    if index == 1 { XCTAssertGreaterThan(frame.height, 24, "The long path must wrap") }
                    try host.snapshot("default-save-folder-\(index)-\(appearance.rawValue)-\(Int(size.width))", width: size.width, height: size.height)
                }
            }
            XCTAssertFalse(FileManager.default.fileExists(atPath: expectedParent))
            XCTAssertTrue(host.text.contains("Choose a different save location…"))
        }
    }
    func testResumeRetainsReadOnlyBrowseAndReturnsWithoutMutation() async throws {
        await navigation.beginNewSetup()
        await navigation.saveAndFinishLater()
        let draft = try XCTUnwrap(store.loadDraft())
        let draftID = draft.id
        let destination = URL(fileURLWithPath: try XCTUnwrap(draft.destination))
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle()
        XCTAssertEqual(navigation.presentation, .resume)
        XCTAssertNotNil(host.find("entry-browse"))
        try host.press("entry-browse"); await host.settle()
        XCTAssertEqual(navigation.presentation, .projects)
        XCTAssertTrue(host.text.contains("browsing only until setup is ready"))
        try host.press(title: "Back", in: host.window); await host.settle()
        XCTAssertEqual(navigation.presentation, .resume)
        XCTAssertEqual(try store.loadDraft()?.id, draftID)
        XCTAssertFalse(FileManager.default.fileExists(atPath: destination.path))
        XCTAssertEqual(native.creates, 0)
        XCTAssertEqual(backend.starts, 0)
        XCTAssertEqual(backend.controls, 0)
        XCTAssertEqual(backend.commits, 0)
    }
    func testInitialInspectionNeverShowsWelcomeBeforeEvidence() async throws {
        XCTAssertEqual(String(describing: navigation.presentation), "checking")
        backend.ready = true
        await router.selectConfiguration(backend.config)
        backend.holdInspection = true
        let pending = Task { await navigation.refreshEntry() }
        for _ in 0..<1000 { if backend.inspectionWaiter != nil { break }; await Task.yield() }
        XCTAssertNotNil(backend.inspectionWaiter)
        XCTAssertEqual(String(describing: navigation.presentation), "checking")
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
        backend.releaseInspection(); await pending.value
        XCTAssertEqual(navigation.presentation, .everyday)
    }
    func testRememberedMissingIsDistinctFromUnavailableAndRecovery() async throws {
        await router.selectConfiguration(backend.config)
        let selection = router.selectedConfiguration
        backend.configurationState = "missing"
        await navigation.refreshEntry()
        XCTAssertEqual(String(describing: navigation.presentation), "missingSetup")
        XCTAssertEqual(router.selectedConfiguration, selection)
        XCTAssertFalse(FileManager.default.fileExists(atPath: backend.config.path))
        backend.configurationState = "unavailable"
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        backend.configurationState = "missing"; backend.recovery = true
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testLateEntryCannotReplaceChosenTaskOrClosedWindow() async throws {
        backend.ready = true
        await router.selectConfiguration(backend.config)
        backend.holdInspection = true
        let pending = Task { await navigation.refreshEntry() }
        for _ in 0..<1000 { if backend.inspectionWaiter != nil { break }; await Task.yield() }
        XCTAssertNotNil(backend.inspectionWaiter)
        navigation.browseProjects()
        backend.releaseInspection(); await pending.value
        XCTAssertEqual(navigation.presentation, .projects)
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
        navigation.cancelPendingNavigation()
        XCTAssertNil(navigation.flow)
    }
    func testSupersededEntryPreviewCannotReplaceReadyDestination() async throws {
        await router.selectConfiguration(backend.config)
        backend.holdPreview = true
        let older = Task { await navigation.refreshEntry() }
        for _ in 0..<1000 { if backend.previewWaiter != nil { break }; await Task.yield() }
        XCTAssertNotNil(backend.previewWaiter)
        backend.ready = true
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .everyday)
        backend.releasePreview(); await older.value
        XCTAssertEqual(navigation.presentation, .everyday)
        XCTAssertNil(navigation.flow)
    }
    func testExistingDraftResumesAfterPresentationUpgrade() async throws {
        for method in [SetupDraft.KeyMethod.savedItem, .newKey] {
            await navigation.beginNewSetup()
            let flow = try XCTUnwrap(navigation.flow)
            let original = try XCTUnwrap(flow.form.preview.originalDirect.credential)
            flow.confirmCodexKey(original); try flow.next()
            let id = flow.form.accounts[0].id
            flow.form.accounts[0].displayName = "Work"
            flow.form.accounts[0].upstreamBaseUrl = "https://work.invalid/v1"
            try flow.next(); flow.selectKeyMethod(method, for: id)
            if method == .newKey {
                try flow.form.useNewCredential(for: id, keychainPath: "/synthetic/upgrade.keychain-db")
                flow.secret.value = "PUBLIC_UPGRADE_FIXTURE"
            } else { flow.form.accounts[0].credential = original }
            try flow.next(); flow.confirmDefault(id); try flow.next()
            await navigation.saveAndFinishLater()
            let draft = try XCTUnwrap(store.loadDraft())
            XCTAssertEqual(draft.schemaVersion, 1); XCTAssertTrue(draft.defaultConfirmed)
            await navigation.resumeDraft()
            let restored = try XCTUnwrap(navigation.flow)
            XCTAssertEqual(restored.form.accounts[0].id, id)
            XCTAssertEqual(restored.form.accounts[0].displayName, "Work")
            XCTAssertTrue(restored.form.incomingConfirmed)
            XCTAssertEqual(restored.form.defaultSelection, method == .newKey ? "" : id)
            XCTAssertEqual(restored.secret.value, "")
            if method == .newKey { XCTAssertEqual(restored.form.accounts[0].credential?.keychainPath, "/synthetic/upgrade.keychain-db") }
            try navigation.discardDraft()
        }
    }
    func testDestinationChangeWithUnfinishedGuideHonoursKeepWorkingAndFailedPause() async throws {
        var decision = SetupNavigation.CloseDecision.keepWorking
        var prompts = 0
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { prompts += 1; return decision })
        await navigation.beginNewSetup()
        let flow = try XCTUnwrap(navigation.flow)
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle(); navigation.showOperationalGuidance(); await host.settle()
        try host.press("companion-projects"); await host.settle()
        XCTAssertEqual(prompts, 1); XCTAssertNil(host.find("project-search"))
        XCTAssertTrue(navigation.flow === flow)
        decision = .save
        try Data("foreign draft".utf8).write(to: root.appendingPathComponent("companion/setup-draft.json"))
        flow.secret.value = "PUBLIC_PAUSE_FIXTURE"
        try host.press("companion-projects"); await host.settle()
        XCTAssertEqual(prompts, 2); XCTAssertTrue(navigation.flow === flow)
        XCTAssertEqual(navigation.presentation, .guide)
        XCTAssertEqual(flow.secret.value, ""); XCTAssertNotNil(navigation.error)
        XCTAssertNil(host.find("project-search"))
    }
    func testReadOnlyGuideOffersSafeRecoveryWithoutSaving() async throws {
        backend.ready = true; backend.allowStart = true
        await router.selectConfiguration(backend.config); await router.start()
        XCTAssertNotNil(router.ownedRouter)
        await navigation.beginAccountSetup(.add)
        let flow = try XCTUnwrap(navigation.flow)
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle()
        try host.press("setup-show-recovery"); await host.settle()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertTrue(navigation.flow === flow)
        XCTAssertEqual(backend.commits, 0); XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.stops, 0)
    }
    func testCleanEntryAndReadOnlyProjectsNeverStartOrSelect() async throws {
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .welcome, navigation.error ?? "No error")
        navigation.browseProjects()
        XCTAssertEqual(navigation.presentation, .projects)
        XCTAssertNil(router.selectedConfiguration); XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testFirstDraftResumesWithoutSelectingOrPersistingSecret() async throws {
        await navigation.beginNewSetup()
        let flow = try XCTUnwrap(navigation.flow), destination = try XCTUnwrap(navigation.destination)
        flow.form.accounts[0].displayName = "Work"; flow.secret.value = "SYNTHETIC_SECRET"
        await navigation.saveAndFinishLater()
        XCTAssertEqual(flow.secret.value, ""); XCTAssertNil(navigation.flow)
        XCTAssertEqual(navigation.presentation, .resume)
        let draft = try XCTUnwrap(store.loadDraft())
        XCTAssertEqual(draft.destination, destination.path)
        XCTAssertNil(router.selectedConfiguration)
        await navigation.resumeDraft()
        XCTAssertEqual(navigation.flow?.form.accounts[0].displayName, "Work")
        XCTAssertEqual(navigation.flow?.secret.value, "")
        XCTAssertEqual(navigation.presentation, .guide)
        XCTAssertNil(router.selectedConfiguration)
    }
    func testExistingDraftCannotBeSilentlyReplacedByNewTask() async throws {
        await navigation.beginNewSetup(); await navigation.saveAndFinishLater()
        let draft = try XCTUnwrap(store.loadDraft())
        await navigation.beginNewSetup()
        XCTAssertEqual(navigation.presentation, .resume); XCTAssertEqual(try store.loadDraft(), draft)
        XCTAssertNil(navigation.flow)
        try navigation.discardDraft()
        await navigation.beginNewSetup()
        XCTAssertEqual(navigation.presentation, .guide); XCTAssertNotEqual(navigation.destination?.path, draft.destination)
    }
    func testReadySetupStaysEverydayAndUsableAlongsideLaterDraft() async throws {
        await router.selectConfiguration(backend.config)
        backend.ready = true
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .everyday)
        let before = router.selectedConfiguration
        await navigation.beginAccountSetup(.add)
        XCTAssertEqual(navigation.presentation, .guide)
        await navigation.saveAndFinishLater()
        XCTAssertEqual(navigation.presentation, .everyday)
        XCTAssertEqual(router.selectedConfiguration, before); XCTAssertTrue(router.canStart)
        XCTAssertNotNil(try store.loadDraft()); XCTAssertEqual(backend.starts, 0)
    }
    func testRecoveryAndCorruptDraftTakePrecedenceWithoutDiscard() async throws {
        await navigation.beginNewSetup(); await navigation.saveAndFinishLater()
        let path = root.appendingPathComponent("companion/setup-draft.json"), bytes = try Data(contentsOf: path)
        backend.recovery = true
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertEqual(try Data(contentsOf: path), bytes)
        backend.recovery = false
        try Data("corrupt".utf8).write(to: path)
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention)
    }
    func testCloseCancelKeepsFormAndDiscardInvalidatesHeldPreparation() async throws {
        await navigation.beginNewSetup()
        let form = navigation.flow
        let cancelled = await navigation.requestClose(); XCTAssertFalse(cancelled)
        XCTAssertTrue(navigation.flow === form)
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { .discard })
        await navigation.beginNewSetup()
        let closed = await navigation.requestClose(); XCTAssertTrue(closed)
        XCTAssertNil(navigation.flow); XCTAssertNil(try store.loadDraft()); XCTAssertEqual(backend.starts, 0)
    }
    func testCloseSaveFailureKeepsFormAndClearsPastedValueTruthfully() async throws {
        await navigation.beginNewSetup()
        let flow = try XCTUnwrap(navigation.flow)
        flow.secret.value = "SYNTHETIC_SECRET"
        let path = root.appendingPathComponent("companion/setup-draft.json")
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        host.window.setContentSize(.init(width: 600, height: 560)); await host.settle()
        try Data("foreign".utf8).write(to: path)
        try host.press("setup-finish-later"); await host.settle()
        XCTAssertTrue(navigation.flow === flow); XCTAssertEqual(flow.secret.value, "")
        XCTAssertNotNil(navigation.error); XCTAssertEqual(navigation.presentation, .guide)
        let feedback = try XCTUnwrap(host.find("setup-feedback"))
        let field = try XCTUnwrap(feedback.object as? NSTextField ?? (feedback.object as? NSCell)?.controlView as? NSTextField)
        XCTAssertTrue(host.window.firstResponder === field || (field.currentEditor() != nil && host.window.firstResponder === field.currentEditor()))
        let area = try XCTUnwrap(host.window.contentView)
        XCTAssertTrue(host.window.convertToScreen(area.convert(area.bounds, to: nil)).contains(feedback.accessibilityFrame()))
    }
    func testIncompleteAndLegacyConfigurationsOpenRelevantGuide() async throws {
        await router.selectConfiguration(backend.config)
        for kind in ["accounts", "legacy"] {
            backend.kind = kind; backend.ready = false
            await navigation.refreshEntry()
            XCTAssertEqual(navigation.presentation, .guide)
            XCTAssertEqual(navigation.flow?.form.intent, kind == "legacy" ? .importConfiguration : .add)
            try navigation.discardDraft()
        }
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testCloseBeforeHeldPreviewFinishesDoesNotReopenForm() async throws {
        backend.holdPreview = true
        let opening = Task { await navigation.beginNewSetup() }
        for _ in 0..<1000 { if backend.previewWaiter != nil { break }; await Task.yield() }
        XCTAssertNotNil(backend.previewWaiter)
        let closed = await navigation.requestClose(); XCTAssertTrue(closed)
        backend.releasePreview(); await opening.value
        XCTAssertNil(navigation.flow)
    }
    func testRenamedNormalConfigurationBesideActivationEvidenceRequiresAttention() async throws {
        navigation = nil; setup = nil; router = nil
        try Data("saved-activation-evidence".utf8).write(to: root.appendingPathComponent("activation.json"))
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: store)
        backend.recovery = true
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertEqual(router.selectedConfiguration, backend.config)
        XCTAssertEqual(backend.starts, 0)
    }
    func testQuitCancellationPreservesProgressAndNeverStops() async throws {
        var decisions = 0, terminations = 0
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { decisions += 1; return .keepWorking })
        await navigation.beginNewSetup()
        let delegate = RouterAppDelegate(controller: router, accountSetup: setup, setupNavigation: navigation,
            presentQuitAlert: { _ in XCTFail("Idle close cancellation needs no blocked-Quit alert"); return .alertSecondButtonReturn },
            terminate: { terminations += 1 })
        await delegate.requestQuit()?.value
        XCTAssertEqual(decisions, 1); XCTAssertEqual(terminations, 0); XCTAssertFalse(router.quitRequested)
        XCTAssertNotNil(navigation.flow); XCTAssertEqual(backend.controls, 0)
    }
    func testSavedCleanupFailureNeverOffersAnotherCreationAndRelaunchRecognizesReceipt() async throws {
        await navigation.beginNewSetup()
        let flow = try XCTUnwrap(navigation.flow), path = try XCTUnwrap(navigation.destination)
        let incoming = try XCTUnwrap(flow.form.preview.originalDirect.credential)
        flow.confirmCodexKey(incoming); try flow.next()
        flow.form.accounts[0].displayName = "Work"; flow.form.accounts[0].upstreamBaseUrl = "https://work.invalid/v1"
        try flow.next()
        let id = flow.form.accounts[0].id
        flow.selectKeyMethod(.newKey, for: id)
        try flow.form.useNewCredential(for: id, keychainPath: "/synthetic/items.keychain-db")
        flow.secret.value = "SYNTHETIC_SECRET"
        try flow.next(); flow.confirmDefault(id); try flow.next()
        backend.onCommit = {
            let draftPath = self.root.appendingPathComponent("companion/setup-draft.json")
            let bytes = try Data(contentsOf: draftPath)
            try bytes.write(to: draftPath, options: .atomic)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: draftPath.path)
        }
        await navigation.save()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        XCTAssertTrue(navigation.error?.contains("Setup was saved") == true)
        XCTAssertNil(navigation.flow); XCTAssertEqual(native.creates, 1)
        XCTAssertEqual(router.selectedConfiguration, path)
        XCTAssertEqual(try SetupTransactionStore(configPath: path).load()?.phase, .complete)
        let mismatchStore = SetupWorkspaceStore(root: root)
        var mismatch = try XCTUnwrap(mismatchStore.loadDraft())
        mismatch.accounts[0].newKeychainPath = "/synthetic/different.keychain-db"
        mismatch.defaultConfirmed = true
        try mismatchStore.saveDraft(mismatch)
        let rejected = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
        await rejected.refreshEntry()
        XCTAssertEqual(rejected.presentation, .needsAttention)
        XCTAssertNil(rejected.flow); XCTAssertEqual(native.creates, 1)
        let correctedStore = SetupWorkspaceStore(root: root)
        var corrected = try XCTUnwrap(correctedStore.loadDraft())
        corrected.accounts[0].newKeychainPath = "/synthetic/items.keychain-db"
        // Editing an array element invalidates default confirmation; restore the user's explicit choice.
        corrected.defaultConfirmed = true
        try correctedStore.saveDraft(corrected)
        let restarted = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
        await restarted.refreshEntry()
        XCTAssertEqual(restarted.presentation, .everyday)
        XCTAssertNil(restarted.flow); XCTAssertNil(try SetupWorkspaceStore(root: root).loadDraft())
        await restarted.resumeDraft()
        XCTAssertEqual(native.creates, 1); XCTAssertEqual(backend.commits, 1)
    }
    func testNativeEntryResumeAndEverydayLayouts() async throws {
        await navigation.refreshEntry()
        var host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        await host.settle(); try host.snapshot("setup-welcome-normal")
        host.window.setContentSize(.init(width: 600, height: 560)); await host.settle(); try host.snapshot("setup-welcome-minimum", width: 600, height: 560)
        XCTAssertTrue(host.text.contains("Welcome to Codex Project Router")); host.close()
        await navigation.beginNewSetup(); await navigation.saveAndFinishLater()
        host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        await host.settle(); try host.snapshot("setup-resume-normal")
        host.window.setContentSize(.init(width: 600, height: 560)); await host.settle(); try host.snapshot("setup-resume-minimum", width: 600, height: 560)
        XCTAssertTrue(host.text.contains("Continue unfinished setup")); host.close()
        try navigation.discardDraft(); backend.ready = true; await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle(); try host.snapshot("setup-everyday-normal")
        XCTAssertTrue(host.text.contains("Router not running")); XCTAssertTrue(host.text.contains("Start router"))
        XCTAssertTrue(host.text.contains("Default connection: Original"))
        XCTAssertTrue(host.text.contains("Project routing")); XCTAssertFalse(host.text.contains("Choose a different save location…"))
        XCTAssertFalse(host.text.contains("Open another setup…"))
    }
    func testInterruptedCreatedReceiptAtManagedDestinationShowsRecoveryBeforeResume() async throws {
        await navigation.beginNewSetup()
        let path = try XCTUnwrap(navigation.destination), flow = try XCTUnwrap(navigation.flow)
        let account = AccountRecord(id: flow.form.accounts[0].id, displayName: "Interrupted Work", upstreamBaseUrl: "https://work.invalid/v1", credential: .init(keychainPath: "/synthetic/items.keychain-db", service: "synthetic", account: "created"))
        let context = flow.form.preview.context
        await navigation.saveAndFinishLater()
        await router.selectConfiguration(path)
        let transaction = SetupTransactionStore(configPath: path), operation = UUID().uuidString
        try transaction.begin(context: context, operationID: operation, receipt: nil)
        try transaction.prepare(.init(operationId: operation, account: account, context: context)); try transaction.advance(.itemCreated)
        navigation = nil; setup = nil; router = nil
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Companion"), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .needsAttention); XCTAssertNil(navigation.flow)
        XCTAssertEqual(setup.pendingReceipt?.phase, .itemCreated); XCTAssertFalse(router.canBeginAccountSetup)
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }; await host.settle()
        XCTAssertTrue(host.text.contains("Do not create"))
        try host.press(title: "Show save recovery", in: host.window); await host.settle()
        XCTAssertTrue(host.text.contains("Interrupted Work")); XCTAssertTrue(host.text.contains("Do not create"))
        XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.starts, 0)
    }
    func testReadyDefaultPathEntersEverydayWithoutScanningOtherFiles() async throws {
        navigation = nil; setup = nil; router = nil
        try Data("{}".utf8).write(to: backend.config)
        try Data("unrelated".utf8).write(to: root.appendingPathComponent("old-backup.json"))
        backend.ready = true
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Companion"), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .everyday); XCTAssertEqual(router.selectedConfiguration, backend.config)
        XCTAssertNil(navigation.flow); XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
        XCTAssertEqual(try Data(contentsOf: root.appendingPathComponent("old-backup.json")), Data("unrelated".utf8))
    }
    func testCorruptPrivateJournalNeverEntersWelcomeOrAllocatesCandidate() async throws {
        navigation = nil; setup = nil; router = nil
        try Data("corrupt".utf8).write(to: root.appendingPathComponent("companion/state.json"))
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Companion"), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
        await navigation.refreshEntry(); await navigation.beginNewSetup()
        XCTAssertEqual(navigation.presentation, .needsAttention); XCTAssertNil(navigation.destination)
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.appendingPathComponent("setups").path))
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testRunningReadySetupWithLaterDraftKeepsRunningWhenQuitIsCancelled() async throws {
        backend.ready = true; backend.allowStart = true
        await router.selectConfiguration(backend.config); await router.start()
        XCTAssertNotNil(router.ownedRouter); XCTAssertTrue(router.canStop)
        var decisions = 0, alerts = 0
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { decisions += 1; return .keepWorking })
        await navigation.beginAccountSetup(.add)
        let delegate = RouterAppDelegate(controller: router, accountSetup: setup, setupNavigation: navigation,
            presentQuitAlert: { _ in alerts += 1; return .alertSecondButtonReturn }, terminate: { XCTFail("Cancelled progress cannot quit") })
        await delegate.requestQuit()?.value
        XCTAssertEqual(decisions, 1); XCTAssertEqual(alerts, 0); XCTAssertEqual(backend.stops, 0)
        XCTAssertTrue(router.ownedRouter?.process.isRunning == true); XCTAssertNotNil(navigation.flow)
        await navigation.saveAndFinishLater()
        XCTAssertEqual(navigation.presentation, .everyday); XCTAssertEqual(backend.stops, 0)
        XCTAssertTrue(router.ownedRouter?.process.isRunning == true); XCTAssertNotNil(try store.loadDraft())
    }
    func testOperationalQuitGuardPrecedesProgressDecisionAndKeepsGuidance() async throws {
        let quitNavigation = QuitGuidanceNavigation()
        let current = quitNavigation.beginRequest(); quitNavigation.present(current)
        backend.mutationRequiresReconciliation = true
        var decisions = 0, alerts = 0
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { decisions += 1; return .discard })
        // The operational guard must win before the injected progress decision.
        backend.mutationRequiresReconciliation = false; await navigation.beginNewSetup(); backend.mutationRequiresReconciliation = true
        let delegate = RouterAppDelegate(controller: router, accountSetup: setup, navigation: quitNavigation, setupNavigation: navigation,
            presentQuitAlert: { alert in alerts += 1; XCTAssertTrue(alert.informativeText.contains("operation")); return .alertSecondButtonReturn }, terminate: { XCTFail("Uncertain operation cannot quit") })
        await delegate.requestQuit()?.value
        XCTAssertEqual(decisions, 0); XCTAssertEqual(alerts, 1); XCTAssertEqual(backend.stops, 0)
        XCTAssertEqual(quitNavigation.requestID, current)
        XCTAssertNotNil(navigation.flow)
    }
    func testMissingNodeIsActionableBeforeAllocatingAnyCandidate() async throws {
        backend.inspectionError = .nodeUnavailable
        await navigation.beginNewSetup()
        XCTAssertEqual(navigation.presentation, .welcome); XCTAssertNil(navigation.destination)
        XCTAssertFalse(FileManager.default.fileExists(atPath: root.appendingPathComponent("setups").path))
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }; await host.settle()
        XCTAssertTrue(host.text.contains("Select Node 24 executable…")); XCTAssertTrue(host.text.contains("Install Node 24"))
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testConfirmedDirectRecoveryKeepsReadySetupAndLaterDraftUsable() async throws {
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.beginAccountSetup(.add); await navigation.saveAndFinishLater()
        let context = try await backend.previewSetup(configPath: backend.config, browseHome: root).context
        navigation = nil; setup = nil; router = nil
        let privateStore = PrivateStore(directory: root.appendingPathComponent("companion"))
        try privateStore.save(.init(selectedConfigurationPath: backend.config.path, pending: .init(context: context, phase: .directConfirmation)))
        router = RouterController(backend: backend, store: privateStore, browseHome: root)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Companion"), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
        await router.refresh(); await router.confirmDirectResponse()
        XCTAssertEqual(router.desktopConfirmation, .confirmedDirect); XCTAssertNotNil(router.recoveryContext)
        await navigation.refreshEntry()
        XCTAssertEqual(navigation.presentation, .everyday); XCTAssertTrue(router.canStart)
        await navigation.resumeDraft()
        XCTAssertEqual(navigation.presentation, .guide); XCTAssertEqual(router.selectedConfiguration, backend.config)
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(native.creates, 0)
    }
    func testClosedNavigationRejectsLateFileSelection() async throws {
        let token = navigation.requestGeneration
        let closed = await navigation.requestClose(); XCTAssertTrue(closed)
        await navigation.openExistingConfiguration(backend.config, request: token)
        XCTAssertNil(router.selectedConfiguration); XCTAssertNil(navigation.flow)
    }
    func testCustomNewKeyLocationSurvivesNativePauseAndRequiresReentry() async throws {
        await navigation.beginNewSetup()
        let flow = try XCTUnwrap(navigation.flow)
        flow.confirmCodexKey(try XCTUnwrap(flow.form.preview.originalDirect.credential)); try flow.next()
        flow.form.accounts[0].displayName = "Work"; flow.form.accounts[0].upstreamBaseUrl = "https://work.invalid/v1"; try flow.next()
        let id = flow.form.accounts[0].id
        flow.selectKeyMethod(.newKey, for: id); try flow.form.useNewCredential(for: id, keychainPath: "/synthetic/custom.keychain-db")
        flow.secret.value = "SYNTHETIC_SECRET"
        await navigation.saveAndFinishLater(); await navigation.resumeDraft()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle()
        XCTAssertTrue(host.text.contains("/synthetic/custom.keychain-db"))
        XCTAssertEqual(navigation.flow?.secret.value, ""); XCTAssertEqual(native.defaultReads, 0); XCTAssertEqual(native.creates, 0)
        try host.press("setup-next"); await host.settle()
        XCTAssertEqual(navigation.flow?.step, .accountKey(id)); XCTAssertEqual(native.creates, 0)
    }
    func testNativeWindowCloseAndEscapeUseOneSharedDecision() async throws {
        var decisions = 0
        navigation = SetupNavigation(router: router, setup: setup, workspace: store, decideClose: { decisions += 1; return .keepWorking })
        await navigation.beginNewSetup()
        let delegate = RouterAppDelegate(controller: router, accountSetup: setup, setupNavigation: navigation, setActivationPolicy: { _ in true })
        delegate.openControls()
        defer { delegate.controlsWindow?.orderOut(nil); delegate.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification)) }
        let window = try XCTUnwrap(delegate.controlsWindow)
        window.performClose(nil)
        for _ in 0..<30 { await Task.yield() }
        XCTAssertTrue(window.isVisible); XCTAssertEqual(decisions, 1)
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle(); try host.pressKey("\u{1b}", keyCode: 53, in: host.window); await host.settle()
        XCTAssertEqual(decisions, 2); XCTAssertNotNil(navigation.flow)
    }
}

@MainActor final class NavigationBackend: CompanionBackend, AccountSetupBackend {
    let config: URL, home: URL
    var ready = false, recovery = false, kind = "accounts", starts = 0, controls = 0
    var previewError: CompanionError?
    var inspectionError: CompanionError?
    var configurationState: String?
    var holdInspection = false
    var inspectionWaiter: CheckedContinuation<Void, Never>?
    func releaseInspection() { holdInspection = false; inspectionWaiter?.resume(); inspectionWaiter = nil }
    var allowStart = false, running = false, stops = 0
    var process: NavigationProcess?
    var savedPreview: SetupPreview?
    var onCommit: (() throws -> Void)?
    var commits = 0
    var holdPreview = false
    var previewWaiter: CheckedContinuation<Void, Never>?
    func releasePreview() { holdPreview = false; previewWaiter?.resume(); previewWaiter = nil }
    var onChildExit: ((UUID, Int32) -> Void)?
    var setupHelperIsRunning = false, mutationRequiresReconciliation = false
    var uncertainSetupOperationID: String?
    init(root: URL) { config = root.appendingPathComponent("config.json"); home = root.appendingPathComponent("codex") }
    func previewSetup(configPath: URL, browseHome: URL) async throws -> SetupPreview {
        if let previewError { throw previewError }
        if let inspectionError { throw inspectionError }
        if holdPreview { await withCheckedContinuation { previewWaiter = $0 } }
        if let savedPreview, savedPreview.context.configPath == configPath.path { return savedPreview }
        let ref = CredentialReference(keychainPath: "/synthetic/items.keychain-db", service: "synthetic", account: "original")
        let a = SetupPreview.Account(id: "11111111-1111-4111-8111-111111111111", displayName: "Original", upstreamBaseUrl: "https://synthetic.invalid/v1", credential: ref, sourceAlias: nil)
        return .init(context: .init(configPath: configPath.path, codexHome: home.path, providerId: "synthetic", listenPort: 43123), configurationRevision: String(repeating: "a", count: 64), setupState: ready ? "ready" : "required", sourceKind: configPath == config ? kind : "missing", accounts: ready ? [a] : [], routeAccounts: [:], incomingCredential: ready ? ref : nil, defaultAccountId: ready ? a.id : nil, incomingHint: .init(service: "synthetic", account: "original"), originalDirect: a)
    }
    func inspect(configPath: URL?, browseHome: URL) async throws -> Inspection {
        if holdInspection { await withCheckedContinuation { inspectionWaiter = $0 } }
        if let inspectionError { throw inspectionError }
        if let savedPreview, savedPreview.context.configPath == configPath?.path {
            return .init(configuration: .init(state: "valid", path: configPath?.path, mode: "accounts", setupState: "ready"), context: savedPreview.context, revision: "saved", provider: .init(state: "direct", recoveryRequired: false, proxyReady: false, recordPhase: "none"), catalog: .init(state: "ready", entries: []))
        }
        return .init(configuration: .init(state: configurationState ?? (configPath == nil || configPath != config ? "missing" : "valid"), path: configPath?.path, mode: kind, setupState: ready ? "ready" : "required", defaultAccount: ready ? .init(id: "11111111-1111-4111-8111-111111111111", displayName: "Original") : nil), context: configPath == config ? .init(configPath: config.path, codexHome: home.path, providerId: "synthetic", listenPort: 43123) : nil, revision: "synthetic", provider: .init(state: "direct", recoveryRequired: recovery, proxyReady: running, recordPhase: "none"), catalog: .init(state: "ready", entries: []))
    }
    func commitSetup(_ change: SetupChange, context: ActivationContext, revision: String, operationID: String) async throws -> SetupCommitResult {
        var p = try await previewSetup(configPath: URL(fileURLWithPath: context.configPath), browseHome: home)
        guard case let .createConfiguration(account, incoming, id) = change else { throw CompanionError.commandFailed }
        p.accounts = [.init(id: account.id, displayName: account.displayName, upstreamBaseUrl: account.upstreamBaseUrl, credential: account.credential, sourceAlias: nil)]
        p.incomingCredential = incoming; p.defaultAccountId = id; p.setupState = "ready"; p.sourceKind = "accounts"; p.configurationRevision = String(repeating: "c", count: 64)
        savedPreview = p; commits += 1; try onCommit?()
        return .init(context: context, operationId: operationID, setupState: "ready", configurationRevision: p.configurationRevision, checkpointPath: nil, changed: true)
    }
    func probeSetupPort(_ context: ActivationContext) async -> StopOutcome.PortState { .empty }
    func finishSetupReconciliation(operationID: String) throws { throw CompanionError.mutationBusy }
    func validateNode(_ path: URL) async throws -> URL { path }
    func setNodeExecutable(_ path: URL) {}
    func start(configPath: URL) async throws -> OwnedRouter {
        starts += 1; guard allowStart else { throw CompanionError.startupFailed }
        let child = NavigationProcess(); process = child; running = true
        return .init(process: child, context: try await previewSetup(configPath: configPath, browseHome: home).context)
    }
    func control(action: ControlAction, configPath: URL, expectedContext: ActivationContext) async throws -> ControlResult { controls += 1; throw CompanionError.commandFailed }
    func readRoutingMode(_ child: OwnedRouter) async throws -> ProjectRoutingMode { .off }
    func setRoutingMode(_ mode: ProjectRoutingMode, for child: OwnedRouter) async throws -> ProjectRoutingMode { mode }
    func stop(_ child: OwnedRouter) async throws -> StopOutcome { stops += 1; process?.alive = false; running = false; return .init(childExited: true, portState: .empty) }
}

private final class NavigationSecurity: KeychainSecurity {
    var creates = 0, defaultReads = 0
    func searchListPaths() throws -> [String] { ["/synthetic/items.keychain-db"] }
    func defaultKeychainPath() throws -> String { defaultReads += 1; return "/synthetic/items.keychain-db" }
    func metadata(keychainPath: String, query: [String: Any]) throws -> [[String: Any]] {
        guard creates > 0 else { return [] }
        return [[kSecAttrService as String: query[kSecAttrService as String] as? String ?? "synthetic", kSecAttrAccount as String: query[kSecAttrAccount as String] as? String ?? "original"]]
    }
    func create(reference: CredentialReference, secret: UnsafeRawBufferPointer, trustedApplicationPaths: [String]) throws { creates += 1 }
}

final class NavigationProcess: Process, @unchecked Sendable {
    var alive = true
    override var isRunning: Bool { alive }
}
