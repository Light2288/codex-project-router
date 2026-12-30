import SwiftUI
import AppKit
import CompanionCore
import Security

/// Each instance has one destination. A completed search can never choose a key itself.
@MainActor struct SavedKeyPickerView: View {
    enum Role: Hashable { case codexConnection, account(String) }
    let setup: AccountSetupController
    let role: Role
    var title: String? = "Saved API keys"
    @Binding var location: String
    var selectedReference: CredentialReference? = nil
    var showsCodexConfirmation = false
    var confirmationRevision = 0
    var onConfirmationFocused: () -> Void = {}
    var onConfirmedRowVisibilityChange: (Bool) -> Void = { _ in }
    let onChoose: (CredentialReference) -> Void
    static let savedItemExplanation = "Service is the label saved by the app or service. Account identifies the entry within it; it is not necessarily your sign-in account or email."
    @State private var advanced = false
    @State private var service = ""
    @State private var account = ""
    @State private var generation = 0
    @State private var active = false
    @State private var busy = false
    @State private var choosingLocation = false
    @State private var references: [CredentialReference] = []
    @State private var scope: String?
    @State private var feedback = "Search saved keys to see the saved items in this Keychain."
    @State private var failed = false
    @State private var lastError: Error?
    @State private var feedbackVersion = 0

    var body: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 10) {
                if let title { Text(title).font(.headline).textSelection(.enabled) }
                Text(scope.map { "\(busy ? "Searching" : "Search location"): \($0)" } ?? (location.isEmpty ? "Search location: Default user Keychain" : "Search location: \(location)"))
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true).accessibilityIdentifier("keychain-scope")
                Text("Search saved keys uses this location. Choose another Keychain only if your key is stored elsewhere.")
                    .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                Button("Choose another Keychain…", action: chooseKeychain)
                    .accessibilityIdentifier("keychain-choose-file").disabled(choosingLocation)
                DisclosureGroup(isExpanded: $advanced) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("These filters match the saved item's details exactly. Leave them blank if you do not know them; they are not your Project Router connection name or API address.")
                            .font(.caption).textSelection(.enabled)
                        Text("Keychain Service filter (optional)").textSelection(.enabled)
                        TextField("Any service", text: $service).accessibilityIdentifier("keychain-service-filter")
                        Text("Use the item's Service value, for example example-codex. Leave blank for any Service.")
                            .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Text("Keychain Account filter (optional)").textSelection(.enabled)
                        TextField("Any account", text: $account).accessibilityIdentifier("keychain-account-filter")
                        Text("Use the item's Account value, for example api-key. This is not necessarily a sign-in email. Leave blank for any Account.")
                            .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Text("Keychain file path (optional)").textSelection(.enabled)
                        TextField("Default user Keychain", text: $location).accessibilityIdentifier("keychain-path-filter")
                        Text("Choose an existing supported user-owned Keychain file, or enter its full path. Leave the path blank to use the default user Keychain. Your Mac's default Keychain and search list stay the same.")
                            .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                    }.textFieldStyle(.roundedBorder).padding(.top, 6)
                } label: {
                    Text("Advanced search options").accessibilityIdentifier("keychain-search-options")
                }
                Button("Search saved keys") { findKeys() }
                    .accessibilityIdentifier("keychain-lookup").disabled(busy)
                if busy { ProgressView().controlSize(.small).accessibilityLabel("Looking for saved keys") }
                SetupFeedbackText(message: feedback, identifier: "keychain-feedback", revision: feedbackVersion, emphasized: failed)
                    .id("keychain-feedback")
                if let lastError, let details = Self.technicalDetails(lastError) {
                    DisclosureGroup {
                        Text(details).font(.caption).textSelection(.enabled)
                    } label: {
                        Text("Technical details").accessibilityIdentifier("keychain-technical-details")
                    }
                }
                if !references.isEmpty {
                    Text(Self.savedItemExplanation).font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                }
                ForEach(Array(references.enumerated()), id: \.element) { index, reference in
                    VStack(alignment: .leading, spacing: 5) {
                        SavedKeyDetails(reference: reference)
                        Button(isConfirmed(reference) ? "Confirmed" : chooseTitle) { onChoose(reference) }
                            .accessibilityIdentifier("keychain-use-\(index)")
                            .disabled(isConfirmed(reference))
                        if showsCodexConfirmation, isConfirmed(reference) {
                            CodexKeyConfirmationView(revision: confirmationRevision, onFocus: onConfirmationFocused)
                        }
                    }.padding(10).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .onChange(of: feedbackVersion) { _, _ in
                proxy.scrollTo("keychain-feedback", anchor: .bottom)
            }
            .onChange(of: confirmationRevision) { _, revision in
                if revision > 0, showsCodexConfirmation { proxy.scrollTo("codex-key-confirmation", anchor: .bottom) }
            }
        }
        .onAppear { active = true; onConfirmedRowVisibilityChange(hasConfirmedRow) }
        .onDisappear { active = false; generation += 1; onConfirmedRowVisibilityChange(false) }
        .onChange(of: hasConfirmedRow) { _, visible in onConfirmedRowVisibilityChange(visible) }
        .onChange(of: role) { _, _ in invalidate() }
        .onChange(of: setup.preview?.context) { _, _ in invalidate() }
        .onChange(of: service) { _, _ in invalidate() }
        .onChange(of: account) { _, _ in invalidate() }
        .onChange(of: location) { _, _ in invalidate() }
    }
    private func isConfirmed(_ reference: CredentialReference) -> Bool {
        role == .codexConnection && reference == selectedReference
    }
    private var hasConfirmedRow: Bool { references.contains(where: isConfirmed) }
    private var chooseTitle: String {
        switch role {
        case .codexConnection: return "Confirm this is Codex's key"
        case .account: return "Use this key for this connection"
        }
    }
    private func invalidate() {
        generation += 1; busy = false; references = []; scope = nil; failed = false; lastError = nil
        feedback = "Search options changed. Search saved keys again to use these options."
    }
    private func chooseKeychain() {
        guard active, !choosingLocation, setup.state == .ready else { return }
        let request = generation, requestedRole = role, context = setup.preview?.context
        let panel = NSOpenPanel()
        panel.title = "Choose a Keychain to search"; panel.prompt = "Choose"
        panel.message = "Choose an existing Keychain file. This selects the search location; it does not change your Mac's default Keychain or search list."
        panel.canChooseFiles = true; panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false; panel.canCreateDirectories = false; panel.resolvesAliases = false
        if !location.isEmpty { panel.directoryURL = URL(fileURLWithPath: location).deletingLastPathComponent() }
        choosingLocation = true
        panel.begin { response in
            choosingLocation = false
            guard response == .OK, active, generation == request, role == requestedRole,
                  setup.preview?.context == context, setup.state == .ready, let url = panel.url else { return }
            // Keep the chosen spelling: native validation must reject unsupported aliases/owners.
            location = url.path
        }
    }
    private func findKeys() {
        generation += 1
        let request = generation, requestedRole = role, context = setup.preview?.context
        let requestedService = service, requestedAccount = account, requestedLocation = location
        busy = true; references = []; scope = nil; failed = false; lastError = nil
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
                if count == 0 {
                    feedback = role == .codexConnection ? "No saved keys found here. Adjust the optional filters or choose another supported Keychain." : "No saved keys found here. Adjust the optional filters, choose another supported Keychain or choose Paste an API key."
                } else { feedback = "\(count) saved \(count == 1 ? "key" : "keys") found. Choose the key you want to use." }
                if omitted > 0 { feedback += "\n\(omitted) \(omitted == 1 ? "item could" : "items could") not be listed because their Service or Account could not identify a usable key." }
                busy = false; feedbackVersion += 1
            } catch {
                guard active, generation == request, role == requestedRole, setup.preview?.context == context, setup.state == .ready else { return }
                busy = false; failed = true; references = []; lastError = error
                feedback = Self.failureMessage(error); feedbackVersion += 1
            }
        }
    }
    static func failureMessage(_ error: Error) -> String {
        guard let keychain = error as? KeychainError else { return "Saved keys could not be checked. Try again or choose another supported Keychain." }
        switch keychain {
        case .ambiguous: return "More than one item has the same saved-key identity. Resolve the duplicate in Keychain Access, or choose a different key."
        case .unsupported: return "The companion cannot use this Keychain or item. Choose another supported user-owned Keychain file."
        case .nativeStatus(let status):
            if status == errSecNoDefaultKeychain { return "No default Keychain was found. Use Choose another Keychain… to select a supported file to search." }
            if status == errSecUserCanceled { return "The Keychain search was cancelled. Your confirmed key choice stays the same. Search again when you are ready." }
            if status == errSecInteractionNotAllowed || status == errSecAuthFailed {
                return "The companion could not access this Keychain. Unlock it or allow access in Keychain Access, then try again."
            }
            return "The Keychain search could not finish. Try again or choose another supported Keychain."
        case .invalidReference: return "The saved-key details are not usable. Check the full Keychain path and the exact Service and Account filters."
        case .invalidSecret, .discardedSecret: return "The key could not be used. Choose a saved key again."
        }
    }
    static func technicalDetails(_ error: Error) -> String? {
        guard let keychain = error as? KeychainError, case let .nativeStatus(status) = keychain else { return nil }
        return "Technical status: \(status)."
    }
}

