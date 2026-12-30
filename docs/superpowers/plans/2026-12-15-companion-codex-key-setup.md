# Companion Codex Key Setup Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking. Enter through personal-workflows:spec-implement and preserve the user's explicit native execution preference.

**Goal:** Make the first Codex-key step understandable and its automatic/manual searches usable, with precise feedback and an owned synthetic review copy.

**Architecture:** Refine AccountSetupView and its existing shared SavedKeyPickerView without changing credential semantics or Security query scope. Use a native existing-file panel for manual location choice and retain current generation/context checks. Add conditional prerequisite guidance to existing entry-error presentation; keep the Node protocol, provider/authentication implementation, persistence formats and five-step order unchanged.

**Tech Stack:** Existing SwiftUI/AppKit/XCTest and Security framework, macOS14 minimum, installed Node24 and current ad-hoc-signed bundle; no dependency.

**Spec:** [Approved Codex key setup specification](../specs/2026-12-15-companion-codex-key-setup.md)

**Slug:** `companion-codex-key-setup`

**Status:** APPROVED

**Implementation status:** Completed locally on 2026-12-15, with the explicitly
user-deferred Tab/Space checks recorded below. The latest build, review identities,
evidence and limits are in [validation](../../validation/companion-codex-key-setup.md).
Earlier artifact-discovery and drafting checkpoints in this document are historical.

**Approval state:** The user confirmed scope/design with “scope and design confirmed” and separately approved the presented specification with “approved”, both on 2026-12-15. The user separately approved this plan with “plan approved” on 2026-12-15. Implementation of this scope is now authorized using the retained native method.

**Provenance:** The approved specification and review findings in this chat, the supplied personal workflow instructions, repository AGENTS.md and docs/ux-principles.md, and the source/test/command evidence below.

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Native (inline), retaining the user's explicit earlier selection. No implementation-agent dispatch or parent-model switch is implied. The personal sequential final specification/quality gate remains required.

## Global Constraints

- “Keep the current five-step guide and existing credential/reference model.” Incoming Codex authentication and outgoing project/default choices remain distinct.
- “Retain macOS14 support, the current native SwiftUI/AppKit stack, installed Node24 build model and existing signing convention.” No new dependency or duplicate picker.
- Use the specification's exact introductory paragraphs, heading **Identify Codex's current API key**, **Find Codex's key automatically**, **Confirm this is Codex's key**, **Choose the saved key yourself…**, **Search saved keys**, and **Choose Keychain…**.
- “Opening the alternative or Advanced search must not start a Keychain query.” Searching, selecting a reference, pausing and native file selection do not change Codex or start routing.
- Preserve one explicit supported Keychain scope, metadata-only browsing, supported-path validation, omission counts, duplicate handling and generation/context guards. Never execute arbitrary provider helpers or silently search a different location after failure.
- Preserve normal settings/credentials/processes; HOME alone does not isolate Keychain. Owned native fixtures use the documented helper and surgical cleanup. No live-provider check, activation, real key selection or VoiceOver enablement/listening.
- The shared picker changes also reach its outgoing-account uses. Check compatibility there; do not redesign later screens or fix the four previously deferred Minor findings.
- No branch/main update or implementation until both artifacts have separately received approval. No worktree, push or merge; preserve the preceding local increments and their historical artifacts.

## Review Focus

1. A Keychain file panel returns after the role, source context or guide changes: the old result must not change the new task's location or confirmed reference (Task2).
2. A delayed search finishes after a filter edit: its results stay invalidated and the editor retains focus; no implicit second query occurs (Task2).
3. A prerequisite check fails for private-state/recovery/remembered-file reasons: conditional advice must not replace operational guidance or claim a missing key (Task3).
4. A native chooser accepts a normal file or a symlink: file selection must not bypass existing supported/canonical owner checks or fall back to another Keychain (Tasks2/4).
5. A retained signed copy can find a public synthetic key: success must belong to its exact owned Keychain/child/source identity, with real default/search-list state preserved and no provider-success claim (Task4).

---

## Artifact, architecture and command evidence

