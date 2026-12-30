import AppKit
import CoreGraphics
@preconcurrency import ApplicationServices
import SwiftUI
import XCTest

/// Native copying necessarily uses the general pasteboard; restore its data without logging it.
@MainActor final class NativeClipboard {
    private let saved: [[NSPasteboard.PasteboardType: Data]]
    private let menu = NSApp.mainMenu

    init() {
        saved = (NSPasteboard.general.pasteboardItems ?? []).map { item in
            Dictionary(uniqueKeysWithValues: item.types.compactMap { type in item.data(forType: type).map { (type, $0) } })
        }
        // SwiftUI installs these standard commands for the real MenuBarExtra scene; XCTest does not.
        let root = NSMenu()
        let edit = NSMenuItem(title: "Edit", action: nil, keyEquivalent: "")
        edit.submenu = NSMenu(title: "Edit")
        for (title, action, key) in [("Cut", "cut:", "x"), ("Copy", "copy:", "c"), ("Paste", "paste:", "v"), ("Select All", "selectAll:", "a")] {
            edit.submenu?.addItem(withTitle: title, action: NSSelectorFromString(action), keyEquivalent: key)
        }
        root.addItem(edit)
        NSApp.mainMenu = root
    }

    func restore() {
        NSPasteboard.general.clearContents()
        let items = saved.map { values in
            let item = NSPasteboardItem()
            for (type, data) in values { XCTAssertTrue(item.setData(data, forType: type)) }
            return item
        }
        if !items.isEmpty { XCTAssertTrue(NSPasteboard.general.writeObjects(items)) }
        NSApp.mainMenu = menu
    }
}

@MainActor extension NativeProjectHost {
    func selectExistingFile(_ file: URL, in panel: NSOpenPanel, beforeAccept: (() async -> Void)? = nil) async throws {
        guard AXIsProcessTrusted() else { throw XCTSkip("Native Open acceptance requires Accessibility access") }
        // An inactive XCTest app can expose an empty AXWindows list even while its panel is visible.
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        await settle()
        func value(_ node: AXUIElement, _ key: String) -> CFTypeRef? {
            var result: CFTypeRef?
            return AXUIElementCopyAttributeValue(node, key as CFString, &result) == .success ? result : nil
        }
        func nodes(_ root: AXUIElement) -> [AXUIElement] {
            var result: [AXUIElement] = [], seen = Set<CFHashCode>()
            func walk(_ node: AXUIElement) {
                guard result.count < 3000, seen.insert(CFHash(node)).inserted else { return }
                result.append(node)
                for key in [kAXWindowsAttribute, kAXChildrenAttribute, "AXSheets"] {
                    for child in value(node, key) as? [AXUIElement] ?? [] { walk(child) }
                }
            }
            walk(root); return result
        }
        let app = AXUIElementCreateApplication(getpid())
        var selected = false
        for _ in 0..<60 {
            await settle()
            let tree = nodes(app)
            if let item = tree.first(where: { node in
                if let url = value(node, kAXURLAttribute) as? URL, url.path == file.path { return true }
                return [kAXTitleAttribute, kAXValueAttribute, kAXDescriptionAttribute].contains { value(node, $0) as? String == file.lastPathComponent }
            }) {
                var current: AXUIElement? = item
                for _ in 0..<5 {
                    guard let node = current else { break }
                    var writable = DarwinBoolean(false)
                    if AXUIElementIsAttributeSettable(node, kAXSelectedAttribute as CFString, &writable) == .success, writable.boolValue,
                       AXUIElementSetAttributeValue(node, kAXSelectedAttribute as CFString, kCFBooleanTrue) == .success {
                        selected = true; break
                    }
                    var actions: CFArray?
                    if AXUIElementCopyActionNames(node, &actions) == .success,
                       (actions as? [String] ?? []).contains(kAXPressAction),
                       AXUIElementPerformAction(node, kAXPressAction as CFString) == .success { selected = true; break }
                    current = value(node, kAXParentAttribute).map { unsafeBitCast($0, to: AXUIElement.self) }
                }
            }
            if selected { break }
        }
        XCTAssertTrue(selected, "Could not select the owned file in the native Open panel (directory: \(panel.directoryURL?.path ?? "nil"), expected: \(file.path), exists: \(FileManager.default.fileExists(atPath: file.path)))")
        guard selected else { throw NativeSelectionError.unavailable }
        await beforeAccept?()
        await settle()
        let open = try XCTUnwrap(nodes(app).first { value($0, kAXIdentifierAttribute) as? String == "OKButton" && value($0, kAXEnabledAttribute) as? Bool == true }, "Missing enabled native Open button")
        let accepted = await withCheckedContinuation { continuation in
            DispatchQueue.global().async { continuation.resume(returning: AXUIElementPerformAction(open, kAXPressAction as CFString)) }
        }
        XCTAssertEqual(accepted, .success)
        for _ in 0..<30 where panel.isVisible { await settle() }
        XCTAssertFalse(panel.isVisible); XCTAssertEqual(panel.url?.path, file.path)
        await settle()
    }

