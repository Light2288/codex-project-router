import XCTest
import Darwin
@testable import CompanionCore

final class SetupWorkspaceStoreTests: XCTestCase {
    var root: URL!
    var path: URL { root.appendingPathComponent("companion/setup-draft.json") }
    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent("setup-workspace-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        let physicalPath = try XCTUnwrap(realpath(root.path, nil)); defer { free(physicalPath) }
        root = URL(fileURLWithPath: String(cString: physicalPath))
    }
    override func tearDownWithError() throws { try FileManager.default.removeItem(at: root) }
    func testRoundTripAndRemovalDoNotTouchRunnableEvidence() throws {
        let config = root.appendingPathComponent("config.json"), journal = root.appendingPathComponent("state.json"), receipt = root.appendingPathComponent("account-setup.json")
        let sentinels = [config, journal, receipt]
        for item in sentinels { try Data("unchanged-\(item.lastPathComponent)".utf8).write(to: item) }
        let store = SetupWorkspaceStore(root: root), draft = try SetupDraftTests.draft()
        XCTAssertNil(try store.loadDraft()); try store.saveDraft(draft)
        XCTAssertEqual(try store.loadDraft(), draft)
        XCTAssertEqual(try SetupWorkspaceStore(root: root).loadDraft(), draft)
        XCTAssertEqual(try mode(path), 0o600); XCTAssertEqual(try mode(path.deletingLastPathComponent()), 0o700)
        XCTAssertThrowsError(try store.removeDraft(id: UUID()))
        XCTAssertEqual(try JSONDecoder().decode(SetupDraft.self, from: Data(contentsOf: path)), draft)
        try store.removeDraft(id: draft.id); XCTAssertNil(try store.loadDraft())
        for item in sentinels { XCTAssertEqual(try Data(contentsOf: item), Data("unchanged-\(item.lastPathComponent)".utf8)) }
    }
    func testUnknownOriginalHelperRequiresFreshReviewOnResume() throws {
        let draft = try SetupDraftTests.draft(hint: false), store = SetupWorkspaceStore(root: root)
        try store.saveDraft(draft)
        let resumed = try XCTUnwrap(SetupWorkspaceStore(root: root).loadDraft())
        XCTAssertFalse(resumed.originalKeyConfirmed); XCTAssertTrue(resumed.defaultConfirmed)
        XCTAssertEqual(resumed.originalKeyReference, draft.originalKeyReference)
    }
    func testInvalidAndOversizedWritesPreserveExistingDraft() throws {
        let store = SetupWorkspaceStore(root: root), draft = try SetupDraftTests.draft()
        try store.saveDraft(draft); let bytes = try Data(contentsOf: path)
        var invalid = draft; invalid.accounts[0].savedKeyReference?.service = ""
        XCTAssertThrowsError(try store.saveDraft(invalid))
        var oversized = draft; oversized.accounts[0].upstreamBaseURL = String(repeating: "a", count: 1024 * 1024)
        XCTAssertThrowsError(try store.saveDraft(oversized))
        XCTAssertEqual(try Data(contentsOf: path), bytes)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: path.deletingLastPathComponent().path), ["setup-draft.json"])
    }
    func testUnsafeFileEvidenceIsNeverLoadedOverwrittenOrRemoved() throws {
        for fixture in ["symlink", "hardlink", "mode", "fifo", "secret", "nested", "version", "oversize"] {
            let privateRoot = root.appendingPathComponent(fixture)
            try FileManager.default.createDirectory(at: privateRoot.appendingPathComponent("companion"), withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
            let candidate = privateRoot.appendingPathComponent("companion/setup-draft.json"), target = privateRoot.appendingPathComponent("target")
            let draft = try SetupDraftTests.draft(); var bytes = try JSONEncoder().encode(draft)
            if ["secret", "nested", "version"].contains(fixture) {
                var json = try JSONSerialization.jsonObject(with: bytes) as! [String: Any]
                if fixture == "version" { json["schemaVersion"] = 2 }
                else if fixture == "nested" { var source = json["source"] as! [String: Any]; source["secret"] = "forbidden"; json["source"] = source }
                else { json["secret"] = "forbidden" }
                bytes = try JSONSerialization.data(withJSONObject: json)
            }
            if fixture == "oversize" { bytes = Data(repeating: 0x20, count: 1024 * 1024 + 1) }
            if fixture == "fifo" { XCTAssertEqual(mkfifo(candidate.path, 0o600), 0) }
            else if fixture == "symlink" { try bytes.write(to: target); try FileManager.default.createSymbolicLink(at: candidate, withDestinationURL: target) }
            else { try bytes.write(to: candidate); XCTAssertEqual(chmod(candidate.path, fixture == "mode" ? 0o644 : 0o600), 0) }
            if fixture == "hardlink" { XCTAssertEqual(link(candidate.path, target.path), 0) }
            let store = SetupWorkspaceStore(root: privateRoot)
            XCTAssertThrowsError(try store.loadDraft(), fixture)
            XCTAssertThrowsError(try store.saveDraft(draft), fixture)
            XCTAssertThrowsError(try store.removeDraft(id: draft.id), fixture)
            if fixture != "fifo" { XCTAssertEqual(try Data(contentsOf: candidate), bytes, fixture) }
        }
    }
    func testForeignOwnedEvidenceIsRejectedWhenFixtureCanSetOwnership() throws {
        let store = SetupWorkspaceStore(root: root), draft = try SetupDraftTests.draft()
        try store.saveDraft(draft); let bytes = try Data(contentsOf: path)
        guard chown(path.path, geteuid() == 0 ? 1 : 0, gid_t.max) == 0 else {
            throw XCTSkip("Foreign ownership requires privileges unavailable to this disposable fixture; owner validation remains mandatory in production.")
        }
        XCTAssertThrowsError(try SetupWorkspaceStore(root: root).loadDraft())
        XCTAssertThrowsError(try store.saveDraft(draft)); XCTAssertThrowsError(try store.removeDraft(id: draft.id))
        XCTAssertEqual(try Data(contentsOf: path), bytes)
    }
    func testLoadedBaselineCannotBeAdoptedAgainAfterConcurrentReplacementOrEdit() throws {
        for replacement in [false, true] {
            let store = SetupWorkspaceStore(root: root), draft = try SetupDraftTests.draft()
            if FileManager.default.fileExists(atPath: path.path) { try FileManager.default.removeItem(at: path) }
            try store.saveDraft(draft)
            var changed = draft; changed.accounts[0].displayName = "Changed elsewhere"
            let bytes = try JSONEncoder().encode(changed)
            if replacement { try FileManager.default.removeItem(at: path) }
            try bytes.write(to: path); XCTAssertEqual(chmod(path.path, 0o600), 0)
            XCTAssertThrowsError(try store.loadDraft())
            XCTAssertThrowsError(try store.saveDraft(draft))
            XCTAssertThrowsError(try store.removeDraft(id: draft.id)) { XCTAssertTrue($0 is SetupWorkspaceStore.CleanupError) }
            XCTAssertEqual(try Data(contentsOf: path), bytes)
        }
    }
    func testSameBytesOnReplacementInodeAndConcurrentCreationRemainProtected() throws {
        let store = SetupWorkspaceStore(root: root), draft = try SetupDraftTests.draft()
        try store.saveDraft(draft); let bytes = try Data(contentsOf: path)
        try FileManager.default.moveItem(at: path, to: root.appendingPathComponent("previous"))
        try bytes.write(to: path); XCTAssertEqual(chmod(path.path, 0o600), 0)
        XCTAssertThrowsError(try store.saveDraft(draft)); XCTAssertThrowsError(try store.removeDraft(id: draft.id))
        try FileManager.default.removeItem(at: path)
        let observer = SetupWorkspaceStore(root: root); XCTAssertNil(try observer.loadDraft())
        try bytes.write(to: path); XCTAssertEqual(chmod(path.path, 0o600), 0)
        XCTAssertThrowsError(try observer.saveDraft(draft)); XCTAssertEqual(try Data(contentsOf: path), bytes)
    }
    func testPrivateDirectoriesAreNeverRepairedOrReachedThroughSymlinks() throws {
        let draft = try SetupDraftTests.draft()
        for fixture in ["rootMode", "companionMode", "setupsMode", "ancestor", "companionLink", "setupsLink"] {
            let candidate = root.appendingPathComponent(fixture)
            try FileManager.default.createDirectory(at: candidate, withIntermediateDirectories: false, attributes: [.posixPermissions: fixture == "rootMode" ? 0o755 : 0o700])
            if fixture.hasSuffix("Mode"), fixture != "rootMode" { try FileManager.default.createDirectory(at: candidate.appendingPathComponent(fixture == "companionMode" ? "companion" : "setups"), withIntermediateDirectories: false, attributes: [.posixPermissions: 0o755]) }
            let actual = root.appendingPathComponent("actual-\(fixture)"); try FileManager.default.createDirectory(at: actual, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
            var storeRoot = candidate
            if fixture == "ancestor" { let alias = root.appendingPathComponent("alias"); try FileManager.default.createSymbolicLink(at: alias, withDestinationURL: candidate); storeRoot = alias }
            if fixture.hasSuffix("Link") { try FileManager.default.createSymbolicLink(at: candidate.appendingPathComponent(fixture == "companionLink" ? "companion" : "setups"), withDestinationURL: actual) }
            let store = SetupWorkspaceStore(root: storeRoot)
            if !fixture.hasPrefix("setups") { XCTAssertThrowsError(try store.saveDraft(draft), fixture) }
            if !fixture.hasPrefix("companion") { XCTAssertThrowsError(try store.allocateConfigurationDestination(), fixture) }
            XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: actual.path).isEmpty)
            if fixture == "rootMode" { XCTAssertEqual(try mode(candidate), 0o755) }
        }
    }
    func testAllocationCreatesFreshEmptyPrivateUUIDDirectoryAndIgnoresOldActivation() throws {
        let old = root.appendingPathComponent("setups/old")
        try FileManager.default.createDirectory(at: old, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let evidence = old.appendingPathComponent("activation.json"), bytes = Data("old-activation-evidence".utf8)
        try bytes.write(to: evidence)
        let store = SetupWorkspaceStore(root: root), first = try store.allocateConfigurationDestination(), next = try store.allocateConfigurationDestination()
        XCTAssertNotEqual(first, next); XCTAssertEqual(first.lastPathComponent, "config.json")
        XCTAssertNotNil(UUID(uuidString: first.deletingLastPathComponent().lastPathComponent))
        XCTAssertEqual(first.deletingLastPathComponent().deletingLastPathComponent(), root.appendingPathComponent("setups", isDirectory: true))
        XCTAssertEqual(try mode(first.deletingLastPathComponent()), 0o700)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: first.deletingLastPathComponent().path).isEmpty)
        XCTAssertEqual(try Data(contentsOf: evidence), bytes); XCTAssertNil(try store.loadDraft())
    }
    func testMissingRootIsCreatedPrivatelyAndNoncanonicalRootsAreRejected() throws {
        let missing = root.appendingPathComponent("new-root"), store = SetupWorkspaceStore(root: missing)
        XCTAssertNil(try store.loadDraft()); XCTAssertEqual(try mode(missing), 0o700)
        let noncanonical = URL(fileURLWithPath: root.path + "/new-root/../another")
        XCTAssertThrowsError(try SetupWorkspaceStore(root: noncanonical).saveDraft(SetupDraftTests.draft()))
    }
    private var recoveryPath: URL { root.appendingPathComponent("companion/.setup-draft-recovery.json") }
    func testPrepublicationRenameFailurePreservesCurrentAndRecoverablePreviousDraft() throws {
        let previous = try SetupDraftTests.draft(), originalStore = SetupWorkspaceStore(root: root)
        try originalStore.saveDraft(previous); let originalBytes = try Data(contentsOf: path)
        var updated = previous; updated.accounts[0].displayName = "Updated"
        let failing = SetupWorkspaceStore(root: root, synchronizeDirectory: { fsync($0) }, publish: { _, _, _ in errno = EIO; return -1 })
        XCTAssertEqual(try failing.loadDraft(), previous)
        XCTAssertThrowsError(try failing.saveDraft(updated)) {
            let error = $0 as? SetupWorkspaceStore.PublicationUncertainError
            XCTAssertEqual(error?.outcome, .notPublished); XCTAssertEqual(error?.recoveryPath, self.recoveryPath)
        }
        XCTAssertEqual(try Data(contentsOf: path), originalBytes)
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
        XCTAssertThrowsError(try SetupWorkspaceStore(root: root).loadDraft()) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
    }
    func testRecoveryPreparationSyncFailureDoesNotPublishOrLosePreviousDraft() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path)
        var updated = previous; updated.accounts[0].displayName = "Updated"
        let failing = SetupWorkspaceStore(root: root, synchronizeDirectory: { _ in errno = EIO; return -1 }, publish: { dir, from, to in renameat(dir, from, dir, to) })
        XCTAssertThrowsError(try failing.saveDraft(updated)) {
            XCTAssertEqual(($0 as? SetupWorkspaceStore.PublicationUncertainError)?.outcome, .notPublished)
        }
        XCTAssertEqual(try Data(contentsOf: path), originalBytes)
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
        XCTAssertEqual(try mode(recoveryPath), 0o600)
    }
    func testPostpublicationDirectorySyncFailureReportsUncertaintyAndPreservesPriorEvidence() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path)
        var updated = previous; updated.accounts[0].displayName = "Updated"
        var published = false
        let failing = SetupWorkspaceStore(root: root, synchronizeDirectory: { fd in
            if published { errno = EIO; return -1 }; return fsync(fd)
        }, publish: { dir, from, to in
            let result = renameat(dir, from, dir, to); published = result == 0; return result
        })
        XCTAssertThrowsError(try failing.saveDraft(updated)) {
            let error = $0 as? SetupWorkspaceStore.PublicationUncertainError
            XCTAssertEqual(error?.outcome, .uncertain); XCTAssertEqual(error?.recoveryPath, self.recoveryPath)
        }
        XCTAssertEqual(try JSONDecoder().decode(SetupDraft.self, from: Data(contentsOf: path)), updated)
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
        XCTAssertThrowsError(try failing.loadDraft()) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
        XCTAssertThrowsError(try failing.saveDraft(previous)) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
        XCTAssertThrowsError(try failing.removeDraft(id: previous.id)) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
        XCTAssertThrowsError(try SetupWorkspaceStore(root: root).loadDraft()) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
    }
    func testPostpublicationObservationFailurePreservesPriorEvidenceWithoutRollback() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path)
        var updated = previous; updated.accounts[0].displayName = "Updated"
        let failing = SetupWorkspaceStore(root: root, synchronizeDirectory: { fsync($0) }, publish: { dir, from, to in
            let result = renameat(dir, from, dir, to)
            if result == 0 { XCTAssertEqual(chmod(self.path.path, 0o644), 0) }; return result
        })
        XCTAssertThrowsError(try failing.saveDraft(updated)) { XCTAssertEqual(($0 as? SetupWorkspaceStore.PublicationUncertainError)?.outcome, .uncertain) }
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
        XCTAssertEqual(try JSONDecoder().decode(SetupDraft.self, from: Data(contentsOf: path)), updated)
        XCTAssertEqual(try mode(path), 0o644)
        XCTAssertThrowsError(try SetupWorkspaceStore(root: root).loadDraft()) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
    }
    func testSameBytePostpublicationReplacementIsNotAdoptedAsBaseline() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path), displaced = root.appendingPathComponent("displaced-published-draft")
        var updated = previous; updated.accounts[0].displayName = "Updated"
        let racing = SetupWorkspaceStore(root: root, synchronizeDirectory: { fsync($0) }, publish: { dir, from, to in
            let result = renameat(dir, from, dir, to)
            if result == 0 {
                do {
                    let bytes = try Data(contentsOf: self.path)
                    try FileManager.default.moveItem(at: self.path, to: displaced)
                    try bytes.write(to: self.path); XCTAssertEqual(chmod(self.path.path, 0o600), 0)
                } catch { XCTFail("Disposable replacement fixture failed: \(error)") }
            }
            return result
        })
        XCTAssertThrowsError(try racing.saveDraft(updated)) { XCTAssertEqual(($0 as? SetupWorkspaceStore.PublicationUncertainError)?.outcome, .uncertain) }
        XCTAssertEqual(try Data(contentsOf: path), try Data(contentsOf: displaced))
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
        XCTAssertThrowsError(try racing.loadDraft()) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
        XCTAssertThrowsError(try racing.removeDraft(id: previous.id)) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
    }
    func testLeftoverRecoveryEvidenceBlocksDraftOperationsWithoutImportOrOverwrite() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path)
        for bytes in [originalBytes, Data(#"{"secret":"forbidden"}"#.utf8)] {
            try bytes.write(to: recoveryPath); XCTAssertEqual(chmod(recoveryPath.path, 0o600), 0)
            let blocked = SetupWorkspaceStore(root: root)
            XCTAssertThrowsError(try blocked.loadDraft()) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
            XCTAssertThrowsError(try blocked.saveDraft(previous)) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
            XCTAssertThrowsError(try blocked.removeDraft(id: previous.id)) { XCTAssertTrue($0 is SetupWorkspaceStore.PublicationUncertainError) }
            XCTAssertEqual(try Data(contentsOf: path), originalBytes); XCTAssertEqual(try Data(contentsOf: recoveryPath), bytes)
        }
    }
    func testSuccessfulPublicationRetainsRecoveryThroughSyncThenCleansIt() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path)
        var updated = previous; updated.accounts[0].displayName = "Updated"
        var published = false, observedRecoverablePublication = false
        let store = SetupWorkspaceStore(root: root, synchronizeDirectory: { fd in
            if published, FileManager.default.fileExists(atPath: self.recoveryPath.path) {
                observedRecoverablePublication = true
                XCTAssertEqual(try? Data(contentsOf: self.recoveryPath), originalBytes)
            }
            return fsync(fd)
        }, publish: { dir, from, to in
            XCTAssertEqual(try? Data(contentsOf: self.recoveryPath), originalBytes)
            let result = renameat(dir, from, dir, to); published = result == 0; return result
        })
        try store.saveDraft(updated)
        XCTAssertTrue(observedRecoverablePublication)
        XCTAssertEqual(try store.loadDraft(), updated)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: path.deletingLastPathComponent().path), ["setup-draft.json"])
    }
    func testReplacedRecoveryEvidenceBlocksPublicationAndPreservesBothPriorCopies() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        let originalBytes = try Data(contentsOf: path), displaced = root.appendingPathComponent("displaced-recovery")
        var updated = previous; updated.accounts[0].displayName = "Updated"
        var replaced = false
        let racing = SetupWorkspaceStore(root: root, synchronizeDirectory: { fd in
            if !replaced, FileManager.default.fileExists(atPath: self.recoveryPath.path) {
                do {
                    try FileManager.default.moveItem(at: self.recoveryPath, to: displaced)
                    try originalBytes.write(to: self.recoveryPath); XCTAssertEqual(chmod(self.recoveryPath.path, 0o600), 0)
                    replaced = true
                } catch { XCTFail("Disposable recovery replacement failed: \(error)") }
            }
            return fsync(fd)
        }, publish: { dir, from, to in renameat(dir, from, dir, to) })
        XCTAssertThrowsError(try racing.saveDraft(updated)) { XCTAssertEqual(($0 as? SetupWorkspaceStore.PublicationUncertainError)?.outcome, .notPublished) }
        XCTAssertEqual(try Data(contentsOf: path), originalBytes)
        XCTAssertEqual(try Data(contentsOf: recoveryPath), originalBytes)
        XCTAssertEqual(try Data(contentsOf: displaced), originalBytes)
    }
    func testCleanupSyncFailureReportsPublishedOutcomeTruthfully() throws {
        let previous = try SetupDraftTests.draft(); try SetupWorkspaceStore(root: root).saveDraft(previous)
        var updated = previous; updated.accounts[0].displayName = "Updated"
        var published = false
        let failing = SetupWorkspaceStore(root: root, synchronizeDirectory: { fd in
            if published, !FileManager.default.fileExists(atPath: self.recoveryPath.path) { errno = EIO; return -1 }
            return fsync(fd)
        }, publish: { dir, from, to in
            let result = renameat(dir, from, dir, to); published = result == 0; return result
        })
        XCTAssertThrowsError(try failing.saveDraft(updated)) { XCTAssertEqual(($0 as? SetupWorkspaceStore.PublicationUncertainError)?.outcome, .published) }
        XCTAssertEqual(try SetupWorkspaceStore(root: root).loadDraft(), updated)
    }
    private func mode(_ url: URL) throws -> Int { (try FileManager.default.attributesOfItem(atPath: url.path)[.posixPermissions] as! NSNumber).intValue }
}
