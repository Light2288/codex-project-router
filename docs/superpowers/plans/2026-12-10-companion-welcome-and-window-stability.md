# Companion Welcome and Window Stability Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Enter through personal-workflows:spec-implement; the user's selected execution method and approval/Git rules take precedence.

**Goal:** Deliver the approved welcome wording and action hierarchy with a main window that retains its size during navigation and anchors sparse content near the top.

**Architecture:** Keep routing, persistence, authentication and lifecycle eligibility unchanged. Refine SetupEntryView and the browse-only branch of ControlsView, and correct main-window hosting in RouterAppDelegate after establishing the sizing cause with a production-window regression. Extend the existing native test fixtures without replacing the production window's hosting configuration.

**Tech Stack:** Existing SwiftUI/AppKit and XCTest, macOS 14 minimum, Swift 6 toolchain in the package's current Swift 5 language mode, installed Node 24 and ad-hoc-signed local app; no new dependencies.

**Spec:** [Approved welcome and window stability specification](../specs/2026-12-10-companion-welcome-and-window-stability.md)

**Slug:** `companion-welcome-and-window-stability`

**Status:** APPROVED

**Approval:** The user replied “approved, proceed with native execution” on 2026-12-10 after the separate Stage 3 presentation. Both required artifacts are now approved for this increment.

**Provenance:** The user approved the separately presented specification by replying “approved” on 2026-12-10 in this chat, after Stage 1 “scope and design confirmed”. Current repository evidence is recorded below. The completed first-redesign plan supplies command/test conventions, not authorization for this increment.

**Created:** 2026-12-10

**Updated:** 2026-12-10

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Native (inline), explicitly selected by the user on 2026-12-10. Full tier; no parent-model switch occurred.

## Global Constraints

- “Keep **Create a new setup** as the single prominent/default action, **Open an existing setup…** as the returning-user alternative, and the save-location section in its current relative position.”
- “Remove **Browse projects** from welcome only.” Preserve resume browsing, ready Projects and all existing editing guards.
- “Preserve the current intended initial content size of 800×820 points and window minimum of 760×680 points on a display that accommodates them.” Preserve manual resizing and respect normal macOS visible-screen constraints.
- “The implementation mechanism for geometry remains the implementer's responsibility after reproduction and causal investigation.” Do not claim a cause from the user's report or the single observed 800×588 frame alone.
- Preserve informational-text selection, semantic colours/contrast, native keyboard/focus access, scrolling and independent sheet/panel sizing.
- “Retain macOS 14 compatibility and the existing installed Node 24/ad-hoc-signed build model. No third-party UI package is selected.”
- No credential/provider/routing/schema changes, live-provider tests, new prerequisite wizard or redesign of later screens. Keep both previously deferred Minor findings out of this increment.
- Preserve real settings, Keychain items and unrelated processes. HOME overrides do not isolate Keychain. Use the documented owned disposable fixtures; no automatic VoiceOver or manual AX-profile run.
- No implementation until both approved artifacts are saved and their approval messages identified. Then safely update main and create a conventional implementation branch in this checkout; no worktree, push or merge.

## Review Focus

1. A late initial inspection switches checking to welcome after layout: preserve the production window's initial frame and minimum, with zero activation or credential access (Task 2).
2. The user resizes, browses from resume, returns, closes and reopens: retain the same window/frame and draft, without a hidden reset to default dimensions (Task 2).
3. Welcome loses Browse but resume and ready Projects still work: preserve read-only eligibility and project search state, and update only the welcome manual-probe expectation (Tasks 1 and 3).
4. Empty/unavailable catalogs and long Unicode project lists share browse layout: keep sparse content at the top and long content scrollable without losing Back or the final item (Task 3).
5. Longer welcome text and required recovery feedback at minimum size: keep controls reachable, text selectable and guidance/focus intact across all four appearances; do not make stable geometry conceal overflow (Tasks 1, 3 and 4).

---

## Resolution, evidence and execution boundary

