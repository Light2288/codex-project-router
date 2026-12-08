# Companion First Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Enter through personal-workflows:spec-implement and follow the user's selected execution method and approval/Git rules.

**Goal:** Deliver a coherent native first redesign of the whole existing companion, preserving its behavior and safeguards, with a verified rebuilt local app ready for user review.

**Architecture:** Keep authority in CompanionCore and the Node backend; reorganize SwiftUI/AppKit presentation into Overview, Projects, Setup and an explicit recovery task. Own destination and long-lived presentation state at the existing main-window root, share a small visual vocabulary, and reuse existing guide, controller, Keychain and native-test boundaries. Add only the entry/navigation state needed to distinguish checking, missing setup and operational attention.

**Tech Stack:** SwiftUI/AppKit, Observation, XCTest and Security on macOS 14+ Apple silicon; existing Node 24 bridge, Node test runner and ad-hoc local app builder; no new UI library.

**Spec:** [Approved companion first redesign specification](../specs/2026-12-06-companion-first-redesign.md)

**Slug:** `companion-first-redesign`

**Status:** APPROVED

**Approval:** User replied “accepted, implement with native execution” on 2026-12-06 after the separate Stage 3 plan presentation.

**Provenance:** Approved `docs/superpowers/specs/2026-12-06-companion-first-redesign.md`; user message “approved” on 2026-12-06 after its Stage 2 presentation; current repository inspection described below.

**Created:** 2026-12-06

**Updated:** 2026-12-08

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Native (inline), explicitly selected by the user on 2026-12-06. Full tier; no parent-model switch occurred. Independent final specification/quality reviews remain required.

## Global Constraints

- “Use the existing SwiftUI/AppKit stack and declared macOS 14 minimum.” “Do not introduce a third-party UI library or a generic workflow framework.”
- “Use **connection** for a recognizable saved name plus service API address and API-key reference”; “Do not use ‘AI account’ as replacement wording.” Persisted `accounts` fields, IDs and supported drafts retain their contracts.
- “Start begins Off.” Save, Start, provider-wide activation, routing mode, settings on disk and user-confirmed replies remain distinct facts/actions.
- “Off alone grants neither authority” for account/default saving or shutdown. Keep existing controller checks, exact contexts, locks, ownership, consent, response confirmation and reconciliation authoritative.
- “Never update/delete an existing user item, enumerate real keys for validation, put secrets in arguments/drafts/logs or change system defaults.” Setup continues to read metadata only for existing keys.
- “Custom text meets at least 4.5:1 contrast for normal text and 3:1 for large text”; meaningful custom control/focus boundaries meet 3:1. Honour light/dark/increased contrast, applicable accent, reduced-motion and transparency preferences.
- Preserve native keyboard/focus/assistive access, resizing and selectable informational text; required action must not be hidden under Advanced. Use native controls and semantic colours wherever possible.
- Preserve real Codex/router state and real Keychain items. Synthetic HOME alone does not isolate Keychain; use the documented owned fixtures, confinement, identity checks and cleanup.
- No saved-connection editing/deletion, new routing/provider capabilities, automatic startup/Codex restart, worktree, distribution redesign, push or merge.
- Complete this one approved coordinated increment, its documentation, verification and independent review, rebuild the local app and report limitations, then stop. Later increments stay provisional.

## Review Focus

1. An initial inspection or file-panel callback completes after close/navigation: checking must resolve without a wrong-screen flash, stale re-entry or fresh-setup mutation. Pin with held-result and close/reopen tests in Task 1.
2. A keyboard user changes destinations after editing project search/details, or while a guide contains a pasted key: preserve project presentation state and resolve guide progress explicitly without focus loss or unintended disclosure. Pin with Tasks 1, 2 and 4 native tests.
3. A new connection saved successfully but draft cleanup failed, or an older supported draft resumes after the UI update: report the actual saved state and never invite duplicate key creation. Pin with Task 3 receipt/draft and rendered-feedback tests.
4. The same visible default name refers to a different stable ID, or a project disappears while its editor is open: show saved/running divergence and retain explicit-versus-inherited selection without rebasing. Pin with Task 4 tests.
5. Quit is blocked, then its reason or ownership changes while the alert is open: reveal the current actionable task without auto-confirmation/retry, and keep idle/start-only exceptions truthful. Pin with Task 6 delegate/native tests.

---

## Evidence, resolution and implementation boundary

- Exact-slug specification resolution: `NEW_ONLY`, selected path above. Existing plan resolution before creation: `MISSING` in new and exact legacy locations; no linked alternative plan found. Reuse this basename for future revisions.
- Observed HEAD: `f63f5c188a21417a042d27b5388ebdf1feba82d6`, branch `docs/companion-ux-guidance`. Only the new redesign specification was untracked before planning. `main` and locally recorded `origin/main` are `68d4b93`; `main` is an ancestor of HEAD. The 17 intervening local commits include guided setup and UX guidance and must remain present. No remote fetch/update was performed during planning.
- Architecture-map path: `docs/architecture/map.md` is **MISSING** at this HEAD; there is no map HEAD/freshness claim. Repository file/directory search found no ADR/decision documents; no accepted ADR constraint was found. Do not generate a map or ADR as part of planning. Direct key-path checks confirmed all production/test/build paths listed below exist except explicitly proposed new files.
- `SetupNavigation` owns drafts/guide entry and generation checks; its `.welcome` initial value is the startup defect. `ControlsView` presently owns nearly all controls, panel callbacks and guidance scroll/focus. `RouterAppDelegate` owns the single window, polling and guarded close/Quit.
- `ProjectListView` currently owns `ProjectListViewState` in local `@State`. A conditional destination would destroy it; Task 4 moves this value to the root and passes a binding. `ProjectListPresentation` retains classification/search semantics. `AssignmentEditor` keeps selection separate from controller authority.
- `AccountSetupFlow` already implements semantic steps, validation, draft conversion and secret clearing. Keep those semantics and step identities stable; improve grouping/copy without a new persistence format. `SavedKeyPickerView` already guards role/context/generation and uses one explicit supported scope.
- `RouterController`, `AccountSetupController`, `ProcessBackend`, private/draft/transaction stores and Node modules remain functional boundaries. No production core/Node change is planned. A necessary presentation-only safe-error wording adjustment must be narrow and regression-checked; any newly discovered functional defect outside the specified startup presentation returns through scope approval.
- No material product clarification is unresolved. Palette, exact prose and spacing are delegated design decisions. Execution method is a handoff choice; the tasks and acceptance obligations are the same for either method.

