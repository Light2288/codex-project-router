import SwiftUI
import AppKit
import CompanionCore

@MainActor struct SetupEntryView: View {
    let router: RouterController
    let navigation: SetupNavigation
    let openSetup: () -> Void
    let chooseDestination: () -> Void
    let selectNode: () -> Void
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CompanionStyle.sectionSpacing) {
                HStack(spacing: 12) {
                    if let icon = NSImage(named: "CompanionIcon") {
                        Image(nsImage: icon).resizable().scaledToFit().frame(width: 52, height: 52).accessibilityHidden(true)
                    }
                    Text("Codex Project Router").font(.headline).textSelection(.enabled)
                }
                switch navigation.presentation {
                case .checking:
                    CompanionTaskHeader(title: "Checking saved setup…", detail: "Looking for your saved choices and any unfinished work.")
                        .accessibilityIdentifier("entry-checking")
                    ProgressView().controlSize(.small)
                case .missingSetup:
                    CompanionTaskHeader(title: "Saved setup not found", detail: "The setup you used before is no longer at its remembered location. Choose its current file, or check again if it is temporarily unavailable.")
                        .accessibilityIdentifier("entry-missing")
                    if let path = router.selectedConfiguration?.path {
                        Text(path).font(.callout.monospaced()).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                    }
                    CompanionNotice(title: "Check the connection before stopping", detail: "A missing setup does not tell us which connection Codex is using. Keep any saved recovery files.", kind: .warning)
                    HStack {
                        Button("Open an existing setup…", action: openSetup).buttonStyle(.borderedProminent).disabled(!router.canSelectConfiguration).accessibilityIdentifier("entry-open")
                        Button("Check again") { Task { await navigation.refreshEntry() } }.accessibilityIdentifier("entry-recheck")
                    }
                    if router.canSelectConfiguration, router.inspection?.provider.recoveryRequired == false {
                        Button("Create a new setup") { Task { await navigation.beginNewSetup() } }.accessibilityIdentifier("entry-create")
                        Text("Create a separate setup only if you no longer need the missing one and no recovery steps remain.").font(.callout).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Button("Choose a different save location…", action: chooseDestination)
                    }
                case .resume:
                    CompanionTaskHeader(title: "Continue unfinished setup", detail: "Your choices were saved on this Mac. Pasted API keys were cleared; enter them again when asked.")
                    Button("Resume setup") { Task { await navigation.resumeDraft() } }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                    Button("Discard unfinished setup…", action: discard)
                    if navigation.isReady { Button("Keep using current setup") { navigation.showCurrentSetup() } }
                    Button("Browse projects") { navigation.browseProjects() }.accessibilityIdentifier("entry-browse")
                default:
                    CompanionTaskHeader(title: "Welcome to Codex Project Router", detail: "Choose a different API connection for each Codex project.")
                        .accessibilityIdentifier("entry-welcome")
                    Text("For example, use a work connection for work projects and a personal connection for others. A connection is a service's API address and key, saved with a name you recognise.")
                        .textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                    CompanionNotice(title: "Before you begin", detail: "Codex must already work with a supported API service, using its API address and an API key. This app can choose between API connections, such as a personal API connection and a work API connection. It cannot use ChatGPT subscription sign-in as a connection or mix it with API connections across projects.")
                    VStack(alignment: .leading, spacing: 8) {
                        Button("Create a new setup") { Task { await navigation.beginNewSetup() } }.accessibilityIdentifier("entry-create")
                            .buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                        Text("Creating and saving a setup does not start the router or change Codex's connection. You choose when to do that later.")
                            .foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                    }
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Already have a saved setup?").font(.headline).textSelection(.enabled)
                        Text("Open its file to keep your existing connections and project assignments.").foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Button("Open an existing setup…", action: openSetup).disabled(!router.canSelectConfiguration)
                    }
                    Divider()
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Save location").font(.headline).textSelection(.enabled)
                        Text("Your Project Router configuration will be saved in its own folder inside:").foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Text(router.setupWorkspaceRoot.appendingPathComponent("setups", isDirectory: true).path)
                            .font(.callout.monospaced()).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                        Text("Most people can use this location. Choose another private folder if you keep separate router setups or organise configuration files elsewhere.").foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Text("The configuration stores your named connections, references to their keys, and project assignments. API keys themselves stay in macOS Keychain.").foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled)
                        Button("Choose a different save location…", action: chooseDestination).disabled(!router.canSelectConfiguration)
                    }
                }
                if let error = navigation.error { CompanionNotice(title: "Setup needs attention", detail: error, kind: .error) }
                if let error = router.error {
                    CompanionNotice(title: "The setup could not be checked", detail: error, kind: .warning)
                    if error == CompanionError.nodeUnavailable.rawValue {
                        Text("Install Node 24, then select its executable to continue.").textSelection(.enabled)
                        Button("Select Node 24 executable…", action: selectNode).disabled(!router.canSelectNode)
                    }
                    Button("Refresh") { Task { await navigation.refreshEntry() } }
                }
            }.frame(maxWidth: 620, alignment: .leading).padding(32).frame(maxWidth: .infinity)
        }.frame(minWidth: 600, minHeight: 560)
    }
    private func discard() {
        let alert = NSAlert(); alert.messageText = "Discard unfinished setup?"
        alert.informativeText = "This removes saved progress only. Your saved connections, keys and current setup remain in place."
        alert.addButton(withTitle: "Keep setup"); alert.addButton(withTitle: "Discard setup")
        if alert.runModal() == .alertSecondButtonReturn {
            do { try navigation.discardDraft() } catch { navigation.report(error) }
        }
    }
}
