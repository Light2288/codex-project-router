# Companion Codex Key Step Follow-up Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking. Enter through personal-workflows:spec-implement and preserve the user's existing native execution choice.

**Goal:** Make Step 1's search scope, saved-item identity, confirmation and Next readiness clear, then safely return the rebuilt isolated screen for human review.

**Architecture:** Keep the current SwiftUI guide, shared picker and exact-reference confirmation model. Lift only search-location ownership into the guide, expose the flow's existing confirmed-reference predicate for presentation, and place one confirmation component according to the action/result currently visible. Preserve Security boundaries, asynchronous generation/context guards, persistence formats and later-step behavior.

**Tech Stack:** Existing SwiftUI/AppKit, Observation, XCTest and Security framework; macOS 14 minimum; installed Node 24; existing ad-hoc signed package. No new dependency.

**Spec:** [Approved Step 1 follow-up specification](../specs/2026-12-15-companion-codex-key-step-followup.md)

**Slug:** `companion-codex-key-step-followup`

**Status:** APPROVED

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Approval state:** Scope/design was confirmed with “scope/design confirmed”; the separately presented specification was approved with “approved”; the separately presented plan was then approved with “approved”, all on 2026-12-15. This authorizes the bounded native implementation. Planning-stage observations below remain historical checkpoints.

**Implementation status:** Completed locally with ordered verification and both
sequential final reviews passed. The rebuilt signed isolated app is open on
unconfirmed Step 1 for human review; see [validation](../../validation/companion-codex-key-step-followup.md).
No push or merge occurred. Earlier physical Tab/Space deferral remains explicit.

**Provenance:** The linked approved specification, continuing synthetic Step 1 walkthrough, supplied personal workflow instructions, repository AGENTS.md, docs/ux-principles.md, and the repository evidence below. Earlier completed increments are preserved dependencies.

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Native (inline), preserving the user's earlier explicit choice. Implement in this session through personal-workflows:spec-implement and its native base. The required final sequential specification/quality review remains separate from implementation; no implementation-agent delegation or parent-model switch is implied.

## Global Constraints

- “Preserve accepted heading/introductory text, five-step order, pause/close/save semantics, final validation, recovery priority and guarded Quit.”
- “Keep macOS 14 support and existing SwiftUI/AppKit/Security tools with no new dependency.”
- “Finding a candidate and confirming it remain separate actions.” Incoming Codex identity never implicitly chooses an outgoing connection or default.
- Use the spec's exact copy: **Search location: Default user Keychain**, **Choose another Keychain…**, **Key details**, **Key confirmed for Codex's connection.**, and **Confirm Codex's key to continue.**, plus its two explanatory sentences.
- “Location preservation is in-memory UI state, bound to its guide/role/context.” No draft/schema/protocol changes, extra queries, broader Keychain scope or silent fallback.
- Preserve the user's earlier Tab/Space-check deferral; test the new disabled/default-action behavior with available native mechanisms without claiming physical keyboard success. No VoiceOver enablement/listening.
- Preserve real settings, credentials, default Keychain/search-list state and processes. HOME alone does not isolate Keychain. Use only documented positively owned disposable fixtures and public synthetic keys.
- No live-provider request, Start, activation, later-screen redesign, unrelated minor fixes, worktree, push or merge. Retain existing local increments and their historical artifacts.

## Review Focus

1. A confirmed manual row disappears after a filter edit or disclosure collapse: retain its exact selected identity and one visible confirmation, without a stale row or focus jump (Tasks 1–2).
2. A new automatic candidate differs from the confirmed choice: show both roles accurately, leave Next tied to the confirmed reference, and replace it only on explicit confirmation (Task 2).
3. A native chooser/search completes after collapse, navigation or a role/context change: preserve the intended scope while rejecting callbacks invalidated by existing visibility/generation/context rules (Tasks 1–2).
4. Step 1 is revisited through Back or a restored draft: show a valid existing confirmation; invalidate readiness when the existing restore rules reject its context/identity (Task 2).
5. A selected path contains spaces/Unicode or is an ordinary file: preserve its spelling across collapse, wrap informational paths, and reject unsupported native input without searching the real default (Tasks 1 and 3).