### Command provenance and meaning

All task commands run from the repository root, even if this chat's panel changes
the working directory. Commands in this plan are future implementation checks;
none was run as app verification during planning.

| Command | Repository source | Passing meaning |
| --- | --- | --- |
| `swift test --package-path companion --filter <Suite>` | Focused SwiftPM command pattern in the approved guided-setup plan and validation; current suites under `companion/Tests/` | The named native suite passes; new suite names below use the same facility. |
| `npm run companion:test` | `package.json`, `companion/README.md` | Complete native core/app suite passes, retaining safety assertions. |
| `npm run companion:build` | `package.json`, `scripts/build-companion.mjs` | Current release bundle built and ad-hoc signed at `dist/Codex Project Router.app`. |
| `npm test` | `package.json`, operating-guide Development checks | Full Node suite, including package integration, passes against current bundled resources. |
| `npm run companion:package-test` | `package.json`, `test/companion-package.test.js` | Current required package/relocation/native cases pass, with zero required skips. |
| `git diff --check` | Operating-guide Development checks | No tracked-diff whitespace errors; inspect newly added files too before staging/commit. |

Run focused suites serially. Retain expected RED and environmental failures in
evidence; compilation-only success is not a behavioral GREEN. Update brittle
copy/structure assertions alongside changed UI while preserving their action,
state, privacy and safety assertions. Do not freeze historical test counts or
rerun broad suites without changes/failures or an unresolved concern.

## Files and interfaces

Paths in this table are relative to the repository root. New Swift files are
automatically discovered by SwiftPM; no package dependency change is required.

| Files | Responsibility and ownership |
| --- | --- |
| Modify `companion/Sources/CodexProjectRouter/ControlsView.swift`, `SetupNavigation.swift`, `RouterApp.swift` | Root destinations, entry states, window/panel integration and preserved close/Quit ownership. |
| Create `companion/Sources/CodexProjectRouter/CompanionStyle.swift` | Shared native task heading and feedback treatment, semantic spacing and restrained adaptive brand accents. |
| Create `companion/Sources/CodexProjectRouter/SetupEntryView.swift` | Checking/welcome/resume/missing/entry-attention layouts with existing navigation callbacks. |
| Create `companion/Sources/CodexProjectRouter/SetupSettingsView.swift` | Current setup, add/import/default entry, storage/runtime choices and Advanced presentation. |
| Modify `AccountSetupView.swift`, `AccountSetupFlow.swift`, `SavedKeyPickerView.swift` in the app source directory | Task-specific connection guide, nearby validation and key roles/methods; retain semantic flow and secret contracts. |
| Modify `ProjectListView.swift`, `ProjectListPresentation.swift`, `ProjectAssignmentView.swift` in the app source directory | Readable project destination and focused editor; hoist transient list state, preserve all policies and write boundaries. |
| Create `companion/Sources/CodexProjectRouter/ControlsPresentation.swift`, `RouterOverviewView.swift`, `RouterRecoveryView.swift`; modify `QuitAlert.swift`, `QuitGuidance.swift` | Extract current projections; focused everyday and recovery tasks, current-blocker focus/navigation and native alerts. |
| Extend existing app test suites named by tasks; create `companion/Tests/CompanionAppTests/CompanionRedesignTests.swift` | Held entry/navigation and integrated visual/native-access checks over production views. Existing `NativeProjectHost`, `NativeClipboard`, setup/project/controller fixtures remain the foundation. |
| Modify `companion/Tests/CompanionAppTests/NativeTextSelection.swift` only where the existing test host needs appearance/snapshot support | Test-only rendering/interaction helpers; preserve pasteboard restoration and real Copy dispatch. |
| Modify `test/helpers/setup-window-probe.swift`, `test/companion-package.test.js` | Stable redesigned accessibility anchors and additional isolated remembered-missing/return-use package evidence. |
| Modify `companion/README.md`, `docs/operating-guide.md`; create `docs/validation/companion-first-redesign.md` | Usage, surface inventory, criterion evidence, design/native observations and limits. Older validation remains historical. |

Preserve existing public/testable initializer contracts unless the table below
explicitly changes them. Do not rename internal Account types or schema fields
solely to match display vocabulary. The new components receive controllers and
closures; do not add a second operation, persistence or routing coordinator.

## Git preflight — after separate plan approval only

1. Identify this saved plan and the approved specification, the message
   “approved” authorizing the specification, and the later message approving
   this plan. Record the selected execution method and resolve model role `full`
   from the active managed routing block through `personal-workflows:spec-implement`.
2. Recheck status, branch, HEAD, remotes and ancestry. Record the existing source
   branch/HEAD as the redesign baseline. Keep prior branches/commits intact.
3. Fetch `origin`, then compare refreshed `origin/main` with local `main` and the
   recorded source HEAD before changing branches. If both can be preserved by
   the fast-forward-only route below, temporarily stash the two uncommitted
   artifacts with their paths and `--include-untracked`, recording the stash ID.
   Preserve any newly discovered unrelated work and its staging separately.
4. Switch to `main`, fast-forward it only, then create
   `refactor/companion-first-redesign` **from the recorded source HEAD**, provided
   it already contains refreshed main. This preserves the completed unmerged
   guided setup/guidance and includes the up-to-date main. Do not branch from the
   older main and drop those prerequisites. Restore the exact artifact stash and
   verify contents/staging before removing that stash.
5. If refreshed main is not an ancestor of the source HEAD, or main cannot
   fast-forward safely, preserve all refs/artifacts and report the actual
   divergence. Do not force-update, merge, rewrite prerequisite branches or
   silently implement on a stale/different base. Reconcile the concrete Git
   situation within the user's instructions before implementation; reassess
   affected plan evidence if product paths changed.
6. Commit the approved specification and plan only, with
   `docs: record companion first redesign specification and plan`. Product edits
   begin afterward. All task commits remain local; never push or merge.

