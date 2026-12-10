import XCTest
import AppKit
@testable import CompanionCore
@testable import CodexProjectRouter

@MainActor final class CompanionWindowTests: XCTestCase {
    private var root: URL!
    private var backend: NavigationBackend!
    private var router: RouterController!
    private var setup: AccountSetupController!
    private var navigation: SetupNavigation!
    private var delegate: RouterAppDelegate!
    private var security: WindowSecurity!
    private var previousPolicy: NSApplication.ActivationPolicy!
    private var previousApp: NSRunningApplication?

    override func setUp() async throws {
        try requireUnlockedNativeSession()
        try XCTSkipUnless(NSScreen.screens.contains { $0.visibleFrame.width >= 920 && $0.visibleFrame.height >= 850 }, "Production-window dimensions require a fitting display.")
        _ = NSApplication.shared
        NSApplication.shared.finishLaunching()
        previousPolicy = NSApp.activationPolicy()
        previousApp = NSWorkspace.shared.frontmostApplication
        root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches/window-stability-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        backend = NavigationBackend(root: root)
        router = RouterController(backend: backend, store: PrivateStore(directory: root.appendingPathComponent("companion")), browseHome: root)
        security = WindowSecurity()
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: security, companionPath: "/Synthetic.app/Companion"), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root), decideClose: { .save })
        delegate = RouterAppDelegate(controller: router, accountSetup: setup, setupNavigation: navigation,
            presentQuitAlert: { _ in XCTFail("Geometry checks must not request Quit"); return .alertSecondButtonReturn },
            terminate: { XCTFail("Geometry checks must not terminate") }, setActivationPolicy: { _ in true })
    }
    override func tearDown() async throws {
        delegate?.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification))
        delegate?.controlsWindow?.orderOut(nil)
        delegate?.controlsWindow?.close()
        if let previousPolicy { _ = NSApp.setActivationPolicy(previousPolicy) }
        if previousApp?.processIdentifier != getpid() { _ = previousApp?.activate(options: []) }
        delegate = nil; navigation = nil; setup = nil; router = nil; backend = nil; security = nil
        if let root { try FileManager.default.removeItem(at: root) }
    }
    private func openWindow() async throws -> NativeProjectHost {
        delegate.openControls()
        let host = try NativeProjectHost(window: XCTUnwrap(delegate.controlsWindow))
        await host.settle()
        return host
    }
    private func observe(_ label: String, _ host: NativeProjectHost) {
        let window = host.window
        print("WINDOW \(label): frame=\(window.frame) content=\(window.contentView?.bounds ?? .zero) min=\(window.minSize) contentMin=\(window.contentMinSize)")
    }
    private func assertFrame(_ expected: NSRect, _ host: NativeProjectHost, _ label: String, file: StaticString = #filePath, line: UInt = #line) {
        observe(label, host)
        let actual = host.window.frame
        XCTAssertEqual(actual.origin.x, expected.origin.x, accuracy: 1, label, file: file, line: line)
        XCTAssertEqual(actual.origin.y, expected.origin.y, accuracy: 1, label, file: file, line: line)
        XCTAssertEqual(actual.width, expected.width, accuracy: 1, label, file: file, line: line)
        XCTAssertEqual(actual.height, expected.height, accuracy: 1, label, file: file, line: line)
        XCTAssertEqual(host.window.minSize, NSSize(width: 760, height: 680), file: file, line: line)
    }
    private func assertNoOperations(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(backend.starts, 0, file: file, line: line)
        XCTAssertEqual(backend.controls, 0, file: file, line: line)
        XCTAssertEqual(backend.commits, 0, file: file, line: line)
        XCTAssertEqual(security.calls, 0, file: file, line: line)
    }
    func testInitialAndLateEntryRespectProductionFrameAndMinimum() async throws {
        backend.holdInspection = true
        delegate.openControls()
        let host = try NativeProjectHost(window: XCTUnwrap(delegate.controlsWindow))
        await host.settle()
        XCTAssertEqual(navigation.presentation, .checking)
        observe("initial checking", host)
        XCTAssertEqual(host.window.contentView?.bounds.size, NSSize(width: 800, height: 820))
        let initial = host.window.frame
        backend.releaseInspection()
        await host.settle()
        XCTAssertEqual(navigation.presentation, .welcome)
        assertFrame(initial, host, "late welcome")
        await navigation.refreshEntry(); await host.settle()
        assertFrame(initial, host, "welcome refresh")
        assertNoOperations()
    }
    func testEntryBrowseBackPreservesDefaultAndUserResizedFrame() async throws {
        let host = try await openWindow()
        for size in [NSSize(width: 800, height: 820), NSSize(width: 900, height: 760)] {
            host.window.setContentSize(size); await host.settle()
            let expected = host.window.frame
            navigation.browseProjects(); await host.settle()
            assertFrame(expected, host, "welcome-equivalent browse")
            try host.press(title: "Back", in: host.window); await host.settle()
            XCTAssertEqual(navigation.presentation, .welcome)
            assertFrame(expected, host, "Back to welcome")
            await navigation.beginNewSetup(); await navigation.saveAndFinishLater(); await host.settle()
            let draftID = navigation.draft?.id
            assertFrame(expected, host, "paused setup")
            try host.press("entry-browse"); await host.settle()
            assertFrame(expected, host, "resume browse")
            try host.press(title: "Back", in: host.window); await host.settle()
            XCTAssertEqual(navigation.presentation, .resume)
            XCTAssertEqual(navigation.draft?.id, draftID)
            assertFrame(expected, host, "Back to resume")
            try navigation.discardDraft(); await host.settle()
        }
        assertNoOperations()
    }
    func testGuideReadyAndRecoveryTransitionsPreserveFrame() async throws {
        let host = try await openWindow()
        let expected = host.window.frame
        await navigation.beginNewSetup(); await host.settle()
        XCTAssertEqual(navigation.presentation, .guide)
        assertFrame(expected, host, "guide")
        await navigation.saveAndFinishLater(); await host.settle()
        assertFrame(expected, host, "resume")
        try navigation.discardDraft()
        backend.ready = true
        await router.selectConfiguration(backend.config); await navigation.refreshEntry(); await host.settle()
        let confirmation = router.desktopConfirmation
        for destination in ["projects", "setup", "recovery", "overview"] {
            try host.press("companion-" + destination); await host.settle()
            assertFrame(expected, host, destination)
        }
        backend.configurationState = "missing"; await navigation.refreshEntry(); await host.settle()
        XCTAssertEqual(navigation.presentation, .missingSetup)
        assertFrame(expected, host, "remembered missing")
        backend.recovery = true; await navigation.refreshEntry(); await host.settle()
        XCTAssertEqual(navigation.presentation, .needsAttention)
        assertFrame(expected, host, "recovery attention")
        XCTAssertEqual(router.desktopConfirmation, confirmation)
        assertNoOperations()
    }
    func testCloseReopenRetainsWindowFrameAndDoesNotStopOrConfirm() async throws {
        let host = try await openWindow()
        await navigation.beginNewSetup()
        await navigation.saveAndFinishLater(); await host.settle()
        let draftID = try XCTUnwrap(navigation.draft).id
        host.window.setContentSize(NSSize(width: 900, height: 760)); await host.settle()
        let expected = host.window.frame, confirmation = router.desktopConfirmation
        try host.press("entry-browse"); await host.settle()
        assertFrame(expected, host, "resized draft browse")
        try host.press(title: "Back", in: host.window); await host.settle()
        XCTAssertEqual(navigation.presentation, .resume)
        assertFrame(expected, host, "draft Back before close")
        host.window.performClose(nil); await host.settle()
        XCTAssertFalse(host.window.isVisible)
        XCTAssertFalse(delegate.applicationShouldTerminateAfterLastWindowClosed(NSApplication.shared))
        XCTAssertTrue(delegate.applicationShouldHandleReopen(NSApplication.shared, hasVisibleWindows: false))
        await host.settle()
        XCTAssertTrue(delegate.controlsWindow === host.window)
        XCTAssertTrue(host.window.isVisible)
        assertFrame(expected, host, "reopened")
        XCTAssertEqual(navigation.presentation, .resume)
        XCTAssertEqual(navigation.draft?.id, draftID)
        XCTAssertEqual(try SetupWorkspaceStore(root: root).loadDraft()?.id, draftID)
        XCTAssertEqual(router.desktopConfirmation, confirmation)
        XCTAssertEqual(backend.stops, 0)
        XCTAssertFalse(router.quitRequested)
        assertNoOperations()
    }
}

private final class WindowSecurity: KeychainSecurity {
    var calls = 0
    private func unexpected() -> CompanionError {
        calls += 1
        XCTFail("Window navigation must not access Keychain")
        return .commandFailed
    }
    func searchListPaths() throws -> [String] { throw unexpected() }
    func defaultKeychainPath() throws -> String { throw unexpected() }
    func metadata(keychainPath: String, query: [String: Any]) throws -> [[String: Any]] { throw unexpected() }
    func create(reference: CredentialReference, secret: UnsafeRawBufferPointer, trustedApplicationPaths: [String]) throws { throw unexpected() }
}
