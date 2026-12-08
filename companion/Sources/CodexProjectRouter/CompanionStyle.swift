import SwiftUI
import AppKit

/// Branding supports orientation; system colours and controls retain status authority.
enum CompanionStyle {
    static let secondaryText = Color(nsColor: .labelColor).opacity(0.8)
    static let contentPadding: CGFloat = 24
    static let sectionSpacing: CGFloat = 20
}

struct CompanionTaskHeader: View {
    let title: String
    var detail: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Capsule().fill(Color.teal).frame(width: 28, height: 4).accessibilityHidden(true)
            Text(title).font(.largeTitle.weight(.semibold)).textSelection(.enabled)
                .accessibilityAddTraits(.isHeader)
            if let detail {
                Text(detail).font(.body).foregroundStyle(CompanionStyle.secondaryText)
                    .textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CompanionNotice: View {
    enum Kind { case information, success, warning, error }
    let title: String
    var detail: String? = nil
    var kind: Kind = .information
    private var symbol: String {
        switch kind {
        case .information: return "info.circle"
        case .success: return "checkmark.circle"
        case .warning: return "exclamationmark.triangle"
        case .error: return "exclamationmark.octagon"
        }
    }
    private var colour: Color {
        switch kind {
        case .information: return .secondary
        case .success: return .primary
        case .warning, .error: return .primary
        }
    }
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol).font(.title3).foregroundStyle(colour).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(title).fontWeight(.semibold)
                if let detail { Text(detail).foregroundStyle(CompanionStyle.secondaryText) }
            }.textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.primary.opacity(0.16)))
    }
}

enum CompanionDestination: String, CaseIterable, Identifiable {
    case overview, projects, setup, recovery
    var id: String { rawValue }
    var title: String {
        switch self { case .overview: return "Overview"; case .projects: return "Projects"; case .setup: return "Setup"; case .recovery: return "Recovery" }
    }
    var symbol: String {
        switch self { case .overview: return "house"; case .projects: return "folder"; case .setup: return "slider.horizontal.3"; case .recovery: return "arrow.uturn.backward.circle" }
    }
}

/// Shared native choices keep keyboard and accessibility behaviour consistent.
struct CompanionRadioChoice: NSViewRepresentable {
    let title: String
    let selected: Bool
    var identifier: String? = nil
    let onChoose: () -> Void
    func makeCoordinator() -> Coordinator { Coordinator(onChoose: onChoose) }
    func makeNSView(context: Context) -> NSButton {
        let button = NSButton(radioButtonWithTitle: title, target: context.coordinator, action: #selector(Coordinator.choose))
        button.setAccessibilityIdentifier(identifier)
        button.cell?.setAccessibilityIdentifier(identifier)
        button.cell?.wraps = true
        button.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        button.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return button
    }
    func updateNSView(_ button: NSButton, context: Context) {
        button.title = title; button.state = selected ? .on : .off
        button.setAccessibilityIdentifier(identifier)
        button.cell?.setAccessibilityIdentifier(identifier)
        context.coordinator.onChoose = onChoose
    }
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSButton, context: Context) -> CGSize? {
        let width = proposal.width ?? nsView.intrinsicContentSize.width
        let size = nsView.cell?.cellSize(forBounds: NSRect(x: 0, y: 0, width: width, height: 10000)) ?? nsView.intrinsicContentSize
        return CGSize(width: width, height: max(20, size.height))
    }
    final class Coordinator: NSObject {
        var onChoose: () -> Void
        init(onChoose: @escaping () -> Void) { self.onChoose = onChoose }
        @objc func choose() { onChoose() }
    }
}