### Task 1: Truthful entry and a native main-window structure [size: L | risk: concurrency | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: concurrency]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-04, AC-05, AC-06, AC-18, AC-19, AC-20, AC-21, AC-22.

**Risk:** Asynchronous entry/file callbacks must not replace a newer task or
misclassify absent versus unreadable/recovery evidence. Visual values themselves
carry no operation authority.

**Files:** Modify `ControlsView.swift`, `SetupNavigation.swift`, `RouterApp.swift`,
`SetupNavigationTests.swift`, `ControlsPresentationTests.swift` in their table
directories; create `CompanionStyle.swift`, `SetupEntryView.swift` and
`CompanionRedesignTests.swift`.

**Interfaces:**
- Extend `SetupNavigation.Presentation` with `.checking` and `.missingSetup`;
  initial value `.checking`. Retain `refreshEntry() async`, `requestGeneration`,
  `beginNewSetup(at:) async`, `openExistingConfiguration(_:request:) async` and
  close/draft method signatures. Distinguish entry-request sequencing from the
  existing navigation generation; a routine refresh must not invalidate an open
  file panel or re-show checking after entry has resolved.
- Add app-local `enum CompanionDestination: String, CaseIterable, Identifiable`
  with `overview`, `projects`, `setup`, `recovery`; recovery is an explicit task
  destination, not a fourth routine sidebar item. `ControlsView` owns destination
  in `@State`; keep its current initializer and controller/navigation owners.
- `CompanionTaskHeader(title: String, detail: String?)` and
  `CompanionNotice(title: String, detail: String?, kind: CompanionNotice.Kind)`
  are reusable native Views; Kind is information/success/warning/error.
- `SetupEntryView(router: RouterController, navigation: SetupNavigation,
  openSetup: @escaping () -> Void, chooseDestination: @escaping () -> Void,
  selectNode: @escaping () -> Void)` renders entry and invokes existing actions.
  Panel creation stays at the root with generation-checked callbacks.

- [x] **Step 1 — Pin entry regressions.** Extend the existing navigation backend with a test-only held-inspection continuation and explicit release, retaining its existing counts. Add `testInitialInspectionNeverShowsWelcomeBeforeEvidence`, `testRememberedMissingIsDistinctFromUnavailableAndRecovery`, and `testLateEntryCannotReplaceChosenTaskOrClosedWindow`. At the hold assert `navigation.presentation == .checking`, `backend.starts == 0`, `backend.controls == 0`; after releasing a valid ready snapshot assert `.everyday`, after genuinely missing selected evidence assert `.missingSetup`, and for unreadable/recovery evidence assert `.needsAttention`. Reuse existing late-file/close tests; verify provider/config/draft bytes and remembered selection stay unchanged.
- [x] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter SetupNavigationTests`. Expect missing entry enum cases or failed initial-state/missing-state assertions. Investigate unrelated setup failures before implementing.
- [x] **Step 3 — Implement entry classification and shell.** Add the two states, latest-entry result guards and actionable failure exit. Extract entry layouts with one emphasized create action, explained Open/browse alternatives, private default storage and custom location near the creation task. Keep recovery precedence and required Node selection visible. Build Overview/Projects/Setup native navigation around existing contents without placeholders or a second window; preserve the app's window lifecycle and supported minimum size unless native evidence justifies adjusting it. An existing `.needsAttention` classification must not unconditionally replace a healthy routed session with the entry screen: render its usable shell with the appropriate current task. Retained activation context alone is not proof that original-connection recovery is the user's next action.
- [x] **Step 4 — Add integrated shell assertions.** In `CompanionRedesignTests`, add `testNavigationDoesNotStartActivateOrConfirm` and `testEntryHasOnePrimaryPathAndSelectableRecovery`. Assert native actions expose stable identifiers `companion-overview`, `companion-projects`, `companion-setup`, `entry-checking`, `entry-missing`; navigation alone leaves action counts/confirmation unchanged. Exercise field/notice Copy and keyboard entry, then capture entry states and the shell at minimum and larger sizes. Background refresh must not move first responder; the normal sidebar must not trap Tab.
- [x] **Step 5 — Verify GREEN and commit.** Run `swift test --package-path companion --filter SetupNavigationTests`, `swift test --package-path companion --filter CompanionRedesignTests`, and `swift test --package-path companion --filter ControlsPresentationTests` serially. Expect the new entry/shell cases and preserved existing lifecycle cases to pass. Inspect native images; commit `refactor: establish companion navigation and truthful entry` with only this task's files.

### Task 2: Understandable connection details and key choices [size: L | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth]

**Acceptance criteria:** AC-05, AC-06, AC-07, AC-08, AC-09, AC-19, AC-20, AC-21, AC-22.

**Risk:** Wording/grouping must preserve original/outgoing key consent, native
scope and concealed-key lifetime. No Keychain implementation change is planned.

**Files:** Modify `AccountSetupView.swift`, `AccountSetupFlow.swift`,
`SavedKeyPickerView.swift`, and existing `AccountSetupActionTests.swift`,
`AccountSetupPresentationTests.swift`, `AccountSetupFlowTests.swift`.

**Interfaces:** Retain `AccountSetupFlow.next() throws`, `back()`,
`confirmCodexKey(_:)`, `confirmDefault(_:)`, `selectKeyMethod(_:for:)`,
`makeDraft(id:) throws`, `restore(_:against:) throws`, and step identities.
Keep `AccountSetupView`'s current initializer/callbacks and
`SavedKeyPickerView(setup:role:onChoose:)`. Add optional view-local validation
focus by a small field enum (name/address/originalKey/outgoingKey/defaultChoice),
without exposing secrets in feedback or changing serialized forms.

- [x] **Step 1 — Pin user decisions before changing fields.** Add `testOriginalSuggestionDoesNotChooseOutgoingKeyOrDefault`, `testValidationFocusesRelevantFieldAndRetainsOtherChoices`, and `testLateSearchCannotSelectAfterMethodOrContextChanges` to existing flow/action suites. Assert incoming confirmation is false until the explicit action; outgoing reference/default remain unset after confirmation; invalid name/address/default moves feedback/focus to its owning choice; late metadata cannot populate another role. Retain all scope/omission/denial/ambiguity tests and saved-item zero-secret-read assertions.
- [x] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter AccountSetupActionTests` and `swift test --package-path companion --filter AccountSetupPresentationTests` serially. Expect missing nearby-validation/focus or redesigned action behavior; preserve passing existing invariants as regression evidence.
- [x] **Step 3 — Redesign the guide and saved-key surfaces.** Apply the shared heading/group/footer system, task-specific progress and connection vocabulary. Explain the original key before selection and outgoing address/key separately, with explicit reuse. Keep related details together; retain the current semantic step sequence to keep old drafts usable. Put persistent name/address labels and field-specific corrective feedback next to the field. Show saved/paste native choices, immediate concealed paste field, scoped results and location exceptions with the exact existing generation/role guards. Use semantic status treatment and readable wrapping rather than shrinking important instructions to fit.
- [x] **Step 4 — Pin final review and secret boundaries.** Extend native action tests to verify complete API prefix, safe identifying metadata, both key roles, destination and explicit default in review. Preserve the existing `SecureField` and test that leaving/method changes/pause/save consumption clear the pasted value. Assert no new item before final Save and exactly one owned item after successful Save in the existing integration path. Stable automation identifiers remain attached to their semantic controls when text changes.
- [x] **Step 5 — Verify GREEN and commit.** Run `swift test --package-path companion --filter AccountSetupFlowTests`, `swift test --package-path companion --filter AccountSetupPresentationTests`, and `swift test --package-path companion --filter AccountSetupActionTests` serially. Expect all role, validation, Copy, concealment, native-panel and late-result assertions to pass. Inspect original-key, saved/paste, default and review/error layouts in the actual native host; commit `refactor: clarify companion connection and key setup`.

