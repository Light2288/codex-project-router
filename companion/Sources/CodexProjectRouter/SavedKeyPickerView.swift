import SwiftUI
import CompanionCore
import Security

/// Each instance has one destination. A completed search can never choose a key itself.
@MainActor struct SavedKeyPickerView: View {
    enum Role: Hashable { case codexConnection, account(String) }
    let setup: AccountSetupController
    let role: Role
    var title: String? = "Saved API keys"
    let onChoose: (CredentialReference) -> Void
    @State private var advanced = false
    @State private var service = ""
    @State private var account = ""
    @State private var location = ""
    @State private var generation = 0
    @State private var active = false
    @State private var busy = false
    @State private var references: [CredentialReference] = []
    @State private var scope: String?
    @State private var feedback = "Find saved keys to see the keys available in your default user Keychain."
    @State private var failed = false
    @State private var feedbackVersion = 0

    var body: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 10) {
                if let title { Text(title).font(.headline).textSelection(.enabled) }
                Text("Service and Account are Keychain item names, separate from your connection name or API address.")
                    .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                Button("Find saved keys") { findKeys() }
                    .accessibilityIdentifier("keychain-lookup").disabled(busy)
                if busy { ProgressView().controlSize(.small).accessibilityLabel("Looking for saved keys") }
                Text(scope.map { "Searching: \($0)" } ?? (location.isEmpty ? "Search location: default user Keychain" : "Search location: \(location)"))
                    .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                SetupFeedbackText(message: feedback, identifier: "keychain-feedback", revision: feedbackVersion, emphasized: failed)
                    .id("keychain-feedback")
                ForEach(Array(references.enumerated()), id: \.element) { index, reference in
                    VStack(alignment: .leading, spacing: 5) {
                        SavedKeyDetails(reference: reference)
                        Button(chooseTitle) { onChoose(reference) }
                            .accessibilityIdentifier("keychain-use-\(index)")
                    }.padding(10).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                }
                DisclosureGroup("Advanced search options", isExpanded: $advanced) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Service and Account identify an item in Keychain. They are separate from your project connection name and API address.")
                            .font(.caption).textSelection(.enabled)
                        Text("Service filter (optional)").textSelection(.enabled)
                        TextField("Any service", text: $service).accessibilityIdentifier("keychain-service-filter")
                        Text("Account filter (optional)").textSelection(.enabled)
                        TextField("Any account", text: $account).accessibilityIdentifier("keychain-account-filter")
                        Text("Other Keychain location (optional)").textSelection(.enabled)
                        TextField("Default user Keychain", text: $location).accessibilityIdentifier("keychain-path-filter")
                        Text("Use the full path to another supported user-owned Keychain file. This does not change your Mac's default Keychain or search list.")
                            .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                    }.textFieldStyle(.roundedBorder).padding(.top, 6)
                }
            }
            .onChange(of: feedbackVersion) { _, _ in
                proxy.scrollTo("keychain-feedback", anchor: .bottom)
            }
        }
        .onAppear { active = true }
        .onDisappear { active = false; generation += 1 }
        .onChange(of: role) { _, _ in invalidate() }
        .onChange(of: setup.preview?.context) { _, _ in invalidate() }
        .onChange(of: service) { _, _ in invalidate() }
        .onChange(of: account) { _, _ in invalidate() }
        .onChange(of: location) { _, _ in invalidate() }
    }
    private var chooseTitle: String {
        switch role {
        case .codexConnection: return "Use this key for Codex's connection"
        case .account: return "Use this key for this connection"
        }
    }
    private func invalidate() {
        generation += 1; busy = false; references = []; scope = nil; failed = false
        feedback = "Search options changed. Find saved keys again to use these options."
    }
    private func findKeys() {
        generation += 1
        let request = generation, requestedRole = role, context = setup.preview?.context
        let requestedService = service, requestedAccount = account, requestedLocation = location
        busy = true; references = []; scope = nil; failed = false
        feedback = "Looking for saved keys…"; feedbackVersion += 1
        Task {
            do {
                let path: String
                if requestedLocation.isEmpty { path = try await setup.defaultKeychainPath() }
                else { path = requestedLocation }
                guard active, generation == request, role == requestedRole, setup.preview?.context == context, setup.state == .ready else { return }
                scope = path
                let result = try await setup.listCredentials(service: requestedService, account: requestedAccount, keychainPath: path)
                guard active, generation == request, role == requestedRole, setup.preview?.context == context, setup.state == .ready else { return }
                scope = result.keychainPath; references = result.listing.references
                let count = references.count, omitted = result.listing.omittedItemCount
                feedback = count == 0 ? "No saved keys found here. Try another supported Keychain or, for a project connection, choose Paste an API key." : "\(count) saved \(count == 1 ? "key" : "keys") found. Choose the key you want to use."
                if omitted > 0 { feedback += "\n\(omitted) \(omitted == 1 ? "item could" : "items could") not be listed because their Service or Account could not identify a usable key." }
                busy = false; feedbackVersion += 1
            } catch {
                guard active, generation == request, role == requestedRole, setup.preview?.context == context, setup.state == .ready else { return }
                busy = false; failed = true; references = []
                feedback = Self.failureMessage(error); feedbackVersion += 1
            }
        }
    }
    static func failureMessage(_ error: Error) -> String {
        guard let keychain = error as? KeychainError else { return "Saved keys could not be checked. Try again or choose another supported Keychain in Advanced search options." }
        switch keychain {
        case .ambiguous: return "More than one item has the same saved-key identity. Resolve the duplicate in Keychain Access, or choose a different key."
        case .unsupported: return "The companion cannot use this Keychain or item. Choose a supported user-owned Keychain file in Advanced search options."
        case .nativeStatus(let status):
            if status == errSecInteractionNotAllowed || status == errSecAuthFailed || status == errSecUserCanceled {
                return "The companion could not access this Keychain. Unlock it or allow access in Keychain Access, then try again. Technical status: \(status)."
            }
            return "The Keychain search did not finish. Check access in Keychain Access or choose another supported location. Technical status: \(status)."
        case .invalidReference: return "The saved-key details are not usable. Check the full Keychain path and the Service and Account filters."
        case .invalidSecret, .discardedSecret: return "The key could not be used. Choose a saved key again."
        }
    }
}