---

## Repository and artifact evidence

- Specification resolution: `NEW_ONLY` at the linked path with exact Slug. Plan resolution before creation: `MISSING`, including exact Slug, linked-spec references and exact legacy path. Both use the original specification date/basename; no conflict was found.
- Dependency HEAD: `60383de170a64f55b740bf7bebf2d8f64c628914` on `refactor/companion-codex-key-setup`. Before planning, only the new specification is untracked. No remote synchronization or current build identity is inferred from historical validation.
- Architecture map `docs/architecture/map.md`: **MISSING** at this dependency. No map HEAD/freshness metadata is available. Direct key-path checks confirmed AccountSetupView, SavedKeyPickerView, AccountSetupFlow, AccountSetupActionTests and GuidedSetupIntegrationTests. The docs inventory found no ADR/decision artifacts; no accepted/proposed ADR constraint was identified. Do not generate a map during planning.
- SavedKeyPickerView has exactly two production call sites, both in AccountSetupView: the Codex manual alternative and outgoing account-key picker. It currently owns location in view-local State. Keep query/filter/result/chooser state local; changing only location ownership minimizes callback changes.
- AccountSetupActionTests provides withGuide(firstSetup:recognizedHint:foreground:...), native Security counters, held-query/default-discovery gates, native chooser support, feedback focus, geometry and capture helpers. NativeProjectHost is in ProjectListLayoutTests; pressKey/selectExistingFile/Copy helpers are in NativeTextSelection. Its press helper requires enabled controls, so disabled-action tests must inspect/invoke the AX element directly rather than weakening that helper.
- AccountSetupFlowTests and SetupNavigationTests already cover rejection before confirmation and draft/context restoration. GuidedSetupIntegrationTests owns a disposable native Keychain, public item, explicit synthetic provider helper, byte comparisons and default/search-list preservation.
- Commands below come from package.json, docs/operating-guide.md **Development checks** and **Repeat first use with disposable state**, and the previous approved Codex-key plan's focused Swift/codesign checks. They are planned commands, not results. Run native suites serially because they share NSApplication/windows and owned-Keychain observations.
- No material product clarification remains open. State ownership, confirmation placement and test interfaces below are planning decisions within the approved behavior. Human comprehension remains unverified.

## Files and responsibilities

| Files | Responsibility |
| --- | --- |
| `companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift` | Bound search location, scope/helper hierarchy, result explanation, selected-row completion/visibility reporting and reusable native confirmation component |
| `companion/Sources/CodexProjectRouter/AccountSetupView.swift` | Separate incoming/outgoing location ownership, candidate details disclosure, confirmation placement/focus and Step 1 Next state |
| `companion/Sources/CodexProjectRouter/AccountSetupFlow.swift` | Expose and reuse the existing exact confirmed-reference validity predicate; no new authentication policy |
| `companion/Tests/CompanionAppTests/AccountSetupActionTests.swift` | Rendered state, multiple identities, callbacks, location retention, feedback, Next/default action and native appearance coverage |
| `companion/Tests/CompanionAppTests/AccountSetupFlowTests.swift`, `companion/Tests/CompanionAppTests/AccountSetupPresentationTests.swift` | Predicate/flow/save guard compatibility and renamed recovery-action wording |
| `companion/Tests/CompanionAppTests/GuidedSetupIntegrationTests.swift` | Real native owned-Keychain selection, chooser/collapse retention, invalid-file and provider-preservation regression |
| `companion/README.md`, `docs/operating-guide.md` | Current labels, readiness and isolation/review instructions |
| New `docs/validation/companion-codex-key-step-followup.md` | Follow-up evidence, build/review identity, deferrals and execution endpoint |

## Execution preconditions

