import CompanionCore

enum OverviewStep: Equatable {
    case waiting, setup, start, connect, verifyRouted, routing, recovery, unavailable
}

@MainActor struct ControlsPresentation {
    var nextStep: OverviewStep {
        if controller.quitBlockReason == .operationInProgress || controller.busy || pendingRoutingMode != nil || controller.mutationRequiresReconciliation || controller.assignmentRequiresReconciliation { return .waiting }
        if controller.needsManualListenerCleanup || controller.inspection?.provider.recoveryRequired == true { return .recovery }
        // Active router evidence retains recovery context as a safeguard, not a recovery task.
        if controller.canConfirmRoutedResponse {
            if controller.desktopConfirmation == .confirmedRouted, case .known = controller.projectRoutingStatus { return .routing }
            return .verifyRouted
        }
        if controller.desktopConfirmation == .directPending ||
            (controller.recoveryContext != nil && controller.desktopConfirmation != .confirmedDirect) { return .recovery }
        if controller.canStart { return .start }
        if controller.ownedRouter != nil, controller.inspection?.provider.state == "direct", controller.canActivate { return .connect }
        if controller.ownedRouter == nil, controller.recoveryContext == nil,
           controller.inspection?.provider.state != "router",
           controller.inspection?.configuration.setupState != "ready" { return .setup }
        return .unavailable
    }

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
        guard controller.inspection?.configuration.mode == "accounts" else { return "Original provider connection" }
        guard let account = controller.inspection?.configuration.defaultAccount else { return "No default connection designated" }
        return "Default connection: \(account.displayName)"
    }
    var originalConnectionGuidance: String? {
        guard controller.inspection?.configuration.mode == "accounts" else { return nil }
        return "Chats outside projects use the original Codex connection in On and Off. Model lists and permitted automatic titles use it too."
    }
    var accountSetupGuidance: String? {
        switch controller.inspection?.configuration.setupState {
        case "migration_required": return "Import this setup to name its connections, choose the original Codex key and choose a default. Saved project assignments will be preserved."
        case "required": return "Finish your connection setup: choose the original Codex key and a default connection before starting."
        case "invalid": return "The connection setup is invalid. Keep the original connection recovery files and open a valid setup."
        default: return controller.selectedConfiguration == nil || controller.inspection?.configuration.state == "missing" ? "Create a private setup using the original Codex connection, or open a saved setup to import." : nil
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