### Task 3: Coherent saved setup, unfinished work and later connection tasks [size: M | risk: data | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: data]

**Acceptance criteria:** AC-01, AC-06, AC-09, AC-10, AC-11, AC-18, AC-19, AC-21, AC-22.

**Risk:** Presentation must distinguish saved state from unfinished progress and
partial publication without replacing configurations or creating duplicate keys.

**Files:** Create `SetupSettingsView.swift`; modify `ControlsView.swift`,
`SetupNavigation.swift`, `AccountSetupView.swift`, `SetupNavigationTests.swift`,
`GuidedSetupIntegrationTests.swift`, `AccountSetupPresentationTests.swift`.

**Interfaces:**
- `SetupSettingsView(router: RouterController, navigation: SetupNavigation,
  openSetup: @escaping () -> Void, selectNode: @escaping () -> Void,
  showRecovery: @escaping () -> Void)` presents existing administration tasks.
- Keep `beginAccountSetup(_:) async`, `save() async`,
  `saveAndFinishLater() async`, `resumeDraft() async`, `discardDraft() throws`,
  `requestClose() async -> Bool` and the underlying draft/receipt formats intact.
  Root destination changes while a guide has progress call the existing progress
  resolution first; keep-working or a failed draft write cancels navigation.

- [x] **Step 1 — Pin upgrade/pause/error cases.** Add `testExistingDraftResumesAfterPresentationUpgrade` using a valid schema-1 `SetupDraft` encoded with the current step/intent and custom key location; assert restored choices/IDs/default confirmation and an empty pasted value. Extend saved-cleanup-failure coverage to inspect visible “saved” facts plus unresolved cleanup and `native.creates == 1` after re-entry. Add `testDestinationChangeWithUnfinishedGuideHonoursKeepWorkingAndFailedPause`; assert the same form survives cancellation/failure and navigation does not imply success.
- [x] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter SetupNavigationTests` and `swift test --package-path companion --filter AccountSetupPresentationTests` serially. Expect the new destination-resolution or task-specific visible-result assertions to fail until wired; already-supported persistence assertions may pass and must be retained.
- [x] **Step 3 — Implement Setup and task-specific continuation.** Move add/import/default/open/runtime entry into Setup with the shared design. Keep required runtime/recovery actions visible outside collapsed Advanced. Label the active intent distinctly in the shared guide and review; preserve addition's existing default/assignments and complete import pairs/checkpoints. Explain why a running/unsafe setup cannot save and offer the recovery destination. Make successful saving lead to Overview with an accurate saved/ready notice and explicit Start; make pause/resume/discard/close state clear without losing the one-draft rule.
- [x] **Step 4 — Exercise real rendered saves.** Update existing guided integration cases to use the redesigned controls, preserving original-byte/config/reference assertions and positively owned scratch-Keychain/default checks. Verify saved-key creation, pasted-key pause/relaunch/final creation, legacy import, later addition and separate default selection; include a read-only setup review while routing save eligibility is blocked. Do not fabricate RED for behavior already covered and working.
- [x] **Step 5 — Verify GREEN and commit.** Run `swift test --package-path companion --filter SetupNavigationTests`, `swift test --package-path companion --filter AccountSetupPresentationTests`, and `swift test --package-path companion --filter GuidedSetupIntegrationTests` serially. Expect preserved import/default/draft contracts, actual rendered saves, no real-state changes and verified scratch cleanup. Commit `refactor: unify saved setup and unfinished connection tasks`.

### Task 4: Focused projects and an accurate assignment editor [size: L | risk: data | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: data,concurrency]

**Acceptance criteria:** AC-05, AC-12, AC-13, AC-15, AC-19, AC-20, AC-21, AC-22.

**Risk:** UI selection must keep stable identity, inheritance and saved/running
meaning. Existing concurrent save/preflight authority remains in the controller;
this task changes presentation/state ownership, not the save protocol.

**Files:** Modify `ControlsView.swift`, `ProjectListView.swift`,
`ProjectListPresentation.swift`, `ProjectAssignmentView.swift`,
`ProjectListPresentationTests.swift`, `ProjectListLayoutTests.swift`,
`ProjectAssignmentPresentationTests.swift`, `CompanionRedesignTests.swift`.

**Interfaces:**
- Hoist `@State private var projectListState = ProjectListViewState()` into
  `ControlsView`; pass `@Binding var state: ProjectListViewState` through
  `ProjectListView(controller:state:editingProjectID:canOpenEditor:pendingRoutingMode:onEdit:)`.
  Update all production/test call sites; fixture root Views own mutable State,
  rather than passing a constant binding to an interactive test.
- Preserve `ProjectListPresentation` classification/search functions,
  `AssignmentSelection`, `AssignmentEditor.load(controller:project:) async`,
  `save(controller:project:) async`, and existing `ProjectAssignmentView` inputs.
  Existing controller APIs remain the only write path.

- [x] **Step 1 — Pin navigation and identity regressions.** Add `testProjectStateSurvivesDestinationRoundTripAndRefresh`, `testSameDisplayNameDifferentDefaultIDRemainsDivergent`, and `testKeyboardSelectionDistinguishesUseDefaultFromNamedDefault`. Assert retained query/disclosures/collapse, unique counts and visible hidden-problem warning after Overview→Projects; after explicitly choosing a named default, `editor.selection == .account(defaultID)`, whereas Use default is `.useDefault`. Keep discovery-loss/no-rebase/pending-after-dismissal assertions from existing editor tests.
- [x] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter CompanionRedesignTests`, `swift test --package-path companion --filter ProjectListLayoutTests`, and `swift test --package-path companion --filter ProjectAssignmentPresentationTests` serially. Expect lost round-trip state or missing redesigned native action assertions, not weakened safe-save assertions.
- [x] **Step 3 — Implement Projects and editor presentation.** Hoist only transient list state, preserve section placement/search/pin algorithms, apply consistent wrapping rows/spacing, and explain default/custom/inactive meanings. Retain all discovery, missing-target, running-difference and filtered-problem notices. Give the editor clear project identity, connection picker, inheritance explanation, saved/running summaries, progress and Save/Save and apply outcomes. Keep unsupported/missing/legacy states accurate and all required reasons visible. Make the editor scroll/adapt at supported sizes instead of clipping long messages.
- [x] **Step 4 — Exercise large and changing lists.** Update existing 200-row Unicode/search/collapsed-preview and text-selection cases to navigate the real root. Save/refresh while an editor is pinned, then remove discovery, change a default ID under the same name and dismiss. Assert stable draft and placement until dismissal, no duplicate rows, current eligibility, exact saved identity and no mode change. Inspect actions at minimum and larger widths and operate search/disclosure/picker through native input/accessibility.
- [x] **Step 5 — Verify GREEN and commit.** Run `swift test --package-path companion --filter ProjectListPresentationTests`, `swift test --package-path companion --filter ProjectListLayoutTests`, `swift test --package-path companion --filter ProjectAssignmentPresentationTests`, and `swift test --package-path companion --filter CompanionRedesignTests` serially. Expect preserved policy/search/editor behavior and round-trip state. Commit `refactor: focus companion project assignment workflows`.

