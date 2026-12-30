# Companion Codex Key Footer Hint Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Enter through personal-workflows:spec-implement and preserve native inline execution. The user's instruction to commit the change themselves overrides every automatic staging/commit step.

**Goal:** Put Step 1's prerequisite hint beside disabled Next, adapt it to constrained space, and reopen the verified isolated app for the user's visual check with all increment changes uncommitted.

**Architecture:** Adjust only AccountSetupView's existing footer composition, using native SwiftUI stacks and ViewThatFits for the right-hand Next group. Reuse one Next-button declaration with its existing action, shortcut, identifier and disabled predicate; keep the hint outside disabled styling. No flow/controller, persistence or authentication policy change.

**Tech Stack:** Existing SwiftUI/AppKit and XCTest, macOS 14 minimum, installed Node 24, current signed companion build. ViewThatFits is a supported system primitive; no dependency or new module.

**Spec:** [Approved footer-hint specification](../specs/2026-12-15-companion-codex-key-footer-hint.md)

**Slug:** `companion-codex-key-footer-hint`

**Status:** APPROVED

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Approval state:** “apply this change to step 1” confirmed the displayed design. The separately presented specification received “approved”. This separately presented implementation plan received the user’s explicit “approved” after the Stage 3 handoff. Native implementation, verification, sequential review and isolated reopening are authorized; all increment changes remain unstaged and uncommitted.

**Provenance:** The linked specification, the user's acceptance of the rest of Step 1 and their decision to commit/push/merge after visual checking; supplied personal workflow instructions, AGENTS.md, docs/ux-principles.md and repository evidence below.

**Execution tier:** lite

**Implementation model role:** light

**Execution method:** Native inline, retaining the user's existing explicit choice. This bounded mechanical layout task meets the recorded lite eligibility fields; inline execution cannot switch the parent model and must not claim a model switch or savings. The normal sequential final specification/quality review still applies.

## Global Constraints

- Keep the exact text **Confirm Codex's key to continue.** in normal readable system colour; no red/error treatment.
- “Once confirmed, remove it and retain the existing enabled Next.” Keep existing readiness, keyboard/default-action, save and recovery guards.
- “Preserve legibility and access to Close and Save and finish later; do not truncate the message or squeeze the button.” Keep the accepted remainder of Step 1 and later steps.
- Preserve the current native stack/macOS 14 support. No new dependency, generic layout framework or speculative wrapper.
- This is a reversible presentation adjustment. Reuse meaningful existing regressions and native visual evidence; do not add tests that mirror spacing/container implementation.
- “Leave this increment's specification, plan and product changes uncommitted for the user's visual check and Git actions; perform no commit, push or merge.” Do not stage files either. This overrides base-skill commit steps and helpers requiring new commits.
- Revalidate the owned disposable fixture and exact running instance; use guarded Quit, never force termination or a normal-home relaunch. HOME alone does not isolate Keychain. No real settings/credentials/provider changes, routing, VoiceOver or reopening of deferred physical Tab/Space checks.

## Review Focus

1. Tight width must not compress the left-hand actions or cut off the hint; inspect normal/minimum native captures (Task 1, Steps 1/4).
2. Disabling Next must not dim or disable the hint; inspect light/dark/increased-contrast text and selection (Step 4).
3. Confirmation and Back/resume must retain the existing hint/Next relationship; run the existing readiness and navigation regressions (Steps 3/4).
4. Adaptive layout must expose one effective Next control and preserve its shortcut/action; inspect AX presentation and retain existing disabled Return/default-choice checks (Steps 3/4).
5. The reopened app must contain the dirty working-tree footer change rather than the prior committed build; bind source-file/build hashes and exact process/home evidence (Steps 4–6).

---

## Evidence, artifact resolution and files

