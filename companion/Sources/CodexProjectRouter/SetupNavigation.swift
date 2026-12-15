import AppKit
import CompanionCore
import Observation

/// Owns non-secret progress independently of the selected, runnable configuration.
@MainActor @Observable final class SetupNavigation {
    enum Presentation: Equatable { case checking, welcome, resume, guide, projects, everyday, missingSetup, needsAttention }
    enum CloseDecision { case save, discard, keepWorking }
    private(set) var presentation: Presentation = .checking
    private(set) var flow: AccountSetupFlow?
    private(set) var destination: URL?
    private(set) var draft: SetupDraft?
    private(set) var error: String?
    private(set) var notice: String?
    private let router: RouterController
    private let setup: AccountSetupController
    private let workspace: SetupWorkspaceStore
    private let decideClose: @MainActor () async -> CloseDecision
    private var generation = 0
    private var entrySequence = 0
    private var draftID = UUID()
    private var closeTask: Task<Bool, Never>?
    private var saving = false
    var showsCodexPrerequisiteGuidance: Bool {
        presentation == .needsAttention && router.selectedConfiguration == nil && !isReady &&
            flow == nil && draft == nil && !operationalAttention &&
            (setup.error != nil || router.error != nil) &&
            ![error, setup.error, router.error].contains(CompanionError.privateState.rawValue) &&
            setup.pendingReceipt == nil && setup.pendingOperationID == nil
    }
    var requestGeneration: Int { generation }
    var hasProgress: Bool { flow != nil }
    var isReady: Bool { router.inspection?.configuration.state == "valid" && router.inspection?.configuration.setupState == "ready" }
    init(router: RouterController, setup: AccountSetupController, workspace: SetupWorkspaceStore,
         decideClose: @escaping @MainActor () async -> CloseDecision = SetupNavigation.presentCloseDecision) {
        self.router = router; self.setup = setup; self.workspace = workspace; self.decideClose = decideClose
    }
    private var operationalAttention: Bool {
        router.mutationRequiresReconciliation || router.assignmentRequiresReconciliation || router.configurationLockRequiresResolution ||
            router.uncertainSetupOperationID != nil || (router.recoveryContext != nil && router.desktopConfirmation != .confirmedDirect) ||
            router.inspection?.provider.recoveryRequired == true || router.needsManualListenerCleanup ||
            router.error == CompanionError.privateState.rawValue || router.error == CompanionError.instanceRunning.rawValue ||
            ["invalid", "unavailable"].contains(router.inspection?.configuration.state ?? "")
    }
    func refreshEntry() async {
        entrySequence += 1
        let sequence = entrySequence
        let request = generation
        func isCurrent() -> Bool { request == generation && sequence == entrySequence }
        await router.refreshAndWait()
        guard isCurrent(), !saving else { return }
        if operationalAttention {
            if router.uncertainSetupOperationID != nil || router.configurationLockRequiresResolution { await setup.refresh() }
            guard isCurrent() else { return }
            presentation = .needsAttention; return
        }
        do {
            let stored = try workspace.loadDraft(); draft = stored
            if let stored {
                guard let destination = stored.destination else { throw CompanionError.privateState }
                // Re-read the exact destination before offering a new-key draft again.
                await setup.refresh(configuration: URL(fileURLWithPath: destination))
                guard isCurrent() else { return }
                if setup.state == .recoveryRequired || setup.state == .uncertain {
                    presentation = .needsAttention; return
                }
                if let preview = setup.preview, try alreadySaved(stored, preview: preview) {
                    do { try workspace.removeDraft(id: stored.id); draft = nil; notice = "Setup saved — ready to start." }
                    catch { self.error = "Setup was saved. Unfinished setup cleanup needs attention. \(error.localizedDescription)"; presentation = .needsAttention; return }
                } else if let preview = setup.preview, savedAdditionConflicts(stored, preview: preview) {
                    throw CompanionError.privateState
                } else if flow == nil {
                    presentation = isReady ? .everyday : .resume; return
                }
            }
            if flow != nil { presentation = .guide; return }
            if isReady { presentation = .everyday }
            else if let selected = router.selectedConfiguration, router.inspection?.configuration.state == "valid" {
                await openGuide(configuration: selected, intent: nil, request: request, entryRequest: sequence)
            } else if router.selectedConfiguration != nil, router.inspection?.configuration.state == "missing" {
                error = nil
                presentation = .missingSetup
            } else if router.error == CompanionError.nodeUnavailable.rawValue, router.selectedConfiguration == nil {
                presentation = .welcome
            } else if router.error != nil || router.selectedConfiguration != nil {
                error = router.error
                presentation = .needsAttention
            } else { presentation = .welcome }
        } catch { self.error = error.localizedDescription; presentation = .needsAttention }
    }
    func beginNewSetup() async { await beginNewSetup(at: nil) }
    func beginNewSetup(at candidate: URL?) async {
        guard !saving, setup.canDismiss else { return }
        generation += 1; let request = generation
        do {
            guard try workspace.loadDraft() == nil, flow == nil else { presentation = .resume; return }
            await router.refreshAndWait()
            guard request == generation else { return }
            if router.error == CompanionError.nodeUnavailable.rawValue {
                error = router.error; presentation = router.selectedConfiguration == nil ? .welcome : .needsAttention; return
            }
            guard !operationalAttention, !isReady, router.canSelectConfiguration,
                  router.inspection?.configuration.state == "missing", router.inspection?.provider.recoveryRequired == false else {
                error = "Keep using the current setup, or finish recovery before creating a new configuration."; presentation = isReady ? .everyday : .needsAttention; return
            }
            let path = try candidate ?? workspace.allocateConfigurationDestination()
            await openGuide(configuration: path, intent: .add, request: request)
        } catch { self.error = error.localizedDescription; presentation = .needsAttention }
    }
    func cancelPendingNavigation() {
        guard flow == nil, !saving else { return }
        generation += 1; setup.cancelPreview()
    }
    func openExistingConfiguration(_ path: URL, request: Int) async {
        guard request == generation, flow == nil else { return }
        do {
            guard try workspace.loadDraft() == nil else { presentation = .resume; return }
            await router.selectConfiguration(path)
            guard request == generation else { return }
            await refreshEntry()
        } catch { self.error = error.localizedDescription; presentation = .needsAttention }
    }
    func beginAccountSetup(_ intent: AccountSetupIntent) async {
        guard !saving, setup.canDismiss else { return }
        generation += 1; let request = generation
        do {
            if let stored = try workspace.loadDraft() { draft = stored; presentation = .resume; return }
            guard flow == nil, let selected = router.selectedConfiguration else { return }
            await openGuide(configuration: selected, intent: intent, request: request)
        } catch { self.error = error.localizedDescription; presentation = .needsAttention }
    }
    private func openGuide(configuration: URL, intent: AccountSetupIntent?, request: Int, entryRequest: Int? = nil) async {
        await setup.refresh(configuration: configuration)
        guard request == generation, entryRequest == nil || entryRequest == entrySequence else { return }
        guard setup.state == .ready, let preview = setup.preview else {
            error = setup.error; presentation = .needsAttention; return
        }
        let resolved = intent ?? (["legacy", "enabled"].contains(preview.sourceKind) ? .importConfiguration : preview.accounts.isEmpty ? .add : .complete)
        destination = configuration; flow = AccountSetupFlow(preview: preview, intent: resolved)
        draftID = UUID(); error = nil; presentation = .guide
    }
    func resumeDraft() async {
        guard !saving, setup.canDismiss else { return }
        generation += 1; let request = generation
        do {
            guard let stored = try workspace.loadDraft() else { await refreshEntry(); return }
            draft = stored
            await router.refreshAndWait()
            guard request == generation else { return }
            guard !operationalAttention else { presentation = .needsAttention; return }
            guard let destination = stored.destination else { throw CompanionError.privateState }
            let path = URL(fileURLWithPath: destination)
            // A later task can never move a ready selected setup to another location.
            guard !isReady || router.selectedConfiguration == path else { throw CompanionError.privateState }
            await setup.refresh(configuration: path)
            guard request == generation else { return }
            guard setup.state == .ready, let preview = setup.preview else { error = setup.error; presentation = .needsAttention; return }
            if try alreadySaved(stored, preview: preview) {
                try workspace.removeDraft(id: stored.id); draft = nil; notice = "Setup saved — ready to start."; await refreshEntry(); return
            }
            guard !savedAdditionConflicts(stored, preview: preview) else { throw CompanionError.privateState }
            let intent: AccountSetupIntent
            switch stored.intent { case .add: intent = .add; case .complete: intent = .complete; case .setDefault: intent = .setDefault; case .importConfiguration: intent = .importConfiguration }
            let restored = AccountSetupFlow(preview: preview, intent: intent)
            try restored.restore(stored, against: preview)
            self.destination = path; draftID = stored.id; flow = restored; error = nil; presentation = .guide
        } catch { self.error = error.localizedDescription; presentation = .needsAttention }
    }
    private func snapshot(_ flow: AccountSetupFlow) throws -> SetupDraft {
        var value = try flow.makeDraft(id: draftID)
        if flow.form.defaultIsPreserved { value.defaultAccountID = flow.form.preview.defaultAccountId; value.defaultConfirmed = value.defaultAccountID != nil }
        return value
    }
    func saveAndFinishLater() async {
        guard !saving, setup.canDismiss, let flow else { return }
        do {
            let value = try snapshot(flow)
            try workspace.saveDraft(value); draft = value
            abandonForm(); presentation = isReady ? .everyday : .resume; error = nil
        } catch {
            flow.clearSecret(); self.error = error.localizedDescription + " Pasted API keys were cleared; enter them again before saving setup."
            // Even published-with-cleanup-error leaves the form open and says exactly what happened.
            presentation = .guide
        }
    }
    func save() async {
        guard !saving, let flow, let destination else { return }
        saving = true
        defer { saving = false }
        do {
            let submission = try flow.form.prepareSave(entry: &flow.secret)
            defer { submission.secret?.discard() }
            let value = try snapshot(flow)
            try workspace.saveDraft(value); draft = value
            await setup.save(submission.change, creatingCredentialFor: submission.accountID, secret: submission.secret, configuration: destination)
            if setup.state == .saved {
                abandonForm(); notice = "Setup saved — ready to start. Start begins with project routing Off."
                do { try workspace.removeDraft(id: value.id); draft = nil; error = nil; presentation = .everyday }
                catch { self.error = "Setup was saved. Unfinished setup cleanup needs attention. \(error.localizedDescription)"; presentation = .needsAttention }
            }
        } catch { flow.clearSecret(); self.error = error.localizedDescription }
    }
    func discardDraft() throws {
        guard !saving, setup.canDismiss, !router.busy, !router.mutationRequiresReconciliation else { throw CompanionError.mutationBusy }
        if let stored = try workspace.loadDraft() { try workspace.removeDraft(id: stored.id) }
        draft = nil; abandonForm(); error = nil; presentation = isReady ? .everyday : .welcome
    }
    func report(_ error: Error) { self.error = error.localizedDescription }
    func showDraftConflict() { presentation = .resume }
    func showGuide() { if flow != nil { presentation = .guide } }
    func showOperationalGuidance() { presentation = .needsAttention }
    func browseProjects() { generation += 1; presentation = .projects }
    func showCurrentSetup() {
        generation += 1
        if flow != nil { presentation = .guide }
        else if operationalAttention { presentation = .needsAttention }
        else if isReady { presentation = .everyday }
        else if draft != nil { presentation = .resume }
        else if router.selectedConfiguration != nil, router.inspection?.configuration.state == "missing" { presentation = .missingSetup }
        else { presentation = .welcome }
    }
    func requestClose() async -> Bool {
        if let closeTask { return await closeTask.value }
        let task = Task { await self.resolveClose() }; closeTask = task
        defer { closeTask = nil }
        return await task.value
    }
    private func resolveClose() async -> Bool {
        guard !saving, setup.canDismiss, !router.busy, !router.mutationRequiresReconciliation, !router.assignmentRequiresReconciliation else { return false }
        guard flow != nil else { abandonForm(); return true }
        switch await decideClose() {
        case .keepWorking: return false
        case .save:
            await saveAndFinishLater(); return flow == nil
        case .discard:
            do { try discardDraft(); return true } catch { self.error = error.localizedDescription; return false }
        }
    }
    private func abandonForm() {
        generation += 1; flow?.clearSecret(); flow = nil; destination = nil; setup.cancelPreview()
    }
    private func savedAdditionConflicts(_ draft: SetupDraft, preview: SetupPreview) -> Bool {
        guard preview.sourceKind == "accounts" else { return false }
        if let id = draft.pendingAccountID, preview.accounts.contains(where: { $0.id == id }) { return true }
        return draft.accounts.contains { account in
            account.keyMethod == .newKey && preview.accounts.contains(where: { $0.id == account.id })
        }
    }
    private func alreadySaved(_ draft: SetupDraft, preview: SetupPreview) throws -> Bool {
        guard let destination = draft.destination, preview.sourceKind == "accounts", preview.setupState == "ready", preview.context.configPath == draft.destination,
              draft.defaultConfirmed, preview.defaultAccountId == draft.defaultAccountID,
              draft.originalKeyReference == preview.incomingCredential,
              Set(draft.accounts.map(\.id)) == Set(preview.accounts.map(\.id)) else { return false }
        let receipt = try SetupTransactionStore(configPath: URL(fileURLWithPath: destination)).load()
        for account in draft.accounts {
            guard let actual = preview.accounts.first(where: { $0.id == account.id }), actual.displayName == account.displayName,
                  actual.upstreamBaseUrl == (try? AccountRecord.normalizedUpstreamBaseURL(account.upstreamBaseURL)) else { return false }
            if account.keyMethod == .newKey {
                guard let chosenPath = account.newKeychainPath, let receipt, receipt.phase == .complete, receipt.context == preview.context,
                      receipt.reference == CredentialReference(keychainPath: chosenPath, service: "codex-project-router", account: "account-\(account.id)"),
                      receipt.account.id == account.id, receipt.account.displayName == actual.displayName,
                      receipt.account.upstreamBaseUrl == actual.upstreamBaseUrl, receipt.reference == actual.credential else { return false }
            } else if actual.credential != account.savedKeyReference { return false }
        }
        return true
    }
    static func presentCloseDecision() async -> CloseDecision {
        let alert = NSAlert(); alert.messageText = "Keep this unfinished setup?"
        alert.informativeText = "Finish later saves your choices on this Mac. Pasted API keys are cleared and must be entered again."
        alert.addButton(withTitle: "Finish later").keyEquivalent = "\r"
        alert.addButton(withTitle: "Discard setup")
        alert.addButton(withTitle: "Keep working").keyEquivalent = "\u{1b}"
        NSApp.activate(ignoringOtherApps: true)
        switch alert.runModal() { case .alertFirstButtonReturn: return .save; case .alertSecondButtonReturn: return .discard; default: return .keepWorking }
    }
}
