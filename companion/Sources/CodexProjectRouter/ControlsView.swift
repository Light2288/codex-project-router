import SwiftUI
import AppKit
import UniformTypeIdentifiers
import CompanionCore

struct ControlsDisclosureState {
    var advancedExpanded = false
    var setupExpanded = false
    var recoveryExpanded = false
    mutating func reveal(for destination: QuitGuidance.Destination) {
        advancedExpanded = true
        if destination == .setup { setupExpanded = true }
        if destination == .manualRecovery { recoveryExpanded = true }
    }
}

@MainActor struct ControlsView: View {
    let controller: RouterController
    let navigation: QuitGuidanceNavigation
    var accountSetup: AccountSetupController? = nil
    var onCloseRequested: (() -> Void)? = nil
    @State private var destination: CompanionDestination = .overview
    @State private var projectListState = ProjectListViewState()
    @State private var setupNavigation: SetupNavigation?
    @State private var assignmentProject: Inspection.Entry?
    @State private var editingProjectID: String?
    @State private var disclosures = ControlsDisclosureState()
    @State private var pendingRoutingMode: ProjectRoutingMode?
    @State private var lastNavigatedRequestID: UUID?
    @FocusState private var focusedGuidance: QuitGuidance.Destination?
    @AccessibilityFocusState private var accessibilityGuidance: QuitGuidance.Destination?
    private var display: ControlsPresentation { ControlsPresentation(controller: controller, pendingRoutingMode: pendingRoutingMode) }
    private var guidance: QuitGuidance? {
        navigation.requestID == nil ? nil : QuitGuidance.current(for: controller)
    }