- Specification resolution: `NEW_ONLY`, selected canonical path linked above. Its Stage 2 approval is explicit. Plan resolution before creation: `MISSING` in exact-slug new/legacy lookup and linked-plan lookup. This plan reuses the specification's exact basename.
- Planning HEAD is `b93e9346c4e6098e2d1794d7cdc65adc4f50d7c8` on `main`. The specification was the sole untracked artifact before planning; its lifecycle metadata now records approval. No product changes, fetch, branch creation, build or test execution occurred during planning.
- Architecture map: `docs/architecture/map.md` is **MISSING** at this HEAD; there is no map HEAD/freshness claim. Direct key-path checks confirmed the production/test/build paths in the file table below. No map is generated.
- ADR discovery: repository filename/directory inventory found no ADR/decision artifacts; no accepted or proposed ADR constraint was identified. Existing approved specifications and `docs/ux-principles.md` constrain this work.
- `RouterAppDelegate.showControlsWindow()` creates a single NSWindow with an 800×820 content rectangle, installs NSHostingView, then sets `minSize` to 760×680. `ControlsView` swaps presentations with different intrinsic/minimum sizes. The local SDK exposes `NSHostingView.sizingOptions` from macOS 13, so explicit hosting sizing is available within the macOS 14 floor. This is a candidate mechanism, not a proven diagnosis.
- `NativeProjectHost` currently constructs its own 720×640 test window; `snapshot` also calls `setContentSize`. Those operations must not be used to establish preservation of production geometry. Existing delegate lifecycle tests show how to inject controllers and inspect `controlsWindow` directly.
- `NavigationBackend`, `SetupNavigation` and controlled KeychainSecurity implementations support synthetic checking, welcome, guide, draft/resume, missing/attention and ready transitions. Reuse those seams; do not add production-only debug controls.
- No unresolved product decision changes the plan. The causal sizing investigation is a bounded implementation task. If it requires different product behavior or wider lifecycle/controller changes, stop for the affected scope/specification/plan approval rather than expanding silently.

**Selected outcome:** A rebuilt local app with the approved welcome changes and demonstrated production-window stability/top alignment. Later walkthrough tasks remain provisional.

**Execution endpoint:** Complete these tasks, relevant verification and required final review; commit the approved increment locally, report its working result/evidence/limitations, and stop before another increment, push or merge.

### Files and interfaces

| File | Responsibility |
| --- | --- |
| `companion/Sources/CodexProjectRouter/SetupEntryView.swift` | Approved welcome copy, adjacent save/start reassurance, storage explanation, removal of welcome Browse only |
| `companion/Sources/CodexProjectRouter/RouterApp.swift` | Main-window hosting/sizing correction; retain existing delegate/control signatures and single-window lifecycle |
| `companion/Sources/CodexProjectRouter/ControlsView.swift` | Top-aligned, scrollable browse-only presentation; preserve current navigation and controller calls |
| `companion/Tests/CompanionAppTests/SetupNavigationTests.swift` | Welcome/resume action distinction and side-effect assertions using current fixtures |
| `companion/Tests/CompanionAppTests/CompanionWindowTests.swift` — new | Production-delegate window regression and geometry evidence; controlled security boundary |
| `companion/Tests/CompanionAppTests/ProjectListLayoutTests.swift` | Small test-only initializer adopting an existing NSWindow without changing its hosting/sizing |
| `companion/Tests/CompanionAppTests/CompanionRedesignTests.swift` | Sparse/dense browse geometry, appearance, selection/keyboard and reachability coverage |
| `test/helpers/setup-window-probe.swift` | Update the existing opted-in welcome expectation to require Browse's absence; do not enable/run the manual profile |
| `README.md`, `companion/README.md`, `docs/operating-guide.md` | Directly affected API-only eligibility, welcome/storage/browse and window behavior documentation |
| `docs/validation/companion-welcome-and-window-stability.md` — new | Reproduction, current verification/review/build identity and explicit evidence limits |

No new production abstraction or public API is planned. Preserve `RouterAppDelegate.openControls()`, `applicationShouldHandleReopen(_:hasVisibleWindows:)`, `SetupNavigation.browseProjects()`, `showCurrentSetup()` and existing controller authority.

### Command provenance

All commands below run from the repository root unless a disposable fixture explicitly requires its private working directory. These are future execution checks, not completed planning-stage verification.