- Specification resolution: `NEW_ONLY`, exact shared Slug and linked path. Plan resolution before creation: `MISSING`, including linked-spec and exact legacy lookup. This plan uses the specification's exact basename/date. No material product question remains; the native interactive-input tool was found in the catalog.
- Baseline: `c53627babe72ef861e243fd000e56ef819a25538` on `refactor/companion-codex-key-step-followup`. Before planning, only this increment's new specification was untracked. All preceding local commits are dependencies to preserve.
- Architecture map `docs/architecture/map.md`: **MISSING** at this HEAD; no map HEAD/freshness metadata exists. Direct checks confirm AccountSetupView, AccountSetupActionTests and package.json paths. The docs inventory found no ADR/decision artifact or accepted ADR constraint. Do not generate a map during planning.
- AccountSetupView.footer currently places `codex-key-next-guidance` above its action HStack. Its condition and Next's disabled state already use `.codexKey` plus `flow.confirmedCodexKey == nil`; only the hint's ready-state branch is relocated.
- Existing AccountSetupActionTests supplies `testCodexNextRequiresConfirmedReferenceForButtonAndDefaultAction`, `testPauseGuidanceIsBesideActionAndPauseClearsPastedValue`, both guide styles, and `testCodexSearchStatesRemainReachableAcrossAppearances` with settled captures at 600×560/800×820 in four appearances. Reuse it without new layout tests. SetupNavigationTests covers pause/resume/context behavior.
- Focused Swift commands below follow the previous approved companion plans. The final serial native → build → Node → package sequence, syntax and diff checks come from package.json and docs/operating-guide.md **Development checks**. Strict codesign/source identity and isolated relaunch follow the completed Step 1 validation and **Repeat first use with disposable state**. Commands here are planned, not results.

| Files | Responsibility |
| --- | --- |
| Modify `companion/Sources/CodexProjectRouter/AccountSetupView.swift` | Relocate/adapt the existing hint with the existing Next control |
| Read/reuse existing app/flow/navigation tests | Verify unchanged behavior and inspect native captures; no new tests for this cosmetic change |
| Create `docs/validation/companion-codex-key-footer-hint.md` | Before/after observations, exact source/build/review identity and explicit limitations |
| This increment's spec/plan | Approval and lifecycle metadata only; remain uncommitted |

### Task 1: Relocate, verify and present the Step 1 footer hint [size: M | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01–AC-05.

**Interfaces:** Consume `AccountSetupFlow.confirmedCodexKey`, `flow.step`, `setup.state`, existing `next()` and the current footer callbacks. Extract `private var nextButton: some View` in AccountSetupView using the current Next declaration unchanged. In the unconfirmed Codex-key branch only, use `ViewThatFits(in: .horizontal)` with a side-by-side HStack and a right-aligned VStack fallback; both reuse nextButton. Preserve `setup-next`, `codex-key-next-guidance`, existing shortcuts and button-only disabling. Other steps use nextButton directly.

- [x] **Step 1 — Establish authorization, baseline and safe native preparation.** Identify both separate artifact approval messages before any product edit; mark this plan APPROVED only then. Recheck `git status --short --branch`/HEAD, preserving all prior changes. After approvals, safely fetch main without force using the established `git fetch origin main:main` only if main is not checked out elsewhere and can fast-forward; do not merge unrelated work. Create `fix/companion-codex-key-footer-hint` from the preserved dependency checkout using `git switch -c fix/companion-codex-key-footer-hint` (inspect/reuse if resuming). Keep spec/plan files untracked and all edits unstaged; make no commit. Revalidate the retained fixture's manifest, app/process identity and cleanup ownership before guarded Quit → Finish later, preserving its draft/home. Require an unlocked native session for GUI checks; continue independent layout work if that prerequisite is unavailable. Run `swift test --package-path companion --filter AccountSetupActionTests`; expect existing behavior checks to pass and obtain the unchanged baseline captures. Record the current full-width hint as before-change visual evidence, not an automated failing test.
- [x] **Step 2 — Apply the minimal footer composition change.** Remove the old standalone hint paragraph. Keep Close/Save and finish later at the left and align the footer row to its bottom so the fallback Next stays on the button baseline. Preserve the left actions' intrinsic widths. In the right-hand group, first offer hint immediately left of Next with an 8-point gap and intrinsic horizontal sizes; if that cannot fit, offer the complete wrapping hint directly above Next with trailing alignment and a 4-point gap. Retain `.font(.callout)`, `.textSelection(.enabled)` and the hint identifier, and use normal system foreground independent of the button's disabled styling. Keep the exact existing condition, handler, shortcut and enabled predicate; do not refactor other setup sections.
- [x] **Step 3 — Verify unchanged behavior.** Run `swift test --package-path companion --filter AccountSetupActionTests` and `swift test --package-path companion --filter SetupNavigationTests` serially. Expected: no failures or required native skips. Existing readiness checks must still reject disabled AX/Return attempts, enable Next only after valid confirmation, remove the hint then, and restore the correct state through Back/resume. Retain the existing single-default shortcut and left-action behavior; do not add spacing or view-structure assertions merely to mirror the edit.

  Existing decisive readiness assertions, reused rather than newly added:

  ```swift
  XCTAssertFalse(next.isAccessibilityEnabled())
  XCTAssertEqual(flow.step, .codexKey)
  ```

