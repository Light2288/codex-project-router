import XCTest
import CompanionCore
@testable import CodexProjectRouter

@MainActor final class AccountSetupFlowTests: XCTestCase {
    private let first = "11111111-1111-4111-8111-111111111111"
    private let second = "22222222-2222-4222-8222-222222222222"
    private let incoming = CredentialReference(keychainPath: "/synthetic/incoming.keychain-db", service: "desktop", account: "original")
    private let outgoing = CredentialReference(keychainPath: "/synthetic/outgoing.keychain-db", service: "provider", account: "work")
    private func preview(_ kind: String = "missing", hint: Bool = true) -> SetupPreview {
        let account = SetupPreview.Account(id: first, displayName: "Original", upstreamBaseUrl: "https://direct.example/api/prefix", credential: kind == "missing" ? nil : outgoing, sourceAlias: "original-alias")
        return .init(context: .init(configPath: "/synthetic/config.json", codexHome: "/synthetic/codex", providerId: "synthetic", listenPort: 43123), configurationRevision: String(repeating: "a", count: 64), setupState: kind == "missing" ? "required" : "ready", sourceKind: kind, accounts: kind == "missing" ? [] : [account], routeAccounts: ["original-alias": first, "inherited": nil], incomingCredential: ["accounts", "enabled"].contains(kind) ? incoming : nil, defaultAccountId: kind == "accounts" ? first : nil, incomingHint: hint ? .init(service: "desktop", account: "original") : nil, originalDirect: account)
    }
    private func details(_ flow: AccountSetupFlow) {
        flow.form.accounts[0].displayName = "Work"
        flow.form.accounts[0].upstreamBaseUrl = "HTTPS://WORK.EXAMPLE:443/api/complete%2Fprefix/"
    }
    private func ready(_ flow: AccountSetupFlow, newKey: Bool = false) throws {
        flow.confirmCodexKey(incoming)
        try flow.next()
        details(flow); try flow.next()
        let id = flow.form.accounts[0].id
        flow.selectKeyMethod(newKey ? .newKey : .savedItem, for: id)
        if newKey {
            try flow.form.useNewCredential(for: id, keychainPath: "/synthetic/owned.keychain-db")
            flow.secret.value = "SYNTHETIC_FLOW_SENTINEL"
        } else { flow.form.accounts[0].credential = outgoing }
        try flow.next(); flow.confirmDefault(id); try flow.next()
    }
    func testConfirmedCodexKeyPredicateRetainsIndependentFlowAndSaveGuards() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add)
        try ready(flow)
        while flow.step != .codexKey { flow.back() }
        XCTAssertEqual(flow.confirmedCodexKey, incoming)
        let malformed = CredentialReference(keychainPath: "relative.keychain", service: "desktop", account: "original")
        for reference in [nil, malformed, incoming] as [CredentialReference?] {
            flow.form.incomingSelection = reference
            flow.form.incomingConfirmed = reference != incoming
            flow.form.defaultSelection = flow.form.accounts[0].id
            XCTAssertNil(flow.confirmedCodexKey)
            XCTAssertThrowsError(try flow.next()); XCTAssertEqual(flow.step, .codexKey)
            var entry = AccountSecretEntry()
            XCTAssertThrowsError(try flow.form.prepareSave(entry: &entry))
        }
        flow.confirmCodexKey(incoming); flow.confirmDefault(flow.form.accounts[0].id)
        XCTAssertEqual(flow.confirmedCodexKey, incoming)
        var entry = AccountSecretEntry()
        XCTAssertNoThrow(try flow.form.prepareSave(entry: &entry))
        try flow.next()
        XCTAssertEqual(flow.step, .accountDetails(flow.form.accounts[0].id))
    }

    func testNewKeyDraftRetainsCustomLocationWithEmptySecretOnResume() throws {
        let source = preview()
        let flow = AccountSetupFlow(preview: source, intent: .add)
        try ready(flow, newKey: true)
        let id = flow.form.accounts[0].id
        try flow.form.useNewCredential(for: id, keychainPath: "/synthetic/custom.keychain-db")
        let draft = try flow.makeDraft(id: UUID())
        XCTAssertEqual(draft.accounts[0].newKeychainPath, "/synthetic/custom.keychain-db")
        XCTAssertNil(draft.accounts[0].savedKeyReference)
        let decoded = try JSONDecoder().decode(SetupDraft.self, from: JSONEncoder().encode(draft))
        let restored = AccountSetupFlow(preview: source, intent: .add)
        try restored.restore(decoded, against: source)
        XCTAssertEqual(restored.form.accounts[0].credential?.keychainPath, "/synthetic/custom.keychain-db")
        XCTAssertEqual(restored.form.nativeAccountID, id); XCTAssertEqual(restored.secret.value, "")
        XCTAssertEqual(restored.step, .accountKey(id)); XCTAssertThrowsError(try restored.next())
        var invalid = draft; invalid.accounts[0].keyMethod = .savedItem
        XCTAssertThrowsError(try JSONDecoder().decode(SetupDraft.self, from: JSONEncoder().encode(invalid)))
    }
    func testPendingPastedValueBelongsOnlyToItsAccount() throws {
        var source = preview("legacy")
        source.accounts[0].credential = nil
        source.accounts.append(.init(id: second, displayName: "Second", upstreamBaseUrl: "https://second.example/v1", credential: nil, sourceAlias: nil))
        let flow = AccountSetupFlow(preview: source, intent: .importConfiguration)
        flow.selectKeyMethod(.newKey, for: first)
        try flow.form.useNewCredential(for: first, keychainPath: "/synthetic/owned.keychain-db")
        flow.secret.value = "SYNTHETIC_OWNED_VALUE"
        flow.selectKeyMethod(.savedItem, for: second)
        XCTAssertEqual(flow.secret.value, "SYNTHETIC_OWNED_VALUE")
        flow.selectKeyMethod(.newKey, for: second)
        XCTAssertEqual(flow.keyMethod(for: second), .savedItem)
        XCTAssertEqual(flow.form.nativeAccountID, first)
        XCTAssertEqual(flow.secret.value, "SYNTHETIC_OWNED_VALUE")
        flow.selectKeyMethod(.savedItem, for: first)
        XCTAssertEqual(flow.secret.value, ""); XCTAssertNil(flow.form.nativeAccountID)
    }
    func testFirstCreateIsBlankAndRequiresSeparateOriginalKeyDetailsKeyAndDefaultActions() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add)
        let id = flow.form.accounts[0].id
        XCTAssertEqual(flow.steps, [.codexKey, .accountDetails(id), .accountKey(id), .defaultAccount, .review])
        XCTAssertEqual(flow.form.accounts.count, 1)
        XCTAssertEqual(flow.form.accounts[0].displayName, ""); XCTAssertEqual(flow.form.accounts[0].upstreamBaseUrl, "")
        XCTAssertNil(flow.form.incomingSelection); XCTAssertEqual(flow.form.defaultSelection, "")
        XCTAssertThrowsError(try flow.next()); XCTAssertEqual(flow.step, .codexKey)
        flow.confirmCodexKey(incoming); try flow.next()
        XCTAssertThrowsError(try flow.next()); XCTAssertEqual(flow.step, .accountDetails(id))
        details(flow); try flow.next()
        XCTAssertThrowsError(try flow.next()); XCTAssertEqual(flow.step, .accountKey(id))
        flow.selectKeyMethod(.savedItem, for: id); flow.form.accounts[0].credential = outgoing; try flow.next()
        XCTAssertThrowsError(try flow.next()); flow.confirmDefault(id); try flow.next()
        guard case let .createConfiguration(account, selectedIncoming, selectedDefault) = try flow.form.change() else { return XCTFail("Expected creation") }
        XCTAssertEqual(account.upstreamBaseUrl, "https://work.example/api/complete%2Fprefix")
        XCTAssertEqual(selectedIncoming, incoming); XCTAssertEqual(selectedDefault, id)
    }
    func testOutgoingCanExplicitlyReuseOriginalButDoesNotImplicitlySelectIt() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add)
        flow.confirmCodexKey(incoming); try flow.next(); details(flow); try flow.next()
        XCTAssertNil(flow.form.accounts[0].credential)
        let id = flow.form.accounts[0].id
        flow.selectKeyMethod(.savedItem, for: id); flow.form.accounts[0].credential = incoming
        try flow.next(); flow.confirmDefault(id); try flow.next()
        guard case let .createConfiguration(account, original, _) = try flow.form.change() else { return XCTFail() }
        XCTAssertEqual(account.credential, original)
    }
    func testExistingAddDefaultAndCompletionDoNotResetOrDuplicateSavedAccounts() throws {
        let source = preview("accounts")
        let add = AccountSetupFlow(preview: source, intent: .add)
        let id = add.form.accounts[0].id
        XCTAssertEqual(add.steps, [.accountDetails(id), .accountKey(id), .review])
        details(add); try add.next(); add.selectKeyMethod(.savedItem, for: id); add.form.accounts[0].credential = outgoing; try add.next()
        guard case .addAccount = try add.form.change() else { return XCTFail() }
        let choose = AccountSetupFlow(preview: source, intent: .setDefault)
        XCTAssertEqual(choose.steps, [.defaultAccount, .review]); XCTAssertThrowsError(try choose.next())
        choose.confirmDefault(first); try choose.next()
        XCTAssertEqual(try choose.form.change(), .setDefault(defaultAccountId: first))
        var incomplete = source; incomplete.incomingCredential = nil; incomplete.defaultAccountId = nil
        let complete = AccountSetupFlow(preview: incomplete, intent: .complete)
        XCTAssertEqual(complete.steps, [.codexKey, .defaultAccount, .review]); XCTAssertEqual(complete.form.accounts, source.accounts)
        complete.confirmCodexKey(incoming); try complete.next(); complete.confirmDefault(first); try complete.next()
        XCTAssertEqual(try complete.form.change(), .setDefault(defaultAccountId: first, incomingCredential: incoming))
    }
    func testIncompleteAddRequiresExplicitDefaultAndCanChooseExistingOrNewAccount() throws {
        for existing in [false, true] {
            var source = preview("accounts"); source.incomingCredential = nil; source.defaultAccountId = nil
            if !existing { source.accounts = []; source.routeAccounts = [:] }
            let flow = AccountSetupFlow(preview: source, intent: .add)
            let id = flow.form.accounts[0].id
            XCTAssertEqual(flow.steps, [.codexKey, .accountDetails(id), .accountKey(id), .defaultAccount, .review])
            flow.confirmCodexKey(incoming); try flow.next(); details(flow); try flow.next()
            flow.selectKeyMethod(.savedItem, for: id); flow.form.accounts[0].credential = outgoing; try flow.next()
            XCTAssertThrowsError(try flow.form.change())
            flow.confirmDefault(existing ? first : id); try flow.next()
            guard case let .addAccount(_, original, chosen) = try flow.form.change() else { return XCTFail() }
            XCTAssertEqual(original, incoming); XCTAssertEqual(chosen, existing ? first : id)
            let draft = try flow.makeDraft(id: UUID())
            _ = try JSONDecoder().decode(SetupDraft.self, from: JSONEncoder().encode(draft))
        }
    }
    func testImportPreservesEveryPairAliasAndIDAndOnlyRequestsMissingKeys() throws {
        var source = preview("enabled")
        source.accounts.append(.init(id: second, displayName: "Second", upstreamBaseUrl: "https://second.example/full/prefix", credential: nil, sourceAlias: "second-alias"))
        source.routeAccounts["second-alias"] = second
        let flow = AccountSetupFlow(preview: source, intent: .importConfiguration)
        XCTAssertEqual(flow.steps, [.accountKey(second), .defaultAccount, .review])
        XCTAssertEqual(flow.form.accounts, source.accounts)
        XCTAssertThrowsError(try flow.form.useNewCredential(for: first, keychainPath: "/synthetic/new.keychain-db"))
        flow.selectKeyMethod(.savedItem, for: second); flow.form.accounts[1].credential = incoming
        try flow.next(); flow.confirmDefault(second); try flow.next()
        guard case let .migrate(accounts, original, selected) = try flow.form.change() else { return XCTFail() }
        XCTAssertEqual(accounts.map(\.id), [first, second]); XCTAssertEqual(accounts[0].credential, outgoing)
        XCTAssertEqual(original, incoming); XCTAssertEqual(selected, second); XCTAssertEqual(flow.form.preview.routeAccounts, source.routeAccounts)
        flow.form.incomingSelection = outgoing; XCTAssertThrowsError(try flow.form.change())
    }
    func testSecretSurvivesNavigationButNeverDraftAndMustBeReenteredAfterRestore() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add); try ready(flow, newKey: true)
        flow.back(); XCTAssertEqual(flow.secret.value, "SYNTHETIC_FLOW_SENTINEL"); try flow.next()
        let draft = try flow.makeDraft(id: UUID())
        XCTAssertEqual(flow.secret.value, "", "Finishing later ends the entry lifetime")
        let data = try JSONEncoder().encode(draft)
        XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("SYNTHETIC_FLOW_SENTINEL"))
        XCTAssertNil(draft.accounts[0].savedKeyReference)
        let resumed = AccountSetupFlow(preview: preview(), intent: .add); try resumed.restore(draft, against: preview())
        XCTAssertEqual(resumed.form.accounts[0].id, flow.form.accounts[0].id)
        XCTAssertEqual(resumed.form.accounts[0].displayName, "Work"); XCTAssertEqual(resumed.secret.value, "")
        XCTAssertEqual(resumed.step, .accountKey(flow.form.accounts[0].id))
        XCTAssertThrowsError(try resumed.form.prepareSave(entry: &resumed.secret))
    }
    func testChangingKeyMethodAndConsumedSaveClearSecretOnSuccessAndFailure() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add); try ready(flow, newKey: true)
        let id = flow.form.accounts[0].id
        flow.selectKeyMethod(.savedItem, for: id)
        XCTAssertEqual(flow.secret.value, ""); XCTAssertNil(flow.form.nativeAccountID); XCTAssertNil(flow.form.accounts[0].credential)
        flow.selectKeyMethod(.newKey, for: id); try flow.form.useNewCredential(for: id, keychainPath: "/synthetic/new.keychain-db")
        flow.secret.value = "SYNTHETIC_FLOW_SENTINEL"; flow.confirmDefault(id)
        let submission = try flow.form.prepareSave(entry: &flow.secret)
        XCTAssertEqual(flow.secret.value, ""); XCTAssertNotNil(submission.secret); submission.secret?.discard()
        flow.secret.value = "SYNTHETIC_FLOW_SENTINEL"; flow.form.accounts[0].displayName = ""
        XCTAssertThrowsError(try flow.form.prepareSave(entry: &flow.secret)); XCTAssertEqual(flow.secret.value, "")
        flow.secret.value = "SYNTHETIC_FLOW_SENTINEL"; flow.clearSecret(); XCTAssertEqual(flow.secret.value, "")
    }
    func testSourceChangesAndUnknownIdentityInvalidateConfirmationsWithoutErasingTypedFields() throws {
        for mutation in ["revision", "context", "hint", "unknown"] {
            let flow = AccountSetupFlow(preview: preview(), intent: .add); try ready(flow)
            let draft = try flow.makeDraft(id: UUID())
            var fresh = preview()
            switch mutation {
            case "revision": fresh.configurationRevision = String(repeating: "b", count: 64)
            case "context": fresh.context.providerId = "changed"
            case "hint": fresh.incomingHint?.account = "changed"
            default: fresh.incomingHint = nil
            }
            let resumed = AccountSetupFlow(preview: fresh, intent: .add); try resumed.restore(draft, against: fresh)
            XCTAssertEqual(resumed.step, .codexKey); XCTAssertFalse(resumed.form.incomingConfirmed)
            XCTAssertNil(resumed.confirmedCodexKey)
            XCTAssertEqual(resumed.form.defaultSelection, ""); XCTAssertEqual(resumed.form.accounts[0].displayName, "Work")
            XCTAssertThrowsError(try resumed.form.change())
        }
    }
    func testChangedSourceRemovalKeepsPendingAccountIdentityWithoutReplayingRemovedAccounts() throws {
        var source = preview("accounts"); source.incomingCredential = nil; source.defaultAccountId = nil
        let flow = AccountSetupFlow(preview: source, intent: .add); try ready(flow)
        let pendingID = flow.form.accounts[0].id
        let draft = try flow.makeDraft(id: UUID())
        XCTAssertEqual(draft.accounts.map(\.id), [first, pendingID])
        var fresh = source; fresh.configurationRevision = String(repeating: "b", count: 64)
        fresh.accounts = []; fresh.routeAccounts = [:]
        let resumed = AccountSetupFlow(preview: fresh, intent: .add)
        try resumed.restore(draft, against: fresh)
        XCTAssertEqual(resumed.form.accounts.map(\.id), [pendingID])
        XCTAssertEqual(resumed.form.accounts[0].displayName, "Work")
        XCTAssertEqual(resumed.form.accounts[0].upstreamBaseUrl, "HTTPS://WORK.EXAMPLE:443/api/complete%2Fprefix/")
        XCTAssertEqual(resumed.form.preview.accounts, [])
        XCTAssertEqual(resumed.form.preview.routeAccounts, [:])
        XCTAssertFalse(resumed.form.incomingConfirmed); XCTAssertEqual(resumed.form.defaultSelection, "")
        XCTAssertEqual(resumed.step, .codexKey)
        resumed.confirmCodexKey(incoming); try resumed.next(); try resumed.next(); try resumed.next()
        resumed.confirmDefault(pendingID); try resumed.next()
        guard case let .addAccount(account, original, chosen) = try resumed.form.change() else { return XCTFail() }
        XCTAssertEqual(account.id, pendingID); XCTAssertEqual(original, incoming); XCTAssertEqual(chosen, pendingID)
    }
    func testLegacyDraftRestoresOnlyWithUnambiguousPendingAccountEvidence() throws {
        let source = preview("accounts"), flow = AccountSetupFlow(preview: preview("accounts"), intent: .add)
        details(flow); try flow.next()
        let pendingID = flow.form.accounts[0].id
        flow.selectKeyMethod(.savedItem, for: pendingID); flow.form.accounts[0].credential = outgoing; try flow.next()
        var legacy = try flow.makeDraft(id: UUID()); legacy.pendingAccountID = nil
        let unchanged = AccountSetupFlow(preview: source, intent: .add)
        try unchanged.restore(legacy, against: source)
        XCTAssertEqual(unchanged.form.accounts.map(\.id), [pendingID])
        var fresh = source; fresh.configurationRevision = String(repeating: "b", count: 64)
        fresh.accounts = []; fresh.defaultAccountId = nil; fresh.routeAccounts = [:]
        let ambiguous = AccountSetupFlow(preview: fresh, intent: .add)
        XCTAssertThrowsError(try ambiguous.restore(legacy, against: fresh))
        legacy.step = .accountDetails(accountID: pendingID)
        let explicitProgress = AccountSetupFlow(preview: fresh, intent: .add)
        try explicitProgress.restore(legacy, against: fresh)
        XCTAssertEqual(explicitProgress.form.accounts.map(\.id), [pendingID])
        XCTAssertEqual(explicitProgress.form.preview.accounts, [])
    }
    func testRestoreRefusesPendingAccountAlreadyPresentInFreshPreview() throws {
        let source = preview("accounts"), flow = AccountSetupFlow(preview: preview("accounts"), intent: .add)
        details(flow)
        let pending = flow.form.accounts[0]
        let draft = try flow.makeDraft(id: UUID())
        var fresh = source; fresh.configurationRevision = String(repeating: "b", count: 64)
        fresh.accounts.append(.init(id: pending.id, displayName: "Work", upstreamBaseUrl: "https://work.example/api/complete%2Fprefix", credential: outgoing, sourceAlias: nil))
        let resumed = AccountSetupFlow(preview: fresh, intent: .add)
        XCTAssertThrowsError(try resumed.restore(draft, against: fresh))
    }
    func testChangedImportUsesFreshPreviewInsteadOfReplayingDraftMappings() throws {
        let flow = AccountSetupFlow(preview: preview("enabled"), intent: .importConfiguration)
        flow.confirmDefault(first); try flow.next()
        let draft = try flow.makeDraft(id: UUID())
        var fresh = preview("enabled"); fresh.configurationRevision = String(repeating: "b", count: 64)
        fresh.accounts[0].credential = incoming; fresh.routeAccounts = ["fresh-alias": nil]
        let resumed = AccountSetupFlow(preview: fresh, intent: .importConfiguration); try resumed.restore(draft, against: fresh)
        XCTAssertEqual(resumed.form.accounts, fresh.accounts); XCTAssertEqual(resumed.form.preview.routeAccounts, fresh.routeAccounts)
        XCTAssertEqual(resumed.step, .defaultAccount); XCTAssertThrowsError(try resumed.form.change())
    }
    func testChangingAccountOrOriginalChoiceInvalidatesDefaultAndReviewOnly() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add); try ready(flow)
        flow.form.accounts[0].displayName = "Renamed"
        XCTAssertEqual(flow.form.defaultSelection, ""); XCTAssertTrue(flow.form.incomingConfirmed)
        XCTAssertThrowsError(try flow.form.change()); XCTAssertEqual(flow.form.accounts[0].upstreamBaseUrl, "HTTPS://WORK.EXAMPLE:443/api/complete%2Fprefix/")
        flow.confirmDefault(flow.form.accounts[0].id); flow.confirmCodexKey(outgoing)
        XCTAssertEqual(flow.form.defaultSelection, ""); XCTAssertEqual(flow.form.accounts[0].displayName, "Renamed")
    }
    func testUnconfirmingOriginalInvalidatesDefaultAndPreservedImportCannotClaimNativeCreation() throws {
        let flow = AccountSetupFlow(preview: preview(), intent: .add); try ready(flow)
        flow.form.incomingConfirmed = false
        XCTAssertEqual(flow.form.defaultSelection, "")
        var imported = AccountSetupForm(preview: preview("enabled"), intent: .importConfiguration)
        imported.defaultSelection = first; imported.nativeAccountID = first
        var entry = AccountSecretEntry(); entry.value = "SYNTHETIC_FLOW_SENTINEL"
        XCTAssertThrowsError(try imported.prepareSave(entry: &entry))
        XCTAssertEqual(entry.value, "")
    }
    func testCompletionWithSavedDefaultOnlyRequestsMissingOriginalAndAddsNothing() throws {
        var source = preview("accounts"); source.incomingCredential = nil
        let flow = AccountSetupFlow(preview: source, intent: .complete)
        XCTAssertEqual(flow.steps, [.codexKey, .review])
        flow.confirmCodexKey(incoming); try flow.next()
        XCTAssertEqual(try flow.form.change(), .setDefault(defaultAccountId: first, incomingCredential: incoming))
    }
    func testDraftProjectionRejectsInvalidSourceMetadataAndOneNewItemLimitIsPreserved() throws {
        var invalid = preview(); invalid.configurationRevision = "unknown"
        let flow = AccountSetupFlow(preview: invalid, intent: .add)
        XCTAssertThrowsError(try flow.makeDraft(id: UUID()))
        var source = preview("legacy"); source.accounts[0].credential = nil
        source.accounts.append(.init(id: second, displayName: "Second", upstreamBaseUrl: "https://second.example", credential: nil, sourceAlias: nil))
        let imported = AccountSetupFlow(preview: source, intent: .importConfiguration)
        imported.selectKeyMethod(.newKey, for: first); try imported.form.useNewCredential(for: first, keychainPath: "/synthetic/new.keychain-db")
        XCTAssertThrowsError(try imported.form.useNewCredential(for: second, keychainPath: "/synthetic/new.keychain-db"))
    }
}