| Command family | Current repository source | Expected success |
| --- | --- | --- |
| `swift test --package-path companion --filter <Suite>` | Completed first-redesign plan and validation; current SwiftPM targets/tests | Named cases compile and pass; RED steps instead require the stated behavioral failure |
| `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test` | `package.json`; `docs/operating-guide.md` Development checks | Exit 0; current build precedes Node/package tests; zero required package skips |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | First-redesign validation Current sequential verification | Exit 0 against the delivered bundle |
| `git diff --check` | Operating-guide Development checks | Exit 0, with new Markdown also checked before staging |
| Native retained-copy launch/isolation checks | Operating-guide Repeat first use with disposable state; current package fixture and native window observer | Exact child owns its disposable lock; real locations denied; provider unchanged; empty selection; window/geometry observed without VoiceOver |

## Before Task 1 — approval, Git and fixture preconditions

- [x] Identify the approved specification and this separately approved plan, quote their approval messages in execution notes, and resolve their unchanged slug/path pair. Record the selected execution method and current managed full model role through spec-implement.
- [x] Inspect Git status/branch and preserve all local work. Fetch origin and safely fast-forward main only after both approvals. If origin changed product code since planning, review its effect before proceeding; do not discard work or force an update. Create `refactor/companion-welcome-and-window-stability` in this checkout, choosing a nonconflicting conventional name if necessary.
- [x] Commit only the approved specification and plan on that implementation branch: `git add docs/superpowers/specs/2026-12-10-companion-welcome-and-window-stability.md docs/superpowers/plans/2026-12-10-companion-welcome-and-window-stability.md`, then `git commit -m "docs: record approved welcome and window stability plan"`.
- [x] Reconcile the retained review fixture's exact child and supervisor before foreground native suites. Use its normal guarded Quit path, await/reap that owned child, and perform the documented identity-checked cleanup only after confirming it has exited. Preserve evidence on mismatch. Keep unrelated app/process/state untouched; do not use a force-quit shortcut or start a second production instance. Record prior geometry evidence before cleanup.

### Task 1: Clarify welcome and remove its project-preview action [size: S | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-04, AC-08, AC-09.

**Files:** Modify `SetupEntryView.swift`, `SetupNavigationTests.swift`, and `test/helpers/setup-window-probe.swift` at the paths in the file table.

**Interfaces:** Consume existing `SetupNavigation` actions and `NativeProjectHost.find(_:)`, `text`, `press(_:)`. Produce the same `SetupEntryView.body: some View`, with `entry-create` and `entry-open` unchanged and `entry-browse` absent only for welcome. No new production signature.

- [x] **Step 1 — Add behavioral regressions.** In the existing native setup-presentation test class, add `testWelcomeExplainsAPIOnlySupportAndStorageWithoutBrowse()` and `testResumeRetainsReadOnlyBrowseAndReturnsWithoutMutation()`. Assert the exact approved notice/reassurance/storage strings from the specification, welcome's missing `entry-browse`, preserved create/open/custom-location actions, and resume's present Browse action. Through the resume action, enter projects and return; assert no setup commit, native key creation, router start or provider control occurred and the draft identity is unchanged. Rendering welcome must not retrieve default-key metadata; use existing controlled security counters.

  Decisive assertions in `SetupNavigationTests` (the full approved paragraphs also receive exact-text assertions):

  ```swift
  XCTAssertNil(host.find("entry-browse")) // welcome fixture
  XCTAssertNotNil(host.find("entry-create"))
  XCTAssertTrue(host.text.contains("API keys themselves stay in macOS Keychain."))
  XCTAssertEqual(native.defaultReads, 0)
  // A separate paused-draft fixture retains its browsing route.
  XCTAssertNotNil(resumeHost.find("entry-browse"))
  XCTAssertEqual(try store.loadDraft()?.id, draftID)
  XCTAssertEqual(backend.starts, 0)
  XCTAssertEqual(backend.controls, 0)
  XCTAssertEqual(backend.commits, 0)
  XCTAssertEqual(native.creates, 0)
  ```
