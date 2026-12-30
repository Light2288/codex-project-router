import XCTest
import AppKit
import SwiftUI
@testable import CompanionCore
@testable import CodexProjectRouter

@MainActor final class CompanionRedesignTests: XCTestCase {
    var root: URL!
    var backend: NavigationBackend!
    var router: RouterController!
    var setup: AccountSetupController!
    var navigation: SetupNavigation!

    override func setUp() async throws {
        root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches/redesign-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        backend = NavigationBackend(root: root)
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: RedesignSecurity(), companionPath: "/Synthetic.app/Companion"), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root), decideClose: { .keepWorking })
    }
    override func tearDown() async throws {
        navigation = nil; setup = nil; router = nil; backend = nil
        try FileManager.default.removeItem(at: root)
    }
    private func browseHost(_ controller: RouterController) async throws -> (NativeProjectHost, SetupNavigation) {
        let fixtureRoot = controller.setupWorkspaceRoot
        let setup = AccountSetupController(router: controller, backend: NavigationBackend(root: fixtureRoot), keychain: KeychainStore(security: RedesignSecurity(), companionPath: "/Synthetic.app/Companion"), browseHome: fixtureRoot)
        let navigation = SetupNavigation(router: controller, setup: setup, workspace: SetupWorkspaceStore(root: fixtureRoot))
        let host = NativeProjectHost(ControlsView(controller: controller, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        await host.settle()
        navigation.browseProjects(); await host.settle()
        return (host, navigation)
    }
    private func scrollViews(in view: NSView) -> [NSScrollView] {
        (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap { scrollViews(in: $0) }
    }
    private func scroll(_ scroll: NSScrollView, toBottom: Bool) throws {
        let document = try XCTUnwrap(scroll.documentView), clip = scroll.contentView
        let high = max(document.bounds.minY, document.bounds.maxY - clip.bounds.height)
        clip.scroll(to: NSPoint(x: 0, y: toBottom == document.isFlipped ? high : document.bounds.minY))
        scroll.reflectScrolledClipView(clip)
    }
    func testSparseBrowseContentStartsAtTopForEmptyAndUnavailableCatalogs() async throws {
        try await withProjectListFixture { controller, backend in
            backend.snapshot.catalog.entries = []
            await controller.refresh()
            let (host, _) = try await browseHost(controller)
            defer { host.close() }
            let content = try XCTUnwrap(host.window.contentView)
            for state in ["ready", "unavailable"] {
                backend.snapshot.catalog.state = state; await controller.refresh(); await host.settle()
                for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
                    host.window.appearance = try XCTUnwrap(NSAppearance(named: appearance))
                    for size in [NSSize(width: 760, height: 648), NSSize(width: 800, height: 820), NSSize(width: 1000, height: 850)] {
                        host.window.setContentSize(size); await host.settle()
                        let back = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .button && ($0.accessibilityTitle() == "Back" || $0.accessibilityLabel() == "Back") })
                        let frame = host.window.convertToScreen(content.convert(content.bounds, to: nil))
                        let offset = frame.maxY - back.accessibilityFrame().maxY
                        XCTAssertGreaterThanOrEqual(offset, 0)
                        XCTAssertLessThanOrEqual(offset, 28, "Sparse browse content must start near the top")
                        XCTAssertTrue(frame.contains(try XCTUnwrap(host.find("project-search")).accessibilityFrame()))
                        try host.snapshot("welcome-browse-\(state)-\(appearance.rawValue)-\(Int(size.width))", width: size.width, height: size.height)
                    }
                }
            }
            XCTAssertEqual(backend.starts, 0); XCTAssertTrue(backend.changes.isEmpty)
        }
    }
    func testLongBrowseCatalogScrollsWithoutLosingBackOrSearchState() async throws {
        try await withProjectListFixture { controller, backend in
            backend.snapshot.catalog.entries = (1...200).map { ProjectListLayoutTests.entry($0, "Project \(String(format: "%03d", $0)) — 開発 🧭 " + String(repeating: "long name ", count: 4)) }
            await controller.refresh()
            let (host, navigation) = try await browseHost(controller)
            defer { host.close() }
            host.window.setContentSize(NSSize(width: 760, height: 648)); await host.settle()
            let content = try XCTUnwrap(host.window.contentView)
            let scroller = try XCTUnwrap(scrollViews(in: content).first, "Browse must provide a scrolling viewport for long catalogs")
            try scroll(scroller, toBottom: true); await host.settle()
            let final = try XCTUnwrap(host.find("project-details-\(ProjectListLayoutTests.id(200))"))
            let viewport = host.window.convertToScreen(scroller.contentView.convert(scroller.contentView.bounds, to: nil))
            XCTAssertTrue(viewport.contains(final.accessibilityFrame()), "Final row must be reachable inside the scroll viewport")
            XCTAssertFalse(try XCTUnwrap(host.find("project-edit-\(ProjectListLayoutTests.id(200))")).isAccessibilityEnabled())
            try scroll(scroller, toBottom: false); await host.settle()
            let query = "Project 200"
            try host.search(query); await host.settle()
            try host.press(title: "Back", in: host.window); await host.settle()
            navigation.browseProjects(); await host.settle()
            await controller.refresh(); await host.settle()
            XCTAssertEqual(host.find("project-search")?.accessibilityValue() as? String, query)
            XCTAssertNotNil(host.find("project-details-\(ProjectListLayoutTests.id(200))"))
            XCTAssertEqual(backend.starts, 0); XCTAssertTrue(backend.changes.isEmpty)
        }
    }
    func testMinimumWelcomeKeepsLocationAndPrimaryActionsReachableWithLongFeedback() async throws {
        await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        host.window.setContentSize(NSSize(width: 760, height: 648)); await host.settle()
        let content = try XCTUnwrap(host.window.contentView)
        let scroller = try XCTUnwrap(scrollViews(in: content).first)
        try scroll(scroller, toBottom: true); await host.settle()
        let location = try XCTUnwrap(host.elements().first {
            $0.accessibilityRole() == .button && ($0.accessibilityTitle() == "Choose a different save location…" || $0.accessibilityLabel() == "Choose a different save location…")
        })
        let viewport = host.window.convertToScreen(scroller.contentView.convert(scroller.contentView.bounds, to: nil))
        XCTAssertTrue(viewport.contains(location.accessibilityFrame()), "The optional location action must remain reachable at minimum size")
        XCTAssertTrue(location.isAccessibilityEnabled())
        navigation.report(NSError(domain: "Synthetic", code: 1, userInfo: [NSLocalizedDescriptionKey: String(repeating: "Long synthetic feedback — 接続\n", count: 25)]))
        await host.settle()
        try scroll(scroller, toBottom: false); await host.settle()
        XCTAssertTrue(viewport.contains(try XCTUnwrap(host.find("entry-create")).accessibilityFrame()))
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testMinimumWelcomeAndBrowseRetainSelectableTextAndKeyboardAccess() async throws {
        try requireUnlockedNativeSession()
        await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        let clipboard = NativeClipboard(), policy = NSApp.activationPolicy(), prior = NSWorkspace.shared.frontmostApplication
        defer {
            clipboard.restore(); host.close(); _ = NSApp.setActivationPolicy(policy)
            if prior?.processIdentifier != getpid() { _ = prior?.activate(options: []) }
        }
        XCTAssertTrue(NSApp.setActivationPolicy(.regular)); NSApp.activate(ignoringOtherApps: true)
        host.window.makeKeyAndOrderFront(nil)
        for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
            host.window.appearance = try XCTUnwrap(NSAppearance(named: appearance))
            for size in [NSSize(width: 760, height: 648), NSSize(width: 800, height: 820), NSSize(width: 1000, height: 850)] {
                await host.settle()
                try host.snapshot("welcome-refined-\(appearance.rawValue)-\(Int(size.width))", width: size.width, height: size.height)
            }
        }
        host.window.setContentSize(NSSize(width: 760, height: 648)); await host.settle()
        let reassurance = "Creating and saving a setup does not start the router or change Codex's connection. You choose when to do that later."
        try host.selectText(reassurance, range: NSRange(location: 0, length: reassurance.utf16.count))
        XCTAssertEqual(try host.copySelection(), reassurance)
        let defaultParent = root.path + "/setups"
        try host.selectText(defaultParent, range: NSRange(location: 0, length: defaultParent.utf16.count))
        XCTAssertEqual(try host.copySelection(), defaultParent)
        XCTAssertTrue(host.window.makeFirstResponder(host.window.contentView))
        try host.pressAndReleaseKey("\t", keyCode: 48, in: host.window); await host.settle()
        XCTAssertNotNil(host.window.firstResponder)
        navigation.report(NSError(domain: "Synthetic", code: 1, userInfo: [NSLocalizedDescriptionKey: String(repeating: "Long synthetic feedback — 接続\n", count: 25)]))
        await host.settle()
        XCTAssertNotNil(host.find("entry-create"))
        navigation.browseProjects(); await host.settle()
        try host.focus("project-search")
        try host.search("retained query"); await host.settle()
        try host.press(title: "Back", in: host.window); await host.settle()
        XCTAssertEqual(navigation.presentation, .welcome)
        XCTAssertTrue(host.window.makeFirstResponder(host.window.contentView))
        try host.pressAndReleaseKey("\r", keyCode: 36, in: host.window); await host.settle()
        XCTAssertEqual(navigation.presentation, .guide, "Return must invoke the welcome default action")
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testCompleteSurfaceMatrixAtSupportedSizesAndAppearances() async throws {
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
            let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
            host.window.appearance = try XCTUnwrap(NSAppearance(named: appearance))
            defer { host.close() }
            await host.settle()
            for destination in ["overview", "projects", "setup", "recovery"] {
                try host.press("companion-" + destination); await host.settle()
                XCTAssertTrue(host.text.contains(destination.capitalized))
                try host.snapshot("matrix-" + appearance.rawValue + "-" + destination)
                try host.snapshot("matrix-large-" + appearance.rawValue + "-" + destination, width: 1000, height: 850)
            }
            host.close()
        }
        await navigation.beginAccountSetup(.add)
        _ = try XCTUnwrap(navigation.flow)
        for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
            let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
            host.window.appearance = try XCTUnwrap(NSAppearance(named: appearance)); await host.settle()
            try host.press("setup-next"); await host.settle()
            XCTAssertNotNil(host.find("setup-name-error"))
            try host.snapshot("matrix-form-error-" + appearance.rawValue, width: 600, height: 560)
            try host.snapshot("matrix-form-error-large-" + appearance.rawValue, width: 1000, height: 850)
            host.close()
        }
        try await withProjectListFixture { controller, backend in
            backend.snapshot.catalog.entries = (1...200).map { ProjectListLayoutTests.entry($0, "Project \($0) — 開発 🧭") }
            await controller.refresh()
            for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
                let host = NativeProjectHost(ControlsView(controller: controller, navigation: QuitGuidanceNavigation()))
                host.window.appearance = NSAppearance(named: appearance); await host.settle()
                try host.press("companion-projects"); await host.settle()
                try host.snapshot("matrix-dense-" + appearance.rawValue)
                try host.snapshot("matrix-dense-large-" + appearance.rawValue, width: 1000, height: 850)
                host.close()
            }
        }
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }
    func testNativeCopyFocusAndAnnouncementsDoNotTriggerActions() async throws {
        try requireUnlockedNativeSession()
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        let clipboard = NativeClipboard()
        let policy = NSApp.activationPolicy(), prior = NSWorkspace.shared.frontmostApplication
        defer {
            clipboard.restore(); host.close(); _ = NSApp.setActivationPolicy(policy)
            if prior?.processIdentifier != getpid() { _ = prior?.activate(options: []) }
        }
        XCTAssertTrue(NSApp.setActivationPolicy(.regular)); NSApp.activate(ignoringOtherApps: true)
        host.window.makeKeyAndOrderFront(nil)
        for _ in 0..<30 where !NSApp.isActive || !host.window.isKeyWindow { await host.settle() }
        XCTAssertTrue(NSApp.isActive); XCTAssertTrue(host.window.isKeyWindow)
        try host.pressAndReleaseKey("\t", keyCode: 48, in: host.window); await host.settle()
        XCTAssertNotNil(host.window.firstResponder)
        try host.press("companion-projects"); await host.settle()
        try host.focus("project-search"); try host.search("unmatched synthetic"); await host.settle()
        XCTAssertTrue(host.text.contains("No matching projects.") || host.text.contains("No local Codex projects found yet."))
        try host.press("companion-overview"); await host.settle()
        let text = "Ready to start the router"
        try host.selectText(text, range: NSRange(location: 0, length: text.utf16.count))
        XCTAssertEqual(try host.copySelection(), text)
        await router.refresh(); await host.settle()
        XCTAssertEqual(try host.copySelection(), text)
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
        XCTAssertNotEqual(router.desktopConfirmation, .confirmedRouted)
    }
    func testRequiredRecoveryRemainsReachableUnderLongFeedback() async throws {
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        navigation.report(NSError(domain: "Synthetic", code: 1, userInfo: [NSLocalizedDescriptionKey: String(repeating: "Long synthetic feedback — 接続の確認\n", count: 30)]))
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle()
        try host.press("companion-recovery"); await host.settle()
        let restore = try XCTUnwrap(host.find("recovery-restore"))
        XCTAssertEqual(restore.isAccessibilityEnabled(), router.canRestoreDirect)
        XCTAssertNotNil(host.find("recovery-confirm-direct"))
        try host.snapshot("recovery-long-feedback")
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
    }

    func testCustomTextAndFocusContrastAcrossAppearances() throws {
        for name in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
            try XCTUnwrap(NSAppearance(named: name)).performAsCurrentDrawingAppearance {
                for background in [NSColor.windowBackgroundColor, .controlBackgroundColor] {
                    XCTAssertGreaterThanOrEqual(contrast(NSColor(CompanionStyle.secondaryText), background), 4.5, name.rawValue)
                    XCTAssertGreaterThanOrEqual(contrast(.labelColor, background), 4.5, name.rawValue)
                    XCTAssertGreaterThanOrEqual(contrast(.labelColor, background), 3, "Guidance focus boundary " + name.rawValue)
                }
            }
        }
    }
    func testNativeLookupFeedbackRetainsReadableContrast() async throws {
        for isError in [false, true] {
            let host = NativeProjectHost(SetupFeedbackText(message: "Synthetic lookup result", identifier: "contrast-feedback", revision: 0, emphasized: isError))
            defer { host.close() }
            for name in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
                host.window.appearance = try XCTUnwrap(NSAppearance(named: name)); await host.settle()
                let element = try XCTUnwrap(host.find("contrast-feedback"))
                let field = try XCTUnwrap(element.object as? NSTextField ?? (element.object as? NSCell)?.controlView as? NSTextField)
                try XCTUnwrap(NSAppearance(named: name)).performAsCurrentDrawingAppearance {
                    XCTAssertGreaterThanOrEqual(contrast(field.textColor!, .windowBackgroundColor), 4.5, "Lookup feedback " + name.rawValue)
                }
            }
        }
    }
    private func contrast(_ foreground: NSColor, _ background: NSColor) -> CGFloat {
        let f = foreground.usingColorSpace(.sRGB)!, b = background.usingColorSpace(.sRGB)!
        func luminance(_ values: [CGFloat]) -> CGFloat {
            let linear = values.map { $0 <= 0.04045 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
            return linear[0] * 0.2126 + linear[1] * 0.7152 + linear[2] * 0.0722
        }
        let bg = [b.redComponent, b.greenComponent, b.blueComponent]
        let fg = zip([f.redComponent, f.greenComponent, f.blueComponent], bg).map { $0 * f.alphaComponent + $1 * (1 - f.alphaComponent) }
        let first = luminance(fg), second = luminance(bg)
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    func testNavigationDoesNotStartActivateOrConfirm() async throws {
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        let confirmation = router.desktopConfirmation
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle()
        for id in ["companion-projects", "companion-setup", "companion-overview"] {
            try host.press(id); await host.settle()
            XCTAssertEqual(host.find(id)?.accessibilityValue() as? String, "Current section")
        }
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
        XCTAssertEqual(router.desktopConfirmation, confirmation)
        try host.snapshot("redesign-overview")
    }
    func testProjectStateSurvivesDestinationRoundTripAndRefresh() async throws {
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        defer { host.close() }
        await host.settle(); try host.press("companion-projects"); await host.settle()
        try host.search("retained"); await host.settle()
        try host.press("companion-overview"); await host.settle()
        await router.refresh()
        try host.press("companion-projects"); await host.settle()
        XCTAssertEqual(host.find("project-search")?.accessibilityValue() as? String, "retained")
    }
    func testEntryHasOnePrimaryPathAndSelectableRecovery() async throws {
        await router.selectConfiguration(backend.config)
        backend.configurationState = "missing"
        await navigation.refreshEntry()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: navigation))
        let clipboard = NativeClipboard()
        defer { clipboard.restore(); host.close() }
        await host.settle()
        XCTAssertNotNil(host.find("entry-missing"))
        let title = "Saved setup not found"
        try host.selectText(title, range: NSRange(location: 0, length: title.utf16.count))
        XCTAssertEqual(try host.copySelection(), title)
        XCTAssertEqual(router.selectedConfiguration, backend.config)
        XCTAssertFalse(FileManager.default.fileExists(atPath: backend.config.path))
        try host.snapshot("redesign-missing-setup")
    }
}

private final class RedesignSecurity: KeychainSecurity {
    func searchListPaths() throws -> [String] { ["/synthetic/items.keychain-db"] }
    func defaultKeychainPath() throws -> String { "/synthetic/items.keychain-db" }
    func metadata(keychainPath: String, query: [String: Any]) throws -> [[String: Any]] { [] }
    func create(reference: CredentialReference, secret: UnsafeRawBufferPointer, trustedApplicationPaths: [String]) throws {
        XCTFail("Appearance/navigation fixture must never create a key")
        throw CompanionError.commandFailed
    }
}