- Specification resolution: `NEW_ONLY` at the linked path, exact Slug. Plan resolution before this file: `MISSING`, including exact legacy/linked-plan lookup. Both filenames retain the specification's creation date.
- Baseline: `6a2f50560c3b312bd0f9418d6b8d1170eede6187` on `refactor/companion-welcome-and-window-stability`. The only pre-plan untracked file is this new specification. Local main/origin-main point to `b93e934`; these are local observations, not a fresh remote synchronization claim.
- `docs/architecture/map.md`: **MISSING** at the inspected HEAD; no map HEAD/freshness assertion applies. Key-path checks confirmed the four production files and existing test paths below. Repository inventory found no ADR/decision artifacts; no accepted/proposed ADR constraint is identified. Do not generate a map/ADR during planning.
- SavedKeyPickerView.failureMessage currently returns a safe string; both the picker and automatic lookup use it. Keep that interface for primary text and add only a shared native-status details formatter, rather than a new error framework.
- Existing AccountSetupActionTests has withGuide(firstSetup:recognizedHint:...), a native host, field editing, feedback focus, geometry, held query/default-path seams and Security operation counters. Reuse these. NativeTextSelection.swift contains native panel/input/Copy helpers; extend only its test-only panel support if needed.
- SetupNavigation currently collapses preview failures into safe error text. Conditional prerequisite advice can use existing state instead of widening the Node error protocol or asserting an unavailable diagnosis.
- Focused `swift test --package-path companion --filter <Suite>` commands follow existing approved companion plans. `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, `node --check src/cli.js`, and `git diff --check` come from package.json/docs/operating-guide.md Development checks. Strict codesign and source/bundle hashes follow current validation records. Commands below are planned, not claimed executed.

## Files and responsibilities

| Files | Responsibility |
| --- | --- |
| `companion/Sources/CodexProjectRouter/AccountSetupView.swift` | First-step copy, manual disclosure, role confirmation, applicable pause guidance and secondary automatic-error details |
| `companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift` | Shared hierarchy, explanatory filters, chooser, search ordering, specific primary feedback/secondary technical status |
| `companion/Sources/CodexProjectRouter/SetupNavigation.swift` | Computed eligibility for conditional initial-setup prerequisite advice; no new persisted state/protocol |
| `companion/Sources/CodexProjectRouter/ControlsView.swift` | Conditional advice and recheck action in the existing attention presentation |
| `companion/Tests/CompanionAppTests/AccountSetupActionTests.swift` | Rendered first-key/manual/chooser/search regressions, query counters, asynchronous guards and four-appearance layout |
| `companion/Tests/CompanionAppTests/AccountSetupPresentationTests.swift` | Native-status feedback semantics while retaining key-role/form validation checks |
| `companion/Tests/CompanionAppTests/SetupNavigationTests.swift` | Entry failure/recheck and existing pause/recovery compatibility |
| `companion/Tests/CompanionAppTests/GuidedSetupIntegrationTests.swift` | Actual Node/owned-Keychain automatic and manual selection, missing provider/recheck, pause/resume and cleanup |
| `companion/Tests/CompanionAppTests/NativeTextSelection.swift` | Only any necessary test-only NSOpenPanel selection helper; no production testing switch |
| `companion/README.md`, `docs/operating-guide.md`, new `docs/validation/companion-codex-key-setup.md` | Current behavior, scoped results, build/review identity and limits |

## Execution preconditions

- [x] **Verify approvals and preserve dependencies.** Identify the separate spec/plan approval messages; mark plan APPROVED only after its approval. Recheck status and exact dependency HEAD. After both approvals, safely update main using a non-forced fast-forward ref update while retaining this checkout's artifacts; for example `git fetch origin main:main` when main is not checked out elsewhere. A divergence is investigated without force or an unrequested merge. Create `refactor/companion-codex-key-setup` from the preserved dependency HEAD `6a2f505`, retaining the old branch. This intentionally includes the preceding approved unmerged UI work; branching from old main would omit required dependencies. Record any newly fetched main position without silently merging unrelated work. Commit only the approved spec/plan pair on the new branch. Expected: previous branch/commits intact, current implementation branch contains both approved artifacts, no product edit yet.
- [x] **Prepare native checking safely.** Inspect the retained review child's exact bundle/PID/manifest afresh; it may have exited. If still running, use guarded Quit and its progress decision, retain/reap the owned supervisor, and identity-check owned cleanup. Do not force-terminate or discard unknown work. Run `swift test --package-path companion --filter AccountSetupActionTests` and then `swift test --package-path companion --filter SetupNavigationTests` serially as baselines, logging actual results. Expected: no failures or required foreground skips; any inherited/environmental limitation is explicitly recorded. Keep currently running processes alone during specification/planning; this step starts only in execution.

### Task 1: Clarify the first-key task and pausing [size: M | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-08, relevant AC-09/AC-10/AC-11.

**Files:** AccountSetupView.swift; a local heading option in SavedKeyPickerView.swift; AccountSetupActionTests.swift and affected existing pause/flow assertions.

**Interfaces:** Consume AccountSetupFlow.confirmCodexKey(_: CredentialReference), existing generation/active/context guards and SetupNavigation.saveAndFinishLater(). Produce an initially collapsed manual disclosure with identifier `codex-manual-choice`; keep `codex-find-key`, `codex-confirm-suggestion`, `keychain-lookup`, `keychain-use-0` and `setup-finish-later` stable. Add `var title: String? = "Saved API keys"` to SavedKeyPickerView; nil suppresses only its redundant inner title in the Codex role. Keep the existing onChoose callback contract and failureMessage(_:) interface for Task2.

- [x] **Step 1 — Add behavioral regressions.** Extend `testOriginalSuggestionDoesNotChooseOutgoingKeyOrDefault` and add `testCodexManualChoiceIsSecondaryAndDoesNotSearchOnExpansion`. Use existing withGuide(firstSetup:true), first verifying the manual picker is hidden and native queries/defaultDiscoveries are zero. Open `codex-manual-choice`; require the manual controls and one effective heading without any query. Search synthetic rows, verify that a result alone leaves incomingConfirmed false, explicitly select it, then verify:

  ```swift
  XCTAssertTrue(flow.form.incomingConfirmed)
  XCTAssertNil(flow.form.accounts.first?.credential)
  XCTAssertTrue(flow.form.defaultSelection.isEmpty)
  XCTAssertEqual(native.creates, 0)
  XCTAssertEqual(backend.commits, 0)
  XCTAssertEqual(backend.starts, 0)
  XCTAssertEqual(backend.activations, 0)
  ```

  Retain separate recognised suggestion/absent/ambiguous coverage and original explicit-confirmation checks. Update existing affected copy expectations; do not add a suite that only mirrors prose. Extend existing footer/pause cases to establish that explanatory text is beside the real pause action and a draft resumes while pasted values are cleared.
- [x] **Step 2 — Observe RED.** Run `swift test --package-path companion --filter AccountSetupActionTests`. Expected: missing disclosure/old hierarchy or old copy causes a relevant assertion failure; compilation/scaffolding errors are corrected before counting the behavioral RED.
- [x] **Step 3 — Refine the existing first-step view.** In codexKeyStep/heading/progressName, use the specification's exact copy and action labels. Add local `@State private var manualCodexKeyExpanded = false` and the identified DisclosureGroup; opening it does not search. Pass title:nil to its picker. On automatic failure, keep the manual action visible and give adjacent guidance; no automatic confirmation or helper execution. Show clear confirmed state and retain all current request guards. Put draft/resume help beside Save and finish later; add pasted-key re-entry help when `flow.form.nativeAccountID != nil`. Remove the trailing mixed prerequisite/pause sentence. Keep Close/save semantics and existing guide state unchanged.
- [x] **Step 4 — Verify the working step and compatibility.** Run `swift test --package-path companion --filter AccountSetupActionTests`, `swift test --package-path companion --filter AccountSetupFlowTests`, and `swift test --package-path companion --filter SetupNavigationTests` serially. Expected: all pass, relevant native interaction executes without skips, no backend/key-creation/activation counters change from navigation/search. Existing saved/pasted/import/default paths retain their assertions; adjust only the deliberate manual-expansion/title changes.
- [x] **Step 5 — Commit.** Run `git diff --check`, then stage only this task's source/tests and commit `refactor: clarify the Codex key setup step`. Expected: exit0; Task1's final task-done command is `swift test --package-path companion --filter AccountSetupActionTests`.

### Task 2: Make shared searches understandable and recoverable [size: M | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth,concurrency]

**Acceptance criteria:** AC-02, AC-04, AC-05, AC-06, AC-09, AC-10, AC-11; Review Focus1/2/4.

**Risk:** The file callback and delayed query must retain exact role/context/scope ownership. This task changes presentation and location selection, not permitted Security operations or authentication semantics.

**Files:** SavedKeyPickerView.swift, AccountSetupView.swift, AccountSetupActionTests.swift, AccountSetupPresentationTests.swift and only necessary native test-panel support in NativeTextSelection.swift.

**Interfaces:** Consume Task1's optional title and unchanged picker callback/IDs. Retain `static func failureMessage(_ error: Error) -> String`; add `static func technicalDetails(_ error: Error) -> String?` for a safe native status only. Add `private func chooseKeychain()` to SavedKeyPickerView using NSOpenPanel, and local last-error state in the picker/automatic view so a Technical details disclosure can use that formatter. In the test-only NativeProjectHost extension, add `func selectExistingFile(_ file: URL, in panel: NSOpenPanel) async throws` using actual native panel navigation/confirmation and the existing clipboard-restoration/input conventions; it must not call the production selection callback directly. No controller/KeychainStore/public protocol change. New IDs: `keychain-choose-file`, `keychain-search-options`, `keychain-scope`, `keychain-technical-details`, `codex-key-technical-details`; existing filter/path IDs remain stable.

- [x] **Step 1 — Pin specific error semantics before changing them.** Add `testKeySearchFeedbackDistinguishesMissingDefaultDeniedAndCancellation` using existing failureMessage and native statuses. Require `-25307` primary text to identify no default Keychain, denied access to stay distinct, cancellation to be reported as cancelled, and unsupported/ambiguous errors to retain their identities. For example:

  ```swift
  let missing = SavedKeyPickerView.failureMessage(KeychainError.nativeStatus(errSecNoDefaultKeychain))
  XCTAssertTrue(missing.contains("No default Keychain was found"))
  XCTAssertFalse(missing.contains("-25307"))
  XCTAssertNotEqual(missing, SavedKeyPickerView.failureMessage(KeychainError.nativeStatus(errSecAuthFailed)))
  ```

  Run `swift test --package-path companion --filter AccountSetupPresentationTests`. Expected RED: old generic failure/status handling fails the missing-default/cancellation assertions, rather than a scaffold error.
- [x] **Step 2 — Add native interaction regressions.** In AccountSetupActionTests add `testExpandedFiltersPrecedeSearchAndApplyOnlyOnExplicitAction`, `testSearchOptionEditRejectsHeldResultAndKeepsEditorFocus`, `testNativeKeychainChooserSelectionAndCancellationPreserveScope`, and `testLateChooserResultCannotChangeAnotherGuideRole`. Prepare the test-only selectExistingFile helper before evaluating the view regression so missing test scaffolding is not the RED. Reuse fake Security counters and held gates. Assert that option expansion, edits and file selection cause zero additional queries/creates until explicit search; Service/Account values reach kSecAttrService/kSecAttrAccount exactly; empty filters are omitted; the selected path reaches lastPath. Measure expanded field frames above the search action and results below it. Release a held old query after editing: no old rows return and the field editor remains first responder. Seed a result/reference, cancel the actual panel and require unchanged state; complete a panel after changing role/context and require no stale location/reference. Exercise a chosen normal file/symlink with the existing rejecting Security seam; require unsupported feedback and no default fallback. Run `swift test --package-path companion --filter AccountSetupActionTests`. Expected RED: absent chooser/old ordering or violated asserted behavior. Do not weaken existing delayed/default-discovery/cancellation tests.
- [x] **Step 3 — Implement the shared interaction.** Arrange location/Choose Keychain…, optional options, Search saved keys, then results/feedback. Keep Advanced optional and add precise field explanations/examples from the spec. Edits invalidate old results and require explicit re-search without focusing feedback while typing. NSOpenPanel permits one existing file and no directories/creation; set resolvesAliases=false and leave actual Keychain acceptance to the existing validator rather than a filename-extension assumption; accept OK only while active with the captured generation, role, preview context and ready state still matching. Keep the selected path's spelling and let existing canonical/owner/Keychain validation accept or reject it; do not silently resolve a symlink into an accepted substitute. Cancel does not mutate state. Retain optional direct path entry. After an accepted path change, clear old rows through the existing invalidation mechanism.
- [x] **Step 4 — Implement precise feedback in both paths.** Map no-default, cancellation, denial, unsupported/invalid and ambiguous outcomes as specified. Keep primary messages free of raw native numbers; technicalDetails returns only `Technical status: <number>.` for nativeStatus and nil otherwise. Render selectable Technical details using the stored caught error; clear it when a new operation/options change or success supersedes it. Keep omission counts, explicit scope, safe unknown-error wording and stale-result guards. Automatic recognition failure stays distinct from recognised-but-absent items; it offers the manual alternative. A missing default leaves Choose Keychain… reachable in the manual path without another implicit query.
- [x] **Step 5 — Verify behavior, keyboard and layout.** Run `swift test --package-path companion --filter AccountSetupPresentationTests` and `swift test --package-path companion --filter AccountSetupActionTests` serially. Expected GREEN, no required foreground skip. In the action suite extend native capture/geometry to automatic success/failure, manual/Advanced expanded, long space/Unicode paths, results and footer at600×560 and800×820 in Aqua, Dark Aqua and both increased-contrast appearances. Scroll to prove complete reachability; inspect contact sheets directly. Exercise keyboard activation of the disclosure/search/panel controls, assert the intended focused field/control, and Copy a path/technical detail with clipboard restoration. Leave the earlier unrelated weak Tab test unchanged.
- [x] **Step 6 — Commit.** Run `git diff --check`, stage only this task's source/tests and commit `refactor: make saved key searches clear and recoverable`. Expected exit0; final task-done command: `swift test --package-path companion --filter AccountSetupActionTests`.

### Task 3: Explain unmet setup prerequisites without guessing [size: M | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-07, related AC-08/AC-11; Review Focus3.

**Files:** SetupNavigation.swift, ControlsView.swift, AccountSetupView.swift and SetupNavigationTests.swift. Keep Node source, wire types and AccountSetupBackend unchanged.

**Interfaces:** Add `var showsCodexPrerequisiteGuidance: Bool` to SetupNavigation, computed from existing state: needsAttention, no selected/ready setup, no active flow/draft, a setup/router error, and no operationalAttention. It must not override private-state/recovery/uncertain-operation priority. Consume existing `refreshEntry() async` and `beginNewSetup()` for recheck/re-entry; no new persisted state or destination allocation for displaying help. A test-only `NavigationBackend.previewError: CompanionError?` can distinguish preview failure from initial inspection failure.

- [x] **Step 1 — Add the entry regressions.** Add `testFailedFirstSetupOffersConditionalPrerequisiteHelpAndRecheck` and `testPrerequisiteHelpNeverOverridesRecoveryPrivateStateOrRememberedSelection`. Begin with a safe fresh fixture, make only preview fail with commandFailed, then require the conditional help alongside the original error, with zero commit/start/control/key-creation operations. Clear the fake error, activate the recheck action and then the existing Create action; require guide entry. Cover privateState, recovery, held-operation and remembered-selected-file variants: existing attention/recovery behavior remains, and the prerequisite helper must not claim a missing key. Record these representative assertions:

  ```swift
  XCTAssertTrue(navigation.showsCodexPrerequisiteGuidance)
  XCTAssertEqual(navigation.error, CompanionError.commandFailed.rawValue)
  XCTAssertEqual(backend.commits, 0)
  XCTAssertEqual(backend.starts, 0)
  XCTAssertEqual(backend.controls, 0)
  ```

  Run `swift test --package-path companion --filter SetupNavigationTests`. Expected RED for missing conditional help/recheck behavior; if the new computed property is not yet declared, add its empty false scaffold to observe the intended behavioral failure before implementing its decision.
- [x] **Step 2 — Add minimal guidance at the existing entry error.** Implement the computed eligibility without changing operationalAttention or navigation priority. In ControlsView's existing setup-error area show conditional prerequisite advice and `Check Codex setup again` (`setup-recheck-prerequisite`), calling refreshEntry. Explain that after configuring Codex the user checks again, then uses Create a new setup. Keep the original error visible and avoid a success badge based on inspection alone. In codexKeyStep add concise Codex not set up yet? guidance using the approved wording intent; it explains the existing API prerequisite and pausing, with no provider-editing action. Do not claim a key is absent/invalid from an opaque preview error.
- [x] **Step 3 — Verify existing entry and lifecycle safeguards.** Run `swift test --package-path companion --filter SetupNavigationTests`, `swift test --package-path companion --filter ControlsPresentationTests`, and `swift test --package-path companion --filter QuitAlertTests` serially. Expected: pass, no actual provider change or guard weakening; display/help/recheck alone never allocates a destination or creates a draft/key. Existing deliberate Create allocation remains unchanged.
- [x] **Step 4 — Commit.** Run `git diff --check`, stage only this task's source/tests and commit `fix: explain the Codex setup prerequisite on entry failure`. Expected exit0; final task-done command: `swift test --package-path companion --filter SetupNavigationTests`.

### Task 4: Verify owned searches and deliver the reviewed step [size: M | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth]

**Acceptance criteria:** AC-09, AC-10, AC-11, AC-12, AC-13; integrated AC-01–AC-08; Review Focus4/5.

**Risk:** Native fixture provisioning/cleanup must preserve unrelated Keychain/default/search-list state and exact retained-child ownership. No real-provider verification is part of this deliverable.

**Files:** GuidedSetupIntegrationTests.swift, directly affected existing app/window compatibility expectations, companion/README.md, docs/operating-guide.md and new docs/validation/companion-codex-key-setup.md; this pair's lifecycle/checklists. Scratch fixture helpers/manifests remain outside Git.

**Interfaces:** Consume Tasks1–3's stable controls/role behavior, OwnedScratchKeychain and the existing ProcessBackend/native host. The copied signed bundle, canonical home and Seatbelt/retained-child procedure come from operating-guide Repeat first use with disposable state. Produce build/source identity, scoped verification and one integrated sequential final-review package from baseline6a2f505.

- [x] **Step 1 — Extend real integration coverage before any remaining adaptation.** Add `testCodexAutomaticAndManualSelectionUseOnlyOwnedKeychain` and `testMissingProviderGuidanceCanReturnToFirstStepWithoutActivation` in GuidedSetupIntegrationTests. Use its existing public synthetic original item and explicit supported helper reference. Assert automatic suggestion alone is unconfirmed, confirmation sets only the original reference, and manual expansion/Choose Keychain…/search/selection uses that exact file and reference. A normal selected file must fail native validation without fallback; never query the real default to simulate success. For missing/unsupported configuration, alter only the fixture provider, retain original bytes for restoration, check truthful conditional help, restore bytes and re-enter through recheck/Create. Keep existing saved/pasted completion, import, pause/relaunch and cleanup coverage. Run `swift test --package-path companion --filter GuidedSetupIntegrationTests`; expect pass after Tasks1–3, or a genuine missing-behavior RED requiring the smallest approved correction and GREEN. Do not count a scaffold/locked skip as acceptance. Verify provider bytes and the original default handle/search-list preservation using existing helpers; tests never invoke Start/activation.
- [x] **Step 2 — Run the integrated sequence once on final product/tests.** Run, strictly serially: `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, then `node --check src/cli.js`. Expected exit0 throughout, zero required native/package skips. Record actual counts, timings and the inherited privilege-dependent foreign-owner skip if still present; earlier counts are historical. Use process-scoped keep-awake only under the user's existing permission. If locked, obtain an unlocked session before claiming foreground acceptance; never enable/request VoiceOver. Do not run companion:manual-ui-check or a second GUI suite concurrently.
- [x] **Step 3 — Record identity and current usage.** Run `codesign --verify --deep --strict "dist/Codex Project Router.app"` and `git diff --check`; expected exit0. Record executable SHA-256, HEAD:companion/Sources and Node src tree identity, and byte equality of all bundled router modules with checkout source. Update current README/operating-guide descriptions and create this increment's validation with RED/GREEN evidence, successful owned-key observations, error stubs, direct visual/keyboard evidence and limits. Do not rewrite previous validation or the unrelated stale focus sentence.
- [x] **Step 4 — Prepare the retained human-review copy.** Copy the current signed app outside the checkout and allocate a canonical owned Caches home. Provision an owned file-backed test Keychain with a public synthetic item and a supported helper reference explicitly naming that file; use existing native ownership/receipt helpers and ACL conventions. The helper is recognised but never executed for discovery. Do not replace the default or entire search list. Launch via sandbox-exec with child-only HOME/CFFIXED_USER_HOME, denied real Codex/router/checkout lexical/resolved paths and outbound network. Verify exact native PID/window, disposable instance lock, provider bytes and source/binary identity. Use a separate verification home/child to exercise successful native fixture paths with this signed copy and exact owned Keychain, then guarded-Quit/reap that verification child. Launch the retained human-review child from a fresh canonical home with the same public synthetic helper reference; enter only this first step. Through the ordinary manual file chooser, preselect the owned test Keychain without searching or confirming an item, then collapse that alternative. This keeps a later manual search in the owned scope without a product reset switch or a change to the Mac default. Record that operator-prepared location separately from the user’s later independent actions. Retain exact manifests/supervisors/Keychain cleanup evidence privately; keep the owned Keychain alive until all dependent children exit. Expected: reviewable unconfirmed Step1 backed by genuine owned synthetic state, no final Save/Start/activation, no dummy helper and no assumption that HOME isolates Keychain.
- [x] **Step 5 — Commit the reviewable state and run the final gate.** After `git diff --check`, commit the new verification/docs/tests needed for this task as `test: verify owned Codex key setup flows`. Invoke personal-workflows:code-review exactly once in integrated mode for the complete contribution from6a2f505, with approved artifacts, complete diff/changed list/source context, observed evidence and clearly historical ledger checkpoints. Use one immutable package, unique gate/state IDs and out-of-band SHA-256; specification review must PASS before quality on those same bytes. No generic final reviewer. Apply native execution's one Critical/Important TDD fix pass; record all declined-judgment rulings/costs and defer new Minor findings instead of silently fixing them. Expected: gate passed or findings disposition complete under that policy, no unreviewed material scope change.
- [x] **Step 6 — Close out locally and present this screen.** Update lifecycle/checklists and validation with review disposition and remaining limits, run `git diff --check` and changed-document local-link checks, then commit `docs: record Codex key setup validation`. Expected: clean implementation branch, unchanged reviewed product/build identity after documentation-only closeout, no push/merge. Final task-done command is `git diff --check`; preserve the full integrated command evidence in the ledger/validation rather than rerunning GUI suites without a new product change. After capturing every ruling/deferred finding, remove only this plan's scratch workspace, preserve the owned live review fixture and follow branch finishing with the user's keep-local boundary. Bring this exact signed synthetic copy forward on Step1, report the result and stop until the user explicitly advances.

