import Foundation
import Observation
import CompanionCore

struct AccountSecretEntry {
    var value = ""
    mutating func takeSecret() throws -> KeychainSecret {
        defer { clear() }
        return try KeychainSecret(value)
    }
    mutating func clear() { value = "" }
}

enum AccountSetupIntent: String, Identifiable {
    case add, importConfiguration, setDefault, complete
    var id: String { rawValue }
}

enum AccountFormError: Error, LocalizedError {
    case name, credential, incoming, defaultChoice, changedImport
    var errorDescription: String? {
        switch self {
        case .name: return "Use a unique connection name of 1–80 characters, without leading/trailing whitespace or control characters."
        case .credential: return "Select an exact existing item, or enter a new key and choose its Keychain."
        case .incoming: return "Confirm the original Codex key separately."
        case .defaultChoice: return "Choose a default explicitly, or finish later without saving configuration."
        case .changedImport: return "Import must preserve any saved incoming verifier and every saved account endpoint and credential reference. Refresh the preview."
        }
    }
}

/// Non-secret form data only; the controller revalidates this against fresh source evidence.
struct AccountSetupForm {
    let preview: SetupPreview
    let intent: AccountSetupIntent
    var accounts: [SetupPreview.Account] {
        didSet { if accounts != oldValue { defaultSelection = "" } }
    }
    var defaultSelection = ""
    var incomingSelection: CredentialReference? {
        didSet {
            if incomingSelection != oldValue { incomingConfirmed = false; defaultSelection = "" }
        }
    }
    var incomingConfirmed = false {
        didSet { if incomingConfirmed != oldValue { defaultSelection = "" } }
    }
    var nativeAccountID: String?
    var defaultIsPreserved: Bool {
        preview.sourceKind == "accounts" && (intent == .add || intent == .complete) && preview.defaultAccountId != nil
    }
    var defaultAccounts: [SetupPreview.Account] {
        preview.sourceKind == "accounts" && intent == .add ? preview.accounts + accounts : accounts
    }
    var isImport: Bool { ["legacy", "enabled"].contains(preview.sourceKind) }
    var needsIncomingChoice: Bool { preview.incomingCredential == nil }
    var offersDefaultChoice: Bool { !defaultIsPreserved }
    var selectableCredentialAccounts: [SetupPreview.Account] {
        accounts.filter { $0.id != nativeAccountID && (preview.sourceKind == "missing" || !isImport && intent == .add || $0.credential == nil) }
    }
    var title: String {
        if preview.sourceKind == "missing" { return "Create account configuration" }
        if isImport { return "Import account configuration" }
        return intent == .setDefault ? "Choose default connection" : "Add account"
    }
    init(preview: SetupPreview, intent: AccountSetupIntent) {
        self.preview = preview; self.intent = intent
        incomingSelection = preview.incomingCredential
        if preview.sourceKind == "missing" {
            accounts = [.init(id: UUID().uuidString, displayName: "", upstreamBaseUrl: "", credential: nil, sourceAlias: nil)]
        }
        else if ["legacy", "enabled"].contains(preview.sourceKind) { accounts = preview.accounts }
        else if intent == .setDefault || intent == .complete { accounts = preview.accounts }
        else {
            accounts = [.init(id: UUID().uuidString, displayName: "", upstreamBaseUrl: "", credential: nil, sourceAlias: nil)]
        }
    }
    func change() throws -> SetupChange {
        if preview.sourceKind == "enabled" {
            guard let preserved = preview.incomingCredential, incomingSelection == preserved else { throw AccountFormError.changedImport }
        }
        if needsIncomingChoice && (!incomingConfirmed || incomingSelection == nil) { throw AccountFormError.incoming }
        let incoming = needsIncomingChoice ? incomingSelection : nil
        if let incoming, !Self.validReference(incoming) { throw AccountFormError.credential }
        let defaultID: String?
        if offersDefaultChoice {
            guard defaultAccounts.contains(where: { $0.id == defaultSelection }) else { throw AccountFormError.defaultChoice }
            defaultID = defaultSelection
        } else { defaultID = preview.defaultAccountId }
        if preview.sourceKind == "accounts", (intent == .setDefault || intent == .complete) {
            return .setDefault(defaultAccountId: defaultID, incomingCredential: incoming)
        }
        var names = Set(preview.sourceKind == "accounts" ? preview.accounts.map { $0.displayName.lowercased() } : [])
        let records = try accounts.map { draft -> AccountRecord in
            try validateDetails(draft, names: &names)
            let name = draft.displayName
            guard let credential = draft.credential, Self.validReference(credential) else { throw AccountFormError.credential }
            let url = try AccountRecord.normalizedUpstreamBaseURL(draft.upstreamBaseUrl)
            if isImport {
                guard let original = preview.accounts.first(where: { $0.id == draft.id }), original.upstreamBaseUrl == url,
                      original.credential == nil || original.credential == credential else { throw AccountFormError.changedImport }
            }
            return AccountRecord(id: draft.id, displayName: name, upstreamBaseUrl: url, credential: credential)
        }
        if preview.sourceKind == "missing", let account = records.first {
            return .createConfiguration(account: account, incomingCredential: incomingSelection, defaultAccountId: defaultID)
        }
        if isImport {
            guard Set(records.map(\.id)) == Set(preview.accounts.map(\.id)) else { throw AccountFormError.changedImport }
            return .migrate(accounts: records, incomingCredential: incomingSelection, defaultAccountId: defaultID)
        }
        guard let account = records.first else { throw AccountFormError.credential }
        return .addAccount(account: account, incomingCredential: incoming, defaultAccountId: defaultIsPreserved ? nil : defaultID)
    }
    func validateDetails(_ draft: SetupPreview.Account) throws {
        var names = Set(preview.sourceKind == "accounts" ? preview.accounts.map { $0.displayName.lowercased() } : [])
        try validateDetails(draft, names: &names)
    }
    private func validateDetails(_ draft: SetupPreview.Account, names: inout Set<String>) throws {
        let name = draft.displayName
        guard !name.isEmpty, name.unicodeScalars.count <= 80,
              name == name.trimmingCharacters(in: .whitespacesAndNewlines),
              !name.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) }),
              names.insert(name.lowercased()).inserted else { throw AccountFormError.name }
        _ = try AccountRecord.normalizedUpstreamBaseURL(draft.upstreamBaseUrl)
    }
    mutating func useNewCredential(for accountID: String, keychainPath: String) throws {
        guard let index = accounts.firstIndex(where: { $0.id == accountID }),
              nativeAccountID == nil || nativeAccountID == accountID,
              !isImport || preview.accounts.first(where: { $0.id == accountID })?.credential == nil else { throw AccountFormError.credential }
        accounts[index].credential = .init(keychainPath: keychainPath, service: "codex-project-router", account: "account-\(accountID)")
        nativeAccountID = accountID
    }
    static func validReference(_ reference: CredentialReference) -> Bool {
        reference.keychainPath.hasPrefix("/") && [reference.keychainPath, reference.service, reference.account].allSatisfy {
            !$0.isEmpty && $0.utf16.count <= 1024 && !$0.unicodeScalars.contains(where: { CharacterSet.controlCharacters.contains($0) })
        }
    }
    func prepareSave(entry: inout AccountSecretEntry) throws -> (change: SetupChange, accountID: String?, secret: KeychainSecret?) {
        defer { entry.clear() }
        let change = try change()
        if let id = nativeAccountID {
            guard accounts.contains(where: { $0.id == id }),
                  !isImport || preview.accounts.first(where: { $0.id == id })?.credential == nil else { throw AccountFormError.credential }
        }
        return (change, nativeAccountID, nativeAccountID == nil ? nil : try entry.takeSecret())
    }
    static func bindingPreview(_ preview: SetupPreview, entries: [Inspection.Entry]) -> [String] {
        entries.compactMap { entry in
            guard let alias = entry.routeAlias else { return nil }
            let name = entry.name.isEmpty ? "Unresolved project \(entry.id)" : entry.name
            guard let target = preview.routeAccounts[alias] else { return "\(name) — Missing target; alias: \(alias)" }
            guard let target else { return "\(name) — Inherited label: \(alias)" }
            guard let account = preview.accounts.first(where: { $0.id == target }) else { return "\(name) — Missing target; alias: \(alias)" }
            return "\(name) — \(account.displayName); alias: \(alias)"
        }
    }
}

