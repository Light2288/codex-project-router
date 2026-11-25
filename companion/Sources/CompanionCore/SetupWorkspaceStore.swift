import Foundation
import Darwin

/// Private form storage, independent of router configurations, recovery journals and creation receipts.
public final class SetupWorkspaceStore {
    public struct CleanupError: Error, LocalizedError {
        public var errorDescription: String? { "The unfinished setup could not be removed safely. Check its stored state before trying cleanup again." }
    }
    public struct PublicationUncertainError: Error, LocalizedError {
        public enum Outcome: Equatable { case notPublished, uncertain, published }
        public let outcome: Outcome
        /// The fixed location to inspect; cleanup may have unlinked it before its final sync failed.
        public let recoveryPath: URL?
        public var errorDescription: String? {
            switch outcome {
            case .notPublished: return "The new draft was not published. Previous draft recovery evidence needs review before continuing."
            case .uncertain: return "The draft may have been published. Check its stored state and recovery evidence before continuing."
            case .published: return "The draft was saved, but recovery evidence cleanup could not be confirmed."
            }
        }
    }
    private struct Evidence {
        let identity: stat
        let bytes: Data
        let draft: SetupDraft
    }
    private enum Baseline { case unobserved, absent, present(Evidence) }
    private let root: URL
    private let maximumDraftBytes = 1024 * 1024
    private let draftName = "setup-draft.json", recoveryName = ".setup-draft-recovery.json"
    private var publicationFailure: PublicationUncertainError?
    private var baseline = Baseline.unobserved
    private var rootIdentity: stat?, companionIdentity: stat?
    private let synchronizeDirectory: (Int32) -> Int32
    private let publish: (Int32, String, String) -> Int32
    public convenience init(root: URL) {
        self.init(root: root, synchronizeDirectory: { fsync($0) }, publish: { dir, from, to in renameat(dir, from, dir, to) })
    }
    init(root: URL, synchronizeDirectory: @escaping (Int32) -> Int32, publish: @escaping (Int32, String, String) -> Int32) {
        self.root = root; self.synchronizeDirectory = synchronizeDirectory; self.publish = publish
    }