## Traceability and endpoint

| Criterion | Tasks / decisive evidence |
| --- | --- |
| AC-01 | Task1 first-step labels and explicit role behavior; Task4 human review remains pending |
| AC-02 | Task1 suggestion/confirmation separation; Task2 specific feedback; Task4 owned automatic success |
| AC-03 | Task1 collapsed/expanded manual path and zero-query counters; Task4 native manual selection |
| AC-04 | Task2 exact query attributes, geometry, invalidation/focus and explicit search |
| AC-05 | Task2 actual file-panel success/cancel/stale callback and no-query assertions; Task4 native validation |
| AC-06 | Task2 deterministic status mapping plus scoped empty/omission/ambiguity and technical-details behavior |
| AC-07 | Task3 conditional guidance/recheck/recovery priority; Task4 real missing/unsupported synthetic provider |
| AC-08 | Task1 footer and existing draft/secret-clearing cases; Task4 pause/relaunch integration |
| AC-09 | Task2 native appearance/geometry/keyboard/Copy; Task4 integrated production-window coverage |
| AC-10 | Tasks1/2 role-specific controls; Task4 existing saved/pasted/import/add/default regressions |
| AC-11 | Task1/2/3 counters/guards; unchanged Security/Node protocol; Task4 native ownership/cleanup assertions |
| AC-12 | Task4 real owned Keychain/Node/signed-copy evidence with explicit fixture and live-provider limits |
| AC-13 | Task4 current docs, exact signed identity, sole sequential final gate, local commits and endpoint report |