/// Decisions are in memory until a separately authorized controller Save.
enum AccountSetupStep: Equatable {
    case codexKey, accountDetails(String), accountKey(String), defaultAccount, review
}

@MainActor @Observable final class AccountSetupFlow {
    var form: AccountSetupForm {
        didSet {
            if step == .review { step = firstUnfinishedStep ?? .review }
        }
    }
    var secret = AccountSecretEntry()
    var confirmedCodexKey: CredentialReference? {
        guard form.incomingConfirmed, let reference = form.incomingSelection,
              AccountSetupForm.validReference(reference) else { return nil }
        return reference
    }
    private(set) var step: AccountSetupStep
    private var keyMethods: [String: SetupDraft.KeyMethod] = [:]
    var steps: [AccountSetupStep] {
        var result: [AccountSetupStep] = form.needsIncomingChoice ? [.codexKey] : []
        if form.isImport {
            result += form.preview.accounts.filter { $0.credential == nil }.map { .accountKey($0.id) }
        } else if form.intent == .add {
            for account in form.accounts { result += [.accountDetails(account.id), .accountKey(account.id)] }
        }
        if form.offersDefaultChoice { result.append(.defaultAccount) }
        return result + [.review]
    }
    init(preview: SetupPreview, intent: AccountSetupIntent) {
        form = AccountSetupForm(preview: preview, intent: intent)
        step = .review
        step = steps.first ?? .review
    }
    func next() throws {
        try validate(step)
        guard let index = steps.firstIndex(of: step), index + 1 < steps.count else { return }
        step = steps[index + 1]
    }
    func back() {
        guard let index = steps.firstIndex(of: step), index > 0 else { return }
        step = steps[index - 1]
    }
    func selectKeyMethod(_ method: SetupDraft.KeyMethod, for accountID: String) {
        guard let index = form.accounts.firstIndex(where: { $0.id == accountID }),
              !form.isImport || form.preview.accounts.first(where: { $0.id == accountID })?.credential == nil else { return }
        guard keyMethods[accountID] != method else { return }
        // The one pending native item cannot migrate to another account by changing a picker.
        if method == .newKey, let native = form.nativeAccountID, native != accountID { return }
        // A saved-key choice for another account does not own the pending pasted value.
        if form.nativeAccountID == nil || form.nativeAccountID == accountID { clearSecret() }
        keyMethods[accountID] = method
        if form.nativeAccountID == accountID { form.nativeAccountID = nil }
        form.accounts[index].credential = nil
    }
    func confirmCodexKey(_ reference: CredentialReference) {
        guard form.needsIncomingChoice else { return }
        form.incomingSelection = reference
        form.incomingConfirmed = AccountSetupForm.validReference(reference)
    }
    func confirmDefault(_ accountID: String) {
        guard form.offersDefaultChoice, form.defaultAccounts.contains(where: { $0.id == accountID }),
              accountKeysComplete else { return }
        form.defaultSelection = accountID
    }
    func keyMethod(for accountID: String) -> SetupDraft.KeyMethod? { keyMethods[accountID] }
    func clearSecret() { secret.clear() }