- [x] **Identify approvals and preserve Git dependencies.** Re-read both artifacts and identify the separate scope, specification and plan approval messages. Only after plan approval, mark this plan APPROVED. Recheck `git status --short --branch` and `git rev-parse HEAD`; preserve unrelated edits. Safely update main without force using the established `git fetch origin main:main` only when main is not checked out elsewhere and can fast-forward; investigate divergence without resetting or merging unrelated work. Create `refactor/companion-codex-key-step-followup` from the preserved dependency checkout with `git switch -c refactor/companion-codex-key-step-followup`. Inspect/reuse an existing matching branch if resuming; never delete it blindly. Do not branch from old main and omit prior approved work. Commit only the approved spec/plan pair with `docs: approve Codex key step follow-up`. Expected: both artifacts saved/approved on the implementation branch, all preceding local commits retained, no product edit yet.
- [x] **Prepare native execution safely.** Freshly identify any retained app/supervisor and owned fixture from their private manifest, not stale PIDs in a document. If running, use its guarded Quit and progress-preserving choice; retain/reap its supervisor and verify ownership before cleanup. Never force-terminate, bypass recovery, launch an isolated bundle with normal HOME, or inspect unrelated credential values. Run `swift test --package-path companion --filter AccountSetupActionTests` as the baseline; expect no failures or required native skips. If the desktop is locked, request the unlocked-session prerequisite and continue only independent non-native work. Do not treat a skip as native acceptance.

### Task 1: Clarify manual scope and retain its location [size: M | risk: concurrency | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: concurrency]

**Acceptance criteria:** AC-01, AC-03, AC-06, AC-07, AC-08; supporting AC-09.

**Risk rationale:** Lifting location ownership can allow late chooser/search results or disclosure reconstruction to change the wrong scope. Retain existing request/role/context guards and pin the lifecycle behavior with held callbacks.

**Files:** Modify SavedKeyPickerView.swift, AccountSetupView.swift, AccountSetupActionTests.swift and AccountSetupPresentationTests.swift.

**Interfaces:** Replace the picker's `@State private var location` with `@Binding var location: String` and update both call sites. In AccountSetupView add separate `@State private var manualCodexKeySearchLocation = ""` and `@State private var accountKeySearchLocation = ""`. Preserve the incoming location for the same flow/context; reset outgoing location on step/key-method changes and reset both when flow identity/source context changes. Keep the existing query methods, callback contract, failureMessage(_:) and technicalDetails(_:) signatures. Add `static let savedItemExplanation: String` on SavedKeyPickerView with the spec's exact Service/Account sentence for reuse in Task 2.

- [x] **Step 1 — Add behavioral regressions.** In AccountSetupActionTests add `testManualScopeIsReadyWithoutChoosingAnotherKeychain`, `testManualSearchLocationSurvivesCollapseWithoutSearching`, and `testManualResultsDistinguishExactSavedItemIdentities`. Use firstSetup fixtures and assert the scope/helper/chooser labels from the spec; no query/default discovery on expansion or edits; choosing no explicit location resolves the synthetic default only on Search. For direct entry use `/synthetic/開発 with spaces/owned.keychain-db`, collapse/reopen, search, and assert `native.lastPath` remains that exact path with zero fallback default discoveries. Repeat the retention assertion through the existing native chooser helper. Supply rows `(Desktop, Original)`, `(Desktop, Other)` and `(Other, Original)` in one synthetic file; each result exposes both identifiers and the shared explanation, and explicit confirmation selects the matching exact reference. Extend the held-query/late-chooser tests for collapse/reopen and a changed role/context. Keep backend commits/starts/activations and native creates at zero.

  Decisive assertions after reopening and explicitly searching the direct-entry location:

  ```swift
  XCTAssertEqual(native.lastPath, "/synthetic/開発 with spaces/owned.keychain-db")
  XCTAssertEqual(native.defaultDiscoveries, 0)
  XCTAssertFalse(flow.form.incomingConfirmed)
  XCTAssertTrue(host.text.contains("Choose another Keychain…"))
  XCTAssertTrue(host.text.contains("Search saved keys uses this location. Choose another Keychain only if your key is stored elsewhere."))
  ```