### Task 5: A truthful everyday overview and explicit Codex connection [size: M | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth]

**Acceptance criteria:** AC-01, AC-05, AC-09, AC-14, AC-15, AC-18, AC-19, AC-20, AC-21, AC-22.

**Risk:** A simplified primary action must not collapse provider-wide consent,
running/readiness facts or the user's response confirmation into an inferred state.

**Files:** Create `ControlsPresentation.swift`, `RouterOverviewView.swift`;
modify `ControlsView.swift`, `ControlsPresentationTests.swift`,
`CompanionRedesignTests.swift`.

**Interfaces:** Move the existing `ControlsPresentation` type out of
`ControlsView.swift` without changing its controller/pending-mode inputs or
removing independently testable facts. Add `enum OverviewStep: Equatable` with
`waiting`, `setup`, `start`, `connect`, `verifyRouted`, `routing`, `recovery`,
`unavailable` and `var nextStep: OverviewStep` as a display projection only.
`RouterOverviewView(controller:pendingRoutingMode:showSetup:showRecovery:)`
takes the controller, a `Binding<ProjectRoutingMode?>` and two navigation closures.
Keep pending mode owned by ControlsView so Projects receives the same value.
For `nextStep`, a live operation shows waiting; a genuine recovery blocker shows
recovery; incomplete safe setup shows setup. An owned matching router with active
provider evidence and an unconfirmed routed response shows verifyRouted, even
though activation recovery context remains retained. Safe stopped state shows
start, an owned ready listener with direct settings shows connect, and confirmed
routed state with a known mode shows routing; unsupported evidence is unavailable.
These are presentation choices only: every enabled action still requires its
existing controller permission, and the projection must not synthesize confirmation.