    public func loadDraft() throws -> SetupDraft? {
        let (rootFD, directoryFD) = try openCompanion()
        defer { close(directoryFD); close(rootFD) }
        try requireNoRecovery(directoryFD)
        let observed = try observe(directoryFD, draftName)
        try acceptOrCompare(observed)
        var draft = observed?.draft
        // Unknown helper identity is never a durable authorization to reuse the original key.
        if draft?.source?.incomingHint == nil { draft?.originalKeyConfirmed = false }
        return draft
    }
    public func saveDraft(_ draft: SetupDraft) throws {
        guard draft.isValid else { throw CompanionError.privateState }
        let bytes = try JSONEncoder().encode(draft)
        guard bytes.count <= maximumDraftBytes else { throw CompanionError.privateState }
        let (rootFD, directoryFD) = try openCompanion()
        defer { close(directoryFD); close(rootFD) }
        try requireNoRecovery(directoryFD)
        let previous = try observe(directoryFD, draftName)
        try acceptOrCompare(previous)
        let temporaryName = ".setup-draft-\(UUID().uuidString).tmp"
        let fd = openat(directoryFD, temporaryName, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK, 0o600)
        guard fd >= 0 else { throw CompanionError.privateState }
        defer {
            // A concurrently replaced temporary name is evidence we do not own.
            var held = stat(), named = stat()
            if fstat(fd, &held) == 0, fstatat(directoryFD, temporaryName, &named, AT_SYMLINK_NOFOLLOW) == 0, same(held, named) {
                unlinkat(directoryFD, temporaryName, 0)
            }
            close(fd)
        }
        var recoveryFD: Int32 = -1
        defer { if recoveryFD >= 0 { close(recoveryFD) } }
        var outcome = PublicationUncertainError.Outcome.notPublished
        do {
            try checkFile(fd); try writeAll(bytes, fd: fd)
            guard fsync(fd) == 0 else { throw CompanionError.privateState }
            try validateDirectories(rootFD: rootFD, companionFD: directoryFD)
            try acceptOrCompare(observe(directoryFD, draftName))
            if let previous {
                recoveryFD = openat(directoryFD, recoveryName, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK, 0o600)
                guard recoveryFD >= 0 else {
                    if errno == EEXIST { throw PublicationUncertainError(outcome: .notPublished, recoveryPath: recoveryURL) }
                    throw CompanionError.privateState
                }
                // Keep a synced, separately linked prior draft until the new publication is verified.
                try checkFile(recoveryFD); try writeAll(previous.bytes, fd: recoveryFD)
                guard fsync(recoveryFD) == 0, synchronizeDirectory(directoryFD) == 0 else { throw CompanionError.privateState }
            }
            // Compare with the first observed baseline, never an opportunistic last-minute reread.
            try validateDirectories(rootFD: rootFD, companionFD: directoryFD)
            try acceptOrCompare(observe(directoryFD, draftName))
            if recoveryFD >= 0, let previous { try verifyRecovery(directoryFD, fd: recoveryFD, bytes: previous.bytes) }
            guard publish(directoryFD, temporaryName, draftName) == 0 else { throw CompanionError.privateState }
            outcome = .uncertain
            guard synchronizeDirectory(directoryFD) == 0 else { throw CompanionError.privateState }
            try validateDirectories(rootFD: rootFD, companionFD: directoryFD)
            try checkFile(fd)
            var publishedIdentity = stat()
            guard fstat(fd, &publishedIdentity) == 0, let saved = try observe(directoryFD, draftName),
                  same(publishedIdentity, saved.identity), saved.bytes == bytes else { throw CompanionError.privateState }
            baseline = .present(saved); outcome = .published
            if recoveryFD >= 0, let previous {
                try verifyRecovery(directoryFD, fd: recoveryFD, bytes: previous.bytes)
                guard unlinkat(directoryFD, recoveryName, 0) == 0, synchronizeDirectory(directoryFD) == 0 else { throw CompanionError.privateState }
            }
        } catch {
            if let error = error as? PublicationUncertainError { publicationFailure = error; throw error }
            if recoveryFD >= 0 || outcome != .notPublished {
                let failure = PublicationUncertainError(outcome: outcome, recoveryPath: recoveryFD >= 0 ? recoveryURL : nil)
                publicationFailure = failure; throw failure
            }
            throw error
        }
    }
    public func removeDraft(id: UUID) throws {
        do {
            let (rootFD, directoryFD) = try openCompanion()
            defer { close(directoryFD); close(rootFD) }
            try requireNoRecovery(directoryFD)
            let observed = try observe(directoryFD, draftName)
            try acceptOrCompare(observed)
            guard let observed, observed.draft.id == id else { throw CompanionError.privateState }
            try validateDirectories(rootFD: rootFD, companionFD: directoryFD)
            try acceptOrCompare(observe(directoryFD, draftName))
            guard unlinkat(directoryFD, draftName, 0) == 0, fsync(directoryFD) == 0 else { throw CompanionError.privateState }
            baseline = .absent
        } catch let error as PublicationUncertainError { throw error }
        catch { throw CleanupError() }
    }
    private func verifyRecovery(_ directory: Int32, fd: Int32, bytes: Data) throws {
        try checkFile(fd)
        var identity = stat()
        guard fstat(fd, &identity) == 0, let retained = try observe(directory, recoveryName),
              same(identity, retained.identity), retained.bytes == bytes else { throw CompanionError.privateState }
    }
    private var recoveryURL: URL { root.appendingPathComponent("companion/" + recoveryName) }
    private func requireNoRecovery(_ directory: Int32) throws {
        if let publicationFailure { throw publicationFailure }
        do {
            guard try observe(directory, recoveryName) == nil else {
                throw PublicationUncertainError(outcome: .uncertain, recoveryPath: recoveryURL)
            }
        } catch {
            // Unknown or unsafe recovery evidence is a blocker, never an import or repair candidate.
            let failure = PublicationUncertainError(outcome: .uncertain, recoveryPath: recoveryURL)
            publicationFailure = failure; throw failure
        }
    }
    public func allocateConfigurationDestination() throws -> URL {
        let rootFD = try openRoot(); defer { close(rootFD) }
        let setupsFD = try openOwnedDirectory("setups", parent: rootFD); defer { close(setupsFD) }
        let name = UUID().uuidString
        guard mkdirat(setupsFD, name, 0o700) == 0 else { throw CompanionError.privateState }
        // A new empty UUID directory has no activation history to adopt or clean up.
        let created = try openOwnedDirectory(name, parent: setupsFD); defer { close(created) }
        let currentRoot = try openRoot(); defer { close(currentRoot) }
        let currentSetups = try openOwnedDirectory("setups", parent: currentRoot); defer { close(currentSetups) }
        guard try sameDirectory(setupsFD, currentSetups), fsync(created) == 0, fsync(setupsFD) == 0 else { throw CompanionError.privateState }
        return root.appendingPathComponent("setups", isDirectory: true).appendingPathComponent(name, isDirectory: true).appendingPathComponent("config.json")
    }
    private func canonicalRootPath() -> String? {
        if let path = realpath(root.path, nil) { defer { free(path) }; return String(cString: path) }
        guard errno == ENOENT, let parent = realpath(root.deletingLastPathComponent().path, nil) else { return nil }
        defer { free(parent) }
        return URL(fileURLWithPath: String(cString: parent)).appendingPathComponent(root.lastPathComponent).path
    }
    private func openRoot() throws -> Int32 {
        guard root.isFileURL, root.path.hasPrefix("/"), !root.path.contains("\0"),
              canonicalRootPath() == root.path else { throw CompanionError.privateState }
        let created = mkdir(root.path, 0o700) == 0
        if !created, errno != EEXIST { throw CompanionError.privateState }
        let fd = open(root.path, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
        guard fd >= 0 else { throw CompanionError.privateState }
        do {
            let identity = try checkDirectory(fd)
            // Verify the opened descriptor still names the requested canonical directory.
            var path = [CChar](repeating: 0, count: Int(MAXPATHLEN))
            guard fcntl(fd, F_GETPATH, &path) == 0, String(cString: path) == root.path else { throw CompanionError.privateState }
            if let expected = rootIdentity { guard same(expected, identity) else { throw CompanionError.privateState } }
            else { rootIdentity = identity }
            if created {
                let parent = open(root.deletingLastPathComponent().path, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW)
                guard parent >= 0 else { throw CompanionError.privateState }
                defer { close(parent) }
                guard fsync(parent) == 0 else { throw CompanionError.privateState }
            }
            return fd
        } catch { close(fd); throw error }
    }
    private func openOwnedDirectory(_ name: String, parent: Int32) throws -> Int32 {
        let created = mkdirat(parent, name, 0o700) == 0
        if !created, errno != EEXIST { throw CompanionError.privateState }
        let fd = openat(parent, name, O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
        guard fd >= 0 else { throw CompanionError.privateState }
        do {
            _ = try checkDirectory(fd)
            if created { guard fsync(parent) == 0 else { throw CompanionError.privateState } }
            return fd
        } catch { close(fd); throw error }
    }
    private func openCompanion() throws -> (Int32, Int32) {
        let rootFD = try openRoot()
        do {
            let fd = try openOwnedDirectory("companion", parent: rootFD)
            do {
                let identity = try checkDirectory(fd)
                if let expected = companionIdentity { guard same(expected, identity) else { throw CompanionError.privateState } }
                else { companionIdentity = identity }
                return (rootFD, fd)
            } catch { close(fd); throw error }
        } catch { close(rootFD); throw error }
    }
    private func validateDirectories(rootFD: Int32, companionFD: Int32) throws {
        let (actualRoot, actualCompanion) = try openCompanion()
        defer { close(actualCompanion); close(actualRoot) }
        guard try sameDirectory(rootFD, actualRoot), try sameDirectory(companionFD, actualCompanion) else { throw CompanionError.privateState }
    }
    private func checkDirectory(_ fd: Int32) throws -> stat {
        var info = stat()
        guard fstat(fd, &info) == 0, info.st_mode & S_IFMT == S_IFDIR, info.st_uid == geteuid(), info.st_mode & 0o7777 == 0o700 else { throw CompanionError.privateState }
        return info
    }
    private func checkFile(_ fd: Int32) throws {
        var info = stat()
        guard fstat(fd, &info) == 0, info.st_mode & S_IFMT == S_IFREG, info.st_uid == geteuid(), info.st_nlink == 1,
              info.st_mode & 0o7777 == 0o600, info.st_size <= maximumDraftBytes else { throw CompanionError.privateState }
    }
    private func same(_ a: stat, _ b: stat) -> Bool { a.st_dev == b.st_dev && a.st_ino == b.st_ino }
    private func sameDirectory(_ a: Int32, _ b: Int32) throws -> Bool { try same(checkDirectory(a), checkDirectory(b)) }
    private func observe(_ directory: Int32, _ name: String) throws -> Evidence? {
        let fd = openat(directory, name, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
        if fd < 0 { guard errno == ENOENT else { throw CompanionError.privateState }; return nil }
        defer { close(fd) }
        try checkFile(fd)
        var before = stat(); guard fstat(fd, &before) == 0 else { throw CompanionError.privateState }
        var bytes = Data(), buffer = [UInt8](repeating: 0, count: 4096)
        while true {
            let count = read(fd, &buffer, buffer.count)
            if count < 0 { if errno == EINTR { continue }; throw CompanionError.privateState }
            if count == 0 { break }
            guard bytes.count + count <= maximumDraftBytes else { throw CompanionError.privateState }
            bytes.append(buffer, count: count)
        }
        try checkFile(fd)
        var after = stat(), named = stat()
        guard fstat(fd, &after) == 0, fstatat(directory, name, &named, AT_SYMLINK_NOFOLLOW) == 0,
              same(before, after), same(after, named), before.st_size == after.st_size,
              before.st_mtimespec.tv_sec == after.st_mtimespec.tv_sec, before.st_mtimespec.tv_nsec == after.st_mtimespec.tv_nsec,
              before.st_ctimespec.tv_sec == after.st_ctimespec.tv_sec, before.st_ctimespec.tv_nsec == after.st_ctimespec.tv_nsec else { throw CompanionError.privateState }
        let draft: SetupDraft
        do { draft = try JSONDecoder().decode(SetupDraft.self, from: bytes) }
        catch { throw CompanionError.privateState }
        return Evidence(identity: after, bytes: bytes, draft: draft)
    }
    private func acceptOrCompare(_ observed: Evidence?) throws {
        switch (baseline, observed) {
        case (.unobserved, nil): baseline = .absent
        case let (.unobserved, evidence?): baseline = .present(evidence)
        case (.absent, nil): break
        case let (.present(expected), actual?): guard same(expected.identity, actual.identity), expected.bytes == actual.bytes else { throw CompanionError.privateState }
        default: throw CompanionError.privateState
        }
    }
    private func writeAll(_ bytes: Data, fd: Int32) throws {
        let success = bytes.withUnsafeBytes { raw -> Bool in
            var offset = 0
            while offset < raw.count {
                let count = write(fd, raw.baseAddress!.advanced(by: offset), raw.count - offset)
                if count < 0 { if errno == EINTR { continue }; return false }
                if count == 0 { return false }; offset += count
            }
            return true
        }
        guard success else { throw CompanionError.privateState }
    }
}
