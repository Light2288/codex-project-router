import SwiftUI
import CompanionCore

@MainActor struct RouterRecoveryView: View {
    let controller: RouterController
    let accountSetup: AccountSetupController?
    let setupNavigation: SetupNavigation?
    let guidance: QuitGuidance?
    let requestID: UUID?
    let showSetup: () -> Void
    @State private var manualExpanded = false
    @FocusState private var focused: QuitGuidance.Destination?
    @AccessibilityFocusState private var accessibilityFocused: QuitGuidance.Destination?
    private var display: ControlsPresentation { .init(controller: controller) }
    private var focusTarget: QuitGuidanceTarget? {
        guard let requestID, let guidance else { return nil }
        return .init(requestID: requestID, destination: guidance.destination)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: CompanionStyle.sectionSpacing) {
                    CompanionTaskHeader(title: "Recovery", detail: "Return Codex to its original connection, or review what is preventing a safe stop.")
                    VStack(alignment: .leading, spacing: 10) {
                        guidanceText(.status)
                        if controller.busy || controller.mutationRequiresReconciliation || controller.assignmentRequiresReconciliation {
                            CompanionNotice(title: "An operation is running or its result needs checking", detail: "Keep the app open. Refresh to check the outcome; do not repeat the change or remove a lock while its helper may still be running.", kind: .warning)
                        }
                        if let error = controller.error { CompanionNotice(title: "The last action needs attention", detail: error, kind: .error) }
                        if let text = display.assignmentGuidance { CompanionNotice(title: "Project save needs checking", detail: text, kind: .warning) }
                        Text("Codex settings on disk: \(display.disk)").textSelection(.enabled)
                        Text("Reply check: \(display.confirmation)").textSelection(.enabled)
                        Text(display.ownership).textSelection(.enabled)
                        Text(display.readiness).textSelection(.enabled)
                    }.id(QuitGuidance.Destination.status)
                    setupRecovery
                    if controller.needsManualListenerCleanup {
                        CompanionNotice(title: "Another listener needs manual inspection", detail: "This app does not own that listener and cannot adopt or stop it. Review the manual instructions below.", kind: .warning)
                    }
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("1. Restore the original connection").font(.headline).textSelection(.enabled)
                            Text("This restores the recorded provider address in Codex's settings. Keep the router running until Codex has reloaded the original connection and any required reply check is complete.").textSelection(.enabled)
                            guidanceText(.restoreDirect)
                            Button("Restore original connection") { Task { await controller.restoreDirect() } }
                                .disabled(!controller.canRestoreDirect).accessibilityIdentifier("recovery-restore")
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(6)
                    }.id(QuitGuidance.Destination.restoreDirect)
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("2. Check a reply after restarting Codex").font(.headline).textSelection(.enabled)
                            Text("Quit and reopen Codex yourself, then send a message. Confirm only after receiving a working reply with the original connection. The app cannot check this reply for you.").textSelection(.enabled)
                            guidanceText(.directResponse)
                            Button("I restarted Codex and received a direct response") { Task { await controller.confirmDirectResponse() } }
                                .disabled(!controller.canConfirmDirectResponse).accessibilityIdentifier("recovery-confirm-direct")
                            if controller.ownedRouter == nil, controller.canConfirmDirectResponse {
                                Text("No router is owned by this app. You may choose Quit to check the saved recovery information and close the idle app without confirming a reply. That does not confirm Codex has reloaded its settings.")
                                    .foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(6)
                    }.id(QuitGuidance.Destination.directResponse)
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("3. Stop the router when it is safe").font(.headline).textSelection(.enabled)
                            guidanceText(.stopRouter)
                            if controller.ownedRouter != nil {
                                Button("Stop owned router") { Task { await controller.stop() } }
                                    .disabled(!controller.canStop).accessibilityIdentifier("recovery-stop")
                                Text(controller.canStop
                                     ? "The current checks allow this app's router to stop. If it was started without connecting Codex, no new reply check is required."
                                     : "Keep the router running while the recovery checks above are incomplete. Project routing Off alone does not make stopping safe.")
                                    .textSelection(.enabled)
                            } else { Text("This app has no router process to stop.").textSelection(.enabled) }
                            if let outcome = controller.lastStopOutcome {
                                Text(outcome.childExited ? "The owned router exited." : "Router exit has not been confirmed.").textSelection(.enabled)
                                Text(outcome.portState == .empty ? "Its port is empty." : outcome.portState == .occupied ? "The port is occupied. Inspect the listener manually; the app will not stop it." : "The port state is unknown. Inspect it locally.").textSelection(.enabled)
                            }
                            Text("Use Quit to close the app after its safety check. Closing this window keeps the app and any owned router running.")
                                .foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(6)
                    }.id(QuitGuidance.Destination.stopRouter)
                    VStack(alignment: .leading, spacing: 10) {
                        guidanceText(.manualRecovery)
                        DisclosureGroup("Manual recovery and listener inspection", isExpanded: $manualExpanded) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("If automatic restoration is blocked, inspect the private activation.json beside the recorded setup and its named TOML backup locally. Restore only the original base_url for the recorded provider. Preserve authentication, models and unrelated edits. Keep recovery evidence; verify the helper has exited before manually resolving a lock.").textSelection(.enabled)
                                if let context = controller.recoveryContext ?? controller.inspection?.context {
                                    path("Recorded setup", context.configPath)
                                    path("Recorded provider", context.providerId)
                                    path("Recorded Codex settings", URL(fileURLWithPath: context.codexHome).appendingPathComponent("config.toml").path)
                                    Text("Restart Codex and check a reply after restoring its settings. For an external listener, inspect its port and independently verify the executable and origin before stopping it yourself. Retain an unverified listener for investigation.").textSelection(.enabled)
                                    Text("lsof -nP -iTCP:\(context.listenPort) -sTCP:LISTEN").font(.callout.monospaced()).textSelection(.enabled)
                                } else {
                                    Text("The original connection context is unavailable. Preserve the selected setup and recovery files; do not guess which provider setting or process to change.").textSelection(.enabled)
                                }
                            }.padding(.top, 10)
                        }
                    }.id(QuitGuidance.Destination.manualRecovery)
                    Button("Review setup", action: showSetup)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            .task(id: focusTarget) {
                guard let target = focusTarget else { return }
                if target.destination == .manualRecovery { manualExpanded = true }
                // Locate only a new request/blocker, after the required content joins layout.
                await Task.yield()
                guard !Task.isCancelled, focusTarget == target else { return }
                proxy.scrollTo(target.destination, anchor: .center)
                focused = target.destination
                accessibilityFocused = target.destination
            }
        }
    }
    @ViewBuilder private var setupRecovery: some View {
        if let accountSetup, accountSetup.state == .uncertain || accountSetup.state == .recoveryRequired {
            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Connection save needs checking").font(.headline).textSelection(.enabled)
                    Text("A key may have been created before the connection was linked. Do not create another key or retry Save. Keep the receipt and activation lock; check the outcome and verify that the helper has finished before resolving a lock manually.").textSelection(.enabled)
                    if let error = accountSetup.error { Text(error).textSelection(.enabled) }
                    if let receipt = accountSetup.pendingReceipt {
                        Text(receipt.account.displayName).fontWeight(.semibold).textSelection(.enabled)
                        SavedKeyDetails(reference: receipt.reference)
                        path("Saved receipt context", receipt.context.configPath)
                        Text("Saved phase: \(receipt.phase.rawValue)").textSelection(.enabled)
                    }
                    if accountSetup.state == .uncertain {
                        Button("Check operation outcome") { Task { await accountSetup.reconcile(); await setupNavigation?.refreshEntry() } }
                    }
                    if setupNavigation?.flow != nil { Button("Review setup progress") { setupNavigation?.showGuide() } }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }
        }
    }
    @ViewBuilder private func guidanceText(_ destination: QuitGuidance.Destination) -> some View {
        if let guidance, guidance.destination == destination {
            Text(guidance.text).font(.callout.weight(.semibold)).textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true).padding(10)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.primary, lineWidth: 2))
                .focusable().focused($focused, equals: destination)
                .accessibilityFocused($accessibilityFocused, equals: destination)
                .accessibilityIdentifier("recovery-guidance-" + String(describing: destination))
        }
    }
    private func path(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.caption).foregroundStyle(CompanionStyle.secondaryText)
            Text(value).font(.callout.monospaced()).fixedSize(horizontal: false, vertical: true)
        }.textSelection(.enabled)
    }
}
