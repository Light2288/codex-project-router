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
    // This opt-in host supports observed VoiceOver use; passing it proves only fixture integrity.
    func testVoiceOverObservationFixture() async throws {
        let requested = ProcessInfo.processInfo.environment["ROUTER_VOICEOVER_STAGE_FILE"]
        try XCTSkipIf(requested == nil, "Manual VoiceOver observation fixture; run as documented when observing speech.")
        try requireUnlockedNativeSession()
        let file = URL(fileURLWithPath: try XCTUnwrap(requested)).standardizedFileURL
        let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        guard file.deletingLastPathComponent().path == repo.appendingPathComponent(".superpowers/sdd/2026-12-06-companion-first-redesign").path else { throw CompanionError.privateState }
        XCTAssertTrue(NSWorkspace.shared.isVoiceOverEnabled)
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry()
        let quitNavigation = QuitGuidanceNavigation()
        let host = NativeProjectHost(ControlsView(controller: router, navigation: quitNavigation, accountSetup: setup, setupNavigation: navigation))
        host.window.title = "Synthetic Project Router VoiceOver review"
        let policy = NSApp.activationPolicy(), previous = NSWorkspace.shared.frontmostApplication
        defer {
            host.close(); _ = NSApp.setActivationPolicy(policy)
            if previous?.processIdentifier != getpid() { _ = previous?.activate(options: []) }
        }
        XCTAssertTrue(NSApp.setActivationPolicy(.regular)); NSApp.activate(ignoringOtherApps: true)
        host.window.makeKeyAndOrderFront(nil); await host.settle()
        let ready = file.appendingPathExtension("ready")
        try "ready".write(to: ready, atomically: true, encoding: .utf8)
        defer {
            do { try FileManager.default.removeItem(at: ready) }
            catch { XCTFail("VoiceOver ready signal cleanup failed: \(error)") }
        }
        print("voiceover-fixture-navigation-ready"); fflush(stdout)
        let deadline = Date().addingTimeInterval(1800)
        var seen: Set<String> = []
        while Date() < deadline {
            let command = try String(contentsOf: file, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
            if seen.insert(command).inserted {
                if command == "navigation" {
                    NSApp.activate(ignoringOtherApps: true); host.window.makeKeyAndOrderFront(nil); await host.settle()
                    try host.press("companion-projects"); await host.settle()
                    try host.focus("project-search")
                } else if command == "result" {
                    NSApp.activate(ignoringOtherApps: true); host.window.makeKeyAndOrderFront(nil); await host.settle()
                    XCTAssertTrue(NSApp.isActive); XCTAssertTrue(host.window.isKeyWindow)
                    await navigation.beginAccountSetup(.add)
                    let flow = try XCTUnwrap(navigation.flow)
                    guard case .accountDetails(let id) = flow.step,
                          let index = flow.form.accounts.firstIndex(where: { $0.id == id }) else { throw CompanionError.privateState }
                    flow.form.accounts[index].displayName = "VoiceOver sample"
                    flow.form.accounts[index].upstreamBaseUrl = "https://synthetic.invalid/v1"
                    try flow.next(); await host.settle()
                    try host.press("keychain-lookup"); await host.settle()
                    XCTAssertTrue(host.text.contains("No saved keys found here."))
                    print("voiceover-fixture-result-presented"); fflush(stdout)
                } else if command == "recovery" {
                    NSApp.activate(ignoringOtherApps: true); host.window.makeKeyAndOrderFront(nil); await host.settle()
                    XCTAssertTrue(NSApp.isActive); XCTAssertTrue(host.window.isKeyWindow)
                    let request = quitNavigation.beginRequest(); quitNavigation.present(request); await host.settle()
                    XCTAssertNotNil(host.find("recovery-guidance-status"))
                    print("voiceover-fixture-recovery-presented"); fflush(stdout)
                } else if command == "done" {
                    XCTAssertTrue(seen.contains("result")); XCTAssertTrue(seen.contains("recovery"))
                    XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.controls, 0)
                    XCTAssertFalse(router.quitRequested)
                    return
                }
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTFail("VoiceOver observation fixture timed out; spoken behavior remains unverified")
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