struct SavedKeyDetails: View {
    let reference: CredentialReference
    var body: some View {
        Text("Service: \(reference.service)\nAccount: \(reference.account)\nKeychain: \(reference.keychainPath)")
            .font(.caption).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
    }
}

/// Selectable native feedback gives keyboard users and VoiceOver the same new outcome.
@MainActor struct SetupFeedbackText: NSViewRepresentable {
    let message: String
    let identifier: String
    let revision: Int
    let emphasized: Bool
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeNSView(context: Context) -> NSTextField {
        let field = NSTextField(wrappingLabelWithString: message)
        field.isSelectable = true
        field.setContentCompressionResistancePriority(.required, for: .vertical)
        field.font = .systemFont(ofSize: NSFont.systemFontSize)
        return field
    }
    func updateNSView(_ field: NSTextField, context: Context) {
        if field.stringValue != message { field.stringValue = message }
        field.textColor = .labelColor
        field.font = .systemFont(ofSize: NSFont.systemFontSize, weight: emphasized ? .semibold : .regular)
        field.setAccessibilityIdentifier(identifier)
        field.cell?.setAccessibilityIdentifier(identifier)
        let needsFocus = revision > 0 && context.coordinator.revision != revision
        context.coordinator.revision = revision
        guard needsFocus else { return }
        DispatchQueue.main.async { [weak field, weak coordinator = context.coordinator] in
            guard let field, field.stringValue == message, coordinator?.revision == revision, let window = field.window else { return }
            window.makeFirstResponder(field)
            field.selectText(nil)
            NSAccessibility.post(element: field, notification: .announcementRequested,
                userInfo: [.announcement: message, .priority: NSAccessibilityPriorityLevel.high.rawValue])
        }
    }
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSTextField, context: Context) -> CGSize? {
        let width = proposal.width ?? 560
        nsView.preferredMaxLayoutWidth = width
        return CGSize(width: width, height: nsView.fittingSize.height)
    }
    final class Coordinator {
        var revision = -1
    }
}