- [x] **Step 2 — Observe RED.** Run `swift test --package-path companion --filter SetupNavigationTests`. Expect the new welcome text/absence assertions to fail on current content. Preserve passing resume/no-mutation assertions; do not manufacture a failure in working behavior.
- [x] **Step 3 — Implement welcome only.** Replace the prerequisite notice with the specification's approved text, put the separate save/start reassurance immediately beside/below Create, and add both approved storage paragraphs in the existing section. Remove only welcome's Browse button. Preserve selection, wrapping, identifiers, keyboard default, native panels and controller calls. In the manual probe's `welcome` case, change the Browse-presence expectation to an absence assertion while retaining welcome/purpose/create checks. Do not run the opted-in probe or change its VoiceOver policy.
- [x] **Step 4 — Verify GREEN.** Run `swift test --package-path companion --filter SetupNavigationTests`. Expected: new and existing cases pass, including resume browsing/draft preservation and no-mutation checks. Record the exact cases/results; do not claim human comprehension from them.
- [x] **Step 5 — Commit.** Run `git add companion/Sources/CodexProjectRouter/SetupEntryView.swift companion/Tests/CompanionAppTests/SetupNavigationTests.swift test/helpers/setup-window-probe.swift`, then `git commit -m "refactor: clarify companion welcome and setup storage"`. Expected: only this task's changes committed.

### Task 2: Establish and correct production-window size stability [size: M | risk: other | mechanical: false | clear_pattern: false | objectively_verifiable: true | concerns: borderline]

**Acceptance criteria:** AC-05, AC-06, AC-09; geometry integration for AC-07, AC-08.

**Risk:** Shared native hosting can affect every destination and lifecycle return. The observed cause is not yet established. Full execution is required; authentication, data and controller authority remain outside this task.

**Files:** Create `CompanionWindowTests.swift`; modify `RouterApp.swift` and the test helper in `ProjectListLayoutTests.swift` only as necessary for adopting the actual window.

**Interfaces:** Instantiate the existing injected `RouterAppDelegate(controller:accountSetup:navigation:setupNavigation:presentQuitAlert:showControls:terminate:setActivationPolicy:)`; inspect its existing `controlsWindow: NSWindow?`. Add test-only `NativeProjectHost.init(window: NSWindow) throws`, which retains that exact window and its existing contentView without changing frames, minimums or NSHostingView settings. Reuse `settle()` and `elements(in:)`; do not call the resizing `snapshot` helper during geometry sequences. The new `@MainActor CompanionWindowTests` owns private disposable controllers/backends and a security fake that fails and counts any credential query/create.

- [x] **Step 1 — Build the failing production-window regressions.** Add `testInitialAndLateEntryRespectProductionFrameAndMinimum()`, `testEntryBrowseBackPreservesDefaultAndUserResizedFrame()`, `testGuideReadyAndRecoveryTransitionsPreserveFrame()`, and `testCloseReopenRetainsWindowFrameAndDoesNotStopOrConfirm()`. Create windows through the production delegate, hold/release inspection with `NavigationBackend`, and record frame, content bounds, minSize and contentMinSize at each boundary after settling. On a display that fits, assert 800×820 initial content and 760×680 window minimum; compare every subsequent frame/origin to the captured valid frame with at most one point tolerance. Repeat at a manually set 900×760 content size. Reach browse through a paused/resume fixture and retain a programmatic `browseProjects()`→`showCurrentSetup()` round trip as an equivalent to the removed welcome entry. Reuse existing ready/sidebar, guide, missing/attention and delegate close/reopen seams. Check same-window identity, retained draft and zero commit/start/control/credential calls; close/reopen tests must leave a controlled owned-child fixture unchanged where one is supplied by existing lifecycle tests. Restore global app activation/foreground state and stop delegate polling before releasing fixture state.

  Capture `expectedFrame` before navigation and assert after settling, without resetting the frame:

  ```swift
  XCTAssertEqual(window.minSize, NSSize(width: 760, height: 680))
  XCTAssertEqual(window.frame.width, expectedFrame.width, accuracy: 1)
  XCTAssertEqual(window.frame.height, expectedFrame.height, accuracy: 1)
  XCTAssertEqual(window.frame.origin.x, expectedFrame.origin.x, accuracy: 1)
  XCTAssertEqual(window.frame.origin.y, expectedFrame.origin.y, accuracy: 1)
  XCTAssertTrue(delegate.controlsWindow === window)
  XCTAssertEqual(router.desktopConfirmation, previousConfirmation)
  XCTAssertEqual(backend.starts, 0)
  XCTAssertEqual(backend.controls, 0)
  ```