struct SavedKeyDetails: View {
    let reference: CredentialReference
    var body: some View {
        Text("Service: \(reference.service)\nAccount: \(reference.account)\nKeychain: \(reference.keychainPath)")
            .font(.caption).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
    }
}

struct CodexKeyConfirmationView: View {
    let revision: Int
    var onFocus: (() -> Void)? = nil
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle").font(.title3).accessibilityHidden(true)
            SetupFeedbackText(message: "Key confirmed for Codex's connection.", identifier: "codex-key-confirmation",
                              revision: revision, emphasized: true, onFocus: onFocus)
        }.id("codex-key-confirmation")
    }
}

/// Selectable native feedback gives keyboard users and VoiceOver the same new outcome.
@MainActor struct SetupFeedbackText: NSViewRepresentable {
    let message: String
    let identifier: String
    let revision: Int
    let emphasized: Bool
    var onFocus: (() -> Void)? = nil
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
        let onFocus = onFocus
        DispatchQueue.main.async { [weak field, weak coordinator = context.coordinator] in
            guard let field, field.stringValue == message, coordinator?.revision == revision, let window = field.window else { return }
            if window.makeFirstResponder(field) {
                // Create the native editor with an empty selection, retaining focus and copying.
                if let editor = window.fieldEditor(true, for: field) {
                    field.cell?.select(withFrame: field.bounds, in: field, editor: editor, delegate: field, start: 0, length: 0)
                }
                onFocus?()
            }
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