- [x] **Step 4 — Inspect native layout and run the final ordered checks.** Directly inspect the before/after settled captures at 800×820 and 600×560, including both guide styles where already covered and all four appearances. Require adjacent readable hint, all footer actions contained, no overlap/truncation, one effective Next, selectable text and correct disappearance after confirmation. Where horizontal layout still fits at minimum width, report that actual result; do not claim the vertical fallback was observed without evidence. Do not change global display/accessibility preferences to force a case. Then run `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, `node --check src/cli.js`, and `git diff --check` in that exact serial order. Expected: exit 0, no new failures/required native skips; qualify inherited privilege skips and existing manual deferrals. Run `codesign --verify --deep --strict "dist/Codex Project Router.app"`; expect exit 0. Record the executable hash and a SHA-256 manifest of actual working-tree Swift/Node sources plus tracked diff and untracked artifact contents: HEAD alone does not identify this uncommitted build. Compare bundled router modules with current source. Create the validation record and check its local links. No commit/staging.
- [x] **Step 5 — Complete the sole sequential final review on frozen working-tree bytes.** Invoke personal-workflows:code-review in integrated mode: specification review first, then quality only after PASS on the unchanged package. Include the approved pair, complete tracked diff against `c53627b`, complete changed-file list and contents of new untracked increment artifacts, current source hashes, observed checks and known limits. Assign unique gate/state IDs and hash the final package out-of-band. Explicitly identify the approved no-commit state; do not create a commit or use an unrelated old commit range to satisfy a helper's nonempty-range requirement. Adapt the execution ledger/package mechanics to the frozen working tree while preserving the base's one-fix-pass policy. Expected: actual sequential results, with any scoped fixes reverified and material scope/plan changes returned through their existing approval gates. No duplicate generic final review or implementation-agent dispatch.
- [x] **Step 6 — Reopen safely and hand off the uncommitted change.** Copy the verified signed bundle outside the checkout and use the documented positively owned disposable HOME/Keychain procedure, preserving the preceding review draft. Bind the new exact process/home/instance lock to the copied hash and unchanged synthetic provider; show unconfirmed Step 1 without Search/confirmation/Save/Start. Prepare only the owned manual search location if needed and record it as operator assistance. Observe the actual updated footer, then leave the app for the user's visual check. Update only this increment's lifecycle/validation evidence, retain private ownership/cleanup receipts, and end any temporary owned display-awake assertion. Finish with `git diff --check` and `git status --short --branch`; expect only the intended footer edit and this increment's uncommitted documents. Report checks/limits and branch, with no commit, push, merge or advance to Step 2.

## Self-review and endpoint

The single task covers AC-01–AC-03 through footer composition/native inspection,
AC-04 through existing behavior checks and the final review, and AC-05 through
identity-bound isolated relaunch and the explicit no-commit handoff. All five
Review Focus conditions have named native or existing regression checks. The
interfaces reuse current action/identifiers/predicates, and command sources,
architecture-map absence and approval state are explicit. No material unresolved
decision or uncovered requirement was found during plan self-review.

**Execution endpoint:** Present the verified/reviewed footer adjustment in the
isolated Step 1 app with its specification, plan and product change uncommitted.
Stop for the user's visual check and their own commit/push/merge. Human acceptance
and the move to Step 2 require the user's subsequent explicit direction.

**Verification checkpoint:** Focused and final ordered checks passed; actual native captures inspected. The post-review retained-app AX/selection and safe reopening checks also passed and are recorded with Step 6. See the validation record for observed results and explicit limits.

**Execution outcome:** All six steps completed under the separately approved plan. Sequential specification and quality reviews passed with no findings. The exact isolated rebuilt app is open on unconfirmed Step 1; one disabled Next, one selectable adjacent hint, public manual scope and unchanged provider/process/home identity were observed. Temporary display-awake assertion ended. Product code and all increment artifacts remain unstaged and uncommitted for the user’s visual check and Git actions. Human acceptance remains pending.
