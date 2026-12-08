import Foundation

/// Non-secret unfinished form state. This is never a runnable router configuration.
public struct SetupDraft: Codable, Equatable {
    public enum Intent: String, Codable { case add, importConfiguration, setDefault, complete }
    public enum KeyMethod: String, Codable { case savedItem, newKey }
    public enum Step: Codable, Equatable {
        case welcome, originalKey, accountDetails(accountID: String), accountKey(accountID: String), defaultChoice, review
        private enum CodingKeys: String, CodingKey { case kind, accountID }
        public init(from decoder: Decoder) throws {
            try draftKeys(decoder, allowed: ["kind", "accountID"])
            let c = try decoder.container(keyedBy: CodingKeys.self), kind = try c.decode(String.self, forKey: .kind)
            switch kind {
            case "accountDetails": self = .accountDetails(accountID: try c.decode(String.self, forKey: .accountID))
            case "accountKey": self = .accountKey(accountID: try c.decode(String.self, forKey: .accountID))
            default:
                guard !c.contains(.accountID) else { throw CompanionError.privateState }
                switch kind {
                case "welcome": self = .welcome
                case "originalKey": self = .originalKey
                case "defaultChoice": self = .defaultChoice
                case "review": self = .review
                default: throw CompanionError.privateState
                }
            }
        }
        public func encode(to encoder: Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            let kind: String
            switch self {
            case .welcome: kind = "welcome"
            case .originalKey: kind = "originalKey"
            case let .accountDetails(id): kind = "accountDetails"; try c.encode(id, forKey: .accountID)
            case let .accountKey(id): kind = "accountKey"; try c.encode(id, forKey: .accountID)
            case .defaultChoice: kind = "defaultChoice"
            case .review: kind = "review"
            }
            try c.encode(kind, forKey: .kind)
        }
    }
    public struct Account: Codable, Equatable {
        public let id: String
        public var displayName: String, upstreamBaseURL: String
        public var keyMethod: KeyMethod?
        public var savedKeyReference: CredentialReference?
        public var newKeychainPath: String?
        public init(id: String, displayName: String = "", upstreamBaseURL: String = "", keyMethod: KeyMethod? = nil, savedKeyReference: CredentialReference? = nil, newKeychainPath: String? = nil) {
            self.id = id; self.displayName = displayName; self.upstreamBaseURL = upstreamBaseURL
            self.keyMethod = keyMethod; self.savedKeyReference = savedKeyReference; self.newKeychainPath = newKeychainPath
        }
        private enum CodingKeys: String, CodingKey { case id, displayName, upstreamBaseURL, keyMethod, savedKeyReference, newKeychainPath }
        public init(from decoder: Decoder) throws {
            try draftKeys(decoder, allowed: ["id", "displayName", "upstreamBaseURL", "keyMethod", "savedKeyReference", "newKeychainPath"])
            let c = try decoder.container(keyedBy: CodingKeys.self)
            if c.contains(.savedKeyReference), try !c.decodeNil(forKey: .savedKeyReference) { try draftReferenceKeys(c.superDecoder(forKey: .savedKeyReference)) }
            self.init(id: try c.decode(String.self, forKey: .id), displayName: try c.decode(String.self, forKey: .displayName), upstreamBaseURL: try c.decode(String.self, forKey: .upstreamBaseURL), keyMethod: try c.decodeIfPresent(KeyMethod.self, forKey: .keyMethod), savedKeyReference: try c.decodeIfPresent(CredentialReference.self, forKey: .savedKeyReference), newKeychainPath: try c.decodeIfPresent(String.self, forKey: .newKeychainPath))
            guard isValid else { throw CompanionError.privateState }
        }
        fileprivate var isValid: Bool {
            draftIdentifier(id) && !displayName.contains("\0") && !upstreamBaseURL.contains("\0") &&
                (savedKeyReference == nil || savedKeyReference!.isValid) && (keyMethod != .newKey || savedKeyReference == nil) &&
                (newKeychainPath == nil || (keyMethod == .newKey && draftPath(newKeychainPath!)))
        }
    }
    public struct Source: Codable, Equatable {
        public let context: ActivationContext, configurationRevision: String, sourceKind: String
        public let incomingHint: SetupPreview.IncomingHint?
        public let originalDirectURL: String
        public init(preview: SetupPreview) throws {
            context = preview.context; configurationRevision = preview.configurationRevision; sourceKind = preview.sourceKind
            incomingHint = preview.incomingHint; originalDirectURL = preview.originalDirect.upstreamBaseUrl
            func validAccount(_ account: SetupPreview.Account) -> Bool {
                UUID(uuidString: account.id) != nil && !account.displayName.isEmpty && account.displayName.unicodeScalars.count <= 80 &&
                    account.displayName == account.displayName.trimmingCharacters(in: .whitespacesAndNewlines) &&
                    !account.displayName.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains) &&
                    (try? AccountRecord.normalizedUpstreamBaseURL(account.upstreamBaseUrl)) == account.upstreamBaseUrl &&
                    (account.credential == nil || account.credential!.isValid)
            }
            guard isValid, ["ready", "required", "migration_required"].contains(preview.setupState), validAccount(preview.originalDirect),
                  preview.accounts.allSatisfy(validAccount), Set(preview.accounts.map(\.id)).count == preview.accounts.count,
                  preview.incomingCredential == nil || preview.incomingCredential!.isValid,
                  preview.defaultAccountId == nil || preview.accounts.contains(where: { $0.id == preview.defaultAccountId }),
                  preview.routeAccounts.values.allSatisfy({ $0 == nil || UUID(uuidString: $0!) != nil }) else { throw CompanionError.privateState }
        }
        private enum CodingKeys: String, CodingKey { case context, configurationRevision, sourceKind, incomingHint, originalDirectURL }
        public init(from decoder: Decoder) throws {
            try draftKeys(decoder, allowed: ["context", "configurationRevision", "sourceKind", "incomingHint", "originalDirectURL"])
            let c = try decoder.container(keyedBy: CodingKeys.self)
            try draftKeys(c.superDecoder(forKey: .context), allowed: ["configPath", "codexHome", "providerId", "listenPort"])
            if c.contains(.incomingHint), try !c.decodeNil(forKey: .incomingHint) { try draftKeys(c.superDecoder(forKey: .incomingHint), allowed: ["service", "account", "keychainPath"]) }
            context = try c.decode(ActivationContext.self, forKey: .context)
            configurationRevision = try c.decode(String.self, forKey: .configurationRevision); sourceKind = try c.decode(String.self, forKey: .sourceKind)
            incomingHint = try c.decodeIfPresent(SetupPreview.IncomingHint.self, forKey: .incomingHint); originalDirectURL = try c.decode(String.self, forKey: .originalDirectURL)
            guard isValid else { throw CompanionError.privateState }
        }
        fileprivate var isValid: Bool {
            draftPath(context.configPath) && draftPath(context.codexHome) && (1...65535).contains(context.listenPort) &&
                context.providerId.range(of: "^[a-zA-Z0-9_-]+$", options: .regularExpression) != nil &&
                configurationRevision.range(of: "^[a-f0-9]{64}$", options: .regularExpression) != nil &&
                ["missing", "legacy", "enabled", "accounts"].contains(sourceKind) &&
                (try? AccountRecord.normalizedUpstreamBaseURL(originalDirectURL)) == originalDirectURL &&
                (incomingHint == nil || (draftIdentifier(incomingHint!.service) && draftIdentifier(incomingHint!.account) &&
                    (incomingHint!.keychainPath == nil || draftPath(incomingHint!.keychainPath!))))
        }
    }
    public var schemaVersion = 1
    public let id: UUID
    public var intent: Intent { didSet { if intent != oldValue { invalidateConfirmations() } } }
    public var step: Step
    public var destination: String? { didSet { if destination != oldValue { invalidateConfirmations() } } }
    public var source: Source? { didSet { if source != oldValue { invalidateConfirmations() } } }
    public var accounts: [Account] = [] { didSet { if accounts != oldValue { defaultConfirmed = false } } }
    /// Identifies the one editable addition independently of accounts preserved in a source preview.
    public var pendingAccountID: String? { didSet { if pendingAccountID != oldValue { invalidateConfirmations() } } }
    public var originalKeyReference: CredentialReference? { didSet { if originalKeyReference != oldValue { originalKeyConfirmed = false } } }
    public var originalKeyConfirmed = false
    public var defaultAccountID: String? { didSet { if defaultAccountID != oldValue { defaultConfirmed = false } } }
    public var defaultConfirmed = false
    public init(id: UUID = UUID(), intent: Intent, step: Step = .welcome, destination: String? = nil, source: Source? = nil) {
        self.id = id; self.intent = intent; self.step = step; self.destination = destination; self.source = source
    }
    public mutating func revalidateSource(preview: SetupPreview) throws {
        source = try Source(preview: preview)
        if source?.incomingHint == nil { originalKeyConfirmed = false }
    }
    private mutating func invalidateConfirmations() { originalKeyConfirmed = false; defaultConfirmed = false }
    private enum CodingKeys: String, CodingKey { case schemaVersion, id, intent, step, destination, source, accounts, pendingAccountID, originalKeyReference, originalKeyConfirmed, defaultAccountID, defaultConfirmed }
    public init(from decoder: Decoder) throws {
        try draftKeys(decoder, allowed: ["schemaVersion", "id", "intent", "step", "destination", "source", "accounts", "pendingAccountID", "originalKeyReference", "originalKeyConfirmed", "defaultAccountID", "defaultConfirmed"])
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if c.contains(.originalKeyReference), try !c.decodeNil(forKey: .originalKeyReference) { try draftReferenceKeys(c.superDecoder(forKey: .originalKeyReference)) }
        self.init(id: try c.decode(UUID.self, forKey: .id), intent: try c.decode(Intent.self, forKey: .intent), step: try c.decode(Step.self, forKey: .step), destination: try c.decodeIfPresent(String.self, forKey: .destination), source: try c.decodeIfPresent(Source.self, forKey: .source))
        schemaVersion = try c.decode(Int.self, forKey: .schemaVersion); accounts = try c.decode([Account].self, forKey: .accounts)
        pendingAccountID = try c.decodeIfPresent(String.self, forKey: .pendingAccountID)
        originalKeyReference = try c.decodeIfPresent(CredentialReference.self, forKey: .originalKeyReference)
        originalKeyConfirmed = try c.decode(Bool.self, forKey: .originalKeyConfirmed)
        defaultAccountID = try c.decodeIfPresent(String.self, forKey: .defaultAccountID); defaultConfirmed = try c.decode(Bool.self, forKey: .defaultConfirmed)
        guard isValid else { throw CompanionError.privateState }
    }
    var isValid: Bool {
        guard schemaVersion == 1, destination == nil || draftPath(destination!), source == nil || source!.isValid,
              source == nil || destination == nil || source!.context.configPath == destination,
              accounts.allSatisfy(\.isValid), Set(accounts.map(\.id)).count == accounts.count,
              originalKeyReference == nil || originalKeyReference!.isValid, !originalKeyConfirmed || originalKeyReference != nil,
              defaultAccountID == nil || accounts.contains(where: { $0.id == defaultAccountID }) else { return false }
        if let pendingAccountID {
            guard intent == .add, UUID(uuidString: pendingAccountID) != nil,
                  accounts.contains(where: { $0.id == pendingAccountID }) else { return false }
            switch step {
            case let .accountDetails(id), let .accountKey(id): guard id == pendingAccountID else { return false }
            default: break
            }
        }
        if let source {
            switch intent {
            case .importConfiguration: guard ["legacy", "enabled"].contains(source.sourceKind) else { return false }
            case .setDefault: guard source.sourceKind == "accounts" else { return false }
            case .add, .complete: guard ["missing", "accounts"].contains(source.sourceKind) else { return false }
            }
        }
        switch step {
        case let .accountDetails(id), let .accountKey(id): return accounts.contains { $0.id == id }
        default: return true
        }
    }
}

private struct DraftKey: CodingKey {
    var stringValue: String
    init?(stringValue: String) { self.stringValue = stringValue }
    var intValue: Int? { nil }
    init?(intValue: Int) { return nil }
}
private func draftKeys(_ decoder: Decoder, allowed: Set<String>) throws {
    let c = try decoder.container(keyedBy: DraftKey.self)
    guard Set(c.allKeys.map(\.stringValue)).isSubset(of: allowed) else { throw CompanionError.privateState }
}
private func draftReferenceKeys(_ decoder: Decoder) throws { try draftKeys(decoder, allowed: ["keychainPath", "service", "account"]) }
private func draftIdentifier(_ value: String) -> Bool {
    !value.isEmpty && value.utf16.count <= 1024 && !value.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains)
}
private func draftPath(_ value: String) -> Bool {
    draftIdentifier(value) && value.hasPrefix("/") && !value.split(separator: "/").contains(where: { $0 == "." || $0 == ".." })
}