- [x] **Step 2 — Observe RED.** Run `swift test --package-path companion --filter AccountSetupActionTests`. Expected: the new hierarchy/copy or collapse-retention assertions fail against current behavior. Fix test scaffolding errors before counting a behavioral failure; release held gates in cleanup.
- [x] **Step 3 — Implement the bound location and hierarchy.** In the files/interfaces above, give Search location normal body prominence, retain wrapping/selectability, add the exact scope helper and rename the chooser to Choose another Keychain…. Keep filters before Search and show savedItemExplanation once before nonempty manual results. Preserve metadata-only scope and result identifiers. Preserve the incoming bound location across disclosure reconstruction without persisting it; retain local result/request state and existing cancellation/stale guards. Update missing-default recovery text to refer consistently to the renamed chooser. No results are restored merely because the path was retained.
- [x] **Step 4 — Verify scope and compatibility.** Run `swift test --package-path companion --filter AccountSetupActionTests` then `swift test --package-path companion --filter AccountSetupPresentationTests`. Expected: all pass with required native chooser cases executed, exact scopes and no additional implicit queries. Preserve existing outgoing-key, invalid-file/symlink, cancellation, focus and delayed-result assertions. A fresh flow/context or different account picker does not inherit the incoming path.
- [x] **Step 5 — Commit the working scope change.** Run `git diff --check`; stage only Task 1 source/tests and commit `refactor: clarify and retain saved key search location`. Expected: exit 0 and no unowned changes staged.

### Task 2: Unify confirmation and Step 1 readiness [size: M | risk: concurrency | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: auth,concurrency]

**Acceptance criteria:** AC-02, AC-04, AC-05, AC-06, AC-08; supporting AC-03/AC-09.

**Risk rationale:** Asynchronous candidate replacement and disappearing result rows must not misrepresent the incoming identity, duplicate confirmation or enable a different choice. This affects selection presentation, not authentication algorithms or key access.

**Files:** Modify AccountSetupView.swift, AccountSetupFlow.swift, SavedKeyPickerView.swift, AccountSetupActionTests.swift and AccountSetupFlowTests.swift.

**Interfaces:** Add `var confirmedCodexKey: CredentialReference?` to AccountSetupFlow, returning incomingSelection only when incomingConfirmed and AccountSetupForm.validReference agree; reuse it in validate(.codexKey). Keep form.change()/prepareSave independent guards. Add optional picker inputs `selectedReference: CredentialReference? = nil`, `showsCodexConfirmation: Bool = false` and `onConfirmedRowVisibilityChange: (Bool) -> Void = { _ in }` before the existing trailing onChoose closure. Report whether a current result row matches selectedReference on mount/result/selection changes and false on disappearance; never report a selection. Add a small reused `CodexKeyConfirmationView(revision: Int)` beside SavedKeyDetails, pairing a checkmark with existing SetupFeedbackText and one stable `codex-key-confirmation` identifier. Its revision/focus behavior must distinguish new confirmation from moving an existing status.

- [x] **Step 1 — Add readiness regressions.** Add `testCodexNextRequiresConfirmedReferenceForButtonAndDefaultAction` in AccountSetupActionTests. With firstSetup/recognizedHint, assert initial Next disabled and the exact footer hint; directly attempt disabled AX invocation and send Return using `host.pressKey("\r", keyCode: 36, in: host.window)`, then assert the flow stays .codexKey. Repeat after unconfirmed automatic/manual success. Confirm explicitly, require Next enabled and the hint removed, advance and Back, then require the valid confirmation still visible. Do not use host.press for a disabled control or weaken its enabled assertion. In AccountSetupFlowTests add `testConfirmedCodexKeyPredicateRetainsIndependentFlowAndSaveGuards`: nil/unconfirmed/malformed references return nil and next/save preparation fail; a valid explicit confirmation returns the exact reference and permits only the existing next transition. Restore changed-identity/context fixtures using existing helpers and require the prior invalidation behavior, not a new policy.

  Core initial-state assertions in withGuide(firstSetup: true):

  ```swift
  let next = try XCTUnwrap(host.find("setup-next"))
  XCTAssertFalse(next.isAccessibilityEnabled())
  XCTAssertTrue(host.text.contains("Confirm Codex's key to continue."))
  _ = next.accessibilityPerformPress()
  try host.pressKey("\r", keyCode: 36, in: host.window)
  await host.settle()
  XCTAssertEqual(flow.step, .codexKey)
  XCTAssertNil(flow.confirmedCodexKey)
  XCTAssertThrowsError(try flow.next())
  ```

