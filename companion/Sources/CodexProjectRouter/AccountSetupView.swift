import SwiftUI
import CompanionCore

struct AccountSetupPresentation {
    let state: AccountSetupController.State
    let routerCanSave: Bool
    let createdItem: Bool
    var canSave: Bool { state == .ready && routerCanSave }
    var canReconcile: Bool { state == .uncertain }
    var guidance: String {
        if state == .uncertain || state == .recoveryRequired {
            if createdItem { return "A Keychain item may exist without saved connection settings. Do not create it again. Keep the receipt and activation lock; check the outcome, then follow manual recovery guidance." }
            return "Setup needs recovery or an operation outcome check. Do not create another item or retry Save. Preserve the receipt and activation lock; verify the helper has finished before any manual lock resolution."
        }
        if state == .saving { return "Keep this app open while Keychain permission and saving finish." }
        if state == .saved { return "Setup saved — ready to start. Key access and a working provider reply still need to be checked. Start begins with project routing Off." }
        if !routerCanSave { return "You can review these choices, but saving is unavailable. Finish any recovery steps, restore Direct settings, and Stop the router first. Resolve any other listener, unfinished operation or activation lock. Project routing Off alone does not allow saving." }
        return "Saving keeps these settings on this Mac. It does not start the router or change Codex's connection."
    }
}

