import SwiftUI
import CompanionCore

@MainActor struct SetupSettingsView: View {
    let router: RouterController
    let navigation: SetupNavigation
    let openSetup: () -> Void
    let selectNode: () -> Void
    let showRecovery: () -> Void
    @State private var advanced = false
    private var missingRuntime: Bool { router.error == CompanionError.nodeUnavailable.rawValue }
    var body: some View {
        VStack(alignment: .leading, spacing: CompanionStyle.sectionSpacing) {
            CompanionTaskHeader(title: "Setup", detail: "Add the connections your projects can use, or choose their default.")
            if let guidance = ControlsPresentation(controller: router).accountSetupGuidance, !navigation.isReady {
                CompanionNotice(title: "Finish setting up your connections", detail: guidance, kind: .warning)
            }
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("A connection is a service's API address and key, saved with a name you recognise. Adding one here does not create an account with the service.").textSelection(.enabled)
                    if router.inspection?.configuration.mode == "accounts" {
                        Text("Default connection: " + (router.inspection?.configuration.defaultAccount?.displayName ?? "Not chosen"))
                            .font(.headline).textSelection(.enabled)
                        ForEach(router.inspection?.configuration.accounts ?? [], id: \.id) { connection in
                            Text(connection.displayName).textSelection(.enabled)
                        }
                        HStack {
                            Button("Add a connection…") { Task { await navigation.beginAccountSetup(.add) } }
                                .buttonStyle(.borderedProminent).accessibilityIdentifier("setup-add-connection")
                            Button("Choose default…") { Task { await navigation.beginAccountSetup(.setDefault) } }
                                .accessibilityIdentifier("setup-choose-default")
                        }
                        Text("Projects without a different connection assigned use the default. Adding a connection keeps your current default and project assignments.")
                            .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                    } else if router.selectedConfiguration != nil, router.inspection?.configuration.state != "missing" {
                        Button("Import saved connections…") { Task { await navigation.beginAccountSetup(.importConfiguration) } }
                            .buttonStyle(.borderedProminent).accessibilityIdentifier("setup-import")
                        Text("Review existing addresses, keys and project assignments before saving the imported setup.").textSelection(.enabled)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).padding(8)
            } label: { Text("Connections").font(.headline).textSelection(.enabled) }
            if router.ownedRouter != nil || router.recoveryContext != nil || router.configurationLockRequiresResolution || router.mutationRequiresReconciliation {
                CompanionNotice(title: "Review now, save after a safe stop", detail: "Connection and default changes require the original connection to be restored, any required reply check completed and the router stopped safely. Turning project routing Off is not enough.")
                Button("Show safe recovery steps", action: showRecovery)
            }
            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    Text(router.selectedConfiguration?.path ?? "No saved setup selected")
                        .font(.callout.monospaced()).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                    Button("Open another setup…", action: openSetup).disabled(!router.canSelectConfiguration)
                    Text("The file stays in its private location on this Mac. Opening a setup never starts the router or changes Codex's connection.")
                        .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(8)
            } label: { Text("Saved setup file").font(.headline).textSelection(.enabled) }
            if missingRuntime {
                CompanionNotice(title: "Node 24 is needed", detail: "Install Node 24, then select its executable to continue.", kind: .warning)
                runtimeChoice
            }
            DisclosureGroup("Advanced", isExpanded: $advanced) {
                VStack(alignment: .leading, spacing: 12) {
                    if !missingRuntime { runtimeChoice }
                    Text("Configuration formats and Keychain references stay compatible with your existing setup. For unsafe files or unfinished operations, follow the recovery steps before changing anything.")
                        .font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                }.padding(.top, 10)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
    private var runtimeChoice: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Node runtime").font(.headline).textSelection(.enabled)
            Text(router.selectedNode?.path ?? "Automatic installed Node 24 discovery")
                .font(.callout.monospaced()).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            Button("Select Node 24 executable…", action: selectNode).disabled(!router.canSelectNode)
        }
    }
}