**Execution endpoint:** Deliver this first-step/search improvement through its owned synthetic verification, independent review and signed rebuild; present Step1 and the evidence, then stop before another increment, push or merge.

Historical planning self-review: all13 criteria map to tasks and each Review Focus condition has a named behavioral check. Task interfaces preserve current controller/credential APIs; only shared view presentation and a computed initial-error eligibility property are added. Full tier is selected because Tasks2/4 handle sensitive scopes and native ownership; this is not lite-eligible. No material product clarification remains. The dependency-preserving new-branch choice and inherited native execution preference are explicit. This file is a separate DRAFT plan awaiting approval; no implementation task, native suite, build or integration test has been executed during planning. Document-only metadata/link/format checks do not establish implementation success.

## Execution clarification — 2026-12-15

Task4's real ordinary-file regression exposed a pre-existing native validation gap:
`SecKeychainOpen` returns success for the public plain-file fixture and the later
query returns zero items. A direct native probe returns `errSecInvalidKeychain`
from `SecKeychainGetStatus` for that file and success for the owned real Keychain.
Under Task4 Step1's explicitly anticipated smallest correction, AC-05/AC-06 require
a status check in `KeychainStore.openKeychain` before querying. This extends
Task4's file responsibility to `companion/Sources/CompanionCore/KeychainStore.swift`;
Task2's no-core-change boundary remains historical and was respected. There is no
public API, authentication method, query-scope, helper-execution or permission
change. Locked state flags are not required; only a failed native status is
rejected. The existing UI integration regression is the observed RED and native
owned-key integration plus the complete suites provide GREEN evidence. This is a
bounded implementation correction to the approved behavior, not a new increment.

## User-directed verification exception — 2026-12-15

After reviewing the completed implementation and automated evidence, the user
explicitly said “defer those checks” in response to the choice about remaining
Tab/Space control checks. Defer only those checks; they are not a passed result.
AC-09 and the plan's keyboard-control checks retain this explicit limitation.
Existing observed native panel/default-action keyboard, field focus, selection,
Copy and geometry evidence remains valid. Keyboard navigation stays Off and
VoiceOver is neither enabled nor requested. No product scope or implementation
change is authorized by this verification exception.

## Final fixture preparation clarification — 2026-12-15

After the frozen final gate, a direct collapse/reopen check found that the manual
picker's chosen path is transient child-view state and resets on reconstruction.
No product change follows this Minor observation. For isolation, the retained
human-review child leaves the manual alternative **open** with its owned Keychain
selected through the ordinary native chooser. This supersedes only Task4's planned
collapsed fixture presentation; default product behavior remains collapsed and
all searching/confirmation stays explicit. Operator assistance and the lost
location are recorded in validation. The cost is that this prepared copy cannot
establish independent discovery of the collapsed alternative. Do not search a
reset/default scope as part of this disposable walkthrough.
