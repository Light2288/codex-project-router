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
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(), browseHome: root)
        navigation = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: root), decideClose: { .keepWorking })
    }
    override func tearDown() async throws {
        navigation = nil; setup = nil; router = nil; backend = nil
        try FileManager.default.removeItem(at: root)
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
