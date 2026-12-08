import XCTest
@testable import CompanionCore

final class SetupDraftTests: XCTestCase {
    static let reference = CredentialReference(keychainPath: "/private/synthetic.keychain-db", service: "synthetic", account: "original")
    static func preview(kind: String = "missing", hint: Bool = true) -> SetupPreview {
        .init(context: .init(configPath: "/private/synthetic/config.json", codexHome: "/private/synthetic/codex", providerId: "synthetic", listenPort: 43123), configurationRevision: String(repeating: "a", count: 64), setupState: kind == "missing" ? "required" : "ready", sourceKind: kind, accounts: [], routeAccounts: [:], incomingCredential: nil, defaultAccountId: nil, incomingHint: hint ? .init(service: "synthetic", account: "original") : nil, originalDirect: .init(id: "11111111-1111-4111-8111-111111111111", displayName: "Original", upstreamBaseUrl: "https://example.invalid/api", credential: nil, sourceAlias: nil))
    }
    static func draft(hint: Bool = true) throws -> SetupDraft {
        var draft = SetupDraft(intent: .add, step: .accountDetails(accountID: "imported-stable-id"), destination: "/private/synthetic/config.json", source: try .init(preview: preview(hint: hint)))
        draft.accounts = [.init(id: "imported-stable-id", displayName: "Unfinished ", upstreamBaseURL: "https://", keyMethod: .savedItem, savedKeyReference: reference)]
        draft.originalKeyReference = reference; draft.originalKeyConfirmed = true
        draft.defaultAccountID = "imported-stable-id"; draft.defaultConfirmed = true
        return draft
    }
    func testRoundTripPreservesIncompleteFieldsStableIDsAndExplicitChoices() throws {
        let draft = try Self.draft()
        let data = try JSONEncoder().encode(draft)
        XCTAssertEqual(try JSONDecoder().decode(SetupDraft.self, from: data), draft)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(Set(json.keys), ["schemaVersion", "id", "intent", "step", "destination", "source", "accounts", "originalKeyReference", "originalKeyConfirmed", "defaultAccountID", "defaultConfirmed"])
        let account = try XCTUnwrap((json["accounts"] as? [[String: Any]])?.first)
        XCTAssertEqual(Set(account.keys), ["id", "displayName", "upstreamBaseURL", "keyMethod", "savedKeyReference"])
        let source = try XCTUnwrap(json["source"] as? [String: Any])
        XCTAssertEqual(Set(source.keys), ["context", "configurationRevision", "sourceKind", "incomingHint", "originalDirectURL"])
    }
    func testExplicitPendingAccountIdentityRoundTripsAndOldDraftEnvelopeStillDecodes() throws {
        let oldData = try JSONEncoder().encode(Self.draft())
        _ = try JSONDecoder().decode(SetupDraft.self, from: oldData)
        var original = try XCTUnwrap(JSONSerialization.jsonObject(with: oldData) as? [String: Any])
        let pending = "22222222-2222-4222-8222-222222222222"
        original["accounts"] = [["id": "11111111-1111-4111-8111-111111111111", "displayName": "Preserved", "upstreamBaseURL": "https://preserved.invalid"], ["id": pending, "displayName": "Typed pending", "upstreamBaseURL": "https://pending.invalid"]]
        original["step"] = ["kind": "review"]; original["defaultAccountID"] = pending
        original["pendingAccountID"] = pending
        let decoded = try JSONDecoder().decode(SetupDraft.self, from: JSONSerialization.data(withJSONObject: original))
        let encoded = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(decoded)) as? [String: Any])
        XCTAssertEqual(encoded["pendingAccountID"] as? String, pending)
        XCTAssertEqual(decoded.accounts.map(\.id), ["11111111-1111-4111-8111-111111111111", pending])
    }
    func testPendingAccountIdentityRejectsMissingMalformedWrongIntentAndConflictingStep() throws {
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(Self.draft())) as? [String: Any])
        for fixture in ["missing", "malformed", "wrongType", "intent", "step"] {
            var json = original
            let pending = "22222222-2222-4222-8222-222222222222"
            json["accounts"] = [["id": "11111111-1111-4111-8111-111111111111", "displayName": "Preserved", "upstreamBaseURL": ""], ["id": pending, "displayName": "Pending", "upstreamBaseURL": ""]]
            json["step"] = ["kind": "review"]; json["defaultAccountID"] = pending
            json["pendingAccountID"] = pending
            switch fixture {
            case "missing": json["pendingAccountID"] = "33333333-3333-4333-8333-333333333333"
            case "malformed":
                json["pendingAccountID"] = "invalid"; json["defaultAccountID"] = "invalid"
                json["accounts"] = [["id": "invalid", "displayName": "Pending", "upstreamBaseURL": ""]]
            case "wrongType": json["pendingAccountID"] = 42
            case "intent": json["intent"] = "complete"
            default: json["step"] = ["kind": "accountDetails", "accountID": "11111111-1111-4111-8111-111111111111"]
            }
            XCTAssertThrowsError(try JSONDecoder().decode(SetupDraft.self, from: JSONSerialization.data(withJSONObject: json)), fixture)
        }
    }
    func testStrictDecodeRejectsUnknownFieldsAtEveryNestedBoundary() throws {
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(Self.draft())) as? [String: Any])
        for location in ["root", "source", "context", "incomingHint", "account", "savedKeyReference", "originalKeyReference", "step"] {
            var json = original
            switch location {
            case "root": json["secret"] = "synthetic-forbidden"
            case "source", "originalKeyReference", "step": var nested = json[location] as! [String: Any]; nested["secret"] = "synthetic-forbidden"; json[location] = nested
            case "context", "incomingHint": var source = json["source"] as! [String: Any]; var nested = source[location] as! [String: Any]; nested["unknown"] = true; source[location] = nested; json["source"] = source
            default:
                var accounts = json["accounts"] as! [[String: Any]]
                if location == "account" { accounts[0]["secret"] = "synthetic-forbidden" }
                else { var ref = accounts[0]["savedKeyReference"] as! [String: Any]; ref["unknown"] = true; accounts[0]["savedKeyReference"] = ref }
                json["accounts"] = accounts
            }
            XCTAssertThrowsError(try JSONDecoder().decode(SetupDraft.self, from: JSONSerialization.data(withJSONObject: json)), location)
        }
    }
    func testInvalidVersionsReferencesAndSourceKindsCannotDecode() throws {
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(Self.draft())) as? [String: Any])
        for fixture in ["version", "reference", "kind", "revision", "stepAccount", "defaultAccount", "intent", "destination"] {
            var json = original
            switch fixture {
            case "version": json["schemaVersion"] = 2
            case "reference": var ref = json["originalKeyReference"] as! [String: Any]; ref["keychainPath"] = "relative"; json["originalKeyReference"] = ref
            case "kind", "revision": var source = json["source"] as! [String: Any]; source[fixture == "kind" ? "sourceKind" : "configurationRevision"] = "unknown"; json["source"] = source
            case "stepAccount": json["step"] = ["kind": "accountDetails", "accountID": "missing-id"]
            case "intent": json["intent"] = "importConfiguration"
            case "destination": json["destination"] = "/private/other/config.json"
            default: json["defaultAccountID"] = "missing-id"
            }
            XCTAssertThrowsError(try JSONDecoder().decode(SetupDraft.self, from: JSONSerialization.data(withJSONObject: json)), fixture)
        }
    }
    func testSourceConstructionRejectsUnvalidatedPreviewAndKeepsOnlyIdentity() throws {
        for fixture in ["kind", "revision", "context", "url", "hint", "account", "state"] {
            var preview = Self.preview()
            switch fixture {
            case "kind": preview.sourceKind = "unknown"
            case "revision": preview.configurationRevision = "bad"
            case "context": preview.context.listenPort = 0
            case "url": preview.originalDirect.upstreamBaseUrl = "http://example.invalid"
            case "hint": preview.incomingHint = .init(service: "", account: "invalid")
            case "account": preview.accounts = [.init(id: "invalid", displayName: "Bad", upstreamBaseUrl: "https://example.invalid", credential: nil, sourceAlias: nil)]
            default: preview.setupState = "unknown"
            }
            XCTAssertThrowsError(try SetupDraft.Source(preview: preview), fixture)
        }
    }
    func testRelevantChangesInvalidateConfirmationsWithoutDiscardingFormInput() throws {
        var draft = try Self.draft()
        draft.originalKeyReference = .init(keychainPath: Self.reference.keychainPath, service: "other", account: "other")
        XCTAssertFalse(draft.originalKeyConfirmed); XCTAssertTrue(draft.defaultConfirmed)
        draft.defaultAccountID = nil; XCTAssertFalse(draft.defaultConfirmed)
        draft = try Self.draft(); draft.accounts[0].displayName = "Changed"; XCTAssertFalse(draft.defaultConfirmed)
        for fixture in ["revision", "context", "kind", "hint", "url"] {
            draft = try Self.draft(); var preview = Self.preview()
            switch fixture {
            case "revision": preview.configurationRevision = String(repeating: "b", count: 64)
            case "context": preview.context.listenPort += 1
            case "kind": preview.sourceKind = "accounts"
            case "hint": preview.incomingHint?.account = "changed"
            default: preview.originalDirect.upstreamBaseUrl = "https://changed.invalid"
            }
            try draft.revalidateSource(preview: preview)
            XCTAssertFalse(draft.originalKeyConfirmed, fixture); XCTAssertFalse(draft.defaultConfirmed, fixture)
            XCTAssertEqual(draft.accounts[0].displayName, "Unfinished ")
        }
    }
}