- [x] **Step 2 — Add confirmation placement/race regressions.** Add `testAutomaticDetailsAreOptionalAndConfirmationFollowsItsAction`, `testManualConfirmationHasOneVisibleOwnerAcrossResultChanges`, and `testNewSuggestionDoesNotReplaceConfirmedIdentity`. Assert collapsed Key details, no hidden identifying text in the visible AX tree until expansion, no query on detail expansion, action-completed state, one effective confirmation element and geometry below the used action. Confirm manually, collapse/reopen, invalidate results with a filter edit, and require a compact inspectable current-choice summary when its row is absent. Keep the field editor focused after editing; moving old feedback must not request fresh focus. Inject a different suggestion/held response and errors after confirmation: the exact chosen reference and Next remain unchanged until explicit replacement. Check repeated identity selection cannot duplicate status or choose outgoing credentials/defaults. Exercise a restored valid draft and a new flow identity so transient placement state is not mistaken for persisted selection.
- [x] **Step 3 — Observe RED.** Run `swift test --package-path companion --filter AccountSetupFlowTests` then `swift test --package-path companion --filter AccountSetupActionTests`. A new property may need its declaration-only nil scaffold to reach the behavioral assertion; do not count a missing-symbol compile error as RED. Expected: current unguarded button/detail/confirmation presentation fails the added assertions.
- [x] **Step 4 — Implement one authoritative confirmation.** Use the interfaces above. Add a private confirmation-origin enum in AccountSetupView with automatic/manual/summary cases, a confirmation revision and current confirmed-row visibility. Record origin/revision only for explicit confirmation. For automatic origin, render confirmation after its matching suggestion action; for manual origin, render it after the matching visible row's action; otherwise render the compact confirmed-choice summary outside the manual disclosure. Keep its identity inspectable under Key details. Suppress the alternate copy so exactly one message is effective, including when both paths show the same item. Disable an already-selected row/candidate action with a completed label, retaining its existing identifier; unselected candidates remain actionable. Keep suggestionFeedback for lookup outcomes, not confirmation success. Reset candidate-details expansion for each new candidate; retain spec wording/location and use savedItemExplanation inside Key details. Route fresh success through the existing scroll/focus mechanism, without scrolling/focusing again on ordinary filter edits or relocation of old status. Disable Next only for .codexKey when confirmedCodexKey is nil, with the exact prerequisite hint. Preserve later-step validation, existing controller guards and late-callback invalidation.
- [x] **Step 5 — Verify the step and surrounding flows.** Run `swift test --package-path companion --filter AccountSetupFlowTests`, `swift test --package-path companion --filter AccountSetupActionTests`, and `swift test --package-path companion --filter SetupNavigationTests` serially. Expected: all pass; selected identity remains exact, feedback is visible without duplicates/focus theft, disabled AX/default-action attempts do not advance, Back/draft restore remains correct and later-step/default behavior is unchanged. Native event dispatch is evidence for that mechanism, not physical keyboard usability.
- [x] **Step 6 — Commit the working confirmation change.** Run `git diff --check`; stage only Task 2 source/tests and commit `refactor: show confirmed key readiness clearly`. Expected: exit 0; no auth/provider/protocol/persistence changes.

### Task 3: Verify, document and reopen the isolated Step 1 [size: L | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security]