- [x] **Step 2 — Observe RED and diagnose before fixing.** Run `swift test --package-path companion --filter CompanionWindowTests`. Expected: a measured production geometry assertion fails before the correction. Record whether the exact reported sequence or only an equivalent failing host case reproduces. If needed, inspect hosting sizing options and constraints at the recorded boundaries, and compare one sizing factor at a time; do not reset frames in the test after each transition. Use personal-workflows:debug for unexpected failures. Stop after its bounded investigation if no causal evidence/failing case is established; do not ship a speculative sizing change or silently weaken AC-05. A compile error in new test scaffolding is not the required behavioral RED.
- [x] **Step 3 — Apply the minimal causal host correction.** In `RouterAppDelegate.showControlsWindow()`, keep AppKit's existing initial frame/minimum and native resizability authoritative instead of allowing destination-dependent content sizing to change them. If Step 2 establishes NSHostingView's automatic sizing as causal, explicitly configure its macOS-14-compatible `sizingOptions` at creation before installing the content view; the candidate is `[]`, with no automatic content-size propagation. Retain the existing display clamping, single window, close/reopen, polling and delegate flow. Do not add navigation-time `setFrame`/recentering loops, cross-launch size persistence or a general manager. If evidence identifies a different local hosting cause, document and correct that same boundary; a change of required behavior or lifecycle/controller authority requires renewed approval.
- [x] **Step 4 — Verify GREEN and lifecycle compatibility.** Run `swift test --package-path companion --filter CompanionWindowTests`, then `swift test --package-path companion --filter ControlsPresentationTests`, then `swift test --package-path companion --filter QuitAlertTests`. Expected: production geometry and existing owned-child, guarded Quit, close/reopen and Dock-presence assertions pass without new required skips. A small display/locked session is recorded as a precondition limit, not a geometry success; complete required native evidence in a suitable unlocked session without enabling VoiceOver.
- [x] **Step 5 — Commit.** Run `git add companion/Sources/CodexProjectRouter/RouterApp.swift companion/Tests/CompanionAppTests/CompanionWindowTests.swift companion/Tests/CompanionAppTests/ProjectListLayoutTests.swift`, then `git commit -m "fix: preserve companion window size during navigation"`. Expected: only the causal correction and its production-window fixture/regressions committed.

### Task 3: Anchor browse content at the top and preserve reachability [size: M | risk: none | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-04, AC-07, AC-08, AC-09; regression coverage for AC-06.

**Files:** Modify `ControlsView.swift` and `CompanionRedesignTests.swift`; extend `CompanionWindowTests.swift` only for the browse return/frame assertion shared with Task 2.

**Interfaces:** Consume the unchanged `SetupNavigation.browseProjects()`, `showCurrentSetup()`, `ProjectListView(controller:state:editingProjectID:canOpenEditor:pendingRoutingMode:onEdit:)`, and Task 2's adopted-window test initializer. Produce the same `ControlsView.body: some View`; keep `projectListState` owned at the current root. Add stable test identifiers `browse-back` to the existing Back button and `browse-content` to the browse task stack, without changing their actions or reading order.

- [x] **Step 1 — Add layout regressions.** Add `testSparseBrowseContentStartsAtTopForEmptyAndUnavailableCatalogs()` and `testLongBrowseCatalogScrollsWithoutLosingBackOrSearchState()` to `CompanionRedesignTests`. Use controlled catalogs and the existing project-list fixture backend; render the production ControlsView in browse mode. Compare native content/control frames: the visible Back row must start within the existing 20-point outer padding plus an 8-point native-layout tolerance at minimum and 1000×850 content sizes. Use 200 Unicode/long-name entries to establish final-row reachability by scrolling, retained search through Back/resume/refresh, and absent/disabled edit actions. Add `testMinimumWelcomeAndBrowseRetainSelectableTextAndKeyboardAccess()` covering long feedback, informational-text selection, Tab traversal and reachable primary/Back/search controls without VoiceOver. Appearance snapshots must run separately from frame-preservation assertions because the snapshot helper intentionally resizes its window.

  With the content area and accessible Back row converted to the same screen coordinates, the key assertions are:

  ```swift
  XCTAssertGreaterThanOrEqual(contentFrame.maxY - backFrame.maxY, 0)
  XCTAssertLessThanOrEqual(contentFrame.maxY - backFrame.maxY, 28)
  XCTAssertTrue(contentFrame.intersects(finalRowFrameAfterScroll))
  XCTAssertEqual(host.find("project-search")?.accessibilityValue() as? String, query)
  XCTAssertEqual(backend.starts, 0)
  ```

  Use the existing accessible project-detail/name row when read-only mode omits edit controls. Do not pass the final-row check using a frame measured before scrolling it into the viewport.