- [x] **Step 1 — Pin state/action combinations.** Extend `ControlsPresentationTests` with `testOverviewSeparatesSavedRunningProviderModeAndReply`, `testRequiredActivationAndResponseCheckAreOutsideAdvanced`, and `testUnknownAndPendingModeNeverLookConfirmed`. Use existing controlled-controller fixtures to assert `.start` for safe saved/stopped, `.connect` for an owned ready listener with direct settings, `.verifyRouted` for routed confirmation pending, and `.recovery` for retained recovery. Waiting/unsafe cases must not expose an enabled action outside controller authority. Preserve known/pending/uncertain/unavailable mode and original-connection tests.
- [x] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter ControlsPresentationTests`. Expect missing next-step projection or absent top-level required controls; distinguish state-label failures from authorization failures.
- [x] **Step 3 — Implement Overview.** Extract clear status groups and one current next-step area. Prioritize running/uncertain operations and recovery before fresh setup/start/connect claims; use existing can-properties for every action. Keep Connect Codex as the existing activation with native provider-wide confirmation, listener dependence, identity-blocking consequences and manual restart guidance. Surface routed-response confirmation when relevant. Present routing On/Off and original/default behavior with concise explanation and no universal “working” badge. Move deep independent facts to accessible details without hiding required checks/errors.
- [x] **Step 4 — Exercise consent and pending UI.** Update native activation alert selection/Copy tests, preserving Cancel/Return behavior and zero activation on cancellation. Press Start and mode controls against the controlled backend, assert Off at start, one explicit action, common pending-mode propagation to Projects and unchanged confirmation. Only the explicit routed-reply confirmation action may call the existing confirmation method; navigation, saving and refresh do not.
- [x] **Step 5 — Verify GREEN and commit.** Run `swift test --package-path companion --filter ControlsPresentationTests` and `swift test --package-path companion --filter CompanionRedesignTests` serially. Expect correct top-level actions, accurate independent facts and preserved consent/Copy invariants. Commit `refactor: guide everyday companion routing and connection`.

### Task 6: Visible recovery and safe close/Quit guidance [size: M | risk: concurrency | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: concurrency]

**Acceptance criteria:** AC-01, AC-10, AC-16, AC-17, AC-18, AC-19, AC-21, AC-22.

**Risk:** Modal re-entry and changing recovery/ownership must preserve single-flight
Quit and current focus without repeating an operation or silently resolving progress.

**Files:** Create `RouterRecoveryView.swift`; modify `ControlsView.swift`,
`RouterApp.swift`, `QuitAlert.swift`, `QuitGuidance.swift`, `QuitAlertTests.swift`,
`QuitGuidanceTests.swift`, `ControlsPresentationTests.swift`,
`SetupNavigationTests.swift`, `CompanionRedesignTests.swift`.

**Interfaces:**
- `RouterRecoveryView(controller: RouterController,
  accountSetup: AccountSetupController?, setupNavigation: SetupNavigation?,
  guidance: QuitGuidance?, requestID: UUID?, showSetup: @escaping () -> Void)`
  receives current evidence and offers existing restore/confirmation/stop/check
  actions. It owns only disclosure/scroll/focus state.
- Preserve `QuitGuidance.current(for:)`, `QuitGuidanceNavigation` request tokens,
  `QuitAlert.make(reason:ownsRouter:)` and delegate Quit/close signatures.
  Map guidance `.setup` to Setup, other blockers to recovery. For a new request,
  reveal/scroll/focus once after layout; if that request's blocker changes, move
  focus to the new required action once, not on every identical poll.

- [x] **Step 1 — Pin changing-blocker focus.** Add `testBlockedQuitFindsCurrentTaskAfterDestinationChange` and `testChangingBlockerRefocusesOnceWithoutRepeatingQuit`. Hold the native alert while changing owned/direct/operation evidence; after Show steps assert the latest guidance destination is visible and focused, no extra mutation/quit attempt occurred, and an identical later poll leaves first responder alone. Preserve the existing owned/direct-pending, idle pending, start-only, initialization-failure and repeated-Quit tests.
- [x] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter QuitAlertTests` and `swift test --package-path companion --filter QuitGuidanceTests` serially. Expect missing destination/focus behavior; do not modify core Stop/Quit eligibility to make presentation checks pass.
- [x] **Step 3 — Implement recovery and app-authored dialogs.** Move restore/check/stop, setup receipt uncertainty, external-listener and manual recovery instructions into the shared recovery task. Keep original recovery context, receipts/locks and safe local details selectable. Explain pending versus saved versus confirmed and show current safe next steps outside optional disclosures. Adapt blocked Quit and unfinished/discard/activation dialog wording/style consistently, retaining native actions and their safeguards. Keep window close/minimize/reopen and regular/accessory activation behavior unchanged.
- [x] **Step 4 — Exercise recovery without real settings.** Use controlled backend/owned-window fixtures for uncertain provider/setup/assignment, created-but-unlinked item, runtime absence, unreadable journal, stopped/occupied port and changing context. Assert no retry, adoption, evidence deletion or new-key invitation; safe idle Quit neither confirms a reply nor demands one universally. Native Escape/Cancel retains running/progress state; repeated Cmd-Q produces one active flow; closed controls reopen to the relevant recovery task.
- [x] **Step 5 — Verify GREEN and commit.** Run `swift test --package-path companion --filter QuitAlertTests`, `swift test --package-path companion --filter QuitGuidanceTests`, `swift test --package-path companion --filter SetupNavigationTests`, `swift test --package-path companion --filter ControlsPresentationTests`, and `swift test --package-path companion --filter CompanionRedesignTests` serially. Expect correct focus/return behavior and unchanged lifecycle/eligibility. Commit `refactor: make companion recovery and safe exit clear`.

### Task 7: Native whole-app checks and isolated packaged return use [size: L | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-07, AC-08, AC-10, AC-12, AC-13, AC-14, AC-16, AC-17, AC-18, AC-19, AC-20, AC-21, AC-22, AC-23, AC-25.

**Risk:** Native/packaged verification must use production views while isolating
real settings/Keychain and observing only owned processes/windows. This task
adds evidence and fixes scoped integration defects, not new product capability.

**Files:** Extend `CompanionRedesignTests.swift`, `NativeTextSelection.swift`,
`GuidedSetupIntegrationTests.swift`, `test/helpers/setup-window-probe.swift`,
`test/companion-package.test.js`; start the sanitized surface/acceptance matrix
in `docs/validation/companion-first-redesign.md`.

**Interfaces:** Reuse `NativeProjectHost`, `NativeClipboard` and
`OwnedScratchKeychain`, adding only test-host appearance/size and snapshot support
where absent. Preserve the setup-window probe's `PID` plus mode arguments;
support `welcome`, `ready`, and a new `missing` mode using semantic accessibility
identifiers, with an exact tracked-process client and bounded waits.

