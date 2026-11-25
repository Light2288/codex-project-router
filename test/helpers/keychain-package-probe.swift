import Foundation
import Security
import Darwin

@main private enum KeychainPackageProbe {
    static func main() async {
        var scratch: OwnedScratchKeychain?
        var passed = false
        var readerReaped = true
        var stage = "arguments"
        var originalDefault: (OSStatus, SecKeychain?)?
        do {
            let args = CommandLine.arguments
            try require(args.count == 5)
            // Compare opaque native default handles only; never inspect that keychain's items.
            originalDefault = try defaultKeychain()
            let store = KeychainStore()
            stage = "native-default-scope"
            let resolvedDefault = try await store.defaultKeychainPath()
            let absent = "codex-router-absent-" + UUID().uuidString
            let defaultListing = try await store.browseMetadata(service: absent, account: absent, keychainPath: resolvedDefault)
            try require(defaultListing.references.isEmpty && defaultListing.omittedItemCount == 0)
            print("native-keychain-default-query-pass")
            // Observe system membership only; never query it or change membership.
            let systemCount = try searchList().filter { try keychainPath($0) == "/Library/Keychains/System.keychain" }.count
            print("native-keychain-system-membership-count-\(systemCount)")
            stage = "scratch"
            let owned = try OwnedScratchKeychain(parent: args[1]); scratch = owned
            try owned.create()
            stage = "metadata-before"
            let reference = CredentialReference(keychainPath: owned.path, service: "codex-router-owned-package-probe", account: "synthetic-package-account")
            let before = try await store.browseMetadata(keychainPath: owned.path)
            try require(before.references.isEmpty && before.omittedItemCount == 0)
            var fixture = String(bytes: (0..<48).map { UInt8(33 + $0 * 7 % 94) }, encoding: .ascii)!
            let secret = try KeychainSecret(fixture); fixture.removeAll(keepingCapacity: false)
            stage = "native-add"
            try await store.createGenericPassword(reference: reference, secret: secret)
            try owned.captureCompletedOwnedAdd()
            try require(secret.isDiscarded)
            stage = "metadata-after"
            let metadata = try await store.browseMetadata(keychainPath: owned.path)
            try require(metadata.references == [reference] && metadata.omittedItemCount == 0)
            try require(metadata.references.allSatisfy { $0.keychainPath == owned.path })
            print("native-keychain-explicit-scope-pass")
            let exact = try await store.lookup(reference: reference)
            try require(exact == reference)
            // The add-only boundary rejects a duplicate; the reader later proves the original value survived.
            let duplicate = try KeychainSecret("duplicate-public-fixture")
            stage = "duplicate-add"
            do {
                try await store.createGenericPassword(reference: reference, secret: duplicate)
                throw ProbeFailure.failed
            } catch KeychainError.nativeStatus(let status) { try require(status == errSecDuplicateItem) }
            try require(duplicate.isDiscarded)
            let afterDuplicate = try await store.listMetadata(keychainPath: owned.path)
            try require(afterDuplicate == [reference])

            stage = "bundled-reader"
            let output = Pipe(), errors = Pipe()
            defer { output.fileHandleForReading.closeFile(); errors.fileHandleForReading.closeFile() }
            var actions: posix_spawn_file_actions_t?
            try require(posix_spawn_file_actions_init(&actions) == 0)
            defer { posix_spawn_file_actions_destroy(&actions) }
            try require(posix_spawn_file_actions_addopen(&actions, STDIN_FILENO, "/dev/null", O_RDONLY, 0) == 0)
            try require(posix_spawn_file_actions_adddup2(&actions, output.fileHandleForWriting.fileDescriptor, STDOUT_FILENO) == 0)
            try require(posix_spawn_file_actions_adddup2(&actions, errors.fileHandleForWriting.fileDescriptor, STDERR_FILENO) == 0)
            var attributes: posix_spawnattr_t?
            try require(posix_spawnattr_init(&attributes) == 0)
            defer { posix_spawnattr_destroy(&attributes) }
            // Foundation Process creates a separate group on macOS. Inherit the
            // Node owner's retained group, closing all unrelated descriptors.
            try require(posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_CLOEXEC_DEFAULT)) == 0)
            let arguments = [args[2], args[3], args[4], reference.keychainPath, reference.service, reference.account].map { $0.withCString { strdup($0) } } + [nil]
            let environment = ["PATH=/usr/bin:/bin", "LANG=en_US.UTF-8"].map { $0.withCString { strdup($0) } } + [nil]
            defer { arguments.forEach { free($0) }; environment.forEach { free($0) } }
            var readerPID: pid_t = 0
            let launched = arguments.withUnsafeBufferPointer { argv in
                environment.withUnsafeBufferPointer { env in
                    posix_spawn(&readerPID, args[2], &actions, &attributes, argv.baseAddress!, env.baseAddress!)
                }
            }
            output.fileHandleForWriting.closeFile(); errors.fileHandleForWriting.closeFile()
            try require(launched == 0)
            readerReaped = false
            var status: Int32 = 0
            func reapReader(before deadline: Double) async throws -> Bool {
                repeat {
                    let result = waitpid(readerPID, &status, WNOHANG)
                    if result == readerPID { readerReaped = true; return true }
                    try require(result == 0 || result == -1 && errno == EINTR)
                    try await Task.sleep(nanoseconds: 25_000_000)
                } while ProcessInfo.processInfo.systemUptime < deadline
                return false
            }
            // Keep cleanup reachable on reader stalls; the longer Node deadline
            // also covers blocked native operations and the whole reader group.
            if try await !reapReader(before: ProcessInfo.processInfo.systemUptime + 8) {
                try require(kill(readerPID, SIGTERM) == 0 || errno == ESRCH)
                if try await !reapReader(before: ProcessInfo.processInfo.systemUptime + 1) {
                    try require(kill(readerPID, SIGKILL) == 0 || errno == ESRCH)
                    let reaped = try await reapReader(before: ProcessInfo.processInfo.systemUptime + 2)
                    try require(reaped)
                }
                throw ProbeFailure.failed
            }
            let bytes = output.fileHandleForReading.readDataToEndOfFile()
            let errorBytes = errors.fileHandleForReading.readDataToEndOfFile()
            try require(status == 0)
            try require(bytes == Data("package-reader-pass\n".utf8) && errorBytes.isEmpty)
            passed = true
        } catch {
            passed = false
            // Fixed stage/status diagnostics contain neither paths nor item attributes/data.
            fputs("native-probe-failed-\(stage == "scratch" ? scratch?.stage ?? stage : stage)\n", stderr)
            if case KeychainError.nativeStatus(let status) = error { fputs("native-probe-status-\(status)\n", stderr) }
            if case ProbeFailure.nativeStatus(let status) = error { fputs("native-probe-status-\(status)\n", stderr) }
        }
        do {
            // A reader with unknown lifecycle may still use the scratch state.
            // Preserve it for inspection rather than claim cleanup completed.
            try require(readerReaped)
            if let scratch { try scratch.cleanup(); print("native-keychain-cleanup-pass") }
        } catch {
            passed = false
            fputs("native-probe-failed-\(scratch?.stage ?? "cleanup")\n", stderr)
            if case ProbeFailure.nativeStatus(let status) = error { fputs("native-probe-status-\(status)\n", stderr) }
        }
        do {
            if let originalDefault {
                let current = try defaultKeychain()
                try require(current.0 == originalDefault.0)
                if let before = originalDefault.1, let after = current.1 { try require(CFEqual(before, after)) }
                else { try require(originalDefault.1 == nil && current.1 == nil) }
            }
        } catch { passed = false; fputs("native-probe-default-changed-or-unavailable\n", stderr) }
        print(passed ? "native-keychain-package-pass" : "native-keychain-package-fail")
        if !passed { exit(1) }
    }
}