- [x] **Step 2 — Observe RED.** Run `swift test --package-path companion --filter CompanionRedesignTests`. Expected: sparse top-offset/reachability assertions expose the current centering or lack of browse scrolling. Missing identifiers alone are insufficient proof of the reported layout problem; establish the numeric/native behavior before changing layout.
- [x] **Step 3 — Correct browse layout narrowly.** In the `.projects` branch of ControlsView, keep Back and the browsing-only heading together at the top with existing 20-point padding; give ProjectListView the available scrollable area and explicitly top-align the branch in its allocated main-window height. Preserve nil editing identity, `canOpenEditor: false`, the root search-state binding and Back's existing action. Keep unrelated guide/everyday/recovery layout unchanged except an independently required root top-alignment integration. Add no new catalog controls or empty-state wording redesign.
- [x] **Step 4 — Verify GREEN and inspect native output.** Run `swift test --package-path companion --filter CompanionRedesignTests`, `swift test --package-path companion --filter ProjectListLayoutTests`, and `swift test --package-path companion --filter CompanionWindowTests` serially. Expected: measured top placement, dense scrolling/search retention, selection/keyboard, existing contrast/navigation and unchanged production frame all pass. Generate and directly inspect affected welcome/browse snapshots in Aqua, Dark Aqua and both increased-contrast appearances at minimum/default/larger sizes. Keep the welcome readable-column cap; scroll instead of clipping required content at small sizes. Record inspected image names and any limits.
- [x] **Step 5 — Commit.** Run `git add companion/Sources/CodexProjectRouter/ControlsView.swift companion/Tests/CompanionAppTests/CompanionRedesignTests.swift companion/Tests/CompanionAppTests/CompanionWindowTests.swift`, then `git commit -m "fix: anchor companion project browsing content at the top"`. Expected: only this task's layout and regression changes committed.

### Task 4: Document, verify, review and deliver the local increment [size: M | risk: none | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-10; integrated AC-01 through AC-09 evidence.

**Files:** Modify only directly affected passages in `README.md`, `companion/README.md`, `docs/operating-guide.md`, and this artifact pair's lifecycle/evidence fields; create `docs/validation/companion-welcome-and-window-stability.md`.

**Interfaces:** Consume Tasks 1–3's unchanged production interfaces, committed code/tests, generated native evidence and current build scripts. Produce the rebuilt `dist/Codex Project Router.app`, new validation record and local commits. No new runtime API.

- [x] **Step 1 — Align current documentation.** State API-only support and unsupported mixed subscription/API routing, identify what the setup file stores, retain storage on welcome, distinguish removed welcome Browse from retained resume/ready Projects, and document stable manually resizable window behavior. Correct only directly affected claims (including any claim that welcome still exposes Browse); preserve historical validation and the unrelated deferred focus-validation sentence. In the new validation record, retain the user's report, the single prior geometry observation and actual new reproduction/cause separately. Map AC-01–AC-10 to evidence without claiming full human understanding.
- [x] **Step 2 — Run the required integrated sequence once.** Run `npm run companion:test`, `npm run companion:build`, `npm test`, and `npm run companion:package-test` strictly in that order, without another GUI suite running. Expected: each exits 0; all required package cases execute with zero skips. Record actual counts and any inherited privilege/environment limitation accurately rather than copying historical counts. The package suites' synthetic native Keychains must pass their ownership/default/search-list cleanup checks. Do not enable VoiceOver or run `companion:manual-ui-check`. If a failure leads to another product/test change, repeat the affected checks and rebuild before checks that depend on the bundle.
- [x] **Step 3 — Verify signature and prepare the reviewable result.** Run `codesign --verify --deep --strict "dist/Codex Project Router.app"` and `git diff --check`; expect exit 0. Check new/changed Markdown's local references and metadata; inspect Git status for unexpected files. Record the delivered executable SHA-256, product source tree/commit and bundled-source agreement using the same read-only identity checks as the existing validation record. Launch a fresh retained welcome fixture by the documented copied-bundle/disposable-home/Seatbelt procedure, use the native geometry observer without the manual AX profile, and verify exact child/lock ownership, empty selection and unchanged synthetic provider. No Start, activation, live provider request or Keychain search is part of this welcome smoke check. Exit/reap and identity-check cleanup before the final broad review, or record an explicitly retained owned review instance if it remains needed for presenting the result.
- [x] **Step 4 — Complete the required final review.** Commit the implementation/documentation state, then use personal-workflows:code-review for the selected execution method's immutable whole-branch package and sequential specification/quality gates. Include the approved artifacts, complete diff, UX instructions, reproduction/native evidence and build identity. Address findings according to that workflow without absorbing unrelated Minor items. Re-run affected verification after a fix and review the final changed state as required; do not label an unreviewed change reviewed.
- [x] **Step 5 — Record closeout and stop.** Update this plan's checkboxes and the new validation record with actual commands/results, review dispositions, fixture ownership/cleanup or retained review identity, delivered build identity and evidence limits; preserve Created and update Updated. Commit closeout locally as `docs: record welcome and window stability validation`. Present the working app and how to reopen its clean welcome fixture, separate verification from pending user comprehension, and stop for the user's next visual review. Do not push, merge or start the next screen's specification.

