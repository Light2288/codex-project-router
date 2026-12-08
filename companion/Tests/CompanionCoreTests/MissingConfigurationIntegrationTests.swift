import XCTest
import Security
import Darwin
@testable import CompanionCore

/// Exercise the actual Node inspection envelope and native authorization together.
@MainActor final class MissingConfigurationIntegrationTests: XCTestCase {
    private var root: URL!, home: URL!, directory: URL!, config: URL!, backend: ProcessBackend!
    private var router: RouterController!, setup: AccountSetupController!, native: FakeKeychainSecurity!
    private var account: AccountRecord!, originalProvider: Data!

    override func setUp() async throws {
        root = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Caches/missing-setup-integration-\(UUID())")
        home = root.appendingPathComponent("codex"); directory = root.appendingPathComponent("router"); config = directory.appendingPathComponent("config.json")
        for path in [root!, home!, directory!] {
            try FileManager.default.createDirectory(at: path, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        }
        originalProvider = Data("""
        model_provider = "synthetic"
        [model_providers.synthetic]
        base_url = "https://synthetic.invalid/v1"
        wire_api = "responses"
        supports_websockets = false
        [model_providers.synthetic.auth]
        command = "/synthetic/auth-must-not-run"
        args = []
        """.utf8)
        try originalProvider.write(to: home.appendingPathComponent("config.toml"))
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: home.appendingPathComponent("config.toml").path)
        try Data("{\"local-projects\":{}}".utf8).write(to: home.appendingPathComponent(".codex-global-state.json"))
        let environment = ProcessInfo.processInfo.environment
        let candidates = [environment["npm_node_execpath"]].compactMap { $0 } + (environment["PATH"] ?? "").split(separator: ":").map { String($0) + "/node" }
        let node = try XCTUnwrap(candidates.first { FileManager.default.isExecutableFile(atPath: $0) })
        var repository = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { repository.deleteLastPathComponent() }
        backend = ProcessBackend(resourcesURL: repository, nodeExecutable: URL(fileURLWithPath: node).resolvingSymlinksInPath())
        native = FakeKeychainSecurity()
        account = AccountRecord(id: "22222222-2222-4222-8222-222222222222", displayName: "Synthetic native account", upstreamBaseUrl: "https://synthetic.invalid/v1/account", credential: .init(keychainPath: "/private/synthetic.keychain-db", service: "synthetic", account: "created"))
        native.rows = [[kSecAttrService as String: account.credential.service, kSecAttrAccount as String: account.credential.account]]
        try makeControllers()
    }
    override func tearDown() async throws {
        setup = nil; router = nil; backend = nil; native = nil
        try FileManager.default.removeItem(at: root)
    }
    private func makeControllers() throws {
        setup = nil; router = nil
        let store = PrivateStore(directory: root.appendingPathComponent("companion-\(UUID())"))
        try store.save(.init(selectedConfigurationPath: config.path))
        router = RouterController(backend: backend, store: store, browseHome: home)
        setup = AccountSetupController(router: router, backend: backend, keychain: KeychainStore(security: native, companionPath: "/Synthetic.app/Contents/MacOS/Companion"), browseHome: home)
    }
    func testRealMissingBridgeAuthorizesNativeCreationAndOwnPreparedRevalidation() async throws {
        await router.refresh(); await setup.refresh()
        XCTAssertEqual(router.inspection?.configuration.state, "missing")
        XCTAssertTrue(router.canBeginAccountSetup)
        let secret = try KeychainSecret("PUBLIC_SYNTHETIC")
        await setup.save(.createConfiguration(account: account, incomingCredential: nil, defaultAccountId: nil), creatingCredentialFor: account.id, secret: secret)
        XCTAssertEqual(setup.state, .saved, setup.error ?? "No setup error")
        guard setup.state == .saved else { return }
        XCTAssertEqual(native.added, [account.credential]); XCTAssertTrue(secret.isDiscarded)
        let saved = try JSONSerialization.jsonObject(with: Data(contentsOf: config)) as? [String: Any]
        XCTAssertEqual(saved?["schemaVersion"] as? Int, 2)
        XCTAssertEqual(router.inspection?.configuration.setupState, "required"); XCTAssertFalse(router.canStart)
        let receipt = try SetupTransactionStore(configPath: config).load()
        XCTAssertEqual(receipt?.phase, .complete); XCTAssertEqual(receipt?.account, account)
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent(".activation.lock").path))
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), originalProvider)
    }
    func testCandidatePreviewAndDraftDoNotSelectUntilExplicitFinalSave() async throws {
        let original = router.selectedConfiguration
        let candidate = try SetupWorkspaceStore(root: root.appendingPathComponent("workspace")).allocateConfigurationDestination()
        await router.refresh(); await setup.refresh(configuration: candidate)
        XCTAssertEqual(setup.preview?.context.configPath, candidate.path)
        XCTAssertEqual(router.selectedConfiguration, original)
        XCTAssertFalse(FileManager.default.fileExists(atPath: candidate.path)); XCTAssertTrue(native.added.isEmpty)
        await setup.save(.createConfiguration(account: account, incomingCredential: account.credential, defaultAccountId: account.id),
                         creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"), configuration: candidate)
        XCTAssertEqual(setup.state, .saved, setup.error ?? "No error")
        XCTAssertEqual(router.selectedConfiguration, candidate)
        XCTAssertEqual(native.added, [account.credential])
        XCTAssertEqual(try Data(contentsOf: home.appendingPathComponent("config.toml")), originalProvider)
    }
    func testCandidateFinalSaveRejectsChangedOriginalSourceBeforeSelectionOrCreation() async throws {
        let original = router.selectedConfiguration
        let candidate = try SetupWorkspaceStore(root: root.appendingPathComponent("workspace")).allocateConfigurationDestination()
        await router.refresh(); await setup.refresh(configuration: candidate)
        let provider = home.appendingPathComponent("config.toml")
        let changed = Data(String(decoding: originalProvider, as: UTF8.self).replacingOccurrences(of: "https://synthetic.invalid/v1", with: "https://changed.invalid/v1").utf8)
        try changed.write(to: provider)
        await setup.save(.createConfiguration(account: account, incomingCredential: account.credential, defaultAccountId: account.id),
                         creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"), configuration: candidate)
        XCTAssertNotEqual(setup.state, .saved)
        XCTAssertEqual(router.selectedConfiguration, original)
        XCTAssertTrue(native.added.isEmpty); XCTAssertFalse(FileManager.default.fileExists(atPath: candidate.path))
        XCTAssertEqual(try Data(contentsOf: provider), changed)
    }
    func testPendingSaveCannotReplaceReadySelectedConfiguration() async throws {
        await router.refresh(); await setup.refresh()
        await setup.save(.createConfiguration(account: account, incomingCredential: account.credential, defaultAccountId: account.id))
        XCTAssertEqual(setup.state, .saved)
        let bytes = try Data(contentsOf: config)
        let candidate = try SetupWorkspaceStore(root: root.appendingPathComponent("workspace")).allocateConfigurationDestination()
        await setup.refresh(configuration: candidate)
        await setup.save(.createConfiguration(account: account, incomingCredential: account.credential, defaultAccountId: account.id),
                         creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"), configuration: candidate)
        XCTAssertNotEqual(setup.state, .saved); XCTAssertEqual(router.selectedConfiguration, config)
        XCTAssertEqual(try Data(contentsOf: config), bytes); XCTAssertTrue(native.added.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: candidate.path))
    }
    func testPendingSaveRejectsFreshCurrentAndCandidateLeasesBeforeSelection() async throws {
        for lockCurrent in [true, false] {
            let candidate = try SetupWorkspaceStore(root: root.appendingPathComponent("workspace-\(UUID())")).allocateConfigurationDestination()
            await router.refresh(); await setup.refresh(configuration: candidate)
            let locked = lockCurrent ? config! : candidate
            let preview = try await backend.previewSetup(configPath: locked, browseHome: home)
            let evidence = SetupTransactionStore(configPath: locked)
            try evidence.begin(context: preview.context, operationID: UUID().uuidString, receipt: nil)
            await setup.save(.createConfiguration(account: account, incomingCredential: account.credential, defaultAccountId: account.id),
                             creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"), configuration: candidate)
            XCTAssertEqual(router.selectedConfiguration, config); XCTAssertTrue(native.added.isEmpty)
            XCTAssertFalse(FileManager.default.fileExists(atPath: candidate.path)); XCTAssertFalse(FileManager.default.fileExists(atPath: config.path))
            try evidence.cancelBeforeMutation()
        }
    }
    func testPendingSaveRejectsOccupiedPortBeforeSelectionOrKeyCreation() async throws {
        let candidate = try SetupWorkspaceStore(root: root.appendingPathComponent("workspace")).allocateConfigurationDestination()
        await router.refresh(); await setup.refresh(configuration: candidate)
        let fd = socket(AF_INET, SOCK_STREAM, 0)
        XCTAssertGreaterThanOrEqual(fd, 0); guard fd >= 0 else { return }
        defer { close(fd) }
        var address = sockaddr_in(); address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size); address.sin_family = sa_family_t(AF_INET)
        address.sin_port = UInt16(8787).bigEndian; address.sin_addr.s_addr = inet_addr("127.0.0.1")
        let bound = withUnsafePointer(to: &address) { $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { Darwin.bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) } }
        XCTAssertEqual(bound, 0); guard bound == 0 else { return }; XCTAssertEqual(listen(fd, 1), 0)
        await setup.save(.createConfiguration(account: account, incomingCredential: account.credential, defaultAccountId: account.id),
                         creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"), configuration: candidate)
        XCTAssertEqual(router.selectedConfiguration, config); XCTAssertTrue(native.added.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: candidate.path))
    }
    func testRealMissingBridgeKeepsProviderRecoveryEvidenceBlockingBeforeNativeCreation() async throws {
        for name in ["activation.json", "codex-config-11111111-1111-4111-8111-111111111111.toml", "account-setup-checkpoint-synthetic.json"] {
            let evidence = directory.appendingPathComponent(name)
            try Data("unsafe-recovery-evidence".utf8).write(to: evidence)
            let inspection = try await backend.inspect(configPath: config, browseHome: home)
            XCTAssertTrue(inspection.provider.recoveryRequired, name)
            await router.refresh(); await setup.refresh()
            await setup.save(.createConfiguration(account: account, incomingCredential: nil, defaultAccountId: nil), creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"))
            XCTAssertTrue(native.added.isEmpty); XCTAssertFalse(FileManager.default.fileExists(atPath: config.path))
            XCTAssertEqual(try Data(contentsOf: evidence), Data("unsafe-recovery-evidence".utf8))
            try FileManager.default.removeItem(at: evidence)
        }
    }
    func testRealMissingBridgeKeepsAbandonedAndUnsafeNativeEvidenceBlocking() async throws {
        let preview = try await backend.previewSetup(configPath: config, browseHome: home)
        let operation = UUID().uuidString, transaction = SetupTransactionStore(configPath: config)
        try transaction.begin(context: preview.context, operationID: operation, receipt: nil)
        try transaction.prepare(.init(operationId: operation, account: account, context: preview.context))
        try makeControllers(); await router.refresh(); await setup.refresh()
        XCTAssertFalse(router.canBeginAccountSetup); XCTAssertEqual(setup.state, .recoveryRequired)
        await setup.save(.createConfiguration(account: account, incomingCredential: nil, defaultAccountId: nil), creatingCredentialFor: account.id, secret: try KeychainSecret("PUBLIC_SYNTHETIC"))
        XCTAssertTrue(native.added.isEmpty); XCTAssertFalse(FileManager.default.fileExists(atPath: config.path))
        let receiptPath = directory.appendingPathComponent("account-setup.json"), lockPath = directory.appendingPathComponent(".activation.lock")
        XCTAssertTrue(FileManager.default.fileExists(atPath: receiptPath.path)); XCTAssertTrue(FileManager.default.fileExists(atPath: lockPath.path))
        // Receipt-only and lease-only interruption must each retain their own authority.
        let leaseBytes = try Data(contentsOf: lockPath)
        try FileManager.default.removeItem(at: lockPath)
        try makeControllers(); await setup.refresh()
        XCTAssertFalse(router.canBeginAccountSetup); XCTAssertEqual(setup.state, .recoveryRequired); XCTAssertTrue(native.added.isEmpty)
        try FileManager.default.removeItem(at: receiptPath)
        try leaseBytes.write(to: lockPath)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: lockPath.path)
        try makeControllers(); await setup.refresh()
        XCTAssertFalse(router.canBeginAccountSetup); XCTAssertEqual(setup.state, .recoveryRequired); XCTAssertTrue(native.added.isEmpty)
        // The remaining cases alter only this test's owned evidence after observing refusal.
        try FileManager.default.removeItem(at: lockPath)
        try FileManager.default.createSymbolicLink(at: receiptPath, withDestinationURL: home.appendingPathComponent("config.toml"))
        try makeControllers(); await setup.refresh()
        XCTAssertFalse(router.canBeginAccountSetup); XCTAssertEqual(setup.state, .recoveryRequired); XCTAssertTrue(native.added.isEmpty)
        try FileManager.default.removeItem(at: receiptPath)
        try Data("malformed-lease".utf8).write(to: lockPath)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: lockPath.path)
        try makeControllers(); await setup.refresh()
        XCTAssertFalse(router.canBeginAccountSetup); XCTAssertEqual(setup.state, .recoveryRequired); XCTAssertTrue(native.added.isEmpty)
    }
}
