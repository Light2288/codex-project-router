import SwiftUI
import AppKit
import UniformTypeIdentifiers
import CompanionCore

@MainActor struct ControlsPresentation {
    let controller: RouterController
    var pendingRoutingMode: ProjectRoutingMode? = nil
    var routingState: String {
        if let pendingRoutingMode { return "Switching project routing \(pendingRoutingMode == .on ? "On" : "Off")…" }
        switch controller.projectRoutingStatus {
        case .known(.on): return "On"
        case .known(.off): return "Off"
        case .uncertain: return "Uncertain — refresh to check"
        case .unavailable: return "Unavailable"
        case .notRunning: return "Router not running"
        }
    }
    var routingActionTitle: String? {
        guard pendingRoutingMode == nil else { return nil }
        switch controller.projectRoutingStatus {
        case .known(.on): return "Turn project routing Off"
        case .known(.off): return "Turn project routing On"
        case .notRunning where controller.canStart: return "Start router (routing Off)"
        default: return nil
        }
    }
    var globalAccount: String {
        guard controller.inspection?.configuration.mode == "accounts" else { return "Existing global provider account" }
        guard let account = controller.inspection?.configuration.defaultAccount else { return "No default account designated" }
        return "Default account: \(account.displayName)"
    }
    var originalConnectionGuidance: String? {
        guard controller.inspection?.configuration.mode == "accounts" else { return nil }
        return "Chats outside projects use the original Codex connection in On and Off. Model lists and permitted automatic titles use it too."
    }
    var accountSetupGuidance: String? {
        switch controller.inspection?.configuration.setupState {
        case "migration_required": return "Import this configuration to choose named accounts, an incoming credential and an explicit default. Saved project bindings will be preserved."
        case "required": return "Account setup is incomplete. Choose an incoming credential and designate a default before Start."
        case "invalid": return "Account setup is invalid. Preserve direct recovery evidence and select a valid configuration."
        default: return controller.selectedConfiguration == nil || controller.inspection?.configuration.state == "missing" ? "Create a private account configuration from the compatible direct provider, or select an existing configuration to import." : nil
        }
    }
    var assignmentGuidance: String? {
        if controller.pendingAssignmentOperationID != nil && controller.busy {
            return "Assignment save in progress. The app keeps tracking it if the editor closes."
        }
        if controller.assignmentRequiresReconciliation {
            return controller.assignmentStatus == .diverged
                ? "Assignment or recovery information changed. The previous save remains pending. Refresh to inspect saved and running assignments; Direct recovery remains available."
                : "Assignment outcome unconfirmed. Refresh to inspect the pending save; Direct recovery remains available."
        }
        return nil
    }
    var configuration: String {
        if let guidance = accountSetupGuidance, controller.inspection?.configuration.setupState != nil { return guidance }
        switch controller.inspection?.configuration.state {
        case "valid": return "Valid"
        case "invalid": return "Invalid configuration. Select a valid private file."
        case "unavailable": return "Configuration unavailable. Check the selected file."
        default: return "Setup required"
        }
    }
    var disk: String {
        switch controller.inspection?.provider.state {
        case "direct": return "Direct"
        case "router": return "Router"
        case "conflict": return "Conflict — inspect recovery evidence"
        default: return "Unavailable"
        }
    }
    var readiness: String {
        switch controller.inspection?.provider.proxyReady {
        case true: return "Matching listener ready"
        case false: return "No matching listener ready"
        default: return "Unknown"
        }
    }
    var ownership: String {
        if controller.ownedRouter != nil { return "Owned by this app session" }
        if controller.needsManualListenerCleanup { return "External listener; never owned" }
        return "No owned router"
    }
    var confirmation: String {
        switch controller.desktopConfirmation {
        case .unknown: return "Not confirmed"
        case .routedPending: return "Routed response confirmation pending"
        case .directPending: return "Direct response confirmation pending"
        case .confirmedRouted: return "User confirmed routed response"
        case .confirmedDirect: return "User confirmed direct response"
        }
    }
    var recoveryGuidance: String? {
        guard controller.recoveryContext != nil, controller.desktopConfirmation != .confirmedDirect else { return nil }
        if controller.canConfirmDirectResponse {
            return controller.ownedRouter == nil
                ? "The direct response check is still pending. You can close this idle app after Quit verifies the saved recovery information."
                : "Direct settings are saved. Confirm a working direct response before Stop or Quit."
        }
        return "Recovery context retained. Restore direct, manually restart Codex, and confirm a working direct response before Quit."
    }
    var quitGuidance: String {
        if controller.recoveryContext != nil, controller.desktopConfirmation != .confirmedDirect,
           controller.ownedRouter == nil, controller.canConfirmDirectResponse {
            return "Closing this idle app does not confirm that Codex has reloaded its settings."
        }
        return "After possible routed use, restore direct and confirm a direct response before Stop or Quit. Closing this window keeps the app and owned router running."
    }
    static func refreshInterval(windowVisible: Bool) -> UInt64 { windowVisible ? 2 : 5 }
}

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
    @State private var setupNavigation: SetupNavigation?
    @State private var assignmentProject: Inspection.Entry?
    @State private var editingProjectID: String?
    @State private var showActivationNotice = false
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
                                }, parentError: setupNavigation.error)
                        }
                    } else { ProgressView("Reading setup…") }
                case .welcome, .resume: entryPanel(setupNavigation)
                case .projects:
                    VStack(alignment: .leading) {
                        Button("Back") { setupNavigation.showCurrentSetup() }
                        Text("Projects — browsing only until setup is ready").font(.headline).textSelection(.enabled)
                        ProjectListView(controller: controller, editingProjectID: nil, canOpenEditor: false) { _ in }
                    }.padding(20).frame(minWidth: 600, minHeight: 560)
                case .everyday, .needsAttention: everyday
                }
            } else { everyday }
        }
        .task { await setupNavigation?.refreshEntry() }
        .onChange(of: navigation.requestID) { _, request in
            if request != nil { setupNavigation?.showOperationalGuidance() }
        }
    }
    private func entryPanel(_ setup: SetupNavigation) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(setup.presentation == .resume ? "Continue unfinished setup" : "Welcome to Codex Project Router").font(.title2.bold()).textSelection(.enabled)
            Text("Choose named accounts and the key Codex already uses. Save gets you ready to start; you decide when to Start and turn project routing On.").textSelection(.enabled)
            if setup.presentation == .resume {
                Button("Resume setup") { Task { await setup.resumeDraft() } }.keyboardShortcut(.defaultAction)
                Button("Discard unfinished setup…") {
                    let alert = NSAlert(); alert.messageText = "Discard unfinished setup?"
                    alert.informativeText = "This removes saved progress. Your current configuration and accounts stay in place."
                    alert.addButton(withTitle: "Keep setup"); alert.addButton(withTitle: "Discard setup")
                    if alert.runModal() == .alertSecondButtonReturn { do { try setup.discardDraft() } catch { setup.report(error) } }
                }
                Button("Keep using current setup") { setup.showCurrentSetup() }.disabled(!setup.isReady)
                Button("Cancel") { setup.showCurrentSetup() }.keyboardShortcut(.cancelAction)
            } else {
                Button("Create a new setup") { Task { await setup.beginNewSetup() } }.keyboardShortcut(.defaultAction)
                Button("Choose a different save location…") { selectDestination() }.disabled(!controller.canSelectConfiguration)
                Button("Open an existing setup…") { selectFile(node: false) }.disabled(!controller.canSelectConfiguration)
            }
            Button("Browse projects") { setup.browseProjects() }
            if let error = setup.error { Text(error).textSelection(.enabled).foregroundStyle(.red) }
            if let error = controller.error {
                Text(error).textSelection(.enabled).foregroundStyle(.orange)
                Button("Select Node 24 executable…") { selectFile(node: true) }.disabled(!controller.canSelectNode)
                Text("Install Node 24, then select its executable and Refresh.").textSelection(.enabled)
                Button("Refresh") { Task { await setup.refreshEntry() } }
            }
        }.padding(24).frame(minWidth: 600, minHeight: 560, alignment: .topLeading)
    }
    private var everyday: some View {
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
                            if let notice = setupNavigation.notice { Text(notice).textSelection(.enabled) }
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
                        routingSection
                        ProjectListView(controller: controller, editingProjectID: editingProjectID,
                                        canOpenEditor: setupNavigation?.flow == nil, pendingRoutingMode: pendingRoutingMode) { project in
                            editingProjectID = project.id
                            assignmentProject = project
                        }
                        Divider()
                        DisclosureGroup("Advanced", isExpanded: $disclosures.advancedExpanded) {
                            advancedContents.padding(.top, 8)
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
        .padding(20).frame(minWidth: 720, minHeight: 640)
        .sheet(isPresented: Binding(get: { assignmentProject != nil }, set: { if !$0 { assignmentProject = nil } }),
               onDismiss: { editingProjectID = nil }) {
            if let project = assignmentProject { ProjectAssignmentView(controller: controller, project: project) }
        }
        .alert("Activate routing for every chat using this provider?", isPresented: $showActivationNotice) {
            Button("Cancel", role: .cancel) {}
            Button("Activate") { Task { await controller.activate() } }
        } message: {
            Text("This changes the provider-wide setting. Identified projects without an override inherit the configured default account; unresolved project identity may block a request. Restart Codex manually after this initial activation and confirm a working routed response. The listener is still required while project routing is Off. Keep it running until direct recovery is confirmed.")
        }
    }
    private var routingSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Project routing").textSelection(.enabled).font(.title2.bold())
                    Spacer()
                    if pendingRoutingMode != nil { ProgressView().controlSize(.small) }
                    Text(display.routingState).textSelection(.enabled).font(.headline)
                }
                HStack {
                    Text("Router: \(controller.ownedRouter == nil ? "Stopped" : "Running")").font(.headline).textSelection(.enabled)
                    if controller.ownedRouter == nil { Button("Start router (routing Off)") { Task { await controller.start() } }.disabled(!controller.canStart) }
                    else { Button("Stop owned router") { Task { await controller.stop() } }.disabled(!controller.canStop)
                        .overlay { guidanceOutline(for: .stopRouter) }.id(QuitGuidance.Destination.stopRouter)
                    }
                }
                guidanceText(for: .stopRouter)
                if controller.ownedRouter != nil, let title = display.routingActionTitle {
                    Button(title) {
                        if case .known(let mode) = controller.projectRoutingStatus {
                            let target: ProjectRoutingMode = mode == .on ? .off : .on
                            pendingRoutingMode = target
                            Task {
                                await controller.setProjectRouting(target)
                                pendingRoutingMode = nil
                            }
                        }
                    }
                    .disabled(controller.ownedRouter == nil ? !controller.canStart : !controller.canSetProjectRouting)
                }
                Text(display.globalAccount).textSelection(.enabled).font(.headline)
                if let guidance = display.originalConnectionGuidance {
                    Text(guidance).textSelection(.enabled).font(.caption).foregroundStyle(.secondary)
                }
                if accountSetup != nil {
                    HStack {
                        if controller.inspection?.configuration.mode == "accounts" {
                            Button("Choose default…") { Task { await setupNavigation?.beginAccountSetup(.setDefault) } }
                            Button("Add account…") { Task { await setupNavigation?.beginAccountSetup(.add) } }
                        } else if controller.selectedConfiguration != nil, controller.inspection?.configuration.state != "missing" {
                            Button("Preview import…") { Task { await setupNavigation?.beginAccountSetup(.importConfiguration) } }
                        }
                    }
                    if let guidance = display.accountSetupGuidance { Text(guidance).textSelection(.enabled).foregroundStyle(.orange) }
                    if controller.inspection?.configuration.mode == "accounts" {
                        Text("Configured account selection; credential access and upstream responses are unverified.").textSelection(.enabled).font(.caption).foregroundStyle(.secondary)
                    }
                }
                if controller.inspection?.configuration.mode == "legacy" {
                    Text("Uses the caller's existing credential; aliases do not select separate accounts.").textSelection(.enabled)
                }
                Text("Off suspends project overrides. Codex still uses the router listener until direct settings are restored and verified.").textSelection(.enabled)
                    .font(.caption).foregroundStyle(.secondary)
                if let guidance = display.assignmentGuidance {
                    Text(guidance).textSelection(.enabled).foregroundStyle(.orange)
                }
                if let error = controller.routingModeError {
                    Text(error).textSelection(.enabled).foregroundStyle(.orange)
                    Text("Refresh to check routing mode before changing it again.").textSelection(.enabled).font(.caption)
                }
                if let guidance = display.recoveryGuidance {
                    Text(guidance).textSelection(.enabled).foregroundStyle(.orange)
                }
                if controller.needsManualListenerCleanup {
                    Text("An external listener requires manual inspection and cleanup. This app cannot adopt or stop it. See the companion recovery instructions.").textSelection(.enabled).foregroundStyle(.orange)
                }
                if controller.mutationRequiresReconciliation {
                    Text("A provider operation must finish and be reconciled before further controls. Keep the app open and refresh.").textSelection(.enabled).foregroundStyle(.orange)
                }
                if let error = controller.error {
                    Text(error).foregroundStyle(.red).textSelection(.enabled)
                    Text("Refresh to recheck current evidence. For setup errors select an existing private configuration or installed Node 24. Preserve recovery files when recovery is blocked.").textSelection(.enabled).font(.caption)
                }
                if display.recoveryGuidance != nil || controller.needsManualListenerCleanup || controller.mutationRequiresReconciliation {
                    Button("Show recovery controls") {
                        let request = navigation.beginRequest()
                        navigation.present(request)
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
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
                Button("Activate for provider…") { showActivationNotice = true }.disabled(!controller.canActivate)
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