## Criterion traceability

| Criterion | Owning task and decisive evidence |
| --- | --- |
| AC-01 | Task 1 exact eligibility copy/native text; Task 4 current usage docs and fresh welcome result |
| AC-02 | Task 1 adjacent reassurance and preserved primary/panel actions; Task 4 visual inspection |
| AC-03 | Task 1 accepted storage paragraphs and unchanged guards; Task 4 docs |
| AC-04 | Task 1 welcome absence/resume presence; Task 3 read-only search/Back continuity; Task 4 manual-probe source consistency |
| AC-05 | Task 2 production-window RED, boundary measurements, root-cause record; Task 4 separates exact versus equivalent reproduction |
| AC-06 | Task 2 default/user-resized/late inspection/guide/ready/recovery/close-reopen frame comparisons; Task 3 browse round trip; Task 4 copied-bundle smoke |
| AC-07 | Task 3 sparse numeric top placement and dense final-row/keyboard reachability; full native suite preserves guide/recovery and independent sheets |
| AC-08 | Tasks 1 and 3 selection/keyboard/four-appearance images and contrast; Task 4 full native suite; no listening claim |
| AC-09 | Tasks 1–3 zero side-effect counters plus preserved lifecycle tests; Task 4 disposable-state/native-Keychain isolation and cleanup |
| AC-10 | Task 4 new evidence record, updated guides, current signed build/source identity, review and local-only closeout |

## Planning self-review and handoff

Coverage includes all ten criteria and all five Review Focus conditions. Geometry assertions inspect the production delegate's window; snapshots are kept out of preservation sequences. No production fixture API, auth/controller change, worktree or automatic manual-accessibility gate is planned. The causal fix remains conditional on failing evidence, with an explicit escalation boundary instead of an invented diagnosis. Public signatures remain current; the sole reusable addition is a test-only existing-window initializer.

Full execution is selected because Task 2 has shared UI/lifecycle risk and no proven mechanical fix. Lite eligibility is not met. The user selected Native after this plan was separately presented. The personal final-review requirements remain in force. Plan approval authorizes implementation of this increment only.

## Local execution closeout — 2026-12-10

All four tasks reached the approved local endpoint on `refactor/companion-welcome-and-window-stability`. The final native/build/Node/package sequence passed; the inherited foreign-owner privilege skip remains explicit. A specification-stage input block was repaired with historical ledger labels and combined round-trip coverage; the refreshed spec stage passed, then quality reported two Minor test findings and no Important/Critical or supported production defect. Both Minors are deferred under native execution policy. Product source/build identity is unchanged after the review-input test addition and documentation closeout.

See [current validation and dispositions](../../validation/companion-welcome-and-window-stability.md) for exact build/review identities, command counts, rulings, evidence limits and the retained welcome-only fixture. Its ownership/cleanup record remains private outside Git. The same existing checkout/branch is retained; no worktree, push, merge or later increment was started. The next activity is the user's review of the revised welcome, not automatic advancement into setup.
