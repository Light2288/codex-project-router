import XCTest
import AppKit
import SwiftUI
import Security
@testable import CompanionCore
@testable import CodexProjectRouter

/// Real rendered controls, Node persistence and disposable native Security state.
@MainActor final class GuidedSetupIntegrationTests: XCTestCase {
    private var root: URL!, home: URL!, provider: Data!, keychain: OwnedScratchKeychain!
    private var backend: ProcessBackend!, router: RouterController!, setup: AccountSetupController!, navigation: SetupNavigation!, host: NativeProjectHost!
    private var original: CredentialReference!
    private var privateStore: PrivateStore?
    private var previousSearchPaths: Set<String> = []
    private var previousDefault: (OSStatus, SecKeychain?)?
    override func setUp() async throws {
        root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches/guided-acceptance-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        previousDefault = try defaultKeychain()
        previousSearchPaths = Set(try searchList().map { try keychainPath($0) })
        keychain = try OwnedScratchKeychain(parent: root.path); try keychain.create()
        home = root.appendingPathComponent("codex")
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        original = .init(keychainPath: keychain.path, service: "owned-guided-original", account: "synthetic-original")
        try await KeychainStore().createGenericPassword(reference: original, secret: KeychainSecret("PUBLIC_ORIGINAL_FIXTURE"))
        try keychain.captureCompletedOwnedAdd()
        provider = Data("""
        model_provider = "synthetic"
        [model_providers.synthetic]
        base_url = "https://synthetic.invalid/v1"
        wire_api = "responses"
        supports_websockets = false
        [model_providers.synthetic.auth]
        command = "/usr/bin/security"
        args = ["find-generic-password", "-w", "-s", "owned-guided-original", "-a", "synthetic-original", "\(keychain.path)"]
        """.utf8)
        try provider.write(to: home.appendingPathComponent("config.toml"))
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: home.appendingPathComponent("config.toml").path)
        try Data("{\"local-projects\":{}}".utf8).write(to: home.appendingPathComponent(".codex-global-state.json"))
        let environment = ProcessInfo.processInfo.environment
        let candidates = [environment["npm_node_execpath"]].compactMap { $0 } + (environment["PATH"] ?? "").split(separator: ":").map { String($0) + "/node" }
        let node = try XCTUnwrap(candidates.first { FileManager.default.isExecutableFile(atPath: $0) })
        var repository = URL(fileURLWithPath: #filePath); for _ in 0..<4 { repository.deleteLastPathComponent() }
        backend = ProcessBackend(resourcesURL: repository, nodeExecutable: URL(fileURLWithPath: node).resolvingSymlinksInPath())
        makeControllers()
    }
    private func makeControllers() {
        navigation = nil; setup = nil; router = nil
        privateStore?.releaseInstanceLock()
        privateStore = PrivateStore(directory: root.appendingPathComponent("companion"))
        router = RouterController(backend: backend, store: privateStore!, browseHome: home)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(), browseHome: home)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root))
    }
    override func tearDown() async throws {
        host?.close(); host = nil; navigation = nil; setup = nil; router = nil; backend = nil
        // Keep owned evidence when native cleanup cannot be verified.
        try keychain?.cleanup(); keychain = nil
        if let previousDefault {
            let current = try defaultKeychain()
            XCTAssertEqual(current.0, previousDefault.0)
            if let before = previousDefault.1, let after = current.1 { XCTAssertTrue(CFEqual(before, after)) }
            else { XCTAssertNil(previousDefault.1); XCTAssertNil(current.1) }
        }
        XCTAssertEqual(Set(try searchList().map { try keychainPath($0) }), previousSearchPaths)
        if let root { try FileManager.default.removeItem(at: root) }
    }
    private func mount() async {
        host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        await host.settle()
    }
    private func wait(_ condition: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
        for _ in 0..<60 { if condition() { return }; await host.settle() }
        XCTAssertTrue(condition(), "Native guide did not reach expected state", file: file, line: line)
    }
    private func edit(_ identifier: String, _ text: String) throws {
        let element = try XCTUnwrap(host.find(identifier), "Missing field \(identifier)")
        let field = try XCTUnwrap((element.object as? NSCell)?.controlView as? NSTextField ?? element.object as? NSTextField)
        XCTAssertTrue(host.window.makeFirstResponder(field))
        field.selectText(nil)
        let editor = try XCTUnwrap(field.currentEditor() as? NSTextView)
        editor.selectAll(nil); editor.insertText(text, replacementRange: editor.selectedRange())
    }
    private func chooseOriginal() async throws {
        try host.press("codex-find-key"); await wait { self.host.find("codex-confirm-suggestion") != nil }
        XCTAssertFalse(try XCTUnwrap(navigation.flow).form.incomingConfirmed)
        try host.press("codex-confirm-suggestion"); await host.settle()
        try host.press("setup-next"); await host.settle()
    }
    private func begin() async throws {
        await navigation.refreshEntry(); await mount()
        XCTAssertEqual(navigation.presentation, .welcome)
        try host.press(title: "Create a new setup", in: host.window)
        await wait { self.navigation.flow != nil }
        try await chooseOriginal()
        try edit("setup-account-name", "Synthetic Work")
        try edit("setup-api-address", "https://work.invalid/v1")
        try host.press("setup-next"); await host.settle()
    }
    private func finishAndAssert(_ reference: CredentialReference, pasted: String? = nil) async throws {
        try host.press("setup-next"); await host.settle()
        XCTAssertEqual(navigation.flow?.step, .defaultAccount)
        XCTAssertTrue(try XCTUnwrap(navigation.flow).form.defaultSelection.isEmpty)
        try host.press("setup-confirm-default"); await host.settle()
        try host.press("setup-next"); await host.settle()
        XCTAssertEqual(navigation.flow?.step, .review)
        let destination = try XCTUnwrap(navigation.destination)
        XCTAssertNil(router.selectedConfiguration); XCTAssertFalse(FileManager.default.fileExists(atPath: destination.path))
        try host.snapshot("integrated-review-minimum", width: 600, height: 560)
        try host.press("setup-save")
        await wait { self.navigation.flow == nil }
        XCTAssertEqual(setup.state, .saved, setup.error ?? navigation.error ?? "No error")
        if pasted != nil && setup.state == .saved { try keychain.captureCompletedOwnedAdd() }
        XCTAssertEqual(navigation.presentation, .everyday); XCTAssertEqual(router.selectedConfiguration, destination)
        let data = try Data(contentsOf: destination)
        let saved = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(saved["schemaVersion"] as? Int, 2)
        let routing = try XCTUnwrap(saved["accountRouting"] as? [String: Any])
        let accounts = try XCTUnwrap(routing["accounts"] as? [String: [String: Any]])
        let id = try XCTUnwrap(routing["defaultAccountId"] as? String)
        let credential = try XCTUnwrap(accounts[id]?["credential"] as? [String: String])
        XCTAssertEqual(credential, ["keychainPath": reference.keychainPath, "service": reference.service, "account": reference.account])
        XCTAssertEqual(accounts[id]?["upstreamBaseUrl"] as? String, "https://work.invalid/v1")
        XCTAssertNil(try SetupWorkspaceStore(root: root).loadDraft())
        XCTAssertEqual(router.inspection?.configuration.setupState, "ready"); XCTAssertTrue(router.canStart)
        XCTAssertNil(router.ownedRouter); XCTAssertEqual(router.desktopConfirmation, .unknown)
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), provider)
        XCTAssertFalse(FileManager.default.fileExists(atPath: destination.deletingLastPathComponent().appendingPathComponent("activation.json").path))
        if let pasted {
            for directory in [destination.deletingLastPathComponent(), root.appendingPathComponent("companion")] {
                for file in try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isRegularFileKey]) where try file.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true {
                    XCTAssertFalse(try Data(contentsOf: file).range(of: Data(pasted.utf8)) != nil, "Pasted bytes must not persist")
                }
            }
        }
        host.close(); host = nil; makeControllers(); await navigation.refreshEntry(); await mount()
        XCTAssertEqual(navigation.presentation, .everyday, navigation.error ?? router.error ?? "No error")
        let before = try Data(contentsOf: destination)
        try host.press("companion-setup"); await host.settle()
        try host.press("setup-add-connection"); await wait { self.navigation.flow != nil }
        try edit("setup-account-name", "Paused Second")
        try host.press("setup-finish-later"); await wait { self.navigation.flow == nil }
        XCTAssertEqual(navigation.presentation, .everyday); XCTAssertTrue(router.canStart)
        XCTAssertEqual(try SetupWorkspaceStore(root: root).loadDraft()?.accounts.last?.displayName, "Paused Second")
        XCTAssertEqual(try Data(contentsOf: destination), before)
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), provider)
        XCTAssertNil(router.ownedRouter)
    }
    func testCodexAutomaticAndManualSelectionUseOnlyOwnedKeychain() async throws {
        try requireUnlockedNativeSession()
        let application = NSApplication.shared
        let previousPolicy = application.activationPolicy()
        NSApp.setActivationPolicy(.regular); NSApp.activate()
        defer {
            for panel in NSApp.windows.compactMap({ $0 as? NSOpenPanel }) where panel.isVisible { panel.cancel(nil) }
            NSApp.setActivationPolicy(previousPolicy)
        }
        await navigation.refreshEntry(); await mount()
        try host.press("entry-create"); await wait { self.navigation.flow != nil }
        var flow = try XCTUnwrap(navigation.flow)
        XCTAssertFalse(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
        try host.press("codex-find-key"); await wait { self.host.find("codex-confirm-suggestion") != nil }
        XCTAssertFalse(flow.form.incomingConfirmed)
        XCTAssertFalse(host.text.contains("Service: owned-guided-original"))
        XCTAssertFalse(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
        try host.press("codex-confirm-suggestion"); await host.settle()
        XCTAssertEqual(flow.form.incomingSelection, original)
        XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
        XCTAssertNotNil(host.find("codex-key-confirmation"))
        XCTAssertNil(flow.form.accounts[0].credential); XCTAssertTrue(flow.form.defaultSelection.isEmpty)
        try host.press("codex-manual-choice"); await host.settle()
        try host.press("keychain-search-options"); await host.settle()
        try edit("keychain-path-filter", URL(fileURLWithPath: keychain.path).deletingLastPathComponent().appendingPathComponent("previous.keychain-db").path)
        await host.settle()
        try host.press("keychain-choose-file"); await host.settle()
        let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
        try await host.selectExistingFile(URL(fileURLWithPath: keychain.path), in: panel)
        try host.press("codex-manual-choice"); await host.settle()
        try host.press("codex-manual-choice"); await host.settle()
        XCTAssertTrue(host.text.contains("Search location: " + keychain.path))
        XCTAssertNil(host.find("keychain-use-0"))
        try host.press("keychain-lookup"); await wait { self.host.find("keychain-use-0") != nil }
        XCTAssertTrue(host.text.contains(keychain.path))
        XCTAssertFalse(try XCTUnwrap(host.find("keychain-use-0")).isAccessibilityEnabled())
        XCTAssertEqual(flow.form.incomingSelection, original)
        try navigation.discardDraft(); await host.settle()
        await navigation.beginNewSetup(); await host.settle()
        flow = try XCTUnwrap(navigation.flow)
        XCTAssertNil(flow.confirmedCodexKey)
        try host.press("codex-manual-choice"); await host.settle()
        try host.press("keychain-search-options"); await host.settle()
        try edit("keychain-path-filter", keychain.path); await host.settle()
        try host.press("keychain-lookup"); await wait { self.host.find("keychain-use-0") != nil }
        try host.press("keychain-use-0"); await host.settle()
        XCTAssertEqual(flow.form.incomingSelection, original)
        XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
        try host.press("codex-manual-choice"); await host.settle()
        XCTAssertNotNil(host.find("codex-key-confirmation"))
        try host.press("codex-manual-choice"); await host.settle()
        XCTAssertTrue(host.text.contains("Search location: " + keychain.path))
        let plain = URL(fileURLWithPath: keychain.path).deletingLastPathComponent().appendingPathComponent("ordinary-file.txt")
        try Data("PUBLIC_NOT_A_KEYCHAIN".utf8).write(to: plain)
        defer { do { try FileManager.default.removeItem(at: plain) } catch { XCTFail("Owned plain-file cleanup: \(error)") } }
        try host.press("keychain-choose-file"); await host.settle()
        let invalidPanel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
        try await host.selectExistingFile(plain, in: invalidPanel)
        try host.press("keychain-lookup")
        await wait { self.host.find("keychain-technical-details") != nil || self.host.text.contains("cannot use this Keychain") }
        XCTAssertNil(host.find("keychain-use-0")); XCTAssertTrue(host.text.contains(plain.path))
        XCTAssertEqual(flow.form.incomingSelection, original); XCTAssertTrue(flow.form.incomingConfirmed)
        XCTAssertNil(flow.form.accounts[0].credential); XCTAssertTrue(flow.form.defaultSelection.isEmpty)
        let items = try await KeychainStore().browseMetadata(keychainPath: keychain.path)
        XCTAssertEqual(items.references, [original])
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), provider)
        XCTAssertNil(router.ownedRouter); XCTAssertEqual(router.desktopConfirmation, .unknown)
        XCTAssertFalse(FileManager.default.fileExists(atPath: try XCTUnwrap(navigation.destination).path))
    }
    func testMissingProviderGuidanceCanReturnToFirstStepWithoutActivation() async throws {
        await navigation.refreshEntry(); await mount()
        let providerURL = home.appendingPathComponent("config.toml")
        defer { do { try provider.write(to: providerURL) } catch { XCTFail("Owned provider restore: \(error)") } }
        for invalid in ["", "model_provider = \"synthetic\"\n[model_providers.synthetic]\nbase_url = \"http://unsupported.invalid/v1\"\n"] {
            try Data(invalid.utf8).write(to: providerURL)
            await navigation.beginNewSetup(); await host.settle()
            XCTAssertNil(navigation.flow); XCTAssertTrue(navigation.showsCodexPrerequisiteGuidance)
            XCTAssertTrue(host.text.contains("If Codex")); XCTAssertNotNil(navigation.error ?? router.error)
            guard host.find("setup-recheck-prerequisite") != nil else { return XCTFail("Missing conditional recheck") }
            try provider.write(to: providerURL)
            try host.press("setup-recheck-prerequisite"); await wait { self.navigation.presentation == .welcome }
            try host.press("entry-create"); await wait { self.navigation.flow?.step == .codexKey }
            XCTAssertFalse(try XCTUnwrap(navigation.flow).form.incomingConfirmed)
            XCTAssertNil(router.selectedConfiguration); XCTAssertNil(router.ownedRouter)
            XCTAssertEqual(router.desktopConfirmation, .unknown)
            XCTAssertEqual(try Data(contentsOf: providerURL), provider)
            try navigation.discardDraft(); await host.settle()
        }
    }
    func testRenderedImportPreservesExactPairsAliasesAndCheckpointWithoutActivation() async throws {
        let outgoing = CredentialReference(keychainPath: keychain.path, service: "owned-import-outgoing", account: "synthetic-work")
        try await KeychainStore().createGenericPassword(reference: outgoing, secret: KeychainSecret("PUBLIC_IMPORT_FIXTURE"))
        try keychain.captureCompletedOwnedAdd()
        let directory = root.appendingPathComponent("legacy")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        let config = directory.appendingPathComponent("config.json")
        let project = "11111111-1111-4111-8111-111111111111"
        func ref(_ value: CredentialReference) -> [String: String] { ["keychainPath": value.keychainPath, "service": value.service, "account": value.account] }
        let legacy: [String: Any] = ["schemaVersion": 1, "codexHome": home.path, "providerId": "synthetic", "upstreamBaseUrl": "https://synthetic.invalid/v1", "listenPort": 8787,
            "projectRoutes": [project: "Work-Alias"],
            "credentialRouting": ["globalCredential": ref(original), "routeTargets": ["Work-Alias": ["upstreamBaseUrl": "https://work.invalid/v1/prefix", "credential": ref(outgoing)]]]]
        let before = try JSONSerialization.data(withJSONObject: legacy, options: [.sortedKeys])
        try before.write(to: config)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: config.path)
        await router.selectConfiguration(config)
        await navigation.refreshEntry(); await mount()
        XCTAssertEqual(navigation.flow?.form.intent, .importConfiguration)
        XCTAssertTrue(host.text.contains("Import saved connections"))
        try host.press(title: "Use Work-Alias as the default connection", in: host.window); await host.settle()
        try host.press("setup-next"); await host.settle()
        XCTAssertTrue(host.text.contains("Review and save")); XCTAssertTrue(host.text.contains("Work-Alias"))
        try host.press("setup-save"); await wait { self.navigation.flow == nil }
        XCTAssertEqual(setup.state, .saved, setup.error ?? navigation.error ?? "No error")
        let saved = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: config)) as? [String: Any])
        XCTAssertEqual(saved["schemaVersion"] as? Int, 2)
        XCTAssertEqual(saved["projectRoutes"] as? [String: String], [project: "Work-Alias"])
        XCTAssertNil(saved["credentialRouting"]); XCTAssertNil(saved["titlePolicy"])
        let routing = try XCTUnwrap(saved["accountRouting"] as? [String: Any])
        XCTAssertEqual(routing["incomingCredential"] as? [String: String], ref(original))
        let mapping = try XCTUnwrap(routing["routeAccounts"] as? [String: String])
        let accountID = try XCTUnwrap(mapping["Work-Alias"])
        XCTAssertEqual(routing["defaultAccountId"] as? String, accountID)
        let accounts = try XCTUnwrap(routing["accounts"] as? [String: [String: Any]])
        XCTAssertEqual(accounts[accountID]?["credential"] as? [String: String], ref(outgoing))
        XCTAssertEqual(accounts[accountID]?["upstreamBaseUrl"] as? String, "https://work.invalid/v1/prefix")
        let originalAccounts = accounts.values.filter { $0["upstreamBaseUrl"] as? String == "https://synthetic.invalid/v1" }
        XCTAssertEqual(originalAccounts.count, 1); XCTAssertEqual(originalAccounts.first?["credential"] as? [String: String], ref(original))
        let checkpoints = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil).filter { $0.lastPathComponent.hasPrefix("account-setup-checkpoint-") }
        XCTAssertEqual(checkpoints.count, 1); XCTAssertEqual(try Data(contentsOf: XCTUnwrap(checkpoints.first)), before)
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), provider)
        XCTAssertNil(router.ownedRouter); XCTAssertTrue(router.canStart)
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("activation.json").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("account-setup.json").path))
        XCTAssertNil(try SetupWorkspaceStore(root: root).loadDraft())
        let metadata = try await KeychainStore().browseMetadata(keychainPath: keychain.path)
        XCTAssertEqual(Set(metadata.references), Set([original!, outgoing]))
    }
    func testRenderedSavedKeyGuideSavesReadyAndPreservesReadyWhileAddingLater() async throws {
        try await begin()
        try host.press("account-use-codex-key"); await host.settle()
        try await finishAndAssert(original)
        let destination = try XCTUnwrap(router.selectedConfiguration)
        let firstData = try Data(contentsOf: destination)
        let first = try XCTUnwrap(JSONSerialization.jsonObject(with: firstData) as? [String: Any])
        let firstRouting = try XCTUnwrap(first["accountRouting"] as? [String: Any])
        let originalDefault = try XCTUnwrap(firstRouting["defaultAccountId"] as? String)
        let originalRoutes = try XCTUnwrap(first["projectRoutes"] as? NSDictionary)
        try host.press(title: "Resume setup", in: host.window); await wait { self.navigation.flow != nil }
        try edit("setup-account-name", "Synthetic second")
        try edit("setup-api-address", "https://second.invalid/v1")
        try host.press("setup-next"); await host.settle()
        try host.press("account-use-codex-key"); await host.settle()
        try host.press("setup-next"); await host.settle()
        let secondID = try XCTUnwrap(navigation.flow?.form.accounts.first?.id)
        try host.press("setup-save"); await wait { self.navigation.flow == nil }
        let added = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: destination)) as? [String: Any])
        let addedRouting = try XCTUnwrap(added["accountRouting"] as? [String: Any])
        XCTAssertEqual(addedRouting["defaultAccountId"] as? String, originalDefault)
        XCTAssertEqual((addedRouting["accounts"] as? [String: Any])?.count, 2)
        try host.press("companion-setup"); await host.settle()
        try host.snapshot("integrated-setup", width: 760, height: 680)
        try host.press("setup-choose-default"); await wait { self.navigation.flow != nil }
        XCTAssertEqual(navigation.flow?.form.intent, .setDefault)
        try host.press(title: "Use Synthetic second as the default connection", in: host.window)
        try host.press("setup-next"); await host.settle()
        try host.press("setup-save"); await wait { self.navigation.flow == nil }
        let changed = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: destination)) as? [String: Any])
        XCTAssertNil(host.find("setup-add-connection"), "Successful save returns to Overview")
        XCTAssertTrue(host.text.contains("Setup saved"))
        let changedRouting = try XCTUnwrap(changed["accountRouting"] as? [String: Any])
        XCTAssertEqual(changedRouting["defaultAccountId"] as? String, secondID)
        XCTAssertEqual(try XCTUnwrap(changed["projectRoutes"] as? NSDictionary), originalRoutes)
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), provider)
        XCTAssertNil(router.ownedRouter)
    }
    func testRenderedPastedKeyGuidePausesRelaunchesAndCreatesOnlyOnFinalSave() async throws {
        try await begin()
        let option = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .radioButton && ($0.accessibilityLabel() == "Paste an API key" || $0.accessibilityTitle() == "Paste an API key") })
        let button = try XCTUnwrap(option.object as? NSButton ?? (option.object as? NSCell)?.controlView as? NSButton)
        button.performClick(nil); XCTAssertEqual(button.state, .on); await host.settle()
        let disclosure = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .disclosureTriangle && ($0.accessibilityLabel()?.contains("where to save") == true || $0.accessibilityTitle()?.contains("where to save") == true) })
        XCTAssertTrue(disclosure.accessibilityPerformPress()); await host.settle()
        try edit("new-key-location", keychain.path); try edit("account-pasted-key", "PUBLIC_PASTED_FIXTURE")
        let reference = try XCTUnwrap(navigation.flow?.form.accounts.first?.credential)
        XCTAssertEqual(reference.service, "codex-project-router")
        XCTAssertEqual(reference.account, "account-" + (try XCTUnwrap(navigation.flow?.form.accounts.first?.id)))
        try host.press("setup-finish-later"); await wait { self.navigation.flow == nil }
        XCTAssertNil(router.selectedConfiguration)
        let paused = try XCTUnwrap(SetupWorkspaceStore(root: root).loadDraft())
        XCTAssertEqual(paused.accounts.first?.newKeychainPath, keychain.path)
        let before = try await KeychainStore().browseMetadata(keychainPath: keychain.path)
        XCTAssertEqual(before.references, [original])
        host.close(); host = nil; makeControllers(); await navigation.refreshEntry(); await mount()
        XCTAssertEqual(navigation.presentation, .resume, navigation.error ?? router.error ?? "No error")
        try host.press(title: "Resume setup", in: host.window); await wait { self.navigation.flow != nil }
        XCTAssertEqual(navigation.flow?.secret.value, "")
        XCTAssertEqual(navigation.flow?.form.accounts.first?.credential, reference)
        try edit("account-pasted-key", "PUBLIC_PASTED_FIXTURE")
        try await finishAndAssert(reference, pasted: "PUBLIC_PASTED_FIXTURE")
        let after = try await KeychainStore().browseMetadata(keychainPath: keychain.path)
        XCTAssertEqual(Set(after.references), Set([original!, reference]))
    }
}