    /// Pausing ends the pasted value's lifetime, including when source validation fails.
    func makeDraft(id: UUID) throws -> SetupDraft {
        defer { clearSecret() }
        let source = try SetupDraft.Source(preview: form.preview)
        var draft = SetupDraft(id: id, intent: draftIntent, step: draftStep(step), destination: source.context.configPath, source: source)
        draft.accounts = form.defaultAccounts.map { account in
            let method = keyMethods[account.id] ?? (account.credential == nil ? nil : .savedItem)
            return .init(id: account.id, displayName: account.displayName, upstreamBaseURL: account.upstreamBaseUrl,
                         keyMethod: method, savedKeyReference: method == .newKey ? nil : account.credential,
                         newKeychainPath: method == .newKey ? account.credential?.keychainPath : nil)
        }
        if form.intent == .add { draft.pendingAccountID = form.accounts.first?.id }
        draft.originalKeyReference = form.incomingSelection
        draft.originalKeyConfirmed = form.incomingConfirmed
        draft.defaultAccountID = form.defaultSelection.isEmpty ? nil : form.defaultSelection
        draft.defaultConfirmed = !form.defaultSelection.isEmpty
        return draft
    }
    func restore(_ draft: SetupDraft, against preview: SetupPreview) throws {
        clearSecret()
        let source = try SetupDraft.Source(preview: preview)
        // Validate the complete draft envelope too; callers may hand us a value without decoding it.
        let decoded = try JSONDecoder().decode(SetupDraft.self, from: JSONEncoder().encode(draft))
        guard decoded.intent == draftIntent else { throw CompanionError.privateState }
        let sameSource = draft.source == source
        let sameIdentity = sameSource && source.incomingHint != nil
        var restored = AccountSetupForm(preview: preview, intent: form.intent)
        var methods: [String: SetupDraft.KeyMethod] = [:]
        if restored.isImport || restored.intent == .complete || restored.intent == .setDefault {
            guard !sameSource || Set(draft.accounts.map(\.id)) == Set(preview.accounts.map(\.id)) else { throw CompanionError.privateState }
            if sameSource, restored.isImport {
                for account in draft.accounts {
                    guard let index = restored.accounts.firstIndex(where: { $0.id == account.id }) else { throw CompanionError.privateState }
                    let original = restored.accounts[index]
                    guard account.displayName == original.displayName, account.upstreamBaseURL == original.upstreamBaseUrl,
                          original.credential == nil || account.savedKeyReference == original.credential else { throw AccountFormError.changedImport }
                    if original.credential == nil { restored.accounts[index].credential = account.savedKeyReference }
                    if let method = account.keyMethod { methods[account.id] = method }
                }
            }
        } else {
            let pendingID: String?
            if let explicitID = draft.pendingAccountID { pendingID = explicitID }
            else {
                // Older drafts have no role marker. Resume only when their own progress or
                // an unchanged source makes the pending account unambiguous.
                switch draft.step {
                case let .accountDetails(id), let .accountKey(id): pendingID = id
                default:
                    if draft.accounts.count == 1 { pendingID = draft.accounts.first?.id }
                    else if sameSource {
                        let additions = draft.accounts.filter { account in !preview.accounts.contains(where: { $0.id == account.id }) }
                        pendingID = additions.count == 1 ? additions.first?.id : nil
                    } else { pendingID = nil }
                }
            }
            guard let pendingID, !preview.accounts.contains(where: { $0.id == pendingID }),
                  let account = draft.accounts.first(where: { $0.id == pendingID }) else { throw CompanionError.privateState }
            restored.accounts = [.init(id: account.id, displayName: account.displayName, upstreamBaseUrl: account.upstreamBaseURL,
                                       credential: account.savedKeyReference, sourceAlias: nil)]
            if let method = account.keyMethod { methods[account.id] = method }
        }
        if restored.needsIncomingChoice {
            restored.incomingSelection = draft.originalKeyReference
            restored.incomingConfirmed = sameIdentity && draft.originalKeyConfirmed
        }
        if sameIdentity, draft.defaultConfirmed, let id = draft.defaultAccountID,
           restored.defaultAccounts.contains(where: { $0.id == id }), !methods.values.contains(.newKey) {
            restored.defaultSelection = id
        }
        for account in draft.accounts where methods[account.id] == .newKey {
            if let path = account.newKeychainPath { try restored.useNewCredential(for: account.id, keychainPath: path) }
        }
        keyMethods = methods
        form = restored
        // Never resume beyond a missing decision; new-key drafts deliberately need key re-entry.
        let savedStep = flowStep(draft.step)
        if let unfinished = firstUnfinishedStep,
           let unfinishedIndex = steps.firstIndex(of: unfinished),
           (steps.firstIndex(of: savedStep) ?? steps.count) >= unfinishedIndex {
            step = unfinished
        } else { step = steps.contains(savedStep) ? savedStep : steps.first ?? .review }
    }
    private var accountKeysComplete: Bool {
        form.accounts.allSatisfy { account in
            guard let reference = account.credential, AccountSetupForm.validReference(reference) else { return false }
            if keyMethods[account.id] == .newKey { return form.nativeAccountID == account.id && !secret.value.isEmpty }
            return true
        }
    }
    private var firstUnfinishedStep: AccountSetupStep? {
        steps.first { candidate in
            do { try validate(candidate); return false } catch { return true }
        }
    }
    private func validate(_ candidate: AccountSetupStep) throws {
        switch candidate {
        case .codexKey:
            guard confirmedCodexKey != nil else { throw AccountFormError.incoming }
        case let .accountDetails(id):
            guard let account = form.accounts.first(where: { $0.id == id }) else { throw AccountFormError.name }
            try form.validateDetails(account)
        case let .accountKey(id):
            guard let account = form.accounts.first(where: { $0.id == id }),
                  let reference = account.credential, AccountSetupForm.validReference(reference),
                  keyMethods[id] != nil else { throw AccountFormError.credential }
            if keyMethods[id] == .newKey {
                guard form.nativeAccountID == id else { throw AccountFormError.credential }
                let checked = try KeychainSecret(secret.value); checked.discard()
            }
        case .defaultAccount:
            guard accountKeysComplete, form.defaultAccounts.contains(where: { $0.id == form.defaultSelection }) else { throw AccountFormError.defaultChoice }
        case .review: _ = try form.change()
        }
    }
    private var draftIntent: SetupDraft.Intent {
        switch form.intent {
        case .add: return .add
        case .importConfiguration: return .importConfiguration
        case .setDefault: return .setDefault
        case .complete: return .complete
        }
    }
    private func draftStep(_ value: AccountSetupStep) -> SetupDraft.Step {
        switch value {
        case .codexKey: return .originalKey
        case let .accountDetails(id): return .accountDetails(accountID: id)
        case let .accountKey(id): return .accountKey(accountID: id)
        case .defaultAccount: return .defaultChoice
        case .review: return .review
        }
    }
    private func flowStep(_ value: SetupDraft.Step) -> AccountSetupStep {
        switch value {
        case .welcome, .originalKey: return .codexKey
        case let .accountDetails(id): return .accountDetails(id)
        case let .accountKey(id): return .accountKey(id)
        case .defaultChoice: return .defaultAccount
        case .review: return .review
        }
    }
}