    func confirmDestination(_ destination: URL) async throws {
        guard AXIsProcessTrusted() else { throw XCTSkip("Native Save acceptance requires Accessibility access") }
        var lastReadError: String?
        func value(_ node: AXUIElement, _ attribute: String) -> CFTypeRef? {
            var output: CFTypeRef?
            let status = AXUIElementCopyAttributeValue(node, attribute as CFString, &output)
            switch status {
            case .success: return output
            case .attributeUnsupported, .noValue: return nil
            default:
                lastReadError = "\(attribute): AX error \(status.rawValue)"
                return nil
            }
        }
        func find(_ identifier: String, in root: AXUIElement) -> AXUIElement? {
            var seen: Set<CFHashCode> = []
            func walk(_ node: AXUIElement) -> AXUIElement? {
                guard seen.count < 1000, seen.insert(CFHash(node)).inserted else { return nil }
                if value(node, kAXIdentifierAttribute) as? String == identifier { return node }
                for key in [kAXWindowsAttribute, kAXChildrenAttribute, "AXSheets"] {
                    for child in value(node, key) as? [AXUIElement] ?? [] {
                        if let found = walk(child) { return found }
                    }
                }
                return nil
            }
            return walk(root)
        }
        let application = AXUIElementCreateApplication(getpid())
        var panel: AXUIElement?
        for _ in 0..<60 {
            if let found = find("save-panel", in: application), find("OKButton", in: found) != nil {
                panel = found; break
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        let locked = (CGSessionCopyCurrentDictionary() as? [String: Any])?["CGSSessionScreenIsLocked"] as? Bool == true
        let dialog = try XCTUnwrap(panel, "Missing native Save panel; \(lastReadError ?? "no accessibility read errors"); sessionLocked=\(locked). Native acceptance requires an unlocked session.")
        let name = try XCTUnwrap(find("saveAsNameTextField", in: dialog), lastReadError ?? "Missing filename field")
        let save = try XCTUnwrap(find("OKButton", in: dialog), lastReadError ?? "Missing Save button")
        XCTAssertEqual(AXUIElementSetAttributeValue(name, kAXValueAttribute as CFString, destination.lastPathComponent as CFString), .success)
        // Leave the main thread available for the native window's completion callback.
        let accepted = await withCheckedContinuation { continuation in
            DispatchQueue.global().async { continuation.resume(returning: AXUIElementPerformAction(save, kAXPressAction as CFString)) }
        }
        XCTAssertEqual(accepted, .success)
    }

    func dialog(containing text: String) async throws -> NSWindow {
        for _ in 0..<30 {
            if let dialog = NSApp.windows.first(where: { candidate in
                candidate !== window && candidate.isVisible && elements(in: candidate).contains {
                    $0.accessibilityValue() as? String == text || $0.accessibilityLabel() == text
                }
            }) { return dialog }
            await settle()
        }
        return try XCTUnwrap(nil as NSWindow?, "Missing native dialog")
    }

    func pressKey(_ characters: String, keyCode: UInt16, in target: NSWindow, modifiers: NSEvent.ModifierFlags = []) throws {
        let event = try XCTUnwrap(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: modifiers,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: target.windowNumber,
            context: nil, characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode))
        if !target.performKeyEquivalent(with: event) { target.sendEvent(event) }
    }

    /// Native buttons may track Space until key-up; queue its release before entering that loop.
    func pressAndReleaseKey(_ characters: String, keyCode: UInt16, in target: NSWindow) throws {
        let timestamp = ProcessInfo.processInfo.systemUptime
        let down = try XCTUnwrap(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: timestamp, windowNumber: target.windowNumber, context: nil,
            characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode))
        let up = try XCTUnwrap(NSEvent.keyEvent(with: .keyUp, location: .zero, modifierFlags: [],
            timestamp: timestamp + 0.01, windowNumber: target.windowNumber, context: nil,
            characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode))
        NSApp.postEvent(up, atStart: true)
        target.sendEvent(down)
        if let release = NSApp.nextEvent(matching: .keyUp, until: Date(), inMode: .default, dequeue: true) {
            target.sendEvent(release)
        }
    }

