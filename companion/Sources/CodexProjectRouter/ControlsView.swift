import SwiftUI
import AppKit
import UniformTypeIdentifiers
import CompanionCore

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
    @State private var setupGuidanceRevision = 0
    @State private var pendingRoutingMode: ProjectRoutingMode?
    private var guidance: QuitGuidance? {
        navigation.requestID == nil ? nil : QuitGuidance.current(for: controller)
    }

    private var guidanceTarget: QuitGuidanceTarget? {
        guard let requestID = navigation.requestID, let guidance else { return nil }
        return .init(requestID: requestID, destination: guidance.destination)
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
                        Button("Back") { setupNavigation.showCurrentSetup() }.accessibilityIdentifier("browse-back")
                        Text("Projects — browsing only until setup is ready").font(.headline).textSelection(.enabled)
                        ScrollView {
                            ProjectListView(controller: controller, state: $projectListState, editingProjectID: nil, canOpenEditor: false) { _ in }
                        }
                    }.padding(20)
                        .frame(minWidth: 600, maxWidth: .infinity, minHeight: 560, maxHeight: .infinity, alignment: .topLeading)
                        .accessibilityIdentifier("browse-content")
                case .everyday, .needsAttention: everyday
                }
            } else { everyday }
        }
        .task { await setupNavigation?.refreshEntry() }
        .onChange(of: accountSetup?.state) { _, state in
            if state == .saved { destination = .overview }
        }
        .task(id: guidanceTarget) {
            guard let target = guidanceTarget else { return }
            setupNavigation?.showOperationalGuidance()
            destination = target.destination == .setup ? .setup : .recovery
            if target.destination == .setup {
                await Task.yield()
                guard !Task.isCancelled, guidanceTarget == target else { return }
                setupGuidanceRevision += 1
            }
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
                Text("PROJECT ROUTER").font(.caption.weight(.semibold)).foregroundStyle(CompanionStyle.secondaryText).padding(.vertical, 16)
                ForEach([CompanionDestination.overview, .projects, .setup]) { item in
                    Button { navigate(to: item) } label: {
                        Label(item.title, systemImage: item.symbol)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                            .background(destination == item ? Color.accentColor.opacity(0.14) : Color.clear, in: RoundedRectangle(cornerRadius: 7))
                    }.buttonStyle(.plain).fontWeight(destination == item ? .semibold : .regular)
                        .accessibilityValue(destination == item ? "Current section" : "")
                        .accessibilityAddTraits(destination == item ? .isSelected : [])
                        .accessibilityIdentifier("companion-" + item.rawValue)
                }
                Spacer()
                Button { navigate(to: .recovery) } label: { Label("Recovery", systemImage: "arrow.uturn.backward.circle") }
                    .accessibilityIdentifier("companion-recovery")
                Text("Closing this window keeps the app running.").font(.caption).foregroundStyle(CompanionStyle.secondaryText).textSelection(.enabled).padding(.top, 8)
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
            if destination == .recovery {
                RouterRecoveryView(controller: controller, accountSetup: accountSetup, setupNavigation: setupNavigation,
                    guidance: guidance, requestID: navigation.requestID, showSetup: { navigate(to: .setup) })
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: CompanionStyle.sectionSpacing) {
                        if let setupNavigation {
                            if let error = setupNavigation.error { CompanionNotice(title: "Setup needs attention", detail: error, kind: .warning) }
                            if setupNavigation.showsCodexPrerequisiteGuidance {
                                CompanionNotice(title: "Codex not set up yet?", detail: "If Codex does not yet use a supported API service and API key, configure it first. Then check again and choose Create a new setup. Project Router cannot perform that setup or use ChatGPT subscription sign-in as an API connection.")
                                Button("Check Codex setup again") { Task { await setupNavigation.refreshEntry() } }
                                    .accessibilityIdentifier("setup-recheck-prerequisite")
                            }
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
                            CompanionNotice(title: "A connection save needs checking", detail: "Do not create another key or repeat Save. Review the saved receipt and recovery steps.", kind: .warning)
                            Button("Show save recovery") { navigate(to: .recovery) }
                        }
                        if destination == .overview {
                            RouterOverviewView(controller: controller, pendingRoutingMode: $pendingRoutingMode,
                                showSetup: { navigate(to: .setup) }, showRecovery: { navigate(to: .recovery) })
                        }
                        if destination == .projects {
                            ProjectListView(controller: controller, state: $projectListState, editingProjectID: editingProjectID,
                                canOpenEditor: setupNavigation?.flow == nil, pendingRoutingMode: pendingRoutingMode) { project in
                                    editingProjectID = project.id; assignmentProject = project
                                }
                        }
                        if destination == .setup {
                            if let target = guidanceTarget, target.destination == .setup {
                                SetupFeedbackText(message: guidance?.text ?? "Review the saved setup before trying Quit again.",
                                    identifier: "setup-quit-guidance", revision: setupGuidanceRevision, emphasized: true)
                            }
                            if let setupNavigation {
                                SetupSettingsView(router: controller, navigation: setupNavigation,
                                    openSetup: { selectFile(node: false) }, selectNode: { selectFile(node: true) },
                                    showRecovery: { navigate(to: .recovery) })
                            } else {
                                CompanionTaskHeader(title: "Setup", detail: "Select your saved setup or an installed Node 24 runtime.")
                                Text(controller.selectedConfiguration?.path ?? "No setup file selected").textSelection(.enabled)
                                Button("Open another setup…") { selectFile(node: false) }.disabled(!controller.canSelectConfiguration)
                                Button("Select Node 24 executable…") { selectFile(node: true) }.disabled(!controller.canSelectNode)
                            }
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
            .padding(CompanionStyle.contentPadding)
        }.frame(minWidth: 720, minHeight: 640)
        .sheet(isPresented: Binding(get: { assignmentProject != nil }, set: { if !$0 { assignmentProject = nil } }),
               onDismiss: { editingProjectID = nil }) {
            if let project = assignmentProject { ProjectAssignmentView(controller: controller, project: project) }
        }
    }
    private func selectDestination() {
        if setupNavigation?.draft != nil || setupNavigation?.flow != nil { setupNavigation?.showDraftConflict(); return }
        let request = setupNavigation?.requestGeneration
        let panel = NSSavePanel()
        panel.title = "Choose where to save the new setup"
        panel.nameFieldStringValue = "config.json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        let instructions = NSTextField(wrappingLabelWithString: "Choose a new file in a private directory outside Git. The preview uses the original Codex connection when it is compatible. Choosing a location does not create the setup or start the router.")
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
