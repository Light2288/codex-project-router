import XCTest
import AppKit
import SwiftUI
@testable import CodexProjectRouter

@MainActor final class FeedbackTextSelectionTests: XCTestCase {
    private func withFixture(_ body: (NativeProjectHost, FeedbackState) async throws -> Void) async throws {
        let state = FeedbackState()
        let host = NativeProjectHost(FeedbackFixture(state: state))
        defer { host.close() }
        await host.settle()
        XCTAssertTrue(host.window.makeFirstResponder(try field("feedback-other", in: host)))
        state.showsFeedback = true
        await host.settle()
        try await body(host, state)
    }

    private func field(_ id: String = "feedback-under-test", in host: NativeProjectHost) throws -> NSTextField {
        let item = try XCTUnwrap(host.find(id))
        return try XCTUnwrap(item.object as? NSTextField ?? (item.object as? NSCell)?.controlView as? NSTextField)
    }

    private func assertFocusedWithoutSelection(_ host: NativeProjectHost, state: FeedbackState,
                                               expectedCallbacks: Int) throws {
        let field = try field(in: host)
        let editor = try XCTUnwrap(field.currentEditor() as? NSTextView,
            "callbacks=\(state.focusCount), fieldIsResponder=\(host.window.firstResponder === field), responder=\(String(describing: host.window.firstResponder))")
        XCTAssertTrue(host.window.firstResponder === editor)
        XCTAssertEqual(editor.selectedRange().length, 0)
        XCTAssertTrue(field.isSelectable)
        XCTAssertFalse(field.isEditable)
        XCTAssertTrue(editor.isSelectable)
        XCTAssertFalse(editor.isEditable)
        XCTAssertEqual(field.accessibilityIdentifier(), "feedback-under-test")
        XCTAssertEqual(field.stringValue, state.message)
        XCTAssertEqual(state.focusCount, expectedCallbacks)
    }

    func testInitialFeedbackDoesNotTakeFocusOrSelectText() async throws {
        try await withFixture { host, state in
            let other = try self.field("feedback-other", in: host)
            XCTAssertTrue(host.window.firstResponder === other.currentEditor())
            XCTAssertNil(try self.field(in: host).currentEditor())
            XCTAssertEqual(state.focusCount, 0)
        }
    }

    func testNewFeedbackRetainsNativeFocusWithoutSelectingText() async throws {
        try await withFixture { host, state in
            for (index, emphasized) in [false, true].enumerated() {
                state.emphasized = emphasized
                state.revision += 1
                await host.settle()
                try self.assertFocusedWithoutSelection(host, state: state, expectedCallbacks: index + 1)
            }
        }
    }

    func testManualUnicodeSelectionAndCopySurviveOrdinaryRedraw() async throws {
        try await withFixture { host, state in
            let clipboard = NativeClipboard()
            defer { clipboard.restore() }
            state.message = "café 🧭\nstatus — ready"
            state.revision = 1
            await host.settle()
            let range = NSRange(location: 5, length: 2)
            try host.selectText(state.message, range: range)
            XCTAssertEqual(try host.copySelection(), "🧭")
            state.emphasized = true
            await host.settle()
            let editor = try XCTUnwrap(try self.field(in: host).currentEditor() as? NSTextView)
            XCTAssertTrue(host.window.firstResponder === editor)
            XCTAssertEqual(editor.selectedRange(), range)
            XCTAssertEqual(try host.copySelection(), "🧭")
            XCTAssertEqual(state.focusCount, 1)
            try host.selectText(state.message, range: NSRange(location: 0, length: state.message.utf16.count))
            XCTAssertEqual(try host.copySelection(), state.message)
        }
    }

    func testRepeatedAndReplacementFeedbackFocusOnceWithoutSelection() async throws {
        try await withFixture { host, state in
            state.revision = 1
            await host.settle()
            try self.assertFocusedWithoutSelection(host, state: state, expectedCallbacks: 1)
            try host.selectText(state.message, range: NSRange(location: 0, length: 4))
            state.revision = 2
            await host.settle()
            try self.assertFocusedWithoutSelection(host, state: state, expectedCallbacks: 2)
            let other = try self.field("feedback-other", in: host)
            XCTAssertTrue(host.window.makeFirstResponder(other))
            let responder = host.window.firstResponder
            state.emphasized = true
            await host.settle()
            XCTAssertTrue(host.window.firstResponder === responder)
            XCTAssertNil(try self.field(in: host).currentEditor())
            XCTAssertEqual(state.focusCount, 2)
            state.message = "A replacement result — ready"
            state.revision = 3
            await host.settle()
            try self.assertFocusedWithoutSelection(host, state: state, expectedCallbacks: 3)
            await host.settle()
            XCTAssertEqual(state.focusCount, 3)
        }
    }
}

@MainActor private final class FeedbackState: ObservableObject {
    @Published var message = "Synthetic feedback result"
    @Published var revision = 0
    @Published var emphasized = false
    @Published var showsFeedback = false
    var focusCount = 0
}

@MainActor private struct FeedbackFixture: View {
    @ObservedObject var state: FeedbackState
    var body: some View {
        VStack {
            TextField("Other field", text: .constant("Other"))
                .accessibilityIdentifier("feedback-other")
            if state.showsFeedback {
                SetupFeedbackText(message: state.message, identifier: "feedback-under-test", revision: state.revision,
                                  emphasized: state.emphasized, onFocus: { state.focusCount += 1 })
            }
        }.padding()
    }
}