    func snapshot(_ name: String, in target: NSWindow) throws {
        let view = try XCTUnwrap(target.contentView)
        let bitmap = try XCTUnwrap(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let data = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
        let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent(".build/text-selection-qa")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: directory.appendingPathComponent("\(name).png"))
    }

    func selectText(_ text: String, range: NSRange, in target: NSWindow? = nil) throws {
        let target = target ?? window
        target.makeKeyAndOrderFront(nil)
        let element = try XCTUnwrap(elements(in: target).first {
            $0.accessibilityValue() as? String == text || $0.accessibilityLabel() == text
        }, "Missing displayed text: \(text)")
        if let field = (element.object as? NSCell)?.controlView as? NSTextField ?? element.object as? NSTextField {
            XCTAssertTrue(field.isSelectable, "Displayed text must be selectable: \(text)")
            XCTAssertFalse(field.isEditable, "Informational text must stay read-only")
            XCTAssertTrue(target.makeFirstResponder(field))
            field.selectText(nil)
            let editor = try XCTUnwrap(field.currentEditor() as? NSTextView)
            editor.setSelectedRange(range)
        } else {
            _ = target.makeFirstResponder(target.contentView)
            element.setAccessibilityFocused(true)
            let setter = NSSelectorFromString("setAccessibilitySelectedTextRange:")
            guard element.object.responds(to: setter), let method = element.object.method(for: setter) else {
                XCTFail("Displayed text has no native selection: \(text)")
                throw NativeSelectionError.unavailable
            }
            let set = unsafeBitCast(method, to: (@convention(c) (AnyObject, Selector, NSRange) -> Void).self)
            set(element.object, setter, range)
        }
    }

    func copySelection(in target: NSWindow? = nil) throws -> String {
        let target = target ?? window
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString("COPY_DID_NOT_RUN", forType: .string)
        let event = try XCTUnwrap(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: .command,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: target.windowNumber,
            context: nil, characters: "c", charactersIgnoringModifiers: "c", isARepeat: false, keyCode: 8))
        // Keep native menu validation and responder copying, without requiring OS foreground ownership.
        let edit = try XCTUnwrap(NSApp.mainMenu?.items.first?.submenu)
        let copy = try XCTUnwrap(edit.items.first { $0.action == NSSelectorFromString("copy:") })
        copy.target = target.firstResponder
        _ = edit.performKeyEquivalent(with: event)
        return try XCTUnwrap(NSPasteboard.general.string(forType: .string))
    }
}

private enum NativeSelectionError: Error { case unavailable }

@MainActor final class NativeTextSelectionTests: XCTestCase {
    func testCopyFixtureUsesTheRenderedUnicodeSelection() async throws {
        let host = NativeProjectHost(Text("café 🧭\nstatus — ready").textSelection(.enabled).padding())
        let clipboard = NativeClipboard()
        defer { clipboard.restore(); host.close() }
        await host.settle()
        try host.selectText("café 🧭\nstatus — ready", range: NSRange(location: 5, length: 2))
        XCTAssertEqual(try host.copySelection(), "🧭")
    }
}

/// A locked console cannot supply native foreground input or remote file-panel actions.
@MainActor func requireUnlockedNativeSession() throws {
    let session = CGSessionCopyCurrentDictionary() as? [String: Any]
    try XCTSkipIf(session?["CGSSessionScreenIsLocked"] as? Bool == true,
        "Requires an unlocked macOS session; native interaction acceptance remains pending.")
}