- [x] **Step 1 — Inventory every surface.** Record welcome/checking/missing/resume, all four guide intents and their relevant steps, saved/paste searches and failures, destination/Open panels and instructions, Overview's operational states, Projects/editor states, Setup/Advanced, restore/manual recovery, activation/discard/close/blocked-Quit alerts and menu-bar/window return. For each identify the responsible production view, fixture, inspected image/native action and unobserved limitation. No row is “satisfactory” merely because it exists or no issue was reported.
- [x] **Step 2 — Add integrated native assertions.** In `CompanionRedesignTests` add `testCompleteSurfaceMatrixAtSupportedSizesAndAppearances`, `testNativeCopyFocusAndAnnouncementsDoNotTriggerActions`, and `testRequiredRecoveryRemainsReachableUnderLongFeedback`. Use minimum content/window dimensions implemented in Task 1 and a larger 1000×850 window; retain the 200-project/Unicode fixtures. Render light/dark/increased contrast over sparse, dense and error forms; exercise keyboard navigation, choices, search, editor, disclosures and Return/Escape. Resolve actual custom foreground/background/focus colours in the tested appearances and assert the spec's 4.5:1/3:1 contrast thresholds. Do not write snapshots or clipboard content from real state.
- [x] **Step 3 — Verify native coverage.** Run `swift test --package-path companion --filter CompanionRedesignTests` and `swift test --package-path companion --filter GuidedSetupIntegrationTests` serially. New behavior checks must fail before fixing any uncovered defect, then pass after a scoped fix; do not break working code to manufacture RED. Inspect the generated native images directly, and perform an owned-app keyboard and VoiceOver smoke check covering reading order, names, result announcements and recovery focus. Record observed native use separately from hosted accessibility assertions. Missing session/access is a blocker to the affected acceptance, not a passing substitute.
- [x] **Step 4 — Update the packaged probes and checks.** Replace old English-label expectations in `setup-window-probe.swift` with stable semantic anchors plus meaningful displayed-state assertions. Extend existing clean/ready source-denied fixtures with remembered-missing entry, no file recreation and return-use checks. Keep source equality, signing/relocation, real-home denial, exact instance-lock/PID, provider-byte preservation, native Keychain creation/reader and owned-process/port cleanup assertions. Reuse the current lifecycle harness and private canonical Caches preparation, never a production reset switch.
- [x] **Step 5 — Build and verify the package.** Run `npm run companion:build`, then `npm run companion:package-test`. Expect a fresh signed local bundle and all required package cases passing with zero required skips. Inspect isolated welcome/ready/missing native content for the exact child; do not infer GUI control action from a window-presence probe or claim packaged consent identity from a different native executable. Record the actual source/build identity, environment, diagnostics, failures and cleanup results.
- [x] **Step 6 — Commit evidence-bearing checks.** Review the new/modified test code for real-state access and fixture ownership, then commit `test: verify redesigned companion native and packaged flows`. Include the validation matrix's observations so far, with genuinely pending items marked pending. Preserve any failure requiring broader scope for user resolution rather than silently altering functional policy.

### Task 8: Documentation, final verification, independent review and local delivery [size: M | risk: none | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01, AC-05, AC-19, AC-20, AC-21, AC-22, AC-23, AC-24, AC-25, AC-26.

**Files:** Update `companion/README.md`, `docs/operating-guide.md`,
`docs/validation/companion-first-redesign.md`; update this plan's tracking/evidence
and the specification's lifecycle metadata only as warranted by actual results.
Any reviewed in-scope fix belongs to its owning source/test task above.

**Interfaces:** Documentation names the actual delivered controls and local bundle.
The criterion matrix distinguishes automated model/core evidence, hosted native
actions/images, packaged observations, observed assistive use and unobserved human
comprehension/real-provider success. Final review uses the recorded redesign base
through current HEAD, including both documentation and product changes.

