import AppKit
import ApplicationServices

func fail(_ marker: String) -> Never { fputs(marker + "\n", stderr); exit(1) }
guard CommandLine.arguments.count == 3, let pid = Int32(CommandLine.arguments[1]), pid > 0,
      AXIsProcessTrusted() else { fail("setup-window-invalid-client") }
let app = AXUIElementCreateApplication(pid)
_ = AXUIElementSetAttributeValue(app, "AXManualAccessibility" as CFString, kCFBooleanTrue)
_ = AXUIElementSetAttributeValue(app, "AXEnhancedUserInterface" as CFString, kCFBooleanTrue)
func value(_ node: AXUIElement, _ attribute: String) -> CFTypeRef? {
    var output: CFTypeRef?
    guard AXUIElementCopyAttributeValue(node, attribute as CFString, &output) == .success else { return nil }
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
    walk(app); return seen
}
func named(_ text: String) -> AXUIElement? {
    nodes().first { node in [kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute].contains { value(node, $0) as? String == text } }
}
func waitFor(_ marker: String, _ lookup: () -> AXUIElement?) -> AXUIElement {
    let deadline = Date().addingTimeInterval(3)
    repeat {
        if let found = lookup() { return found }
        RunLoop.current.run(until: min(deadline, Date().addingTimeInterval(0.05)))
    } while Date() < deadline
    let locked = (CGSessionCopyCurrentDictionary() as? [String: Any])?["CGSSessionScreenIsLocked"] as? Bool == true
    fputs("setup-native-session-locked-\(locked)\n", stderr)
    fail(marker)
}
switch CommandLine.arguments[2] {
case "welcome":
    _ = waitFor("setup-welcome-missing") { named("Welcome to Codex Project Router") }
    _ = waitFor("setup-create-missing") { named("Create a new setup") }
    _ = waitFor("setup-browse-missing") { named("Browse projects") }
    print("setup-native-clean-welcome-pass")
case "ready":
    _ = waitFor("setup-everyday-default-missing") { named("Default account: Synthetic default") }
    _ = waitFor("setup-everyday-stopped-missing") { named("Router: Stopped") }
    let start = waitFor("setup-everyday-start-missing") { named("Start router (routing Off)") }
    guard value(start, kAXEnabledAttribute) as? Bool == true else { fail("setup-everyday-start-disabled") }
    _ = waitFor("setup-everyday-add-missing") { named("Add account…") }
    print("setup-native-ready-controls-pass")
default: fail("setup-window-invalid-mode")
}