**Acceptance criteria:** AC-01–AC-10, with integrated AC-07/AC-09/AC-10 evidence.

**Risk rationale:** Native acceptance and the retained review instance involve actual Security fixtures and process lifetimes. Ownership, default/search-list preservation and guarded Quit must remain demonstrable; no real credential value is needed.

**Files:** Modify AccountSetupActionTests.swift, GuidedSetupIntegrationTests.swift, companion/README.md and docs/operating-guide.md; create docs/validation/companion-codex-key-step-followup.md. Update only lifecycle/progress metadata in this increment's spec/plan as warranted; do not rewrite earlier completed artifacts.

**Interfaces:** Reuse existing withGuide/capture/assertVisible/Copy helpers, GuidedSetupIntegrationTests' OwnedScratchKeychain and explicit original reference, plus the documented disposable review procedure. Consume Task 2's stable confirmation identifier and exact-reference predicate. Do not add a production test mode or new native protocol.

- [x] **Step 1 — Extend owned-Keychain end-to-end acceptance.** Extend `testCodexAutomaticAndManualSelectionUseOnlyOwnedKeychain`: require Next disabled before confirmation, the automatic details disclosure collapsed, confirmation enables Next without touching outgoing choices, and the native chooser's exact owned path survives manual collapse/reopen before Search. When a manual result matches the already-confirmed automatic choice, assert its completed-action state instead of pressing that disabled action. Exercise independent explicit manual confirmation in a fresh unconfirmed guide using the existing navigation.discardDraft()/beginNewSetup() operations only on this owned unfinished fixture; require the same exact original reference. After collapse retain one inspectable confirmation and no silent default query. Keep ordinary-file rejection, unchanged provider bytes, no destination publication/owned router/activation, and exact default-handle/search-list cleanup checks. Run `swift test --package-path companion --filter GuidedSetupIntegrationTests`. Expected: pass after Tasks 1–2; if a scoped missing behavior is exposed, record a genuine RED, correct minimally within scope and rerun GREEN. Required native cases cannot be counted as passed when skipped.
- [x] **Step 2 — Complete native presentation coverage.** Extend the existing `testCodexSearchStatesRemainReachableAcrossAppearances` and related visibility assertions for initial, suggested, Key details expanded, confirmed, multiple manual results and reopened-location states at 600×560 and 800×820 across Aqua, Dark Aqua and both increased-contrast appearances. Use a fresh withGuide flow for each appearance/size combination so an earlier confirmation cannot make a later initial state misleading. Include long space/Unicode paths and error/retry with a confirmed choice. Require complete scroll reachability, footer containment, adjacent confirmation and retained selectable scope/details. Use actual confirmation feedback focus/Copy checks with clipboard restoration; reuse known disclosure geometry qualification. Run `swift test --package-path companion --filter AccountSetupActionTests`; expect pass and actual captures. Inspect a contact sheet plus representative full-size captures directly; record limitations rather than inferring visual quality from AX geometry. Keep prior Tab/Space deferral; do not enable VoiceOver or change global keyboard preferences.
- [x] **Step 3 — Run the integrated repository sequence.** Run `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, `node --check src/cli.js`, and `git diff --check` in that exact serial order from the operating guide. Expected: exit 0 with no new failures or required native skips; record actual counts and inherited/user-deferred limits rather than promising historical counts. Build/package must compare current signed resources. Rerun affected checks if later product edits occur; do not repeat passed broad suites without a new reason.
- [x] **Step 4 — Record current behavior and identity.** Update README/operating-guide labels, optional details, confirmation, Step 1 Next and retained-location descriptions, including removal of the prior collapse-reset workaround where now obsolete. Keep historical validation and unrelated stale focus wording unchanged. Run `codesign --verify --deep --strict "dist/Codex Project Router.app"` and `git diff --check`; expect exit 0. Record dependency/current source trees, executable SHA-256, strict signature result, bundled-module byte equality and relevant RED/GREEN/native results using the prior validation's identity procedure. Create this increment's validation, explicitly separating user observations, operator assistance, synthetic/native checks, prior deferrals and unchecked real-provider success. Check edited local document links resolve. Commit scoped tests/current docs as `test: verify Codex key step follow-up`, with this new validation recording actual evidence.
- [x] **Step 5 — Complete the sole integrated final review gate.** Invoke personal-workflows:code-review with the approved pair, complete increment diff from the preserved dependency, changed-file list and latest evidence. Follow the current personal sequential specification review first, then quality only after PASS on the same frozen package; use the workflow's required reviewer roles/identities and bounded finding-resolution policy. Implement only scoped corrections, rerun affected verification and obtain the required follow-up result. Expected: recorded sequential PASS or an explicit unresolved limitation, never an invented review result. Do not perform extra independent per-task agent reviews in native execution.
- [x] **Step 6 — Safely prepare the human-review instance.** Recheck retained fixture/supervisor identity and finish any guarded Quit/owned cleanup still pending. Copy the verified signed bundle outside the checkout and use the documented owned Caches homes, public synthetic original item and supported explicit helper reference; retain supervisor/ownership receipts and deny real state/outbound network as the documented procedure requires. Reuse an old owned Keychain only after fresh identity/content/lifetime checks; otherwise prepare a fresh documented fixture without disturbing unknown state. Verify copied executable/signature, exact process/home/instance lock, unchanged provider, empty initial selection and unconfirmed Step 1. Use ordinary UI to reach Step 1; avoid preselecting a key or treating operator navigation as user success. If manual review needs fixture-path preparation, record it explicitly as assistance, never a successful independent task. Leave the app ready without Search/confirmation/Save/Start and keep lifecycle/cleanup evidence outside Git. Record any post-gate fixture-only actions honestly; product edits require affected verification/review again.
- [x] **Step 7 — Deliver and stop.** Commit the final scoped lifecycle/validation evidence with `docs: record Codex key follow-up validation` if changed, then run `git diff --check` and `git status --short --branch`; expect no unintended changes. Report the working result, build/review identities, checks actually run, deferrals and remaining human questions. Tell the user the isolated app is on Step 1 and wait for their report. No push, merge, Step 2 or next increment begins.

## Criterion traceability

| Criteria | Implementation and decisive evidence |
| --- | --- |
| AC-01, AC-03 | Task 1 scope/hierarchy/multiple-identity action tests; Task 3 native captures and owned scope |
| AC-02 | Task 2 candidate disclosure/no-query test; Task 3 expanded-details captures |
| AC-04 | Task 2 placement/single-owner/Back/restore tests; Task 3 actual confirmation visibility/focus |
| AC-05 | Task 2 flow/save/disabled AX/Return regressions; Task 3 owned initial-to-confirmed transition |
| AC-06 | Tasks 1–2 held callback, editor-focus, retry/replacement/context tests; Task 3 invalid-file retention |
| AC-07 | Task 1 direct/native path collapse and role-isolation tests; Task 3 real owned chooser/reopen |
| AC-08 | Tasks 1–2 outgoing-role and existing late-result/default compatibility; Task 3 full native/package suites |
| AC-09 | Task 3 four-appearance/two-size captures, direct inspection and qualified selection/focus evidence |
| AC-10 | Task 3 ordered checks, current docs, exact build identity, sequential gate, isolated review and result report |

## Planning self-review and endpoint

Self-review checked spec coverage, exact interfaces/types/copy, AC-01–AC-10
traceability, task routing fields, test/command provenance, all five Review Focus
cases and proportionality. No uncovered material requirement or product decision
was identified. Architecture-map absence and inherited keyboard deferral are
explicit; neither is recorded as a passing check. No command in the execution
tasks has been run merely by writing this plan.

**Execution endpoint:** Deliver the verified, reviewed Step 1 follow-up, safely
reopen its isolated rebuilt review instance, report actual evidence and limits,
then stop for the user's visual review before Step 2 or another increment. Plan
approval authorizes this bounded execution; human acceptance remains pending.