/// The parent owns saving, draft storage, and navigation outside this guide.
@MainActor struct AccountSetupView: View {
    enum PresentationStyle { case inline, sheet }
    let router: RouterController
    let setup: AccountSetupController
    @Bindable var flow: AccountSetupFlow
    let style: PresentationStyle
    let onSave: () -> Void
    let onFinishLater: () -> Void
    let onClose: () -> Void
    var parentError: String? = nil
    var onShowRecovery: (() -> Void)? = nil
    private enum DetailField: Hashable { case name, address }
    @State private var invalidField: DetailField?
    @FocusState private var focusedField: DetailField?
    @State private var localError: String?
    @State private var suggestion: CredentialReference?
    @State private var suggestionFeedback: String?
    @State private var suggestionError: Error?
    @State private var suggestionBusy = false
    @State private var manualCodexKeyExpanded = false
    @State private var manualCodexKeySearchLocation = ""
    @State private var accountKeySearchLocation = ""
    private enum ConfirmationOrigin { case automatic, manual, summary }
    @State private var confirmationOrigin: ConfirmationOrigin = .summary
    @State private var confirmationRevision = 0
    @State private var confirmationFocusRevision = 0
    @State private var manualConfirmedRowVisible = false
    @State private var suggestedKeyDetailsExpanded = false
    @State private var generation = 0
    @State private var active = false
    @State private var keyLocation = ""
    @State private var keyLocationBusy = false
    @State private var keyLocationError: String?
    @State private var locationExpanded = false
    @State private var feedbackRevision = 0
    @State private var suggestionFeedbackRevision = 0
    private var display: AccountSetupPresentation {
        .init(state: setup.state, routerCanSave: router.canBeginAccountSetup || setup.canSavePendingDestination,
            createdItem: setup.observedCreatedItem != nil || setup.pendingReceipt?.phase == .itemCreated || setup.pendingReceipt?.phase == .committing)
    }
    private var taskTitle: String {
        switch flow.form.intent {
        case .add: return flow.form.preview.sourceKind == "missing" ? "Set up your first connection" : "Add a connection"
        case .importConfiguration: return "Import saved connections"
        case .setDefault: return "Choose the default connection"
        case .complete: return "Complete your setup"
        }
    }
    private var heading: String {
        switch flow.step {
        case .codexKey: return "Identify Codex's current API key"
        case .accountDetails: return "Name and address"
        case let .accountKey(id): return "Choose the API key for \(account(id)?.displayName ?? "this connection")"
        case .defaultAccount: return "Choose the default connection"
        case .review: return "Review and save"
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CompanionTaskHeader(title: taskTitle)
            Text("Step \((flow.steps.firstIndex(of: flow.step) ?? 0) + 1) of \(flow.steps.count): \(progressName)")
                .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                .accessibilityIdentifier("setup-progress")
            Divider()
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(heading).font(.title2.bold()).textSelection(.enabled).id("step-top")
                            .accessibilityIdentifier("setup-step-heading")
                        if setup.state == .ready || setup.state == .saved { stepContents }
                        if setup.state == .loading { ProgressView("Reading saved settings…") }
                        if display.canReconcile { Button("Check operation outcome") { Task { await setup.reconcile() } } }
                        if setup.state == .uncertain || setup.state == .recoveryRequired { recoveryEvidence }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: flow.step) { _, _ in proxy.scrollTo("step-top", anchor: .top) }
                .onChange(of: keyLocationError) { _, error in
                    if error != nil { proxy.scrollTo("key-location-feedback", anchor: .bottom); focusFeedback() }
                }
                .onChange(of: suggestionFeedback) { _, feedback in
                    if feedback != nil {
                        proxy.scrollTo("codex-key-feedback", anchor: .bottom)
                        suggestionFeedbackRevision += 1
                    }
                }
                .onChange(of: confirmationRevision) { _, _ in
                    proxy.scrollTo("codex-key-confirmation", anchor: .bottom)
                }
            }
            footer
        }
        .padding(CompanionStyle.contentPadding)
        .frame(minWidth: 600, idealWidth: 650, minHeight: 560, idealHeight: 690)
        .interactiveDismissDisabled(!setup.canDismiss)
        .onAppear { active = true }
        .onDisappear { active = false; generation += 1; flow.clearSecret() }
        .onChange(of: flow.step) { _, _ in
            resetCodexKeyPresentation()
            keyLocationBusy = false; keyLocationError = nil; localError = nil; invalidField = nil
            accountKeySearchLocation = ""
            if case .accountDetails = flow.step { focusedField = .name } else { focusedField = nil }
        }
        .onChange(of: ObjectIdentifier(flow)) { _, _ in
            resetCodexKeyPresentation(); manualCodexKeyExpanded = false
            manualCodexKeySearchLocation = ""; accountKeySearchLocation = ""
        }
        .onChange(of: setup.preview?.context) { _, _ in
            resetCodexKeyPresentation(); manualCodexKeyExpanded = false
            manualCodexKeySearchLocation = ""; accountKeySearchLocation = ""
        }
        .onChange(of: parentError) { _, error in
            if error != nil { focusFeedback() }
        }
        .onChange(of: setup.state) { _, state in
            if state != .ready { flow.clearSecret() }
            if setup.error != nil { focusFeedback() }
        }
        .onChange(of: setup.error) { _, error in if error != nil { focusFeedback() } }
    }
    private var progressName: String {
        switch flow.step {
        case .codexKey: return "Codex's current API key"
        case .accountDetails: return "Connection details"
        case .accountKey: return "Connection API key"
        case .defaultAccount: return "Default connection"
        case .review: return "Review"
        }
    }
    @ViewBuilder private var stepContents: some View {
        switch flow.step {
        case .codexKey: codexKeyStep
        case let .accountDetails(id): detailsStep(id)
        case let .accountKey(id): keyStep(id)
        case .defaultAccount: defaultStep
        case .review: reviewStep
        }
    }
    private var codexKeyStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Project Router needs to recognise the requests Codex sends it. Find and confirm the saved API key that Codex is already configured to use.").textSelection(.enabled)
            Text("This records the key for Project Router and leaves Codex's settings unchanged. You will choose your project connections and their default in the next steps.").font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
            Button("Find Codex's key automatically") { findCodexKey() }
                .accessibilityIdentifier("codex-find-key").disabled(suggestionBusy)
            if suggestionBusy { ProgressView("Checking the saved connection…").controlSize(.small) }
            if let feedback = suggestionFeedback {
                SetupFeedbackText(message: feedback, identifier: "codex-key-feedback", revision: suggestionFeedbackRevision, emphasized: false)
                    .id("codex-key-feedback")
            }
            if let suggestionError, let details = SavedKeyPickerView.technicalDetails(suggestionError) {
                DisclosureGroup {
                    Text(details).font(.caption).textSelection(.enabled)
                } label: {
                    Text("Technical details").accessibilityIdentifier("codex-key-technical-details")
                }
            }
            if let suggestion {
                DisclosureGroup(isExpanded: $suggestedKeyDetailsExpanded) {
                    codexKeyDetails(suggestion)
                } label: {
                    Text("Key details").accessibilityIdentifier("codex-key-details")
                }
                Button(flow.confirmedCodexKey == suggestion ? "Confirmed" : "Confirm this is Codex's key") {
                    confirmCodexKey(suggestion, origin: .automatic)
                }.accessibilityIdentifier("codex-confirm-suggestion").disabled(flow.confirmedCodexKey == suggestion)
                if automaticOwnsConfirmation { codexKeyConfirmation }
            }
            DisclosureGroup(isExpanded: $manualCodexKeyExpanded) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Choose the saved item that matches the API key configured in Codex. This does not choose a connection for your projects.")
                        .font(.callout).textSelection(.enabled)
                    SavedKeyPickerView(setup: setup, role: .codexConnection, title: nil, location: $manualCodexKeySearchLocation,
                        selectedReference: flow.confirmedCodexKey, showsCodexConfirmation: manualOwnsConfirmation,
                        confirmationRevision: confirmationFocusRevision, onConfirmationFocused: { confirmationFocusRevision = 0 },
                        onConfirmedRowVisibilityChange: { manualConfirmedRowVisible = $0 }) { reference in
                        suggestion = nil; suggestionFeedback = nil
                        confirmCodexKey(reference, origin: .manual)
                    }.id("codex-key-picker")
                }.padding(.top, 8)
            } label: {
                Text("Choose the saved key yourself…").accessibilityIdentifier("codex-manual-choice")
            }
            if let reference = flow.confirmedCodexKey, !automaticOwnsConfirmation, !manualOwnsConfirmation {
                codexKeyConfirmation
                DisclosureGroup {
                    codexKeyDetails(reference)
                } label: {
                    Text("Confirmed key details").accessibilityIdentifier("codex-confirmed-key-details")
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text("Codex not set up yet?").font(.headline).textSelection(.enabled)
                Text("First configure Codex with a supported API service and API key. Project Router cannot do that setup or use ChatGPT subscription sign-in instead. Save your progress and return after Codex is configured.")
                    .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
            }

        }
    }
    private func codexKeyDetails(_ reference: CredentialReference) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(SavedKeyPickerView.savedItemExplanation)
                .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
            SavedKeyDetails(reference: reference)
                .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
        }.padding(.top, 8)
    }
    private var manualOwnsConfirmation: Bool {
        confirmationOrigin == .manual && manualCodexKeyExpanded && manualConfirmedRowVisible && flow.confirmedCodexKey != nil
    }
    private var automaticOwnsConfirmation: Bool {
        guard let reference = flow.confirmedCodexKey else { return false }
        return suggestion == reference && !manualOwnsConfirmation
    }
    private var codexKeyConfirmation: some View {
        CodexKeyConfirmationView(revision: confirmationFocusRevision, onFocus: { confirmationFocusRevision = 0 })
    }
    private func confirmCodexKey(_ reference: CredentialReference, origin: ConfirmationOrigin) {
        generation += 1; suggestionBusy = false; suggestionError = nil
        flow.confirmCodexKey(reference); confirmationOrigin = origin
        localError = nil; invalidField = nil
        confirmationRevision += 1; confirmationFocusRevision = confirmationRevision
    }
    private func resetCodexKeyPresentation() {
        generation += 1; suggestionBusy = false; suggestion = nil; suggestionFeedback = nil; suggestionError = nil
        confirmationOrigin = .summary; confirmationFocusRevision = 0
        manualConfirmedRowVisible = false; suggestedKeyDetailsExpanded = false
    }
    private func detailsStep(_ id: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("A connection is an API address and key, saved with a name you recognise. This does not create an account with your provider.").textSelection(.enabled)
            Text("Connection name").font(.headline).textSelection(.enabled)
            TextField("For example, Work", text: accountBinding(id, \.displayName))
                .accessibilityIdentifier("setup-account-name").accessibilityLabel("Connection name")
                .focused($focusedField, equals: .name)
                .accessibilityHint(invalidField == .name ? localError ?? "" : "A name you will recognise when assigning a connection to a project.")
            if invalidField == .name, let localError {
                Text(localError).font(.callout).textSelection(.enabled).accessibilityIdentifier("setup-name-error")
            }
            Text("For example, Work or Personal. You will use this name when assigning a connection to a project.").font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
            Text("API address").font(.headline).textSelection(.enabled)
            TextField("https://api.example.com/v1", text: accountBinding(id, \.upstreamBaseUrl))
                .accessibilityIdentifier("setup-api-address").accessibilityLabel("API address")
                .focused($focusedField, equals: .address)
                .accessibilityHint(invalidField == .address ? localError ?? "" : "Include the full API prefix, for example /v1.")
            if invalidField == .address, let localError {
                Text(localError).font(.callout).textSelection(.enabled).accessibilityIdentifier("setup-address-error")
            }
            Text("The API address supplied by your provider, including any ending such as /v1.").font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
        }.textFieldStyle(.roundedBorder)
    }
    @ViewBuilder private func keyStep(_ id: String) -> some View {
        if let current = account(id) {
            VStack(alignment: .leading, spacing: 12) {
                Text(current.upstreamBaseUrl).font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                Text("API key method").font(.headline).textSelection(.enabled)
                HStack(spacing: 16) {
                    keyMethodRadio("Use a saved key", method: .savedItem, id: id)
                    keyMethodRadio("Paste an API key", method: .newKey, id: id)
                }
                if flow.keyMethod(for: id) == .newKey {
                    SecureField("API key", text: $flow.secret.value).textFieldStyle(.roundedBorder)
                        .accessibilityLabel("API key, concealed").accessibilityIdentifier("account-pasted-key")
                    Text("This key will be saved in macOS Keychain when you save setup.").font(.callout).textSelection(.enabled)
                    if keyLocationBusy { ProgressView("Choosing a supported user Keychain…").controlSize(.small) }
                    if let error = keyLocationError {
                        SetupFeedbackText(message: error, identifier: "key-location-feedback", revision: feedbackRevision, emphasized: true)
                            .id("key-location-feedback")
                    }
                    if flow.form.nativeAccountID == id, let reference = account(id)?.credential {
                        Text("Save in Keychain: \(reference.keychainPath)").font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                    }
                    DisclosureGroup("Advanced — where to save this key", isExpanded: $locationExpanded) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("The companion chooses a supported user Keychain automatically. To use a different supported user-owned Keychain file, enter its full path. Your Mac's default Keychain stays the same.").font(.caption).textSelection(.enabled)
                            TextField("Full Keychain path", text: Binding(get: { keyLocation }, set: { path in
                                generation += 1; keyLocationBusy = false; keyLocation = path
                                do { try flow.form.useNewCredential(for: id, keychainPath: path); keyLocationError = nil }
                                catch { keyLocationError = safe(error) }
                            })).textFieldStyle(.roundedBorder).accessibilityIdentifier("new-key-location")
                        }.padding(.top, 6)
                    }
                    .task { await prepareKeyLocation(id) }
                } else { savedAccountKey(current) }
            }
        }
    }
    private func keyMethodRadio(_ title: String, method: SetupDraft.KeyMethod, id: String) -> some View {
        CompanionRadioChoice(title: title, selected: (flow.keyMethod(for: id) ?? .savedItem) == method) {
            let previous = flow.keyMethod(for: id)
            flow.selectKeyMethod(method, for: id)
            guard flow.keyMethod(for: id) != previous else { return }
            accountKeySearchLocation = ""
            generation += 1; keyLocationBusy = false; keyLocationError = nil; localError = nil
        }.frame(height: 20)
    }
    private func savedAccountKey(_ current: SetupPreview.Account) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let reference = current.credential {
                Text("Chosen API key").font(.headline).textSelection(.enabled)
                SavedKeyDetails(reference: reference)
            } else { Text("No API key chosen yet").font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled) }
            if let original = flow.form.incomingSelection, flow.form.incomingConfirmed || !flow.form.needsIncomingChoice {
                Button("Use Codex's confirmed key for \(current.displayName)") {
                    chooseAccountKey(original, id: current.id)
                }.accessibilityIdentifier("account-use-codex-key")
            }
            SavedKeyPickerView(setup: setup, role: .account(current.id), location: $accountKeySearchLocation) { chooseAccountKey($0, id: current.id) }
                .id(current.id)
        }.padding(.leading, 20)
    }
    private var defaultStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("The default connection is used for project chats that do not have another connection assigned. When project routing is Off, all project chats use the default connection. Chats outside projects keep the original Codex connection.").textSelection(.enabled)
            ForEach(flow.form.defaultAccounts, id: \.id) { account in
                Button("Use \(account.displayName) as the default connection") { flow.confirmDefault(account.id) }
                    .keyboardShortcut(flow.form.defaultAccounts.count == 1 && flow.form.defaultSelection.isEmpty ? .defaultAction : nil)
                    .accessibilityIdentifier("setup-confirm-default")
                if flow.form.defaultSelection == account.id { Text("Default connection: \(account.displayName)").font(.headline).textSelection(.enabled) }
            }
        }
    }
    private var reviewStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Review the connection details below. Saving does not test whether the service accepts your keys.").textSelection(.enabled)
            if let original = flow.form.incomingSelection {
                reviewHeading("Codex's connection key", edit: flow.form.needsIncomingChoice ? .codexKey : nil)
                SavedKeyDetails(reference: original)
            }
            ForEach(flow.form.accounts, id: \.id) { account in
                reviewHeading(account.displayName, edit: flow.steps.contains(.accountDetails(account.id)) ? .accountDetails(account.id) : nil)
                Text("API address: \(account.upstreamBaseUrl)").font(.callout).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                Text("Key used for project chats").font(.callout.weight(.medium)).textSelection(.enabled)
                if flow.form.nativeAccountID == account.id {
                    Text("New key to be saved in Keychain").font(.headline).textSelection(.enabled)
                    Text(account.credential?.keychainPath ?? "").font(.caption).textSelection(.enabled)
                } else if let reference = account.credential { SavedKeyDetails(reference: reference) }
                if flow.steps.contains(.accountKey(account.id)) { Button("Edit API key for \(account.displayName)") { edit(.accountKey(account.id)) } }
                if let alias = account.sourceAlias { Text("Saved alias: \(alias)").font(.caption).textSelection(.enabled) }
            }
            let defaultID = flow.form.defaultIsPreserved ? flow.form.preview.defaultAccountId : flow.form.defaultSelection
            reviewHeading("Default connection: \(flow.form.defaultAccounts.first { $0.id == defaultID }?.displayName ?? "Select a default connection")", edit: flow.form.offersDefaultChoice ? .defaultAccount : nil)
            Text("Save location: \(flow.form.preview.context.configPath)").font(.caption).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            Text("Choosing a saved key checks its identifying details. It does not read the key or prove that your provider will accept it.").font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
            if flow.form.isImport { preservedBindings }
        }
    }
    private func reviewHeading(_ text: String, edit step: AccountSetupStep?) -> some View {
        HStack {
            Text(text).font(.headline).textSelection(.enabled)
            Spacer()
            if let step { Button("Edit") { edit(step) }.accessibilityLabel("Edit \(text)") }
        }
    }
    private var preservedBindings: some View {
        GroupBox("Preserved project assignments") {
            VStack(alignment: .leading, spacing: 5) {
                let rows = AccountSetupForm.bindingPreview(flow.form.preview, entries: router.inspection?.catalog.entries ?? [])
                if rows.isEmpty { Text("No saved project assignments in the available list.").textSelection(.enabled) }
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in Text(row).font(.caption).textSelection(.enabled) }
                if router.inspection?.catalog.state != "ready" { Text("Project list unavailable. Saving preserves the assignments in the imported file.").textSelection(.enabled) }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            if let error = (invalidField == nil ? localError : nil) ?? parentError ?? setup.error {
                SetupFeedbackText(message: saveErrorGuidance(error), identifier: "setup-feedback", revision: feedbackRevision, emphasized: true)
                if saveErrorGuidance(error) != error {
                    DisclosureGroup("Technical details") { Text(error).font(.caption).textSelection(.enabled) }
                }
            }
            Text(display.guidance).font(.caption).textSelection(.enabled)
                .foregroundStyle(display.canSave || setup.state == .saved ? CompanionStyle.secondaryText : Color.primary)
                .fixedSize(horizontal: false, vertical: true)
            if !display.canSave, setup.state == .ready, let onShowRecovery {
                Button("Show safe recovery steps", action: onShowRecovery).accessibilityIdentifier("setup-show-recovery")
                Text("Your choices stay here. Leaving the guide clears any pasted key, so you will need to enter it again.").font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
            }
            if setup.state == .ready {
                Text("Save your progress and resume this unfinished setup later.")
                    .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                    .accessibilityIdentifier("setup-pause-guidance")
                if flow.form.nativeAccountID != nil {
                    Text("Pasted API keys are cleared and must be entered again when you resume.")
                        .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                }
            }
            HStack(alignment: .bottom) {
                Button(setup.state == .saved ? "Done" : "Close") { flow.clearSecret(); onClose() }
                    .keyboardShortcut(.cancelAction).disabled(!setup.canDismiss).fixedSize()
                if setup.state == .ready {
                    Button("Save and finish later") { flow.clearSecret(); onFinishLater() }
                        .accessibilityIdentifier("setup-finish-later").disabled(!setup.canDismiss).fixedSize()
                }
                Spacer()
                if flow.step != flow.steps.first, setup.state == .ready {
                    Button("Back") { localError = nil; flow.back() }
                        .keyboardShortcut("[", modifiers: .command).accessibilityIdentifier("setup-back")
                }
                if setup.state == .saving { ProgressView().controlSize(.small) }
                if setup.state == .ready {
                    if flow.step == .review {
                        Button(flow.form.isImport ? "Import connections" : flow.form.intent == .setDefault ? "Save default connection" : "Save setup") { save() }
                            .buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction).accessibilityIdentifier("setup-save").disabled(!display.canSave)
                    } else if flow.step == .codexKey, flow.confirmedCodexKey == nil {
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 8) {
                                Text("Confirm Codex's key to continue.").font(.callout).textSelection(.enabled)
                                    .accessibilityIdentifier("codex-key-next-guidance")
                                nextButton
                            }.fixedSize()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Confirm Codex's key to continue.").font(.callout).textSelection(.enabled)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .multilineTextAlignment(.trailing)
                                    .accessibilityIdentifier("codex-key-next-guidance")
                                nextButton.fixedSize()
                            }
                        }
                    } else {
                        nextButton
                    }
                }
            }
        }
    }
    private var nextButton: some View {
        Button("Next") { next() }
            .keyboardShortcut(flow.step == .defaultAccount && flow.form.defaultAccounts.count == 1 && flow.form.defaultSelection.isEmpty ? nil : .defaultAction)
            .accessibilityIdentifier("setup-next").buttonStyle(.borderedProminent)
            .disabled(flow.step == .codexKey && flow.confirmedCodexKey == nil)
    }
    private var recoveryEvidence: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let receipt = setup.pendingReceipt {
                Text("Saved operation: \(receipt.operationId)").textSelection(.enabled)
                Text("Connection: \(receipt.account.displayName); receipt phase: \(receipt.phase.rawValue)").textSelection(.enabled)
                DisclosureGroup("Saved reference and recovery paths") {
                    SavedKeyDetails(reference: receipt.reference)
                    Text(receipt.account.upstreamBaseUrl).textSelection(.enabled)
                    Text(URL(fileURLWithPath: receipt.context.configPath).deletingLastPathComponent().appendingPathComponent("account-setup.json").path).textSelection(.enabled)
                    Text(URL(fileURLWithPath: receipt.context.configPath).deletingLastPathComponent().appendingPathComponent(".activation.lock").path).textSelection(.enabled)
                }
            }
            Text("Keep the checkpoint and original connection recovery files. Verify the recorded helper has exited before resolving a lock manually. This guide cannot delete an unlinked key or assume that creation was undone.").font(.caption).textSelection(.enabled)
        }.font(.caption)
    }
    private func account(_ id: String) -> SetupPreview.Account? { flow.form.accounts.first { $0.id == id } }
    private func accountBinding(_ id: String, _ key: WritableKeyPath<SetupPreview.Account, String>) -> Binding<String> {
        Binding(get: { account(id)?[keyPath: key] ?? "" }, set: { value in
            if let index = flow.form.accounts.firstIndex(where: { $0.id == id }) {
                guard flow.form.accounts[index][keyPath: key] != value else { return }
                flow.form.accounts[index][keyPath: key] = value
                let field: DetailField = key == \.displayName ? .name : .address
                if invalidField == field { invalidField = nil; localError = nil }
            }
        })
    }
    private func chooseAccountKey(_ reference: CredentialReference, id: String) {
        guard case .accountKey(id) = flow.step, let index = flow.form.accounts.firstIndex(where: { $0.id == id }) else { return }
        flow.selectKeyMethod(.savedItem, for: id); flow.form.accounts[index].credential = reference
    }
    private func next() {
        do { try flow.next(); localError = nil; invalidField = nil }
        catch {
            localError = safe(error)
            if case .accountDetails = flow.step {
                invalidField = error is AccountValidationError ? .address : .name
                focusedField = invalidField
            } else { focusFeedback() }
        }
    }
    private func save() {
        guard display.canSave else { return }
        do { _ = try flow.form.change(); localError = nil; onSave() }
        catch { localError = safe(error); focusFeedback() }
    }
    private func edit(_ target: AccountSetupStep) {
        while flow.step != target, flow.step != flow.steps.first { flow.back() }
    }
    private func focusFeedback() { feedbackRevision += 1 }
    private func saveErrorGuidance(_ error: String) -> String {
        if error == CompanionError.mutationBusy.rawValue {
            return "The connection settings changed or another connection change needs its result checked. Check the current settings and any saved recovery information before continuing."
        }
        return error
    }
    private func findCodexKey() {
        generation += 1
        let request = generation, context = setup.preview?.context
        suggestedKeyDetailsExpanded = false; confirmationFocusRevision = 0
        suggestionBusy = true; suggestion = nil; suggestionError = nil; suggestionFeedback = "Checking the saved connection…"
        Task {
            do {
                let result = try await setup.suggestedIncomingCredential()
                guard active, generation == request, flow.step == .codexKey, setup.preview?.context == context, setup.state == .ready else { return }
                switch result {
                case .unrecognized:
                    suggestionFeedback = "Project Router could not identify the saved key from Codex's configuration. Choose the saved key yourself below."
                case let .searched(path, reference):
                    suggestion = reference
                    suggestionFeedback = reference == nil ? "No matching saved key was found in \(path). Choose the saved key yourself below. If Codex is not configured yet, set it up with a supported API service first." : "Suggested key found in \(path). Confirm it below if this is the key Codex uses."
                }
                suggestionBusy = false
            } catch {
                guard active, generation == request, flow.step == .codexKey, setup.preview?.context == context, setup.state == .ready else { return }
                suggestionBusy = false; suggestionError = error; suggestionFeedback = "\(SavedKeyPickerView.failureMessage(error)) Choose the saved key yourself below."
            }
        }
    }
    private func prepareKeyLocation(_ id: String) async {
        if flow.form.nativeAccountID == id, let reference = account(id)?.credential, !reference.keychainPath.isEmpty {
            keyLocation = reference.keychainPath; return
        }
        generation += 1
        let request = generation
        keyLocation = ""; keyLocationBusy = true; keyLocationError = nil
        do {
            let path = try await setup.defaultKeychainPath()
            guard active, request == generation, flow.step == .accountKey(id), flow.keyMethod(for: id) == .newKey else { return }
            try flow.form.useNewCredential(for: id, keychainPath: path)
            keyLocation = path; keyLocationBusy = false
        } catch {
            guard active, request == generation, flow.step == .accountKey(id), flow.keyMethod(for: id) == .newKey else { return }
            keyLocationBusy = false; locationExpanded = true
            keyLocationError = "A supported default Keychain could not be chosen. Enter the full path to a supported user-owned Keychain below."
        }
    }
    private func safe(_ error: Error) -> String {
        if let error = error as? AccountFormError {
            switch error {
            case .name: return "Use a unique connection name of 1–80 characters. Remove spaces at either end, line breaks or other hidden characters."
            case .credential: return "Choose a saved API key or paste a valid key. If asked, choose a supported Keychain to save it in."
            case .incoming: return "Choose and confirm the saved key Codex already uses."
            case .defaultChoice: return "Choose a default connection. To pause setup, select Save and finish later."
            case .changedImport: return "The imported settings must keep their saved API addresses, keys and Codex connection. Reload the preview to continue."
            }
        }
        if error is AccountValidationError { return "Use the full HTTPS API address from your service, such as https://api.example.com/v1. Leave out usernames, passwords and any text after ? or #." }
        if let error = error as? KeychainError { return error.localizedDescription }
        return "Setup could not continue. Review your choices and the saved recovery information."
    }
}
