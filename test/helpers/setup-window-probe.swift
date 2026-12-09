import AppKit
import ApplicationServices

func fail(_ marker: String) -> Never { fputs(marker + "\n", stderr); exit(1) }
guard CommandLine.arguments.count == 3, let pid = Int32(CommandLine.arguments[1]), pid > 0,
      AXIsProcessTrusted() else { fail("setup-window-invalid-client") }
let app = AXUIElementCreateApplication(pid)
var accessibilityEnableStatus: [Int32] = []
var lastReadStatus: Int32 = 0
func enableAccessibility() {
    accessibilityEnableStatus = ["AXManualAccessibility", "AXEnhancedUserInterface"].map {
        AXUIElementSetAttributeValue(app, $0 as CFString, kCFBooleanTrue).rawValue
    }
}
enableAccessibility()
func value(_ node: AXUIElement, _ attribute: String) -> CFTypeRef? {
    var output: CFTypeRef?
    let status = AXUIElementCopyAttributeValue(node, attribute as CFString, &output)
    guard status == .success else { lastReadStatus = status.rawValue; return nil }
    return output
}
func nodes() -> [AXUIElement] {
    var seen: [AXUIElement] = []
    func walk(_ node: AXUIElement) {
        guard seen.count < 2000, !seen.contains(where: { CFEqual($0, node) }) else { return }
        seen.append(node)
        for key in [kAXWindowsAttribute, kAXChildrenAttribute, "AXSheets"] {
            for child in value(node, key) as? [AXUIElement] ?? [] { walk(child) }
        }
    }
    for window in value(app, kAXWindowsAttribute) as? [AXUIElement] ?? [] { walk(window) }
    return seen
}
func named(_ text: String) -> AXUIElement? {
    nodes().first { node in [kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute].contains { value(node, $0) as? String == text } }
}
func identified(_ identifier: String) -> AXUIElement? {
    nodes().first { value($0, kAXIdentifierAttribute) as? String == identifier }
}
func press(_ identifier: String) {
    let control = waitFor("setup-control-missing-" + identifier) { identified(identifier) }
    guard value(control, kAXEnabledAttribute) as? Bool == true,
          AXUIElementPerformAction(control, kAXPressAction as CFString) == .success else { fail("setup-control-action-failed-" + identifier) }
}
func waitFor(_ marker: String, _ lookup: () -> AXUIElement?) -> AXUIElement {
    let deadline = Date().addingTimeInterval(3)
    repeat {
        if let found = lookup() { return found }
        RunLoop.current.run(until: min(deadline, Date().addingTimeInterval(0.05)))
    } while Date() < deadline
    let locked = (CGSessionCopyCurrentDictionary() as? [String: Any])?["CGSSessionScreenIsLocked"] as? Bool == true
    fputs("setup-native-session-locked-\(locked)\n", stderr)
    fputs("setup-native-AX-enable-\(accessibilityEnableStatus)-read-\(lastReadStatus)-voiceover-\(NSWorkspace.shared.isVoiceOverEnabled)\n", stderr)
    for node in nodes().prefix(80) {
        let fields = [kAXRoleAttribute, kAXIdentifierAttribute, kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute].compactMap { key -> String? in
            guard let text = value(node, key) as? String, !text.isEmpty else { return nil }
            return key + "=" + String(text.prefix(220))
        }
        if !fields.isEmpty { fputs(fields.joined(separator: " | ") + "\n", stderr) }
    }
    fail(marker)
}
switch CommandLine.arguments[2] {
case "welcome":
    _ = waitFor("setup-welcome-missing") { identified("entry-welcome") }
    _ = waitFor("setup-create-missing") { identified("entry-create") }
    guard identified("entry-browse") == nil else { fail("setup-welcome-unexpected-browse") }
    _ = waitFor("setup-welcome-purpose-missing") { named("Choose a different API connection for each Codex project.") }
    print("setup-native-clean-welcome-pass")
case "ready":
    _ = waitFor("setup-everyday-default-missing") { named("Default connection: Synthetic default") }
    _ = waitFor("setup-everyday-stopped-missing") { named("Router not running") }
    let start = waitFor("setup-everyday-start-missing") { identified("overview-start") }
    guard value(start, kAXEnabledAttribute) as? Bool == true else { fail("setup-everyday-start-disabled") }
    press("companion-setup")
    _ = waitFor("setup-add-missing") { identified("setup-add-connection") }
    _ = waitFor("setup-default-choice-missing") { identified("setup-choose-default") }
    press("companion-overview")
    _ = waitFor("setup-return-start-missing") { identified("overview-start") }
    print("setup-native-ready-controls-pass")
case "missing":
    _ = waitFor("setup-missing-guidance-missing") { identified("entry-missing") }
    _ = waitFor("setup-missing-title-missing") { named("Saved setup not found") }
    _ = waitFor("setup-missing-open-missing") { identified("entry-open") }
    press("entry-recheck")
    _ = waitFor("setup-missing-after-recheck") { identified("entry-missing") }
    guard identified("overview-start") == nil else { fail("setup-missing-must-not-offer-start") }
    print("setup-native-remembered-missing-pass")
default: fail("setup-window-invalid-mode")
}