    init(controller: RouterController, navigation: QuitGuidanceNavigation, accountSetup: AccountSetupController? = nil, setupNavigation: SetupNavigation? = nil, onCloseRequested: (() -> Void)? = nil) {
        self.controller = controller; self.navigation = navigation; self.accountSetup = accountSetup; self.onCloseRequested = onCloseRequested
        _setupNavigation = State(initialValue: setupNavigation ?? accountSetup.map {
            SetupNavigation(router: controller, setup: $0, workspace: SetupWorkspaceStore(root: controller.setupWorkspaceRoot))
        })
    }
    var body: some View {
        Group {
            if let setupNavigation, let accountSetup {
                switch setupNavigation.presentation {
                case .guide:
                    if let flow = setupNavigation.flow {
                        VStack(spacing: 0) {
                            AccountSetupView(router: controller, setup: accountSetup, flow: flow, style: .inline,
                                onSave: { Task { await setupNavigation.save() } },
                                onFinishLater: { Task { await setupNavigation.saveAndFinishLater() } },
                                onClose: {
                                    if let onCloseRequested { onCloseRequested() }
                                    else { Task { if await setupNavigation.requestClose() { setupNavigation.showCurrentSetup() } } }
                                }, parentError: setupNavigation.error, onShowRecovery: {
                                    setupNavigation.showOperationalGuidance(); destination = .recovery
                                })
                        }
                    } else { ProgressView("Reading setup…") }
                case .checking, .welcome, .resume, .missingSetup: entryPanel(setupNavigation)
                case .projects:
                    VStack(alignment: .leading) {
                        Button("Back") { setupNavigation.showCurrentSetup() }
                        Text("Projects — browsing only until setup is ready").font(.headline).textSelection(.enabled)
                        ProjectListView(controller: controller, state: $projectListState, editingProjectID: nil, canOpenEditor: false) { _ in }
                    }.padding(20).frame(minWidth: 600, minHeight: 560)
                case .everyday, .needsAttention: everyday
                }
            } else { everyday }
        }
        .task { await setupNavigation?.refreshEntry() }
        .onChange(of: accountSetup?.state) { _, state in
            if state == .saved { destination = .overview }
        }
        .onChange(of: navigation.requestID) { _, request in
            if request != nil { setupNavigation?.showOperationalGuidance(); destination = .recovery }
        }
    }
    private func navigate(to target: CompanionDestination) {
        Task {
            if let setupNavigation, setupNavigation.hasProgress {
                guard await setupNavigation.requestClose() else { return }
            }
            destination = target
        }
    }
    private func entryPanel(_ setup: SetupNavigation) -> some View {
        SetupEntryView(router: controller, navigation: setup,
            openSetup: { selectFile(node: false) }, chooseDestination: selectDestination,
            selectNode: { selectFile(node: true) })
    }
    private var everyday: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("PROJECT ROUTER").font(.caption.weight(.semibold)).foregroundStyle(.secondary).padding(.vertical, 16)
                ForEach([CompanionDestination.overview, .projects, .setup]) { item in
                    Button { navigate(to: item) } label: {
                        Label(item.title, systemImage: item.symbol)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                            .background(destination == item ? Color.accentColor.opacity(0.14) : Color.clear, in: RoundedRectangle(cornerRadius: 7))
                    }.buttonStyle(.plain).accessibilityIdentifier("companion-" + item.rawValue)
                }
                Spacer()
                Button { navigate(to: .recovery) } label: { Label("Recovery", systemImage: "arrow.uturn.backward.circle") }
                    .accessibilityIdentifier("companion-recovery")
                Text("Closing this window keeps the app running.").font(.caption).foregroundStyle(.secondary).textSelection(.enabled).padding(.top, 8)
            }.padding(14).frame(width: 150).background(Color(nsColor: .windowBackgroundColor))
            Divider()
            VStack(alignment: .leading, spacing: 16) {
            HStack {
                if let icon = NSImage(named: "CompanionIcon") {
                    Image(nsImage: icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .accessibilityHidden(true)
                }
                Text("Codex Project Router").textSelection(.enabled).font(.title2.bold())
                Spacer()
                if controller.busy { ProgressView().controlSize(.small) }
                Button("Refresh") { Task { await controller.refresh() } }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if let setupNavigation {
                            if let error = setupNavigation.error { Text(error).textSelection(.enabled).foregroundStyle(.orange) }
                            if let notice = setupNavigation.notice { CompanionNotice(title: notice, kind: .success) }
                            if setupNavigation.flow != nil {
                                HStack { Text("Unfinished setup in this session").textSelection(.enabled); Button("Resume setup") { setupNavigation.showGuide() } }
                            } else if setupNavigation.draft != nil {
                                HStack { Text("Unfinished setup saved").textSelection(.enabled); Button("Resume setup") { Task { await setupNavigation.resumeDraft() } } }
                            }
                            if !setupNavigation.isReady {
                                HStack {
                                    Button("Create a new setup") { Task { await setupNavigation.beginNewSetup() } }
                                    Button("Choose a different save location…") { selectDestination() }.disabled(!controller.canSelectConfiguration)
                                    Button("Open an existing setup…") { selectFile(node: false) }.disabled(!controller.canSelectConfiguration)
                                }
                            }
                        }
                        if let accountSetup, accountSetup.state == .uncertain || accountSetup.state == .recoveryRequired {
                            GroupBox("Account setup recovery") {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Do not create another key or retry Save. Preserve the receipt and activation lock; check the saved outcome and resolve the lock manually only after the helper has finished.").textSelection(.enabled)
                                    if let error = accountSetup.error { Text(error).textSelection(.enabled) }
                                    if let receipt = accountSetup.pendingReceipt {
                                        Text(receipt.account.displayName).font(.headline).textSelection(.enabled)
                                        SavedKeyDetails(reference: receipt.reference)
                                        pathRow("Saved receipt context", receipt.context.configPath)
                                        Text("Saved phase: \(receipt.phase.rawValue)").textSelection(.enabled)
                                    }
                                    if accountSetup.state == .uncertain {
                                        Button("Check operation outcome") { Task { await accountSetup.reconcile(); await setupNavigation?.refreshEntry() } }
                                    }
                                    if setupNavigation?.flow != nil { Button("Review setup progress") { setupNavigation?.showGuide() } }
                                }.frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                        if destination == .overview {
                            RouterOverviewView(controller: controller, pendingRoutingMode: $pendingRoutingMode,
                                showSetup: { navigate(to: .setup) }, showRecovery: { navigate(to: .recovery) })
                        }
                        if destination == .projects { ProjectListView(controller: controller, state: $projectListState, editingProjectID: editingProjectID,
                                        canOpenEditor: setupNavigation?.flow == nil, pendingRoutingMode: pendingRoutingMode) { project in
                            editingProjectID = project.id
                            assignmentProject = project
                        } }
                        if destination == .setup, let setupNavigation {
                            SetupSettingsView(router: controller, navigation: setupNavigation,
                                openSetup: { selectFile(node: false) }, selectNode: { selectFile(node: true) },
                                showRecovery: { navigate(to: .recovery) })
                        }
                        if destination == .recovery || (destination == .setup && setupNavigation == nil) {
                        Divider()
                        DisclosureGroup("Advanced", isExpanded: $disclosures.advancedExpanded) {
                            advancedContents.padding(.top, 8)
                        }
                        }
                    }
                }
                .task(id: navigation.requestID) { await navigateGuidance(using: proxy) }
                .onChange(of: guidance?.destination) { _, destination in
                    if let destination { disclosures.reveal(for: destination) }
                }
                .onAppear { revealRequiredPanels() }
                .onChange(of: controller.inspection?.configuration.state) { _, _ in revealRequiredPanels() }
                .onChange(of: controller.error) { _, _ in revealRequiredPanels() }
                .onChange(of: controller.desktopConfirmation) { _, _ in revealRequiredPanels() }
                .onChange(of: controller.recoveryContext) { _, _ in revealRequiredPanels() }
                .onChange(of: controller.needsManualListenerCleanup) { _, _ in revealRequiredPanels() }
                .onChange(of: controller.mutationRequiresReconciliation) { _, _ in revealRequiredPanels() }
            }
        }
            .padding(CompanionStyle.contentPadding)
        }.frame(minWidth: 720, minHeight: 640)
        .sheet(isPresented: Binding(get: { assignmentProject != nil }, set: { if !$0 { assignmentProject = nil } }),
               onDismiss: { editingProjectID = nil }) {
            if let project = assignmentProject { ProjectAssignmentView(controller: controller, project: project) }
        }
    }
    private var advancedContents: some View {
        VStack(alignment: .leading, spacing: 14) {
            DisclosureGroup("Setup", isExpanded: $disclosures.setupExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(display.configuration).textSelection(.enabled).font(.headline)
                    pathRow("Configuration", controller.selectedConfiguration?.path ?? "No configuration selected")
                    Button("Open another setup…") { selectFile(node: false) }.disabled(!controller.canSelectConfiguration)
                    pathRow("Node runtime", controller.selectedNode?.path ?? "Automatic installed Node 24 discovery")
                    Button("Select Node 24 executable…") { selectFile(node: true) }.disabled(!controller.canSelectNode)
                    Text("Configuration stays in place outside Git and the app. Selection never starts or activates the router.").textSelection(.enabled).font(.caption).foregroundStyle(.secondary)
                    guidanceText(for: .setup)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            .overlay { guidanceOutline(for: .setup) }
            .id(QuitGuidance.Destination.setup)
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 7) {
                        fact("Configuration kind", controller.inspection?.configuration.mode == "accounts" ? "Account routing" : controller.inspection?.configuration.mode == "credential" ? "Credential routing" : controller.inspection?.configuration.mode == "legacy" ? "Legacy routing" : "Unknown")
                        fact("On disk", display.disk)
                        fact("Matching readiness", display.readiness)
                        fact("Process ownership", display.ownership)
                        fact("Desktop confirmation", display.confirmation)
                        if let outcome = controller.lastStopOutcome {
                            fact("Last owned child stop", outcome.childExited ? "Child exited" : "Exit not confirmed")
                            fact("Port after stop", outcome.portState == .empty ? "Empty" : outcome.portState == .occupied ? "Occupied — manual cleanup required" : "Unknown — inspect locally")
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    guidanceText(for: .status)
                }
            } label: {
                Text("Independent operational facts").textSelection(.enabled)
            }
            .overlay { guidanceOutline(for: .status) }
            .id(QuitGuidance.Destination.status)
            VStack(alignment: .leading, spacing: 8) {
                Button("Restore direct") { Task { await controller.restoreDirect() } }.disabled(!controller.canRestoreDirect)
                    .overlay { guidanceOutline(for: .restoreDirect) }
                    .id(QuitGuidance.Destination.restoreDirect)
            }
            guidanceText(for: .restoreDirect)
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    Text("After provider changes, restart Codex yourself and send a model request. Only confirm after a working response. Readiness does not prove desktop-loaded settings, gateway acceptance, billing, or complete streaming.").textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                    Button("I restarted Codex and received a routed response") { Task { await controller.confirmRoutedResponse() } }.disabled(!controller.canConfirmRoutedResponse)
                    guidanceText(for: .directResponse)
                    Button("I restarted Codex and received a direct response") { Task { await controller.confirmDirectResponse() } }.disabled(!controller.canConfirmDirectResponse)
                        .overlay { guidanceOutline(for: .directResponse) }
                    Text(display.quitGuidance).textSelection(.enabled).font(.caption).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
            } label: {
                Text("Manual desktop restart and response checks").textSelection(.enabled)
            }
            .id(QuitGuidance.Destination.directResponse)
            if let context = controller.recoveryContext ?? controller.inspection?.context {
                VStack(alignment: .leading, spacing: 8) {
                    DisclosureGroup("Manual recovery and external listener cleanup", isExpanded: $disclosures.recoveryExpanded) {
                        VStack(alignment: .leading, spacing: 7) {
                            Text("If Restore direct cannot run safely, inspect the selected configuration's private activation.json and its named TOML backup locally. Restore only the original base_url for the recorded provider; preserve authentication, models, and unrelated edits. Keep recovery evidence and verify any lock's helper has stopped before manual removal.").textSelection(.enabled)
                            pathRow("Recorded provider", context.providerId)
                            pathRow("Recorded provider settings", URL(fileURLWithPath: context.codexHome).appendingPathComponent("config.toml").path)
                            Text("Restart Codex manually and verify a direct response before confirming recovery. For an external listener, inspect the recorded port and independently verify its executable and origin before stopping it yourself. Retain an unverified listener for investigation.").textSelection(.enabled)
                            Text("lsof -nP -iTCP:\(context.listenPort) -sTCP:LISTEN").font(.caption.monospaced()).textSelection(.enabled)
                        }.font(.caption).padding(.top, 6)
                    }
                    guidanceText(for: .manualRecovery)
                }
                .overlay { guidanceOutline(for: .manualRecovery) }
                .id(QuitGuidance.Destination.manualRecovery)
            }
        }
    }
    private func revealRequiredPanels() {
        if let configuration = controller.inspection?.configuration.state, configuration != "valid" {
            disclosures.reveal(for: .setup)
        }
        if controller.error != nil || controller.mutationRequiresReconciliation || display.recoveryGuidance != nil ||
            controller.desktopConfirmation == .routedPending || controller.desktopConfirmation == .directPending {
            disclosures.advancedExpanded = true
        }
        if controller.needsManualListenerCleanup {
            disclosures.reveal(for: .manualRecovery)
        }
    }
    @ViewBuilder private func guidanceText(for destination: QuitGuidance.Destination) -> some View {
        if let guidance, guidance.destination == destination {
            Text(guidance.text).textSelection(.enabled)
                .font(.callout.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .padding(6)
                .focusable()
                .focused($focusedGuidance, equals: destination)
                .accessibilityFocused($accessibilityGuidance, equals: destination)
        }
    }
    @ViewBuilder private func guidanceOutline(for destination: QuitGuidance.Destination) -> some View {
        if guidance?.destination == destination {
            RoundedRectangle(cornerRadius: 6).stroke(Color.primary, lineWidth: 2)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
    }
    private func navigateGuidance(using proxy: ScrollViewProxy) async {
        guard let request = navigation.requestID, request != lastNavigatedRequestID else { return }
        lastNavigatedRequestID = request
        destination = guidance?.destination == .setup ? .setup : .recovery
        if let destination = guidance?.destination { disclosures.reveal(for: destination) }
        // Let the inline guidance and disclosure participate in layout before locating the current target.
        await Task.yield()
        guard !Task.isCancelled, navigation.requestID == request else { return }
        if let destination = guidance?.destination {
            disclosures.reveal(for: destination)
            await Task.yield()
        }
        guard !Task.isCancelled, navigation.requestID == request, let destination = guidance?.destination else { return }
        proxy.scrollTo(destination, anchor: .center)
        focusedGuidance = destination
        accessibilityGuidance = destination
    }
    private func pathRow(_ label: String, _ path: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).textSelection(.enabled).font(.caption).foregroundStyle(.secondary)
            Text(path).font(.system(.caption, design: .monospaced)).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
        }
    }
    private func fact(_ label: String, _ value: String) -> some View {
        GridRow { Text(label).textSelection(.enabled).foregroundStyle(.secondary); Text(value).textSelection(.enabled) }
    }
    private func selectDestination() {
        if setupNavigation?.draft != nil || setupNavigation?.flow != nil { setupNavigation?.showDraftConflict(); return }
        let request = setupNavigation?.requestGeneration
        let panel = NSSavePanel()
        panel.title = "Choose where to save the new setup"
        panel.nameFieldStringValue = "config.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        let instructions = NSTextField(wrappingLabelWithString: "Choose a new file in a private directory outside Git. The setup preview uses the compatible direct provider; this does not start routing or create the configuration.")
        instructions.isSelectable = true
        instructions.isEditable = false
        instructions.preferredMaxLayoutWidth = 440
        instructions.setFrameSize(NSSize(width: 440, height: instructions.fittingSize.height))
        panel.accessoryView = instructions
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            Task { @MainActor in
                guard setupNavigation?.requestGeneration == request else { return }
                await setupNavigation?.beginNewSetup(at: url.resolvingSymlinksInPath())
            }
        }
    }
    private func selectFile(node: Bool, importAfterSelection: Bool = false) {
        if !node, setupNavigation?.draft != nil || setupNavigation?.flow != nil { setupNavigation?.showDraftConflict(); return }
        let request = setupNavigation?.requestGeneration
        let panel = NSOpenPanel()
        panel.canChooseFiles = true; panel.canChooseDirectories = false; panel.allowsMultipleSelection = false
        panel.title = node ? "Select an installed Node 24 executable" : "Open an existing setup"
        if !node { panel.allowedContentTypes = [.json]; panel.allowsOtherFileTypes = true }
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            Task { @MainActor in
                guard setupNavigation?.requestGeneration == request else { return }
                if node { await controller.selectNode(url); await setupNavigation?.refreshEntry() }
                else if let setupNavigation, let request { await setupNavigation.openExistingConfiguration(url, request: request) }
                else { await controller.selectConfiguration(url) }
            }
        }
    }
}
