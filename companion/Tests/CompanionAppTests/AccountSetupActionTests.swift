import XCTest
import AppKit
import SwiftUI
import Security
import UniformTypeIdentifiers
import Darwin
@testable import CompanionCore
@testable import CodexProjectRouter

@MainActor final class AccountSetupActionTests: XCTestCase {
    func testDestinationInstructionsCopyWithoutChangingFileDialogActions() async throws {
        try requireUnlockedNativeSession()
        try await withSetup { router, setup, backend in
            backend.snapshot.configuration = .init(state: "missing")
            backend.snapshot.context = nil
            await router.refresh()
            let original = router.selectedConfiguration
            let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup))
            let clipboard = NativeClipboard()
            defer {
                for panel in NSApp.windows.compactMap({ $0 as? NSSavePanel }) where panel.isVisible { panel.cancel(nil) }
                clipboard.restore(); host.close()
            }
            await host.settle()
            let instructions = "Choose a new file in a private directory outside Git. The preview uses the original Codex connection when it is compatible. Choosing a location does not create the setup or start the router."
            try host.press(title: "Choose a different save location…", in: host.window)
            for _ in 0..<30 where !NSApp.windows.contains(where: { $0 is NSSavePanel && $0.isVisible }) { await host.settle() }
            let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSSavePanel }.first { $0.isVisible })
            let destination = URL(fileURLWithPath: backend.preview.context.configPath).deletingLastPathComponent().appendingPathComponent("selected-config.json")
            await host.settle()
            XCTAssertEqual(panel.allowedContentTypes, [.json])
            XCTAssertTrue(panel.canCreateDirectories)
            for _ in 0..<30 where panel.accessoryView?.window == nil { await host.settle() }
            let accessory = try XCTUnwrap(panel.accessoryView as? NSTextField)
            let accessoryWindow = try XCTUnwrap(accessory.window)
            XCTAssertGreaterThanOrEqual(accessory.bounds.height, accessory.fittingSize.height)
            // AppKit hosts our accessory in a local window alongside the remote file browser.
            try host.selectText(instructions, range: NSRange(location: 0, length: instructions.utf16.count), in: accessoryWindow)
            XCTAssertEqual(try host.copySelection(in: accessoryWindow), instructions)
            XCTAssertEqual(router.selectedConfiguration, original)
            XCTAssertEqual(backend.commits, 0)
            try host.snapshot("destination-selected-instructions", in: accessoryWindow)
            try host.pressKey("\u{1b}", keyCode: 53, in: panel)
            for _ in 0..<30 where panel.isVisible { await host.settle() }
            XCTAssertFalse(panel.isVisible)
            XCTAssertEqual(router.selectedConfiguration, original)
            XCTAssertFalse(FileManager.default.fileExists(atPath: destination.path))
            XCTAssertEqual(backend.commits, 0)
            XCTAssertEqual(backend.activations, 0)
            XCTAssertEqual(backend.starts, 0)
        }
    }

    func testNativeDestinationConfirmationInvokesExistingSelectionCallback() async throws {
        try requireUnlockedNativeSession()
        try await withSetup { router, _, backend in
            backend.snapshot.configuration = .init(state: "missing")
            backend.snapshot.context = nil
            await router.refresh()
            let original = router.selectedConfiguration
            let fixtureDirectory = router.setupWorkspaceRoot
            let native = AccountMetadataSecurity()
            let setup = AccountSetupController(router: router, backend: backend,
                keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Contents/MacOS/Companion"), browseHome: fixtureDirectory)
            let progress = SetupNavigation(router: router, setup: setup, workspace: SetupWorkspaceStore(root: fixtureDirectory))
            defer {
                XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.creates, 0)
                XCTAssertEqual(native.defaultDiscoveries, 0)
            }
            let state = fixtureDirectory.appendingPathComponent("companion/state.json"), stateBytes = try Data(contentsOf: state)
            let providerDirectory = URL(fileURLWithPath: backend.preview.context.codexHome)
            try FileManager.default.createDirectory(at: providerDirectory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            let provider = providerDirectory.appendingPathComponent("config.toml"), providerBytes = Data("synthetic-provider-must-stay-unchanged".utf8)
            try providerBytes.write(to: provider)
            let host = NativeProjectHost(ControlsView(controller: router, navigation: QuitGuidanceNavigation(), accountSetup: setup, setupNavigation: progress))
            defer {
                for panel in NSApp.windows.compactMap({ $0 as? NSSavePanel }) where panel.isVisible { panel.cancel(nil) }
                host.close()
            }
            await host.settle()
            try host.press(title: "Choose a different save location…", in: host.window)
            for _ in 0..<30 where !NSApp.windows.contains(where: { $0 is NSSavePanel && $0.isVisible }) { await host.settle() }
            let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSSavePanel }.first { $0.isVisible })
            for _ in 0..<30 where panel.url == nil { await host.settle() }
            let directory = try XCTUnwrap(panel.url).deletingLastPathComponent()
            let folderIdentity = try identity(directory.path, directory: true)
            guard directory.standardizedFileURL.path == directory.path, folderIdentity.st_mode & 0o7777 == 0o700 else {
                XCTFail("Native destination preflight requires a canonical private owner-only folder")
                throw CompanionError.privateState
            }
            func requireAbsent(_ path: URL) throws {
                var info = stat()
                guard lstat(path.path, &info) == -1, errno == ENOENT else {
                    XCTFail("Native destination preflight requires absent configuration and recovery entries")
                    throw CompanionError.privateState
                }
            }
            let recoveryPaths = ["account-setup.json", ".activation.lock"].map { directory.appendingPathComponent($0) }
            // This exercises filename/Save in the native initial folder. Folder
            // navigation is separate; the preview creates no file in this folder.
            for path in recoveryPaths { try requireAbsent(path) }
            // Native Save chooses the pending location; final guide Save owns active selection.
            let destination = directory.appendingPathComponent("selection-check-\(UUID().uuidString).json")
            try requireAbsent(destination)
            backend.preview.context = .init(configPath: destination.path, codexHome: backend.preview.context.codexHome,
                providerId: backend.preview.context.providerId, listenPort: backend.preview.context.listenPort)
            backend.preview.sourceKind = "missing"
            backend.preview.defaultAccountId = nil
            backend.preview.incomingCredential = nil
            try await host.confirmDestination(destination)
            for _ in 0..<30 where progress.destination != destination { await host.settle() }
            XCTAssertEqual(panel.url?.resolvingSymlinksInPath(), destination, "Native Save must accept the entered filename in the independently observed initial folder")
            XCTAssertFalse(panel.isVisible, "Native Save must finish the panel")
            XCTAssertEqual(progress.destination, destination, progress.error ?? "No navigation error")
            XCTAssertEqual(router.selectedConfiguration, original)
            XCTAssertNotNil(progress.flow)
            try sameIdentity(directory.path, folderIdentity, directory: true)
            try requireAbsent(destination)
            for path in recoveryPaths { try requireAbsent(path) }
            XCTAssertEqual(try Data(contentsOf: state), stateBytes)
            XCTAssertEqual(try Data(contentsOf: provider), providerBytes)
            XCTAssertEqual(backend.commits, 0)
            XCTAssertEqual(backend.activations, 0)
            XCTAssertEqual(backend.starts, 0)
        }
    }

    func testValidationFocusesRelevantFieldAndRetainsOtherChoices() async throws {
        try await withGuide { host, flow, _, _, _ in
            try self.enterDetails(host)
            try self.edit(host.find("setup-account-name"), value: "", host: host)
            try host.press("setup-next"); await host.settle()
            XCTAssertNotNil(host.find("setup-name-error"))
            let nameElement = try XCTUnwrap(host.find("setup-account-name"))
            let nameField = try XCTUnwrap((nameElement.object as? NSCell)?.controlView as? NSTextField ?? nameElement.object as? NSTextField)
            XCTAssertNotNil(nameField.currentEditor())
            XCTAssertTrue(host.window.firstResponder === nameField.currentEditor())
            XCTAssertEqual(flow.form.accounts[0].upstreamBaseUrl, "https://work.example/api")
            try self.edit(host.find("setup-account-name"), value: "Work", host: host)
            try self.edit(host.find("setup-api-address"), value: "not an address", host: host)
            try host.press("setup-next"); await host.settle()
            XCTAssertNotNil(host.find("setup-address-error"))
            let addressElement = try XCTUnwrap(host.find("setup-api-address"))
            let addressField = try XCTUnwrap((addressElement.object as? NSCell)?.controlView as? NSTextField ?? addressElement.object as? NSTextField)
            XCTAssertTrue(host.window.firstResponder === addressField.currentEditor())
            XCTAssertEqual(flow.form.accounts[0].displayName, "Work")
            XCTAssertEqual(flow.step, .accountDetails(flow.form.accounts[0].id))
            try self.assertVisible("setup-address-error", host: host)
            try await self.capture("guide-field-error", host: host)
        }
    }
    func testGuideUsesNativeFieldsRadioChoicesAndConcealedPasteInBothStyles() async throws {
        for style in [AccountSetupView.PresentationStyle.inline, .sheet] {
            try await withGuide(style: style) { host, flow, native, backend, actions in
                XCTAssertTrue(host.text.contains("Connection name")); XCTAssertTrue(host.text.contains("API address"))
                XCTAssertEqual(flow.form.accounts[0].displayName, ""); XCTAssertEqual(flow.form.accounts[0].upstreamBaseUrl, "")
                try self.enterDetails(host)
                try host.press("setup-next"); await host.settle()
                XCTAssertTrue(host.text.contains("Choose the API key for Work"))
                XCTAssertNotNil(host.find("keychain-lookup")); XCTAssertNil(host.find("keychain-service-filter"))
                let pasteChoice = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .radioButton && ($0.accessibilityLabel() == "Paste an API key" || $0.accessibilityTitle() == "Paste an API key") })
                let savedChoice = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .radioButton && ($0.accessibilityLabel() == "Use a saved key" || $0.accessibilityTitle() == "Use a saved key") })
                XCTAssertEqual(savedChoice.accessibilityFrame().midY, pasteChoice.accessibilityFrame().midY, accuracy: 2, "Both methods stay discoverable above the active fields")
                XCTAssertLessThan(try XCTUnwrap(host.find("keychain-lookup")).accessibilityFrame().maxY, savedChoice.accessibilityFrame().minY)
                XCTAssertFalse(host.text.contains("Use selected item for")); XCTAssertFalse(host.text.contains("No outgoing credential selected"))
                try self.selectMethod("Paste an API key", host: host); await host.settle()
                let field = try XCTUnwrap(host.find("account-pasted-key"))
                let option = try XCTUnwrap(host.elements().first { $0.accessibilityLabel() == "Paste an API key" || $0.accessibilityTitle() == "Paste an API key" })
                XCTAssertLessThan(field.accessibilityFrame().maxY, option.accessibilityFrame().maxY)
                XCTAssertGreaterThan(field.accessibilityFrame().minY, host.window.frame.minY + 80)
                XCTAssertNil(host.find("keychain-lookup"))
                try self.edit(field, value: "SYNTHETIC_GUIDE_KEY", host: host)
                let clipboard = NativeClipboard(); defer { clipboard.restore() }
                let secure = try XCTUnwrap((field.object as? NSCell)?.controlView as? NSSecureTextField ?? field.object as? NSSecureTextField)
                let editor = try XCTUnwrap(secure.currentEditor() as? NSTextView); editor.selectAll(nil)
                XCTAssertFalse(try host.copySelection().contains("SYNTHETIC_GUIDE_KEY"))
                XCTAssertFalse(host.text.contains("SYNTHETIC_GUIDE_KEY"))
                let explanation = "This key will be saved in macOS Keychain when you save setup."
                try host.selectText(explanation, range: NSRange(location: 0, length: explanation.utf16.count))
                XCTAssertEqual(try host.copySelection(), explanation)
                try await self.capture("guide-paste-\(style)", host: host)
                try host.pressKey("[", keyCode: 33, in: host.window, modifiers: .command); await host.settle()
                XCTAssertEqual(flow.step, .accountDetails(flow.form.accounts[0].id), "Command-[ returns to account details")
                try host.press("setup-next"); await host.settle()
                XCTAssertEqual(flow.secret.value, "SYNTHETIC_GUIDE_KEY", "Same-session navigation retains concealed entry")
                try self.selectMethod("Use a saved key", host: host); await host.settle()
                XCTAssertEqual(flow.secret.value, "")
                XCTAssertEqual(actions.saves, 0); XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.commits, 0)
            }
        }
    }

    func testNativeSavedKeySelectionReachesReviewAndParentSaveWithoutActivation() async throws {
        try await withGuide { host, flow, native, backend, actions in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            native.rows = [[kSecAttrService as String: "Work service", kSecAttrAccount as String: "Work account"], [:]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertTrue(host.text.contains("/synthetic/items.keychain-db")); XCTAssertTrue(host.text.contains("1 item could not be listed"))
            XCTAssertNil(flow.form.accounts[0].credential)
            host.window.setContentSize(NSSize(width: 600, height: 560)); await host.settle()
            for title in ["Use a saved key", "Paste an API key"] {
                let choice = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .radioButton && ($0.accessibilityLabel() == title || $0.accessibilityTitle() == title) })
                try self.assertVisible(choice, identifier: title, host: host)
            }
            try await self.capture("guide-saved", host: host)
            try host.press("keychain-use-0"); await host.settle()
            XCTAssertEqual(flow.form.accounts[0].credential?.service, "Work service")
            XCTAssertEqual(flow.form.incomingSelection?.service, "Incoming")
            try host.pressKey("\r", keyCode: 36, in: host.window); await host.settle()
            XCTAssertTrue(host.text.contains("Review and save")); XCTAssertEqual(backend.commits, 0)
            XCTAssertTrue(host.text.contains("API address: https://work.example/api"))
            XCTAssertTrue(host.text.contains("Codex's connection key"))
            XCTAssertTrue(host.text.contains("Service: Work service"))
            XCTAssertTrue(host.text.contains("Default connection:"))
            XCTAssertTrue(host.text.contains("Save location: " + backend.preview.context.configPath))
            try await self.capture("guide-review", host: host)
            try host.press("setup-save"); await host.settle()
            XCTAssertEqual(actions.saves, 1); XCTAssertEqual(backend.commits, 0)
            XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.activations, 0)
        }
    }

    func testCodexManualChoiceIsSecondaryAndDoesNotSearchOnExpansion() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, backend, _ in
            XCTAssertNil(host.find("keychain-lookup"), "Manual search starts collapsed")
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
            guard host.find("codex-manual-choice") != nil else { return XCTFail("Missing manual alternative") }
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertNotNil(host.find("keychain-lookup"))
            XCTAssertFalse(host.text.contains("Saved API keys"), "The Codex alternative has one heading")
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertFalse(flow.form.incomingConfirmed)
            try host.press("keychain-use-0"); await host.settle()
            XCTAssertTrue(flow.form.incomingConfirmed)
            XCTAssertNil(flow.form.accounts.first?.credential); XCTAssertTrue(flow.form.defaultSelection.isEmpty)
            XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.commits, 0)
            XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.activations, 0)
        }
    }

    func testManualScopeIsReadyWithoutChoosingAnotherKeychain() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, _, _ in
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertTrue(host.text.contains("Search location: Default user Keychain"))
            XCTAssertTrue(host.text.contains("Choose another Keychain…"))
            XCTAssertTrue(host.text.contains("Search saved keys uses this location. Choose another Keychain only if your key is stored elsewhere."))
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertEqual(native.defaultDiscoveries, 1)
            XCTAssertEqual(native.lastPath, "/synthetic/items.keychain-db")
            XCTAssertFalse(flow.form.incomingConfirmed)
        }
    }

    func testManualSearchLocationSurvivesCollapseWithoutSearching() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, _, _ in
            let path = "/synthetic/開発 with spaces/owned.keychain-db"
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-path-filter"), value: path, host: host)
            await host.settle()
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertTrue(host.text.contains("Search location: " + path))
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertEqual(native.lastPath, path); XCTAssertEqual(native.defaultDiscoveries, 0)
            try host.press("keychain-use-0"); await host.settle()
            try host.press("setup-next"); await host.settle(); try self.enterDetails(host)
            try host.press("setup-next"); await host.settle()
            XCTAssertFalse(host.text.contains(path), "A project connection must not inherit the incoming search location")
        }
    }

    func testManualResultsDistinguishExactSavedItemIdentities() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, _, _ in
            try host.press("codex-manual-choice"); await host.settle()
            native.rows = [
                [kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"],
                [kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Other"],
                [kSecAttrService as String: "Other", kSecAttrAccount as String: "Original"]
            ]
            try host.press("keychain-lookup"); await self.waitFor("3 saved keys found", host: host)
            XCTAssertTrue(host.text.contains("Service is the label saved by the app or service. Account identifies the entry within it; it is not necessarily your sign-in account or email."))
            XCTAssertTrue(host.text.contains("Service: Desktop\nAccount: Original"))
            XCTAssertTrue(host.text.contains("Service: Desktop\nAccount: Other"))
            XCTAssertTrue(host.text.contains("Service: Other\nAccount: Original"))
            XCTAssertFalse(flow.form.incomingConfirmed)
            for (index, service, account) in [(1, "Desktop", "Other"), (2, "Other", "Original"), (0, "Desktop", "Original")] {
                try host.press("keychain-use-\(index)"); await host.settle()
                XCTAssertEqual(flow.form.incomingSelection, .init(keychainPath: "/synthetic/items.keychain-db", service: service, account: account))
                XCTAssertNil(flow.form.accounts[0].credential); XCTAssertTrue(flow.form.defaultSelection.isEmpty)
            }
        }
    }

    func testNativeManualLocationSurvivesCollapseAndCancelledChooser() async throws {
        try requireUnlockedNativeSession()
        try await withGuide(firstSetup: true, foreground: true) { host, _, native, backend, _ in
            defer { for panel in NSApp.windows.compactMap({ $0 as? NSOpenPanel }) where panel.isVisible { panel.cancel(nil) } }
            let file = URL(fileURLWithPath: backend.preview.context.configPath).deletingLastPathComponent().appendingPathComponent("owned 開発 keychain-db")
            try Data("PUBLIC_SYNTHETIC_PLACEHOLDER".utf8).write(to: file)
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-path-filter"), value: file.deletingLastPathComponent().appendingPathComponent("previous.keychain-db").path, host: host)
            await host.settle()
            try host.press("keychain-choose-file"); await host.settle()
            let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
            try await host.selectExistingFile(file, in: panel); await host.settle()
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertTrue(host.text.contains("Search location: " + file.path))
            try host.press("keychain-choose-file"); await host.settle()
            let cancelled = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
            cancelled.cancel(nil); await host.settle()
            XCTAssertTrue(host.text.contains("Search location: " + file.path))
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertEqual(native.lastPath, file.path); XCTAssertEqual(native.defaultDiscoveries, 0)
        }
    }

    func testCollapsedManualSearchCannotRestoreHeldResults() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, _, _ in
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("keychain-search-options"); await host.settle()
            let path = "/synthetic/owned.keychain-db"
            try self.edit(host.find("keychain-path-filter"), value: path, host: host); await host.settle()
            let entered = self.expectation(description: "Held manual query"), gate = DispatchSemaphore(value: 0)
            native.rows = [[kSecAttrService as String: "Obsolete", kSecAttrAccount as String: "Old"]]
            native.entered = { entered.fulfill() }; native.gate = gate
            try host.press("keychain-lookup"); await self.fulfillment(of: [entered], timeout: 3)
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("codex-manual-choice"); await host.settle()
            gate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertTrue(host.text.contains("Search location: " + path))
            XCTAssertNil(host.find("keychain-use-0")); XCTAssertFalse(host.text.contains("Obsolete"))
            XCTAssertFalse(flow.form.incomingConfirmed); XCTAssertEqual(native.queries, 1)
        }
    }

    func testCodexNextRequiresConfirmedReferenceForButtonAndDefaultAction() async throws {
        for automatic in [true, false] {
            try await withGuide(firstSetup: true, recognizedHint: true) { host, flow, native, _, _ in
                @MainActor func assertBlocked() async throws {
                    let next = try XCTUnwrap(host.find("setup-next"))
                    XCTAssertFalse(next.isAccessibilityEnabled())
                    XCTAssertTrue(host.text.contains("Confirm Codex's key to continue."))
                    _ = next.accessibilityPerformPress()
                    try host.pressKey("\r", keyCode: 36, in: host.window); await host.settle()
                    XCTAssertEqual(flow.step, .codexKey)
                    XCTAssertNil(flow.confirmedCodexKey)
                }
                try await assertBlocked()
                native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
                if automatic {
                    try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
                } else {
                    try host.press("codex-manual-choice"); await host.settle()
                    try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
                }
                try await assertBlocked()
                try host.press(automatic ? "codex-confirm-suggestion" : "keychain-use-0"); await host.settle()
                XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
                XCTAssertFalse(host.text.contains("Confirm Codex's key to continue."))
                try host.press("setup-next"); await host.settle()
                XCTAssertEqual(flow.step, .accountDetails(flow.form.accounts[0].id))
                try host.press("setup-back"); await host.settle()
                _ = try self.singleConfirmation(host)
                XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
                let draft = try flow.makeDraft(id: UUID()), source = flow.form.preview
                flow.form.incomingConfirmed = false; await host.settle()
                try flow.restore(draft, against: source); await host.settle()
                _ = try self.singleConfirmation(host)
                XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
                var changed = source; changed.configurationRevision = String(repeating: "b", count: 64)
                try flow.restore(draft, against: changed); await host.settle()
                try await assertBlocked()
            }
        }
    }

    func testAutomaticDetailsAreOptionalAndConfirmationFollowsItsAction() async throws {
        try await withGuide(firstSetup: true, recognizedHint: true) { host, flow, native, _, _ in
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
            try self.assertFeedbackFocused("codex-key-feedback", host: host, selectionShouldBeEmpty: true)
            XCTAssertFalse(host.text.contains("Service: Desktop"))
            let queries = native.queries
            try host.press("codex-key-details"); await host.settle()
            XCTAssertTrue(host.text.contains("Service: Desktop\nAccount: Original"))
            XCTAssertTrue(host.text.contains("it is not necessarily your sign-in account or email"))
            XCTAssertEqual(native.queries, queries); XCTAssertFalse(flow.form.incomingConfirmed)
            try host.press("codex-confirm-suggestion"); await host.settle()
            let status = try self.singleConfirmation(host), action = try XCTUnwrap(host.find("codex-confirm-suggestion"))
            XCTAssertLessThanOrEqual(status.accessibilityFrame().maxY, action.accessibilityFrame().minY + 1)
            XCTAssertFalse(action.isAccessibilityEnabled())
            try self.assertFeedbackFocused("codex-key-confirmation", host: host, selectionShouldBeEmpty: true)
            XCTAssertNil(flow.form.accounts[0].credential); XCTAssertTrue(flow.form.defaultSelection.isEmpty)
        }
    }

    func testManualConfirmationHasOneVisibleOwnerAcrossResultChanges() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, _, _ in
            try host.press("codex-manual-choice"); await host.settle()
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            try self.assertFeedbackFocused("keychain-feedback", host: host, selectionShouldBeEmpty: true)
            try host.press("keychain-use-0"); await host.settle()
            let selected = flow.form.incomingSelection
            let status = try self.singleConfirmation(host), action = try XCTUnwrap(host.find("keychain-use-0"))
            XCTAssertLessThanOrEqual(status.accessibilityFrame().maxY, action.accessibilityFrame().minY + 1)
            XCTAssertFalse(action.isAccessibilityEnabled())
            try self.assertFeedbackFocused("codex-key-confirmation", host: host, selectionShouldBeEmpty: true)
            try host.press("codex-manual-choice"); await host.settle()
            _ = try self.singleConfirmation(host)
            try host.press("codex-manual-choice"); await host.settle()
            _ = try self.singleConfirmation(host)
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            _ = try self.singleConfirmation(host)
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-service-filter"), value: "Other", host: host)
            await host.settle(); let editor = host.window.firstResponder
            _ = try self.singleConfirmation(host)
            await host.settle(); XCTAssertTrue(host.window.firstResponder === editor)
            XCTAssertEqual(flow.form.incomingSelection, selected)
            XCTAssertNil(host.find("keychain-use-0"))
            XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
            try host.press("codex-confirmed-key-details"); await host.settle()
            XCTAssertTrue(host.text.contains("Service: Desktop\nAccount: Original"))
        }
    }

    func testNewSuggestionDoesNotReplaceConfirmedIdentity() async throws {
        try await withGuide(firstSetup: true, recognizedHint: true) { host, flow, native, _, _ in
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
            try host.press("codex-key-details"); await host.settle()
            try host.press("codex-confirm-suggestion"); await host.settle()
            let original = flow.form.incomingSelection
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            native.defaultFailure = .nativeStatus(errSecNoDefaultKeychain)
            try host.press("codex-find-key"); await self.waitFor("No default Keychain", host: host)
            XCTAssertEqual(flow.form.incomingSelection, original); _ = try self.singleConfirmation(host)
            XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
            native.defaultFailure = nil
            native.rows = []
            try host.press("codex-find-key"); await self.waitFor("No matching saved key", host: host)
            XCTAssertEqual(flow.form.incomingSelection, original); _ = try self.singleConfirmation(host)
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            native.defaultPath = "/synthetic/other.keychain-db"
            try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
            XCTAssertFalse(host.text.contains("Service: Desktop"), "Each new candidate starts with its details collapsed")
            XCTAssertTrue(try XCTUnwrap(host.find("codex-confirm-suggestion")).isAccessibilityEnabled())
            XCTAssertEqual(flow.form.incomingSelection, original); _ = try self.singleConfirmation(host)
            try host.press("codex-confirm-suggestion"); await host.settle()
            XCTAssertEqual(flow.form.incomingSelection?.keychainPath, "/synthetic/other.keychain-db")
            try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
            XCTAssertFalse(try XCTUnwrap(host.find("codex-confirm-suggestion")).isAccessibilityEnabled())
            let replacement = flow.form.incomingSelection
            try host.press("codex-manual-choice"); await host.settle()
            native.rows = [[kSecAttrService as String: "Other", kSecAttrAccount as String: "Candidate"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertEqual(flow.form.incomingSelection, replacement); _ = try self.singleConfirmation(host)
            try host.press("keychain-use-0"); await host.settle()
            XCTAssertEqual(flow.form.incomingSelection?.service, "Other")
            XCTAssertEqual(flow.form.incomingSelection?.account, "Candidate")
            _ = try self.singleConfirmation(host)
        }
    }

    func testLateAutomaticCandidateCannotApplyAfterNavigation() async throws {
        try await withGuide(firstSetup: true, recognizedHint: true) { host, flow, native, _, _ in
            let original = CredentialReference(keychainPath: "/synthetic/confirmed.keychain-db", service: "Desktop", account: "Original")
            flow.confirmCodexKey(original); await host.settle()
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            let entered = self.expectation(description: "Held automatic candidate"), gate = DispatchSemaphore(value: 0)
            native.entered = { entered.fulfill() }; native.gate = gate
            try host.press("codex-find-key"); await self.fulfillment(of: [entered], timeout: 3)
            try host.press("setup-next"); await host.settle()
            gate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertEqual(flow.step, .accountDetails(flow.form.accounts[0].id))
            XCTAssertEqual(flow.form.incomingSelection, original)
            XCTAssertNil(host.find("codex-confirm-suggestion")); XCTAssertNil(host.find("codex-key-confirmation"))
        }
    }

    func testPauseGuidanceIsBesideActionAndPauseClearsPastedValue() async throws {
        try await withGuide { host, flow, _, _, actions in
            host.window.setContentSize(NSSize(width: 600, height: 560)); await host.settle()
            let guidance = try XCTUnwrap(host.find("setup-pause-guidance"))
            let pause = try XCTUnwrap(host.find("setup-finish-later"))
            XCTAssertGreaterThanOrEqual(guidance.accessibilityFrame().minY, pause.accessibilityFrame().maxY)
            flow.secret.value = "PUBLIC_PAUSE_FIXTURE"
            try host.press("setup-finish-later"); await host.settle()
            XCTAssertEqual(actions.pauses, 1); XCTAssertTrue(flow.secret.value.isEmpty)
        }
    }

    func testOriginalSuggestionDoesNotChooseOutgoingKeyOrDefault() async throws {
        try await withGuide(firstSetup: true) { host, flow, native, backend, actions in
            XCTAssertTrue(host.text.contains("Identify Codex's current API key"))
            XCTAssertTrue(host.text.contains("choose your project connections and their default"))
            try host.press("codex-find-key"); await self.waitFor("could not identify", host: host)
            XCTAssertNotNil(host.find("codex-manual-choice")); XCTAssertFalse(flow.form.incomingConfirmed)
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertNotNil(host.find("keychain-lookup"))
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertFalse(flow.form.incomingConfirmed)
            try host.press("keychain-use-0"); await host.settle()
            XCTAssertTrue(flow.form.incomingConfirmed)
            XCTAssertNil(flow.form.accounts.first?.credential)
            XCTAssertTrue(flow.form.defaultSelection.isEmpty)
            try host.press("setup-next"); await host.settle(); try self.enterDetails(host)
            try host.press("setup-next"); await host.settle()
            try host.press("account-use-codex-key"); await host.settle()
            try host.press("setup-next"); await host.settle()
            XCTAssertTrue(flow.form.defaultSelection.isEmpty)
            XCTAssertFalse(host.text.contains("No default")); XCTAssertNil(host.find("setup-save"))
            try host.pressKey("\r", keyCode: 36, in: host.window); await host.settle()
            XCTAssertEqual(flow.form.defaultSelection, flow.form.accounts[0].id)
            try host.press("setup-next"); await host.settle()
            XCTAssertTrue(host.text.contains("Review and save")); XCTAssertNotNil(host.find("setup-save"))
            XCTAssertEqual(backend.commits, 0); XCTAssertEqual(actions.saves, 0)
        }
    }

    func testLateSearchCannotSelectAfterMethodOrContextChanges() async throws {
        try await withGuide { host, flow, native, _, _ in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            let entered = self.expectation(description: "Held native metadata")
            let gate = DispatchSemaphore(value: 0); native.gate = gate; native.entered = { entered.fulfill() }
            native.rows = [[kSecAttrService as String: "Obsolete", kSecAttrAccount as String: "Obsolete"]]
            try host.press("keychain-lookup"); await self.fulfillment(of: [entered], timeout: 3)
            await host.settle(); XCTAssertTrue(host.text.contains("Looking for saved keys"))
            XCTAssertTrue(host.text.contains("Searching: /synthetic/items.keychain-db"), "The waiting search must show its resolved scope")
            try self.selectMethod("Paste an API key", host: host); await host.settle()
            gate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertNil(flow.form.accounts[0].credential?.service == "Obsolete" ? flow.form.accounts[0].credential : nil)
            XCTAssertFalse(host.text.contains("Obsolete")); XCTAssertNil(host.find("keychain-use-0"))
            try host.press("setup-back"); await host.settle()
            XCTAssertTrue(host.text.contains("Name and address")); XCTAssertFalse(host.text.contains("saved key found"))
        }
    }

    func testBrowserOutcomesAndFooterErrorsStayVisibleAtMinimumSize() async throws {
        try await withGuide { host, _, native, backend, actions in
            host.window.setContentSize(NSSize(width: 600, height: 560)); await host.settle()
            try host.press("setup-next"); await self.waitFor("unique connection name", host: host)
            try self.assertVisible("setup-name-error", host: host)
            try self.assertFeedbackFocused("setup-account-name", host: host)
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            try host.press("keychain-lookup"); await self.waitFor("No saved keys found", host: host)
            XCTAssertTrue(host.text.contains("Paste an API key"))
            for (failure, guidance) in [(KeychainError.ambiguous, "More than one"), (.nativeStatus(errSecInteractionNotAllowed), "could not access"), (.unsupported, "cannot use this Keychain")] {
                native.failure = failure
                try host.press("keychain-lookup"); await self.waitFor(guidance, host: host)
                XCTAssertNil(host.find("keychain-use-0")); try self.assertVisible("keychain-feedback", host: host)
                try self.assertFeedbackFocused("keychain-feedback", host: host, selectionShouldBeEmpty: true)
                try await self.capture("guide-error-\(guidance.prefix(5))", host: host)
            }
            native.failure = nil
            native.rows = [[kSecAttrService as String: "Saved", kSecAttrAccount as String: "Work"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            try host.press("keychain-use-0"); await host.settle(); try host.press("setup-next"); await host.settle()
            actions.performSave = true
            backend.preview.configurationRevision = "source-changed-before-final-save"
            try host.press("setup-save"); await self.waitFor("connection settings changed", host: host)
            try self.assertVisible("setup-feedback", host: host)
            try self.assertFeedbackFocused("setup-feedback", host: host, selectionShouldBeEmpty: true)
            try await self.capture("guide-final-save-error", host: host)
        }
    }

    func testRecognizedSuggestionReportsFoundEmptyAndAmbiguousWithoutChoosingItself() async throws {
        try await withGuide(firstSetup: true, recognizedHint: true) { host, flow, native, _, _ in
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
            XCTAssertFalse(flow.form.incomingConfirmed); XCTAssertEqual(native.queries, 1)
            XCTAssertTrue(host.text.contains("/synthetic/items.keychain-db"))
            try host.press("codex-confirm-suggestion"); await host.settle()
            XCTAssertTrue(flow.form.incomingConfirmed); XCTAssertEqual(native.queries, 1)
            native.rows = []
            try host.press("codex-find-key"); await self.waitFor("No matching saved key", host: host)
            XCTAssertNotNil(host.find("codex-manual-choice"))
            native.rows = Array(repeating: [kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"], count: 2)
            try host.press("codex-find-key"); await self.waitFor("More than one", host: host)
            XCTAssertTrue(host.text.contains("Choose the saved key yourself")); XCTAssertNil(host.find("codex-confirm-suggestion"))
            try self.assertVisible("codex-key-feedback", host: host)
            try self.assertFeedbackFocused("codex-key-feedback", host: host, selectionShouldBeEmpty: true)
            XCTAssertEqual(native.queries, 3)
        }
    }

    func testNativeFailureDetailsCopyAndClearAfterOptionsChange() async throws {
        try requireUnlockedNativeSession()
        try await withGuide(firstSetup: true, recognizedHint: true, foreground: true) { host, _, native, _, _ in
            let clipboard = NativeClipboard(); defer { clipboard.restore() }
            native.defaultFailure = .nativeStatus(errSecNoDefaultKeychain)
            try host.press("codex-find-key"); await self.waitFor("No default Keychain was found", host: host)
            XCTAssertFalse(host.text.contains("-25307"))
            try host.press("codex-key-technical-details"); await host.settle()
            let details = "Technical status: -25307."
            try host.selectText(details, range: NSRange(location: 0, length: details.utf16.count))
            XCTAssertEqual(try host.copySelection(), details)
            native.defaultFailure = nil
            native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
            try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
            XCTAssertNil(host.find("codex-key-technical-details"))
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertNotNil(host.find("keychain-lookup"))
            native.defaultFailure = .nativeStatus(errSecNoDefaultKeychain)
            try host.press("keychain-lookup")
            await self.waitFor("No default Keychain was found", host: host)
            XCTAssertFalse(host.text.contains("-25307"))
            try host.press("keychain-technical-details"); await host.settle()
            try host.selectText(details, range: NSRange(location: 0, length: details.utf16.count))
            XCTAssertEqual(try host.copySelection(), details)
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-service-filter"), value: "Changed filter", host: host)
            await host.settle(); XCTAssertNil(host.find("keychain-technical-details"))
            XCTAssertEqual(native.queries, 1)
        }
    }

    func testCodexSearchStatesRemainReachableAcrossAppearances() async throws {
        try requireUnlockedNativeSession()
        let longPath = "/synthetic/A different home 開発 with spaces/" + String(repeating: "long-location-", count: 9) + "/owned.keychain-db"
        for appearance in [NSAppearance.Name.aqua, .darkAqua, .accessibilityHighContrastAqua, .accessibilityHighContrastDarkAqua] {
            for size in [NSSize(width: 600, height: 560), NSSize(width: 800, height: 820)] {
                try await withGuide(firstSetup: true, recognizedHint: true, foreground: true) { host, flow, native, _, _ in
                    @MainActor func reveal(_ id: String) async throws {
                        let item = try XCTUnwrap(host.matches(id).first { $0.accessibilityRole() == .disclosureTriangle } ?? host.find(id))
                        let content = try XCTUnwrap(host.window.contentView)
                        @MainActor func scroll(in view: NSView) -> NSScrollView? {
                            if let area = view as? NSScrollView { return area }
                            return view.subviews.lazy.compactMap { scroll(in: $0) }.first
                        }
                        let area = try XCTUnwrap(scroll(in: content)), document = try XCTUnwrap(area.documentView)
                        // Disclosure animation changes frames; retry with current geometry rather than an intermediate frame.
                        for _ in 0..<8 {
                            let rectangle = document.convert(host.window.convertFromScreen(item.accessibilityFrame()), from: nil)
                            document.scrollToVisible(rectangle); area.reflectScrolledClipView(area.contentView)
                            await host.settle()
                            let visible = host.window.convertToScreen(area.contentView.convert(area.contentView.bounds, to: nil))
                            let frame = item.accessibilityFrame()
                            if item.accessibilityRole() == .disclosureTriangle {
                                if frame.minY >= visible.minY, frame.maxY <= visible.maxY { break }
                            } else if visible.contains(frame) { break }
                        }
                        try self.assertVisible(id, host: host)
                    }
                    @MainActor func capture(_ state: String) async throws {
                        var previous: Data?, settled = false
                        // Capture settled native transitions rather than fading copies of a moved confirmation.
                        for _ in 0..<10 {
                            await host.settle()
                            let view = try XCTUnwrap(host.window.contentView)
                            let bitmap = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
                            view.cacheDisplay(in: view.bounds, to: bitmap)
                            let pixels = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
                            if pixels == previous { settled = true; break }
                            previous = pixels
                        }
                        XCTAssertTrue(settled, "Native capture must finish its disclosure/feedback transition")
                        try host.snapshot("key-followup-\(state)-\(appearance.rawValue)-\(Int(size.width))", width: size.width, height: size.height)
                    }
                    host.window.appearance = try XCTUnwrap(NSAppearance(named: appearance))
                    host.window.setContentSize(size); await host.settle()
                    XCTAssertFalse(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
                    try await capture("initial")
                    native.defaultPath = longPath
                    native.rows = [[kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"]]
                    try host.press("codex-find-key"); await self.waitFor("Suggested key found", host: host)
                    XCTAssertFalse(flow.form.incomingConfirmed)
                    try await reveal("codex-confirm-suggestion"); try await capture("suggested")
                    try host.press("codex-key-details"); await host.settle()
                    try await reveal("codex-confirm-suggestion"); try await capture("details")
                    try host.press("codex-confirm-suggestion"); await host.settle()
                    _ = try self.singleConfirmation(host)
                    try self.assertVisible("codex-key-confirmation", host: host)
                    try self.assertFeedbackFocused("codex-key-confirmation", host: host, selectionShouldBeEmpty: true)
                    try await capture("confirmed")
                    try host.press("codex-key-details"); await host.settle()
                    try host.press("codex-manual-choice"); await host.settle()
                    try host.press("keychain-search-options"); await host.settle()
                    try self.edit(host.find("keychain-path-filter"), value: longPath, host: host); await host.settle()
                    native.rows = [
                        [kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Original"],
                        [kSecAttrService as String: "Desktop", kSecAttrAccount as String: "Other"],
                        [kSecAttrService as String: "Other", kSecAttrAccount as String: "Original"]
                    ]
                    try host.press("keychain-lookup"); await self.waitFor("3 saved keys found", host: host)
                    XCTAssertEqual(native.lastPath, longPath)
                    try await reveal("keychain-scope")
                    XCTAssertGreaterThan(try XCTUnwrap(host.find("keychain-scope")).accessibilityFrame().height, 16)
                    for index in 0..<3 { try await reveal("keychain-use-\(index)") }
                    try await reveal("keychain-use-1"); try await capture("manual-results")
                    try host.press("keychain-use-1"); await host.settle()
                    _ = try self.singleConfirmation(host)
                    try self.assertVisible("codex-key-confirmation", host: host)
                    try self.assertFeedbackFocused("codex-key-confirmation", host: host, selectionShouldBeEmpty: true)
                    try await capture("manual-confirmed")
                    try host.press("codex-manual-choice"); await host.settle()
                    try host.press("codex-confirmed-key-details"); await host.settle()
                    try await reveal("codex-confirmed-key-details"); try await capture("retained-details")
                    try host.press("codex-confirmed-key-details"); await host.settle()
                    try host.press("codex-manual-choice"); await host.settle()
                    if appearance == .aqua, size.width == 600 {
                        let clipboard = NativeClipboard(); defer { clipboard.restore() }
                        let message = "Key confirmed for Codex's connection."
                        try host.selectText(message, range: NSRange(location: 0, length: message.utf16.count))
                        XCTAssertEqual(try host.copySelection(), message)
                    }
                    let queries = native.queries
                    try host.press("codex-manual-choice"); await host.settle()
                    try host.press("codex-manual-choice"); await host.settle()
                    XCTAssertTrue(host.text.contains("Search location: " + longPath))
                    XCTAssertEqual(native.queries, queries)
                    _ = try self.singleConfirmation(host)
                    try await reveal("keychain-scope"); try await capture("reopened-location")
                    native.failure = .nativeStatus(errSecAuthFailed)
                    try host.press("keychain-lookup"); await self.waitFor("could not access this Keychain", host: host)
                    XCTAssertEqual(flow.form.incomingSelection?.account, "Other")
                    XCTAssertTrue(try XCTUnwrap(host.find("setup-next")).isAccessibilityEnabled())
                    try await reveal("keychain-feedback"); try await capture("error-retains-confirmation")
                    let footer = try XCTUnwrap(host.find("setup-finish-later")), content = try XCTUnwrap(host.window.contentView)
                    XCTAssertTrue(host.window.convertToScreen(content.bounds).contains(footer.accessibilityFrame()))
                }
            }
        }
    }

    func testLateChooserResultCannotChangeCollapsedCodexLocation() async throws {
        try requireUnlockedNativeSession()
        try await withGuide(firstSetup: true, foreground: true) { host, flow, native, backend, _ in
            defer { for panel in NSApp.windows.compactMap({ $0 as? NSOpenPanel }) where panel.isVisible { panel.cancel(nil) } }
            let root = URL(fileURLWithPath: backend.preview.context.configPath).deletingLastPathComponent()
            let file = root.appendingPathComponent("new-owned.keychain-db"), previous = root.appendingPathComponent("previous.keychain-db").path
            try Data("PUBLIC_SYNTHETIC_PLACEHOLDER".utf8).write(to: file)
            try host.press("codex-manual-choice"); await host.settle()
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-path-filter"), value: previous, host: host); await host.settle()
            let toggle = try XCTUnwrap(host.find("codex-manual-choice"))
            try host.press("keychain-choose-file"); await host.settle()
            let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
            try await host.selectExistingFile(file, in: panel) {
                XCTAssertTrue(toggle.accessibilityPerformPress()); await host.settle()
            }
            try host.press("codex-manual-choice"); await host.settle()
            XCTAssertTrue(host.text.contains("Search location: " + previous))
            XCTAssertFalse(flow.form.incomingConfirmed)
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
        }
    }

    func testExpandedFiltersPrecedeSearchAndApplyOnlyOnExplicitAction() async throws {
        try await withGuide { host, flow, native, _, _ in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            let advanced = try XCTUnwrap(host.elements().first { $0.accessibilityLabel() == "Advanced search options" && $0.accessibilityRole() == .disclosureTriangle })
            XCTAssertTrue(advanced.accessibilityPerformPress()); await host.settle()
            let service = try XCTUnwrap(host.find("keychain-service-filter"))
            let account = try XCTUnwrap(host.find("keychain-account-filter"))
            let search = try XCTUnwrap(host.find("keychain-lookup"))
            XCTAssertGreaterThan(service.accessibilityFrame().minY, search.accessibilityFrame().maxY)
            XCTAssertGreaterThan(account.accessibilityFrame().minY, search.accessibilityFrame().maxY)
            try self.edit(service, value: "example-codex", host: host)
            try self.edit(account, value: "api-key", host: host)
            try self.edit(host.find("keychain-path-filter"), value: "/synthetic/selected.keychain-db", host: host)
            await host.settle(); XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
            native.rows = [[kSecAttrService as String: "example-codex", kSecAttrAccount as String: "api-key"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertEqual(native.lastPath, "/synthetic/selected.keychain-db")
            XCTAssertEqual(native.lastQuery?[kSecAttrService as String] as? String, "example-codex")
            XCTAssertEqual(native.lastQuery?[kSecAttrAccount as String] as? String, "api-key")
            XCTAssertEqual(native.lastQuery?[kSecReturnData as String] as? Bool, false)
            XCTAssertNil(flow.form.accounts[0].credential)
            let result = try XCTUnwrap(host.find("keychain-use-0"))
            XCTAssertLessThan(result.accessibilityFrame().maxY, search.accessibilityFrame().minY)
            try self.edit(host.find("keychain-service-filter"), value: "", host: host)
            try self.edit(host.find("keychain-account-filter"), value: "", host: host)
            await host.settle(); XCTAssertNil(host.find("keychain-use-0")); XCTAssertEqual(native.queries, 1)
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertNil(native.lastQuery?[kSecAttrService as String]); XCTAssertNil(native.lastQuery?[kSecAttrAccount as String])
            XCTAssertEqual(native.defaultDiscoveries, 0)
        }
    }

    func testSearchOptionEditRejectsHeldResultAndKeepsEditorFocus() async throws {
        try await withGuide { host, _, native, _, _ in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            let advanced = try XCTUnwrap(host.elements().first { $0.accessibilityLabel() == "Advanced search options" && $0.accessibilityRole() == .disclosureTriangle })
            XCTAssertTrue(advanced.accessibilityPerformPress()); await host.settle()
            let entered = self.expectation(description: "Held old scope")
            let gate = DispatchSemaphore(value: 0)
            native.rows = [[kSecAttrService as String: "Old service", kSecAttrAccount as String: "Old account"]]
            native.gate = gate; native.entered = { entered.fulfill() }
            try host.press("keychain-lookup"); await self.fulfillment(of: [entered], timeout: 3)
            try self.edit(host.find("keychain-service-filter"), value: "New service", host: host)
            await host.settle(); let editor = host.window.firstResponder
            gate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertNil(host.find("keychain-use-0")); XCTAssertFalse(host.text.contains("Old account"))
            XCTAssertTrue(host.window.firstResponder === editor); XCTAssertEqual(native.queries, 1)
        }
    }

    func testNativeKeychainChooserSelectionAndCancellationPreserveScope() async throws {
        try requireUnlockedNativeSession()
        try await withGuide(foreground: true) { host, flow, native, backend, _ in
            defer { for panel in NSApp.windows.compactMap({ $0 as? NSOpenPanel }) where panel.isVisible { panel.cancel(nil) } }
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            native.defaultFailure = .nativeStatus(errSecNoDefaultKeychain)
            try host.press("keychain-lookup"); await self.waitFor("No default Keychain was found", host: host)
            XCTAssertEqual(native.queries, 0)
            guard host.find("keychain-choose-file") != nil else { return XCTFail("Missing native Keychain chooser") }
            let root = URL(fileURLWithPath: backend.preview.context.configPath).deletingLastPathComponent()
            let file = root.appendingPathComponent("owned-test-\(UUID().uuidString).keychain-db")
            try Data("PUBLIC_SYNTHETIC_PLACEHOLDER".utf8).write(to: file)
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-path-filter"), value: root.appendingPathComponent("previous.keychain-db").path, host: host)
            await host.settle()
            try host.press("keychain-choose-file"); await host.settle()
            let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
            XCTAssertTrue(panel.canChooseFiles); XCTAssertFalse(panel.canChooseDirectories)
            XCTAssertFalse(panel.allowsMultipleSelection); XCTAssertFalse(panel.canCreateDirectories); XCTAssertFalse(panel.resolvesAliases)
            try await host.selectExistingFile(file, in: panel); await host.settle()
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 1)
            native.rows = [[kSecAttrService as String: "Selected service", kSecAttrAccount as String: "Selected account"]]
            try host.press("keychain-lookup"); await self.waitFor("1 saved key found", host: host)
            XCTAssertEqual(native.lastPath, file.path); XCTAssertEqual(native.defaultDiscoveries, 1)
            let clipboard = NativeClipboard(); defer { clipboard.restore() }
            let scopeText = "Search location: \(file.path)"
            try host.selectText(scopeText, range: NSRange(location: "Search location: ".utf16.count, length: file.path.utf16.count))
            XCTAssertEqual(try host.copySelection(), file.path)
            try host.press("keychain-use-0"); await host.settle()
            let chosen = flow.form.accounts[0].credential
            try host.press("keychain-choose-file"); await host.settle()
            let cancelled = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
            cancelled.cancel(nil); await host.settle()
            XCTAssertEqual(flow.form.accounts[0].credential, chosen); XCTAssertNotNil(host.find("keychain-use-0"))
            XCTAssertEqual(native.lastPath, file.path); XCTAssertEqual(native.queries, 1)
            let alias = root.appendingPathComponent("owned-alias.keychain-db")
            try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: file)
            native.failure = .unsupported
            for rejected in [file, alias] {
                try self.edit(host.find("keychain-path-filter"), value: rejected.path, host: host)
                await host.settle(); try host.press("keychain-lookup"); await self.waitFor("cannot use this Keychain", host: host)
                XCTAssertEqual(native.lastPath, rejected.path); XCTAssertEqual(native.defaultDiscoveries, 1)
                XCTAssertNil(host.find("keychain-use-0")); XCTAssertEqual(flow.form.accounts[0].credential, chosen)
            }
        }
    }

    func testLateChooserResultCannotChangeAnotherGuideRole() async throws {
        try requireUnlockedNativeSession()
        try await withGuide(foreground: true) { host, flow, native, backend, _ in
            defer { for panel in NSApp.windows.compactMap({ $0 as? NSOpenPanel }) where panel.isVisible { panel.cancel(nil) } }
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            guard host.find("keychain-choose-file") != nil else { return XCTFail("Missing native Keychain chooser") }
            let file = URL(fileURLWithPath: backend.preview.context.configPath).deletingLastPathComponent().appendingPathComponent("stale-selection.keychain-db")
            try Data().write(to: file)
            try host.press("keychain-search-options"); await host.settle()
            try self.edit(host.find("keychain-path-filter"), value: file.deletingLastPathComponent().appendingPathComponent("previous.keychain-db").path, host: host)
            await host.settle()
            try host.press("keychain-choose-file"); await host.settle()
            let panel = try XCTUnwrap(NSApp.windows.compactMap { $0 as? NSOpenPanel }.first { $0.isVisible })
            try await host.selectExistingFile(file, in: panel) {
                flow.back(); await host.settle()
            }
            try flow.next(); await host.settle()
            XCTAssertFalse(host.text.contains(file.path)); XCTAssertNil(flow.form.accounts[0].credential)
            XCTAssertEqual(native.queries, 0); XCTAssertEqual(native.defaultDiscoveries, 0)
        }
    }

    func testChangedFiltersAndStepsDiscardHeldResultsAndKeepRequestedScope() async throws {
        try await withGuide { host, flow, native, _, _ in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            let advanced = try XCTUnwrap(host.elements().first { $0.accessibilityLabel() == "Advanced search options" && $0.accessibilityRole() == .disclosureTriangle })
            XCTAssertTrue(advanced.accessibilityPerformPress()); await host.settle()
            try self.edit(host.find("keychain-service-filter"), value: "Initial service", host: host)
            try self.edit(host.find("keychain-account-filter"), value: "Initial account", host: host)
            try self.edit(host.find("keychain-path-filter"), value: "/synthetic/other.keychain-db", host: host)
            _ = host.window.makeFirstResponder(host.window.contentView); await host.settle()
            let entered = self.expectation(description: "Captured explicit query"), gate = DispatchSemaphore(value: 0)
            native.entered = { entered.fulfill() }; native.gate = gate
            native.rows = [[kSecAttrService as String: "Initial service", kSecAttrAccount as String: "Initial account"]]
            try host.press("keychain-lookup"); await self.fulfillment(of: [entered], timeout: 3); await host.settle()
            XCTAssertFalse(try XCTUnwrap(host.find("keychain-lookup")).isAccessibilityEnabled())
            try self.edit(host.find("keychain-service-filter"), value: "Changed service", host: host)
            _ = host.window.makeFirstResponder(host.window.contentView); await host.settle()
            gate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertTrue(host.text.contains("Search options changed")); XCTAssertNil(host.find("keychain-use-0"))
            XCTAssertEqual(native.lastQuery?[kSecAttrService as String] as? String, "Initial service")
            XCTAssertEqual(native.lastQuery?[kSecAttrAccount as String] as? String, "Initial account")
            XCTAssertEqual(native.lastPath, "/synthetic/other.keychain-db")
            XCTAssertNil(flow.form.accounts[0].credential)
            let enteredAgain = self.expectation(description: "Held query across Back"), secondGate = DispatchSemaphore(value: 0)
            native.entered = { enteredAgain.fulfill() }; native.gate = secondGate
            try host.press("keychain-lookup"); await self.fulfillment(of: [enteredAgain], timeout: 3)
            try host.press("setup-back"); await host.settle(); try host.press("setup-next"); await host.settle()
            secondGate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertNil(host.find("keychain-use-0")); XCTAssertNil(flow.form.accounts[0].credential)
            XCTAssertEqual(native.queries, 2)
        }
    }

    func testHeldLookupCannotApplyToNextImportedAccount() async throws {
        try await withGuide(importedAccounts: true) { host, flow, native, _, _ in
            let entered = self.expectation(description: "First-account query"), gate = DispatchSemaphore(value: 0)
            native.gate = gate; native.entered = { entered.fulfill() }
            native.rows = [[kSecAttrService as String: "First only", kSecAttrAccount as String: "First only"]]
            try host.press("keychain-lookup"); await self.fulfillment(of: [entered], timeout: 3)
            try host.press("account-use-codex-key"); await host.settle(); try host.press("setup-next"); await host.settle()
            XCTAssertTrue(host.text.contains("Choose the API key for Second"))
            gate.signal(); native.gate = nil; native.entered = nil
            await host.settle(); await host.settle()
            XCTAssertNil(flow.form.accounts[1].credential); XCTAssertNil(host.find("keychain-use-0"))
            XCTAssertFalse(host.text.contains("First only"))
        }
    }

    func testPastedFirstImportKeySurvivesSavedChoiceForSecondAccount() async throws {
        try await withGuide(importedAccounts: true) { host, flow, _, _, actions in
            try self.selectMethod("Paste an API key", host: host); await host.settle()
            try self.edit(host.find("account-pasted-key"), value: "SYNTHETIC_FIRST_ACCOUNT", host: host)
            try host.press("setup-next"); await host.settle()
            XCTAssertTrue(host.text.contains("Choose the API key for Second"))
            XCTAssertEqual(flow.secret.value, "SYNTHETIC_FIRST_ACCOUNT")
            try host.press("account-use-codex-key"); await host.settle()
            XCTAssertEqual(flow.secret.value, "SYNTHETIC_FIRST_ACCOUNT")
            try host.press("setup-finish-later"); await host.settle()
            XCTAssertEqual(flow.secret.value, ""); XCTAssertEqual(actions.pauses, 1)
        }
    }

    func testPastedKeyUsesExplicitLocationWhenDefaultIsUnsupportedAndEndsAtReview() async throws {
        try await withGuide { host, flow, native, _, actions in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            native.defaultFailure = .unsupported
            try self.selectMethod("Paste an API key", host: host); await self.waitFor("default Keychain could not be chosen", host: host)
            XCTAssertNotNil(host.find("new-key-location"))
            try self.edit(host.find("new-key-location"), value: "/synthetic/other-owned.keychain-db", host: host)
            try self.edit(host.find("account-pasted-key"), value: "SYNTHETIC_EXPLICIT_GUIDE", host: host)
            _ = host.window.makeFirstResponder(host.window.contentView); await host.settle()
            try host.press("setup-next"); await host.settle()
            XCTAssertTrue(host.text.contains("Review and save")); XCTAssertTrue(host.text.contains("New key to be saved in Keychain"))
            XCTAssertTrue(host.text.contains("/synthetic/other-owned.keychain-db")); XCTAssertFalse(host.text.contains("SYNTHETIC_EXPLICIT_GUIDE"))
            try host.press("setup-save"); await host.settle()
            XCTAssertEqual(actions.saves, 1); XCTAssertEqual(native.creates, 0)
            try host.pressKey("\u{1b}", keyCode: 53, in: host.window); await host.settle()
            XCTAssertEqual(actions.closes, 1); XCTAssertEqual(flow.secret.value, "")
        }
    }

    func testPressingSelectedPasteMethodKeepsPendingLocationDiscoveryAndReachesReview() async throws {
        try await withGuide { host, flow, native, _, _ in
            try self.enterDetails(host); try host.press("setup-next"); await host.settle()
            let entered = self.expectation(description: "Held default Keychain discovery")
            let gate = DispatchSemaphore(value: 0)
            native.defaultGate = gate; native.defaultEntered = { entered.fulfill() }
            try self.selectMethod("Paste an API key", host: host)
            await self.fulfillment(of: [entered], timeout: 3); await host.settle()
            XCTAssertTrue(host.text.contains("Choosing a supported user Keychain"))
            try self.selectMethod("Paste an API key", host: host); await host.settle()
            XCTAssertTrue(host.text.contains("Choosing a supported user Keychain"), "Pressing the selected method must preserve waiting feedback")
            try self.edit(host.find("account-pasted-key"), value: "SYNTHETIC_PENDING_LOCATION", host: host)
            _ = host.window.makeFirstResponder(host.window.contentView)
            gate.signal(); native.defaultGate = nil; native.defaultEntered = nil
            for _ in 0..<20 where flow.form.nativeAccountID == nil { await host.settle() }
            let accountID = flow.form.accounts[0].id
            XCTAssertEqual(flow.form.nativeAccountID, accountID, "The in-flight discovery must still install its generated reference")
            XCTAssertEqual(flow.form.accounts[0].credential?.keychainPath, "/synthetic/items.keychain-db")
            XCTAssertEqual(native.defaultDiscoveries, 1, "A repeated method choice must not launch another lookup")
            try host.press("setup-next"); await host.settle()
            XCTAssertEqual(flow.step, .review)
            XCTAssertTrue(host.text.contains("New key to be saved in Keychain"))
            XCTAssertEqual(native.creates, 0)
        }
    }

    private func enterDetails(_ host: NativeProjectHost) throws {
        try edit(host.find("setup-account-name"), value: "Work", host: host)
        try edit(host.find("setup-api-address"), value: "https://work.example/api", host: host)
        _ = host.window.makeFirstResponder(host.window.contentView)
    }
    private func selectMethod(_ title: String, host: NativeProjectHost) throws {
        let radio = try XCTUnwrap(host.elements().first { $0.accessibilityRole() == .radioButton && ($0.accessibilityTitle() == title || $0.accessibilityLabel() == title) }, "Missing native radio \(title)")
        if let button = radio.object as? NSButton ?? (radio.object as? NSCell)?.controlView as? NSButton {
            button.performClick(nil)
            XCTAssertEqual(button.state, .on)
        } else { XCTAssertTrue(radio.accessibilityPerformPress()) }
    }
    private func edit(_ element: NativeAXElement?, value: String, host: NativeProjectHost) throws {
        let element = try XCTUnwrap(element)
        let field = try XCTUnwrap((element.object as? NSCell)?.controlView as? NSTextField ?? element.object as? NSTextField)
        XCTAssertTrue(host.window.makeFirstResponder(field))
        let editor = try XCTUnwrap(field.currentEditor() as? NSTextView)
        editor.selectAll(nil); editor.insertText(value, replacementRange: editor.selectedRange())
    }
    private func waitFor(_ text: String, host: NativeProjectHost) async {
        for _ in 0..<30 { await host.settle(); if host.text.contains(text) { return } }
        XCTFail("Missing guide feedback \(text). Tree: \(host.text)")
    }
    private func assertVisible(_ identifier: String, host: NativeProjectHost) throws {
        let item = try XCTUnwrap(host.find(identifier))
        try assertVisible(item, identifier: identifier, host: host)
    }
    private func assertFeedbackFocused(_ id: String, host: NativeProjectHost, selectionShouldBeEmpty: Bool = false) throws {
        let item = try XCTUnwrap(host.find(id))
        let field = try XCTUnwrap(item.object as? NSTextField ?? (item.object as? NSCell)?.controlView as? NSTextField)
        XCTAssertTrue(host.window.firstResponder === field || (field.currentEditor() != nil && host.window.firstResponder === field.currentEditor()), "Feedback must receive native keyboard focus")
        if selectionShouldBeEmpty {
            let editor = try XCTUnwrap(field.currentEditor() as? NSTextView)
            XCTAssertEqual(editor.selectedRange().length, 0, "New feedback must not select text automatically")
        }
    }
    private func singleConfirmation(_ host: NativeProjectHost) throws -> NativeAXElement {
        let elements = host.matches("codex-key-confirmation")
        let fields = elements.compactMap { $0.object as? NSTextField ?? ($0.object as? NSCell)?.controlView as? NSTextField }
        XCTAssertEqual(Set(fields.map(ObjectIdentifier.init)).count, 1, "Only one confirmation message may be presented")
        XCTAssertTrue(host.text.contains("Key confirmed for Codex's connection."))
        return try XCTUnwrap(elements.first)
    }
    private func assertVisible(_ item: NativeAXElement, identifier: String, host: NativeProjectHost) throws {
        let content = try XCTUnwrap(host.window.contentView)
        func descendants(_ view: NSView) -> [NSView] { [view] + view.subviews.flatMap(descendants) }
        let area: NSView
        if identifier == "setup-feedback" { area = content }
        else { area = try XCTUnwrap(descendants(content).compactMap { $0 as? NSScrollView }.first).contentView }
        let visible = host.window.convertToScreen(area.convert(area.bounds, to: nil))
        let frame = item.accessibilityFrame()
        if item.accessibilityRole() == .disclosureTriangle {
            // Native disclosure AX hit bounds extend into the scroll view's leading margin.
            XCTAssertTrue(host.window.convertToScreen(content.bounds).contains(frame), "Disclosure must stay within the window")
            XCTAssertGreaterThanOrEqual(frame.minY, visible.minY)
            XCTAssertLessThanOrEqual(frame.maxY, visible.maxY)
        } else { XCTAssertTrue(visible.contains(frame), "Feedback must be visible: \(identifier)") }
    }
    private func capture(_ name: String, host: NativeProjectHost) async throws {
        for (suffix, width, height) in [("normal", CGFloat(650), CGFloat(690)), ("minimum", 600, 560)] {
            host.window.setContentSize(NSSize(width: width, height: height)); await host.settle()
            try host.snapshot("\(name)-\(suffix)", width: width, height: height)
        }
    }
    private func withGuide(style: AccountSetupView.PresentationStyle = .inline, firstSetup: Bool = false, recognizedHint: Bool = false, importedAccounts: Bool = false,
                           foreground: Bool = false, _ body: (NativeProjectHost, AccountSetupFlow, AccountMetadataSecurity, AppAccountBackend, GuideActions) async throws -> Void) async throws {
        let application = NSApplication.shared, previousPolicy = NSApplication.shared.activationPolicy()
        if foreground { application.finishLaunching(); application.setActivationPolicy(.regular); application.activate() }
        defer { if foreground { application.setActivationPolicy(previousPolicy) } }
        let base = foreground ? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches") : FileManager.default.temporaryDirectory
        let root = base.resolvingSymlinksInPath().appendingPathComponent("guide-app-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { do { try FileManager.default.removeItem(at: root) } catch { XCTFail("Guide fixture cleanup failed: \(error)") } }
        let backend = AppAccountBackend(root: root)
        if firstSetup {
            backend.preview.sourceKind = "missing"; backend.preview.incomingCredential = nil
            backend.preview.defaultAccountId = nil; backend.preview.accounts = []
        }
        if recognizedHint { backend.preview.incomingHint = .init(service: "Desktop", account: "Original") }
        if importedAccounts {
            backend.preview.sourceKind = "enabled"; backend.preview.defaultAccountId = nil
            backend.preview.accounts[0].credential = nil; backend.preview.accounts[0].displayName = "First"
            backend.preview.accounts.append(.init(id: "22222222-2222-4222-8222-222222222222", displayName: "Second", upstreamBaseUrl: "https://second.example/v1", credential: nil, sourceAlias: "second"))
        }
        let store = PrivateStore(directory: root.appendingPathComponent("companion"))
        try store.save(.init(selectedConfigurationPath: backend.preview.context.configPath))
        let router = RouterController(backend: backend, store: store, browseHome: root)
        let native = AccountMetadataSecurity()
        let setup = AccountSetupController(router: router, backend: backend,
            keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Contents/MacOS/Companion"), browseHome: root)
        await router.refresh(); await setup.refresh()
        let flow = AccountSetupFlow(preview: try XCTUnwrap(setup.preview), intent: importedAccounts ? .importConfiguration : .add), actions = GuideActions()
        let host = NativeProjectHost(AccountSetupView(router: router, setup: setup, flow: flow, style: style,
            onSave: {
                actions.saves += 1
                if actions.performSave {
                    do {
                        let submission = try flow.form.prepareSave(entry: &flow.secret)
                        Task { await setup.save(submission.change, creatingCredentialFor: submission.accountID, secret: submission.secret) }
                    } catch { XCTFail("Synthetic parent could not prepare valid submission: \(error)") }
                }
            }, onFinishLater: { actions.pauses += 1 }, onClose: { actions.closes += 1 }))
        defer { native.gate?.signal(); native.defaultGate?.signal(); host.close() }
        await host.settle(); try await body(host, flow, native, backend, actions)
        XCTAssertEqual(native.creates, 0); XCTAssertEqual(backend.commits, 0)
        XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.activations, 0)
    }

    private func withSetup(_ body: (RouterController, AccountSetupController, AppAccountBackend) async throws -> Void) async throws {
        let root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches/account-app-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer {
            do { try FileManager.default.removeItem(at: root) }
            catch { XCTFail("Synthetic account app cleanup failed: \(error)") }
        }
        let backend = AppAccountBackend(root: root), store = PrivateStore(directory: root.appendingPathComponent("companion"))
        try store.save(.init(selectedConfigurationPath: backend.preview.context.configPath))
        let router = RouterController(backend: backend, store: store, browseHome: root)
        // No Keychain method is invoked: all saves here select existing synthetic references.
        let setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(), browseHome: root)
        await router.refresh(); await setup.refresh()
        try await body(router, setup, backend)
    }
    func testFlowNavigationAndPausingNeverMutateBackendOrCreateItems() async throws {
        try await withSetup { _, setup, backend in
            var source = try XCTUnwrap(setup.preview)
            source.configurationRevision = String(repeating: "a", count: 64)
            source.incomingHint = .init(service: "desktop", account: "original")
            let flow = AccountSetupFlow(preview: source, intent: .add)
            let id = flow.form.accounts[0].id
            flow.form.accounts[0].displayName = "Work"; flow.form.accounts[0].upstreamBaseUrl = "https://work.example/api"
            try flow.next(); flow.selectKeyMethod(.savedItem, for: id)
            flow.form.accounts[0].credential = .init(keychainPath: "/synthetic/items.keychain-db", service: "Work", account: "Work")
            try flow.next(); flow.back(); try flow.next()
            _ = try flow.makeDraft(id: UUID()); flow.clearSecret()
            XCTAssertEqual(backend.commits, 0); XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.activations, 0)
            XCTAssertFalse(FileManager.default.fileExists(atPath: backend.preview.context.configPath))
        }
    }
    func testAddingThroughFormPreservesDefaultAndBindingsWithoutActivation() async throws {
        try await withSetup { router, setup, backend in
            var form = AccountSetupForm(preview: try XCTUnwrap(setup.preview), intent: .add)
            form.accounts[0].displayName = "Work"; form.accounts[0].upstreamBaseUrl = "https://work.example/api"
            form.accounts[0].credential = .init(keychainPath: "/synthetic/items.keychain-db", service: "Work", account: "Work")
            var entry = AccountSecretEntry(); entry.value = "SYNTHETIC_UNUSED"
            let submission = try form.prepareSave(entry: &entry)
            XCTAssertEqual(entry.value, ""); XCTAssertNil(submission.secret)
            let bindings = backend.preview.routeAccounts
            await setup.save(submission.change, creatingCredentialFor: submission.accountID, secret: submission.secret)
            XCTAssertEqual(setup.state, .saved)
            XCTAssertEqual(setup.preview?.defaultAccountId, "11111111-1111-4111-8111-111111111111")
            XCTAssertEqual(setup.preview?.routeAccounts, bindings)
            XCTAssertEqual(setup.preview?.accounts.map(\.displayName), ["Personal", "Work"])
            XCTAssertNil(router.ownedRouter); XCTAssertEqual(backend.starts, 0); XCTAssertEqual(backend.activations, 0)
            XCTAssertEqual(router.desktopConfirmation, .unknown)
            XCTAssertTrue(AccountSetupPresentation(state: setup.state, routerCanSave: router.canBeginAccountSetup, createdItem: false).guidance.contains("still need to be checked"))
        }
    }
    func testOpeningFormWhileRunningIsReadOnlyAndSaveExplainsStop() async throws {
        try await withSetup { router, setup, backend in
            await router.start()
            let saved = backend.preview
            await setup.refresh()
            XCTAssertEqual(setup.state, .ready)
            let presentation = AccountSetupPresentation(state: setup.state, routerCanSave: router.canBeginAccountSetup, createdItem: false)
            XCTAssertFalse(presentation.canSave); XCTAssertTrue(presentation.guidance.contains("Stop"))
            XCTAssertEqual(backend.preview, saved); XCTAssertEqual(backend.commits, 0); XCTAssertEqual(backend.starts, 1)
            XCTAssertEqual(backend.activations, 0)
            let delegate = RouterAppDelegate(controller: router, accountSetup: setup)
            XCTAssertTrue(delegate.windowShouldClose(NSWindow()), "Read-only browsing preserves ordinary Controls close")
            XCTAssertFalse(delegate.applicationShouldTerminateAfterLastWindowClosed(NSApplication.shared))
        }
    }
    func testSavingKeepsControlsAndSheetAvailableUntilOutcome() async throws {
        try await withSetup { router, setup, backend in
            var policies: [NSApplication.ActivationPolicy] = []
            let delegate = RouterAppDelegate(controller: router, accountSetup: setup,
                setActivationPolicy: { policies.append($0); return true })
            defer {
                delegate.controlsWindow?.close()
                delegate.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification))
            }
            delegate.openControls()
            let window = try XCTUnwrap(delegate.controlsWindow)
            await router.refreshAndWait()
            backend.holdCommit = true
            var form = AccountSetupForm(preview: try XCTUnwrap(setup.preview), intent: .setDefault)
            form.defaultSelection = "11111111-1111-4111-8111-111111111111"
            let change = try form.change()
            let saving = Task { await setup.save(change) }
            await backend.waitForCommit()
            XCTAssertEqual(setup.state, .saving); XCTAssertFalse(setup.canDismiss)
            XCTAssertFalse(delegate.windowShouldClose(window))
            window.performClose(nil)
            XCTAssertTrue(window.isVisible)
            XCTAssertEqual(policies, [.regular])
            XCTAssertFalse(AccountSetupPresentation(state: setup.state, routerCanSave: router.canBeginAccountSetup, createdItem: false).canSave)
            XCTAssertEqual(QuitGuidance.current(for: router).destination, .status)
            backend.releaseCommit(); await saving.value
            XCTAssertEqual(setup.state, .saved); XCTAssertTrue(setup.canDismiss)
            XCTAssertTrue(delegate.windowShouldClose(window))
            window.performClose(nil)
            XCTAssertFalse(window.isVisible)
            XCTAssertEqual(policies, [.regular, .accessory])
            XCTAssertEqual(setup.preview?.defaultAccountId, "11111111-1111-4111-8111-111111111111"); XCTAssertTrue(router.canStart)
            XCTAssertEqual(backend.activations, 0); XCTAssertEqual(backend.starts, 0)
        }
    }
}

@MainActor private final class AppAccountBackend: CompanionBackend, AccountSetupBackend {
    var onChildExit: ((UUID, Int32) -> Void)?
    var mutationRequiresReconciliation = false
    var setupHelperIsRunning = false
    var uncertainSetupOperationID: String?
    var preview: SetupPreview
    var snapshot: Inspection
    var starts = 0, activations = 0, commits = 0
    var holdCommit = false
    private var commitWaiter: CheckedContinuation<Void, Never>?
    private var commitStarted: CheckedContinuation<Void, Never>?
    private var isCommitting = false
    init(root: URL) {
        let context = ActivationContext(configPath: root.appendingPathComponent("config.json").path, codexHome: root.appendingPathComponent("codex").path, providerId: "synthetic", listenPort: 43123)
        let account = SetupPreview.Account(id: "11111111-1111-4111-8111-111111111111", displayName: "Personal", upstreamBaseUrl: "https://personal.example/api", credential: .init(keychainPath: "/synthetic/items.keychain-db", service: "Personal", account: "Personal"), sourceAlias: nil)
        preview = .init(context: context, configurationRevision: String(repeating: "a", count: 64), setupState: "ready", sourceKind: "accounts", accounts: [account], routeAccounts: ["saved": account.id, "legacy": nil], incomingCredential: .init(keychainPath: "/synthetic/items.keychain-db", service: "Incoming", account: "Desktop"), defaultAccountId: account.id, incomingHint: nil, originalDirect: account)
        snapshot = .init(configuration: .init(state: "valid", path: context.configPath, mode: "accounts", setupState: "ready", defaultAccount: .init(id: account.id, displayName: account.displayName)), context: context, revision: "operational-revision", provider: .init(state: "direct", recoveryRequired: false, proxyReady: false, recordPhase: "none"), catalog: .init(state: "ready", entries: [.init(id: "saved-id", name: "Saved", routeAlias: "saved", routeState: "mapped"), .init(id: "missing-id", name: "", routeAlias: "legacy", routeState: "catalog_missing")]))
    }
    func inspect(configPath: URL?, browseHome: URL) async throws -> Inspection { snapshot }
    func previewSetup(configPath: URL, browseHome: URL) async throws -> SetupPreview { preview }
    func commitSetup(_ change: SetupChange, context: ActivationContext, revision: String, operationID: String) async throws -> SetupCommitResult {
        commits += 1; isCommitting = true; commitStarted?.resume(); commitStarted = nil
        if holdCommit { await withCheckedContinuation { commitWaiter = $0 } }
        guard context == preview.context, revision == preview.configurationRevision else { throw CompanionError.protocolFailure }
        switch change {
        case let .addAccount(account, incoming, id):
            preview.accounts.append(.init(id: account.id, displayName: account.displayName, upstreamBaseUrl: account.upstreamBaseUrl, credential: account.credential, sourceAlias: nil))
            if let incoming { preview.incomingCredential = incoming }; if let id { preview.defaultAccountId = id }
        case let .setDefault(id, incoming):
            preview.defaultAccountId = id; if let incoming { preview.incomingCredential = incoming }
        default: throw CompanionError.protocolFailure
        }
        preview.configurationRevision = String(repeating: "c", count: 64); preview.setupState = preview.defaultAccountId == nil ? "required" : "ready"
        snapshot.configuration.setupState = preview.setupState
        snapshot.configuration.defaultAccount = preview.accounts.first(where: { $0.id == preview.defaultAccountId }).map { .init(id: $0.id, displayName: $0.displayName) }
        return .init(context: context, operationId: operationID, setupState: preview.setupState, configurationRevision: preview.configurationRevision, checkpointPath: nil, changed: true)
    }
    func waitForCommit() async { if !isCommitting { await withCheckedContinuation { commitStarted = $0 } } }
    func releaseCommit() { commitWaiter?.resume(); commitWaiter = nil }
    func probeSetupPort(_ context: ActivationContext) async -> StopOutcome.PortState { .empty }
    func finishSetupReconciliation(operationID: String) throws { throw CompanionError.mutationUncertain }
    func validateNode(_ path: URL) async throws -> URL { path }
    func setNodeExecutable(_ validatedPath: URL) {}
    func start(configPath: URL) async throws -> OwnedRouter { starts += 1; snapshot.provider.proxyReady = true; return .init(process: AppAccountProcess(), context: preview.context) }
    func control(action: ControlAction, configPath: URL, expectedContext: ActivationContext) async throws -> ControlResult { activations += 1; throw CompanionError.commandFailed }
    func readRoutingMode(_ child: OwnedRouter) async throws -> ProjectRoutingMode { .off }
    func setRoutingMode(_ mode: ProjectRoutingMode, for child: OwnedRouter) async throws -> ProjectRoutingMode { mode }
    func stop(_ child: OwnedRouter) async throws -> StopOutcome { throw CompanionError.unownedChild }
}
private final class AppAccountProcess: Process, @unchecked Sendable {
    override var isRunning: Bool { true }
}

// Only the native metadata boundary is faked; production store/controller/view behavior runs unchanged.
private final class AccountMetadataSecurity: KeychainSecurity {
    var rows: [[String: Any]] = [], failure: KeychainError?, gate: DispatchSemaphore?, entered: (() -> Void)?
    var lastQuery: [String: Any]?, creates = 0, queries = 0
    var lastPath: String?, defaultFailure: KeychainError?
    var defaultPath = "/synthetic/items.keychain-db"
    var defaultGate: DispatchSemaphore?, defaultEntered: (() -> Void)?, defaultDiscoveries = 0
    func searchListPaths() throws -> [String] { ["/synthetic/items.keychain-db"] }
    func defaultKeychainPath() throws -> String {
        defaultDiscoveries += 1
        let held = defaultGate, error = defaultFailure
        defaultEntered?()
        if let held, held.wait(timeout: .now() + 10) != .success { throw KeychainError.nativeStatus(errSecUserCanceled) }
        if let error { throw error }
        return defaultPath
    }
    func metadata(keychainPath: String, query: [String: Any]) throws -> [[String: Any]] {
        lastQuery = query; lastPath = keychainPath; queries += 1
        let result = rows, error = failure, held = gate
        entered?()
        if let held, held.wait(timeout: .now() + 10) != .success { throw KeychainError.nativeStatus(errSecUserCanceled) }
        if let error { throw error }
        return result
    }
    func create(reference: CredentialReference, secret: UnsafeRawBufferPointer, trustedApplicationPaths: [String]) throws {
        creates += 1
        throw KeychainError.unsupported
    }
}

@MainActor private final class GuideActions { var saves = 0, pauses = 0, closes = 0; var performSave = false }
