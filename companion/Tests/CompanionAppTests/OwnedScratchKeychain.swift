import Foundation
import Security
import Darwin

// Test-only executable: no product switch or test credential crosses a process boundary.
enum ProbeFailure: Error { case failed, nativeStatus(OSStatus) }
func require(_ condition: @autoclosure () throws -> Bool) throws {
    guard try condition() else { throw ProbeFailure.failed }
}
func check(_ status: OSStatus) throws {
    guard status == errSecSuccess else { throw ProbeFailure.nativeStatus(status) }
}
func keychainPath(_ keychain: SecKeychain) throws -> String {
    var buffer = [CChar](repeating: 0, count: Int(PATH_MAX) + 1), length = UInt32(PATH_MAX)
    try check(SecKeychainGetPath(keychain, &length, &buffer))
    try require(length > 0 && length <= PATH_MAX)
    return String(cString: buffer)
}
func resolvedPath(_ path: String) throws -> String {
    var buffer = [CChar](repeating: 0, count: Int(PATH_MAX) + 1)
    try require(path.withCString { realpath($0, &buffer) } != nil)
    return String(cString: buffer)
}
func identity(_ path: String, directory: Bool) throws -> stat {
    var info = stat()
    try require(lstat(path, &info) == 0 && info.st_uid == geteuid())
    try require(info.st_mode & S_IFMT == (directory ? S_IFDIR : S_IFREG))
    try require(directory ? info.st_mode & 0o777 == 0o700 : info.st_nlink == 1)
    try require(try resolvedPath(path) == path)
    return info
}
func sameIdentity(_ path: String, _ expected: stat, directory: Bool) throws {
    let current = try identity(path, directory: directory)
    try require(current.st_dev == expected.st_dev && current.st_ino == expected.st_ino)
}
func searchList() throws -> [SecKeychain] {
    var list: CFArray?
    try check(SecKeychainCopySearchList(&list))
    guard let result = list as? [SecKeychain] else { throw ProbeFailure.failed }
    return result
}
func defaultKeychain() throws -> (OSStatus, SecKeychain?) {
    var value: SecKeychain?
    let status = SecKeychainCopyDefault(&value)
    try require(status == errSecSuccess || status == errSecNoDefaultKeychain)
    return (status, value)
}

final class OwnedScratchKeychain {
    let directory: String
    private(set) var path: String
    private let directoryIdentity: stat
    private var keychain: SecKeychain?
    private var fileIdentity: stat?
    private(set) var stage = "scratch-directory"

    init(parent: String) throws {
        try require(parent.hasPrefix("/") && !parent.contains("\0"))
        let nativeParent = try resolvedPath(parent)
        _ = try identity(nativeParent, directory: true)
        directory = nativeParent + "/owned-keychain-" + UUID().uuidString
        path = directory + "/probe.keychain"
        try require(mkdir(directory, 0o700) == 0)
        directoryIdentity = try identity(directory, directory: true)
    }

    func create() throws {
        stage = "scratch-validation"
        try sameIdentity(directory, directoryIdentity, directory: true)
        try require((try FileManager.default.contentsOfDirectory(atPath: directory)).isEmpty)
        // Observe membership only, never query any existing item's attributes or data.
        stage = "scratch-search-list"
        for entry in try searchList() { try require(try keychainPath(entry) != path) }
        var password = (0..<48).map { UInt8(65 + $0 % 26) }
        defer { password.withUnsafeMutableBytes { if let base = $0.baseAddress { _ = memset_s(base, $0.count, 0, $0.count) } } }
        var created: SecKeychain?
        stage = "scratch-create"
        let status = path.withCString { destination in
            password.withUnsafeBytes { SecKeychainCreate(destination, UInt32($0.count), $0.baseAddress, false, nil, &created) }
        }
        // Retain a returned handle even on failure so cleanup never loses known owned state.
        keychain = created
        if let created {
            // Capture the returned native file identity before secondary checks;
            // modern Security may append -db to the requested filename.
            path = try keychainPath(created)
            fileIdentity = try identity(path, directory: false)
            stage = "scratch-created-path"
            try require(URL(fileURLWithPath: path).deletingLastPathComponent().path == directory)
            try require(["probe.keychain", "probe.keychain-db"].contains(URL(fileURLWithPath: path).lastPathComponent))
        }
        try check(status)
        try require(keychain != nil && fileIdentity != nil)
    }

    func cleanup() throws {
        stage = "cleanup-ownership"
        try sameIdentity(directory, directoryIdentity, directory: true)
        if let keychain {
            guard let fileIdentity else { throw ProbeFailure.failed }
            try require(URL(fileURLWithPath: path).deletingLastPathComponent().path == directory)
            try require(["probe.keychain", "probe.keychain-db"].contains(URL(fileURLWithPath: path).lastPathComponent))
            stage = "cleanup-file-identity"
            try sameIdentity(path, fileIdentity, directory: false)
            stage = "cleanup-handle-path"
            try require(try keychainPath(keychain) == path)
            // SecKeychainCreate can append the owned keychain. Filter the current
            // list; restoring a snapshot would discard unrelated concurrent edits.
            let current = try searchList()
            stage = "cleanup-search-list"
            var filtered: [SecKeychain] = []
            for entry in current where try keychainPath(entry) != path { filtered.append(entry) }
            if filtered.count != current.count { try check(SecKeychainSetSearchList(filtered as CFArray)) }
            for entry in try searchList() { try require(try keychainPath(entry) != path) }
            try sameIdentity(path, fileIdentity, directory: false)
            stage = "cleanup-native-delete"
            try check(SecKeychainDelete(keychain))
            self.keychain = nil
            var info = stat()
            try require(lstat(path, &info) == -1 && errno == ENOENT)
        }
        try sameIdentity(directory, directoryIdentity, directory: true)
        stage = "cleanup-sidecars"
        // After native deletion, some systems leave a legacy placeholder or .fl
        // lock. Reject any unexpected entry rather than removing a tree.
        let sidecars = try FileManager.default.contentsOfDirectory(atPath: directory).map { name -> (String, stat) in
            try require(name == "probe.keychain" || name.range(of: "^\\.fl[0-9A-Fa-f]{8}$", options: .regularExpression) != nil)
            let candidate = directory + "/" + name
            return (candidate, try identity(candidate, directory: false))
        }
        for (candidate, expected) in sidecars {
            try sameIdentity(directory, directoryIdentity, directory: true)
            try sameIdentity(candidate, expected, directory: false)
            try require(unlink(candidate) == 0)
        }
        stage = "cleanup-directory"
        try require((try FileManager.default.contentsOfDirectory(atPath: directory)).isEmpty)
        try require(rmdir(directory) == 0)
    }

    func captureCompletedOwnedAdd() throws {
        // The observed file-backed add atomically replaces the DB inode. Accept
        // that completed native write only while the exact handle/path and owned
        // directory still match; all later cleanup checks retain this identity.
        try sameIdentity(directory, directoryIdentity, directory: true)
        guard let keychain else { throw ProbeFailure.failed }
        try require(try keychainPath(keychain) == path)
        fileIdentity = try identity(path, directory: false)
    }
}