- [x] **Step 1 — Write delivered usage and limitations.** Describe Overview/Projects/Setup, connection/key/default meanings, storage/Open, pause/resume and later tasks, explicit start/connect/On-Off, restore/reply/stop, close versus Quit, and new startup/missing-state handling. Preserve prerequisites and complete isolated-fixture instructions. In the validation record link all 26 criteria to actual evidence, inventory all inspected surfaces and label unchecked native/provider/usability work accurately. Keep earlier increment records unchanged.
- [x] **Step 2 — Run the final verification sequence.** Run `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, then `git diff --check`, strictly sequentially. Expect current native/core/Node behavior passing, a current ad-hoc signed local bundle, zero required package skips and clean whitespace. Record actual counts, skips/diagnostics and the source/build identity, not historical totals. A required native check that could not run stays incomplete; resolve its environmental precondition or report the remaining blocker without claiming the increment verified.
- [x] **Step 3 — Finish local documentation commits.** Commit complete usage/validation evidence as `docs: explain and validate companion first redesign`; ensure all app changes are committed on the implementation branch. Confirm only this approved increment and necessary fixture changes were introduced, and that real data/settings remain untouched. The final rebuilt app corresponds to the recorded product source; documentation-only closeout need not rebuild unchanged product.
- [x] **Step 4 — Complete the independent final review.** Apply `personal-workflows:code-review` for the required sequential specification review, then quality review, of the entire redesign diff against its approved spec/plan and UX principles. Resolve in-scope findings with meaningful regression/native evidence, then re-review as that workflow requires. If source changes, rerun affected checks and the necessary current-build verification; do not present an older app as the reviewed result. Never substitute self-review or automated success for the independent gate.
- [x] **Step 5 — Report and stop.** Record final review dispositions and local commit/build identity. Present the ready-to-open local app path, navigation/result overview, verified checks, known diagnostics and unobserved comprehension/provider/platform limits. State installed Node 24 and local ad-hoc-signing prerequisites. Stop before subsequent scope, push or merge; the user's working-build review is the next product feedback step, not a prerequisite for marking synthetic evidence honestly.

## Criterion traceability

| Criterion | Owning tasks and decisive evidence |
| --- | --- |
| AC-01 | Tasks 1, 3, 5, 6, 7, 8 — complete surface inventory and real reachable tasks. |
| AC-02 | Tasks 1, 7 — held initial state, late callbacks, packaged entry/return. |
| AC-03 | Tasks 1, 7 — true missing versus unsafe/recovery state, immutable files/selection. |
| AC-04 | Task 1 — native welcome hierarchy and explained alternatives. |
| AC-05 | Tasks 1–5, 8 — consistent connection concepts across delivered UI/docs. |
| AC-06 | Tasks 1–3 — panel/step/progress navigation without mutation. |
| AC-07 | Tasks 2, 7 — role/scope/omission/failure and zero existing-secret reads. |
| AC-08 | Tasks 2, 7 — immediate concealed paste, lifetime and owned final creation. |
| AC-09 | Tasks 2, 3, 5 — nearby validation, review, explicit default and saved/ready separation. |
| AC-10 | Tasks 3, 6, 7 — old draft compatibility, resume/discard/close and partial outcomes. |
| AC-11 | Task 3 — task-specific addition/default/import and exact preservation. |
| AC-12 | Tasks 4, 7 — search/grouping/unknown/pin/count and navigation state. |
| AC-13 | Tasks 4, 7 — native selection, saved/running semantics, no rebase and tracked dismissal. |
| AC-14 | Tasks 5, 7 — exposed start/connect/manual-check actions and consent. |
| AC-15 | Tasks 4, 5 — accurate modes, original/default paths and stable-ID divergence. |
| AC-16 | Tasks 6, 7 — safe return/stop/Quit and existing exceptions. |
| AC-17 | Tasks 6, 7 — native close/reopen, alert cancellation, current focus and single-flight. |
| AC-18 | Tasks 1, 3, 5–7 — required visible failures, immutable evidence and safe recovery. |
| AC-19 | Tasks 1–8 — all task images, long/Unicode/large fixtures and supported sizes. |
| AC-20 | Tasks 1, 2, 4, 5, 7, 8 — adaptive native appearances and measured custom contrast. |
| AC-21 | Tasks 1–8 — actual focus/Copy/actions, native keyboard/VoiceOver and explicit limits. |
| AC-22 | Tasks 1–8 — focused regressions then complete current-source native/Node/package checks. |
| AC-23 | Tasks 7, 8 — realistic connected native tasks, isolated fixtures and bounded claims. |
| AC-24 | Task 8 — current reference/guide plus new validation record. |
| AC-25 | Tasks 7, 8 — ordered build/test evidence, independent reviews, current local app. |
| AC-26 | Task 8 — local commits, owned cleanup, verified report and stop. |

## Plan self-review and approval handoff

Self-review checked all specification sections and AC-01–AC-26 against task and
verification owners. The five Review Focus conditions have explicit regression
steps; new interfaces match later consumers, project transient state is hoisted
at the root, and the existing guide/controller/persistence interfaces remain
authoritative. Commands use current package scripts and established SwiftPM
filters. Cosmetic choices receive native inspection instead of tests that merely
mirror layout; behavior/ownership changes retain RED/GREEN evidence. No product
change, build/test run, branch creation, main update or commit occurred in planning.

The tasks are execution units within the approved coordinated increment, not
new delivery increments or intermediate user approval gates. `full` is required
because this is nonmechanical redesign with auth/data/concurrency boundaries;
`lite` eligibility is not met. This plan is method-independent and records the
Native recommendation without assuming the user selected it.

**Current stage:** Stage 4 — implementation authorized; Native execution selected.

**Approval authorizes:** Implementation of this approved specification through
this plan, including the safe Git preflight, regression/native verification,
independent final review, updated documentation and rebuilt local app. It does
not authorize another increment, push or merge.

**Execution-method handoff:** User approved this plan and selected Native
execution on 2026-12-06. Proceed through the authorized tasks and stop at the
approved local delivery endpoint.


## Execution checkpoint — 2026-12-06

Tasks1–6 are complete. Task7/8 acceptance remains incomplete because the Mac is
locked. Current source and local bundle exist; hosted/native Swift tests report
zero failures with five locked foreground skips (plus one inherited privileged
core-fixture skip). Both the Node and package commands fail two packaged AX
window checks with `session-locked=true`. Package missing/return-use branches,
foreground keyboard/panels/changed-blocker focus, VoiceOver and the independent
final review remain pending. See the [current validation record](../../validation/companion-first-redesign.md)
for commands, counts, artifact identity, surface inventory and exact limitations.
Keep the existing approval/branch context; unlocking is an environmental
prerequisite, not another specification/plan approval.


## Unlocked execution checkpoint — 2026-12-08

The locked-session skips were resolved. Native setup actions18/18, editor17/17,
Quit guidance13/13 and redesign8/8 passed without those skips. Human VoiceOver
observations confirmed search-field label/role/context, the actual saved-key empty
result, and recovery guidance. A genuine recovery-focus issue was repaired with
the existing native selectable feedback component, retaining controller authority.

The latest full Swift run has327 core +197 app cases, zero failures, one inherited
privilege skip and one deliberate manual-observation fixture skip. The app was
rebuilt and ad-hoc signing verified. Packaged AX checks passed32/32 with VoiceOver
active, but the closing Node/package runs failed the two native-window probes
with it off: this macOS does not support the probe's manual/enhanced AX flags.
The final configured sequence and independent specification/quality review remain
pending. Preserve approvals, branch, scratch evidence and exact source/build
identity in the validation record; no new scope approval is required.


## Manual accessibility profile refinement — 2026-12-08

The user explicitly requested that VoiceOver listening not become an automatic
release/commit/push or recurring test requirement. The representative listening
check is complete; no further attendance is needed for this increment. Its
fixture is now reference text outside SwiftPM targets. Packaged AX label/action
checks that need VoiceOver on this Mac are excluded from normal discovery and
available only through `companion:manual-ui-check`. The prior32/32 manual AX
observation remains evidence for the unchanged product source, separate from the
new unattended31-case package profile. Native keyboard/focus/selection, actual
windows/locks, signing, relocation, Keychain, routing and cleanup stay automatic.
This refines verification scheduling without changing product scope or approvals.
The current results and final review disposition are recorded in the validation
record; older checkpoints above are historical.


## Current unattended verification — 2026-12-08

All five prescribed commands completed sequentially with exit0 and VoiceOver off:
Swift327 core (one inherited privilege skip) +196 app (no skips), build/sign,
Node1,153/1,153, package31/31 (zero skips), whitespace. The attended fixture is
outside discovery; prior manual AX32/32 and human listening remain separate
current-product observations. Product source `e0e2813`, Sources tree
`bce2340c1e6666bd2f2ab93c682f7f8ad014e54f`, executable SHA-256
`070ed823462d2fc85de9331b9d4d6285e18a82db45a4ebb9345397bdf4188283`.
Task7 acceptance is complete; Task8 independent review and final local closeout
remain. No new user participation or VoiceOver rerun is required.


## Local delivery closeout — 2026-12-08

Tasks1–8 are complete. The sole integrated final gate reviewed
`f63f5c1..a3784e0`: specification PASS, then quality PASS with two Minor findings,
no Critical/Important findings and no declined-to-judge behaviors. Package identity,
reviewer identities, verified outcomes, three execution rulings and both deferred
minors are preserved in [validation](../../validation/companion-first-redesign.md).
The native execution policy defers those minors; no fix pass/re-review was needed.
The reviewed product/test source and executable are unchanged by this closeout.

The signed local app and native images remain available. An older real companion
instance is intentionally untouched; use guarded Quit and reopen the rebuilt app
for review. No additional listening is required, and VoiceOver checks remain
manual only. Retain this branch/checkout locally, remove only this plan's scratch
workspace after committing the evidence, and stop before any later increment,
push or merge.
