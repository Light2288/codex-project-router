import SwiftUI
import CompanionCore

@MainActor struct RouterOverviewView: View {
    let controller: RouterController
    @Binding var pendingRoutingMode: ProjectRoutingMode?
    let showSetup: () -> Void
    let showRecovery: () -> Void
    @State private var showActivationNotice = false
    private var display: ControlsPresentation { .init(controller: controller, pendingRoutingMode: pendingRoutingMode) }

    var body: some View {
        VStack(alignment: .leading, spacing: CompanionStyle.sectionSpacing) {
            CompanionTaskHeader(title: "Overview", detail: "Choose how Codex connects, then choose whether projects use their saved connections.")
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    nextAction
                }.frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }
            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Project routing").font(.headline).textSelection(.enabled)
                    Text(display.routingState).font(.title2.weight(.semibold)).textSelection(.enabled)
                    if controller.ownedRouter != nil, let title = display.routingActionTitle {
                        Button(title) {
                            guard case .known(let mode) = controller.projectRoutingStatus else { return }
                            let target: ProjectRoutingMode = mode == .on ? .off : .on
                            pendingRoutingMode = target
                            Task { await controller.setProjectRouting(target); pendingRoutingMode = nil }
                        }.disabled(!controller.canSetProjectRouting)
                    }
                    Text("On uses each project's saved connection. Off preserves those choices and uses the running default for every identified project. Codex still needs the router while routing is Off.")
                        .foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                    Text(display.globalAccount).fontWeight(.semibold).textSelection(.enabled)
                    if case .observed(let runtime) = controller.projectListRuntimeState,
                       let saved = controller.inspection?.configuration.defaultAccount,
                       saved.id != runtime.defaultAccount.id {
                        CompanionNotice(title: "The running default differs from the saved default", detail: "Running default: \(runtime.defaultAccount.displayName). Saved default: \(saved.displayName).")
                    }
                    if let text = display.originalConnectionGuidance { Text(text).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled) }
                    if controller.inspection?.configuration.mode == "legacy" {
                        Text("This older setup uses Codex's existing key. Its project labels do not select separate connections.").textSelection(.enabled)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(6)
            }
            if let text = display.assignmentGuidance { CompanionNotice(title: "Project save needs attention", detail: text, kind: .warning) }
            if let error = controller.routingModeError { CompanionNotice(title: "Routing mode could not be confirmed", detail: error + " Refresh before changing it again.", kind: .warning) }
            if let error = controller.error {
                CompanionNotice(title: "The last action could not finish", detail: error, kind: .error)
                Button("Review recovery steps", action: showRecovery)
            }
            DisclosureGroup("Connection details") {
                VStack(alignment: .leading, spacing: 8) {
                    detail("Saved setup", display.configuration)
                    detail("Codex settings on disk", display.disk)
                    detail("Router readiness", display.readiness)
                    detail("Process ownership", display.ownership)
                    detail("Reply check", display.confirmation)
                    Text("Saved settings and a ready router do not prove that Codex reloaded its settings, the service accepted a key or billing succeeded.")
                        .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                }.padding(.top, 8)
            }
            Button("Stop or return to the original connection…", action: showRecovery)
            Text("Closing this window keeps the app and its router running. Use Quit to close the app safely.")
                .font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
        }
        .alert("Activate routing for every chat using this provider?", isPresented: $showActivationNotice) {
            Button("Cancel", role: .cancel) {}
            Button("Connect Codex") { Task { await controller.activate() } }
        } message: {
            Text("This changes the provider-wide setting. Identified projects without an override inherit the configured default connection; unresolved project identity may block a request. Restart Codex manually after this initial activation and confirm a working routed response. The listener is still required while project routing is Off. Keep it running until direct recovery is confirmed.")
        }
    }
    @ViewBuilder private var nextAction: some View {
        switch display.nextStep {
        case .waiting:
            CompanionNotice(title: "Checking an operation", detail: "Keep the app open. Refresh to check the result before trying another change.")
            if !controller.busy { Button("Review operation and recovery", action: showRecovery) }
        case .setup:
            Text("Finish your setup").font(.headline).textSelection(.enabled)
            Text("Save the connections Codex can use before starting the router.").textSelection(.enabled)
            Button("Open setup", action: showSetup).buttonStyle(.borderedProminent)
        case .start:
            Text("Ready to start the router").font(.headline).textSelection(.enabled)
            Text("Starting leaves project routing Off and does not change Codex's connection.").textSelection(.enabled)
            Button("Start router (routing Off)") { Task { await controller.start() } }
                .buttonStyle(.borderedProminent).disabled(!controller.canStart).accessibilityIdentifier("overview-start")
        case .connect:
            Text("Router running — connect Codex next").font(.headline).textSelection(.enabled)
            Text("Connect Codex changes this provider's settings to use the router for its chats. You will restart Codex yourself and check a reply afterward.").textSelection(.enabled)
            Button("Connect Codex…") { showActivationNotice = true }
                .buttonStyle(.borderedProminent).disabled(!controller.canActivate).accessibilityIdentifier("overview-connect")
        case .verifyRouted:
            Text("Check a reply in Codex").font(.headline).textSelection(.enabled)
            Text("Quit and reopen Codex, then send a message. Confirm only after you receive a working reply through the router. A ready router alone does not establish that a reply worked.").textSelection(.enabled)
            Button("I restarted Codex and received a routed response") { Task { await controller.confirmRoutedResponse() } }
                .buttonStyle(.borderedProminent).disabled(!controller.canConfirmRoutedResponse).accessibilityIdentifier("overview-confirm-routed")
        case .routing:
            CompanionNotice(title: "You confirmed a reply through the router", detail: "Project routing is \(display.routingState). You can review or change project assignments in Projects.", kind: .success)
        case .recovery:
            CompanionNotice(title: "Review recovery before continuing", detail: "The app has retained connection or listener information that needs attention. Keep any running router available while you follow the recovery steps.", kind: .warning)
            Button("Show recovery steps", action: showRecovery).buttonStyle(.borderedProminent)
        case .unavailable:
            CompanionNotice(title: "Connection state is not confirmed", detail: "Refresh to inspect the current setup and router. Review recovery if the state stays unavailable.", kind: .warning)
            Button("Review recovery steps", action: showRecovery).buttonStyle(.borderedProminent)
        }
    }
    private func detail(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.caption).foregroundStyle(CompanionStyle.secondaryText)
            Text(value)
        }.textSelection(.enabled)
    }
}
