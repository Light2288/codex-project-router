# Companion Feedback Text Selection Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans through personal-workflows:spec-implement. Steps use checkbox (`- [ ]`) syntax. Retain the user's native inline execution choice. The explicit unstaged/uncommitted handoff overrides automatic staging and commit steps.

**Goal:** Stop automatic selection of new feedback while preserving manual copying, native focus and accessibility, then reopen isolated Step 1 for visual checking.

**Architecture:** Correct the existing SetupFeedbackText native focus operation in SavedKeyPickerView without changing its public interface or consumers. Establish an empty native text selection when new feedback receives focus, preserve deliberate selection during ordinary updates, and retain the existing revision/lifetime guards, callbacks and announcement path. Reuse the native host and clipboard helpers for behavioral tests.

**Tech Stack:** Existing SwiftUI/AppKit, XCTest, macOS 14 minimum, Swift 5 language mode with Swift tools 6, installed Node 24 and current signed packaging. No new dependency.

**Spec:** [Approved feedback-selection specification](../specs/2026-12-30-companion-feedback-text-selection.md)

**Slug:** `companion-feedback-text-selection`

**Status:** APPROVED

**Created:** 2026-12-30

**Updated:** 2026-12-30

**Approval state:** The user separately confirmed scope/design, then approved the separately presented specification with “approved”. The separately presented plan received the user’s explicit “plan approved”. Implementation, verification, sequential review and isolated reopening are authorized, with all work remaining unstaged/uncommitted.

**Provenance:** Linked approved specification, supplied personal AGENTS.md approval/Git rules, [project instructions](../../../AGENTS.md), [UX principles](../../ux-principles.md), source/tests and repository commands cited below.

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Native inline, retaining the user's explicit execution choice from this continuing review. Inline cannot switch the parent model; report that limitation before implementation. The full tier is conservative: native field-editor selection after focus needs actual behavioral proof, and shared recovery feedback must retain focus. The existing two-stage final review still applies.

## Global Constraints

- “New feedback must appear with no nonempty text selection created by the app.” Apply to mouse and keyboard feedback without adding input-method tracking.
- Retain native keyboard focus, focus callbacks, accessibility identifiers/announcement behavior and consumer scrolling. Messages remain read-only, manually selectable and copyable.
- “An ordinary redraw with unchanged feedback/revision must not clear the user's deliberate selection, steal focus again or repeat the announcement.” A genuine new event may replace an old selection without selecting the new message.
- Apply consistently to all existing SetupFeedbackText consumers; preserve wording, controls, confirmation ownership, Next/search/save/Quit/recovery behavior and the existing footer/key-details work.
- Preserve deferred callback guards. No global event interception, new notification/focus architecture, persistence change, broader redesign or third-party dependency.
- Use positively owned disposable app/HOME/Keychain state and guarded Quit only. Preserve prior homes/drafts, real settings/credentials and unrelated processes. No routing activation or live provider.
- Preserve existing physical Tab/Space deferral; normal automated native focus/keyboard/selection checks still apply. VoiceOver listening is unrequested and must not be enabled or required automatically.
- Leave all current and prior work unstaged/uncommitted. No push, merge, worktree, Step 2 or subsequent increment.

## Review Focus

1. Native first-responder acquisition may itself select text; assert the settled real field editor's empty range together with retained focus (Task 1, Steps 2–4).
2. A redraw or style refresh while the user selects part of a long Unicode message must preserve the exact selection and copied bytes (Steps 2–4).
3. Repeating an action with identical feedback is a new event; it must focus once with empty selection, while unchanged polling must not take focus back (Steps 2–4).
4. Shared Quit/recovery guidance must retain keyboard focus and blocker actions without selecting the entire instruction or authorizing Quit (Steps 2–4).
5. Async lookup/navigation or removed feedback must not let obsolete work steal focus; preserve guards and reuse held-result/context regressions (Steps 3–5).

---

## Repository evidence, boundaries and files

Specification lookup is `NEW_ONLY` at the linked path. Plan lookup is `MISSING`, including its exact legacy path. The new plan reuses the specification's original-date basename and exact Slug. Native interactive input is present in the catalog; there is no unresolved product decision before planning.

Planning HEAD is `c53627babe72ef861e243fd000e56ef819a25538` on `fix/companion-codex-key-details`. Existing dirty work consists of the approved footer/details changes and their documents, plus this specification. Baseline SHA-256 values to preserve:

- AccountSetupView.swift: `efd68ec6509f3f09750a484cdd19e99a54a7b2cdf5d46e7165b851d9f1cbd94e`.
- AccountSetupActionTests.swift: `090824cd43151fc0ce7a71d79b255ab8a39b4b5c853fdda750659240a63fe539` (new tests may extend it while retaining the existing delta).
- SavedKeyPickerView.swift: `7dd45f041cdc586f047bb0538a5e12e708518238a9c0f6a1138b578ed5ed2023` before this increment.

No architecture map exists at `docs/architecture/map.md`; consequently there is no map HEAD/freshness assertion. Key paths below were inspected directly at the stated HEAD plus dirty tree. The docs inventory contains no ADR/decision artifact or accepted ADR constraint. Do not generate a map during this increment.

The current SetupFeedbackText uses a wrapping NSTextField with `isSelectable = true`, guards feedback revisions and detached views, then calls `makeFirstResponder`, `selectText(nil)`, the focus callback and `NSAccessibility.post(...announcementRequested...)`. Its update already avoids rewriting identical text. Keep the existing announcement call and its guard path intact; do not add a production notification abstraction merely to spy on it. Review the preserved path and native accessibility content/focus explicitly; no runtime VoiceOver listening success is implied.

The existing NativeProjectHost is in ProjectListLayoutTests.swift and supplies native windows, AX lookup, press, settle and snapshots. NativeTextSelection.swift supplies manual selection, native copy and restoring NativeClipboard. AccountSetupActionTests.assertFeedbackFocused checks the native responder; QuitGuidanceTests.testChangingBlockerRefocusesOnceWithoutRepeatingQuit exercises the real guidance consumer, exact focus and unchanged-polling behavior. Reuse these mechanisms without changing their activation/session guards or hiding failures.

| Files | Responsibility |
| --- | --- |
| Modify `companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift` | SetupFeedbackText selection during its existing guarded focus operation only |
| Create `companion/Tests/CompanionAppTests/FeedbackTextSelectionTests.swift` | Focused native component behavior; private test state/fixture as needed |
| Modify `companion/Tests/CompanionAppTests/AccountSetupActionTests.swift` | Assert no automatic selection alongside existing focus for lookup, manual results/errors and confirmation; preserve prior capture change |
| Modify `companion/Tests/CompanionAppTests/QuitGuidanceTests.swift` | Extend the existing real guidance focus/polling case with the selection check |
| Read existing NativeProjectHost / NativeTextSelection helpers | Reuse them; no new shared helper API or production seam is planned |
| Create `docs/validation/companion-feedback-text-selection.md` | Actual red/green, full checks, native evidence, review/build/fixture identity and limitations |
| Current spec/plan | Approval and completion lifecycle metadata only |

Command sources: [package.json](../../../package.json) and [Development checks](../../operating-guide.md#development-checks) define the serial final sequence; the approved [key-details plan](2026-12-30-companion-codex-key-details.md) establishes `swift test --package-path companion --filter <test class>`, strict signing and source/bundle verification. The [disposable procedure](../../operating-guide.md#repeat-first-use-with-disposable-state) and [key-details validation](../../validation/companion-codex-key-details.md) govern retained native reopening. Commands below are planned, not current results.

### Task 1: Correct and verify shared native feedback selection [size: M | risk: other | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: borderline]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-04, AC-05, AC-06, AC-07.

**Risk:** Native focus/selection and accessibility correctness is the material review domain. This is a presentation change, with no new recovery decision, credential, persistence or concurrency policy. Existing async/lifetime safeguards must remain intact.

**Interfaces:** Consume the unchanged `SetupFeedbackText(message:identifier:revision:emphasized:onFocus:)` and its existing `makeNSView(context:) -> NSTextField` / `updateNSView(_:context:)` methods. Preserve their signatures and coordinator state. Produce the specified empty native selection after a valid focus event; no new product interface. Test-local fixtures may hold message, revision and emphasis state plus a focus-callback count. Reuse `NativeProjectHost`, `NativeClipboard`, `host.selectText(_:range:in:)` and `host.copySelection(in:)` with cleanup/restoration.

- [x] **Step 1 — Preserve approval, dirty work and the live review.** Before product edits, identify the separate specification and plan approvals, mark this plan APPROVED and save the initial complete diff, all untracked artifact contents and source hashes in this increment's private execution evidence. Recheck HEAD/status/empty index. Confirm main is not checked out elsewhere; safely fast-forward-fetch with `git fetch origin main:main`, without force, then create `fix/companion-feedback-text-selection` from the preserved current dependency checkout with `git switch -c fix/companion-feedback-text-selection` (inspect/reuse an existing matching branch on resumption). Preserve all local commits and dirty work; no checkout of main, discard, stash or worktree. Revalidate current fixture/process/executable/HOME/Keychain/helper/dependencies from fresh manifests, not historical PIDs. Use actual guarded Quit → Finish later if needed and collect normal exit, preserving the current draft/home. Expected: unchanged prior work, empty index, exact owned review retained safely. Do not signal the companion or clean fixture data to bypass a guard.

- [x] **Step 2 — Add native regression assertions before the fix.** Create FeedbackTextSelectionTests using the existing native host and clipboard restoration. Keep fixtures test-local. The following test names/assertions define the required behavior; implement them against real NSTextField/NSTextView instances, not a mocked selection property:

  | Test | Assertions |
  | --- | --- |
  | `testInitialFeedbackDoesNotTakeFocusOrSelectText` | Render revision 0 alongside an explicitly focused ordinary field; the initial feedback does not take focus or create selected text. |
  | `testNewFeedbackRetainsNativeFocusWithoutSelectingText` | Deliver a positive revision; the actual feedback field editor owns focus, its selected range has length 0, callback count is 1, and read-only/selectable flags plus native identifier/content are retained. Cover ordinary and emphasized feedback. |
  | `testManualUnicodeSelectionAndCopySurviveOrdinaryRedraw` | After a focus event, deliberately select the `🧭` substring of `café 🧭\nstatus — ready` (UTF-16 range location 5, length 2); native Copy equals `🧭`. Change emphasis with the same text/revision; the exact selection and copied value persist and callback count does not increase. Then deliberate select-all/copy returns the full message. |
  | `testRepeatedAndReplacementFeedbackFocusOnceWithoutSelection` | After deliberate selection/focus elsewhere, issue a new revision with identical text and then a replacement message. Each valid event focuses once with an empty range; an ordinary update after moving focus elsewhere does not take focus back. Callback count changes only for genuine new events. |

  Extend the existing test helper to `assertFeedbackFocused(_ id: String, host: NativeProjectHost, selectionShouldBeEmpty: Bool = false) throws`. Pass `true` **only at freshly delivered feedback assertions**; keep its ordinary editable-field validation use unchanged. Add this check immediately after automatic lookup, manual result/error delivery and automatic/manual confirmation, before deliberate copying. Extend the existing QuitGuidanceTests changed-blocker case immediately after its current editor/focus assertions: the editor's selected range length is 0, with existing unchanged-polling, Quit and backend-control assertions preserved. Reuse the native matrix for captures rather than inventing layout tests.

  Representative native assertion after a freshly delivered message:

  ```swift
  let editor = try XCTUnwrap(field.currentEditor() as? NSTextView)
  XCTAssertTrue(host.window.firstResponder === editor)
  XCTAssertEqual(editor.selectedRange().length, 0)
  XCTAssertTrue(field.isSelectable)
  XCTAssertFalse(field.isEditable)
  ```

- [x] **Step 3 — Observe the intended failing behavior.** Run `swift test --package-path companion --filter FeedbackTextSelectionTests`. Expected before the fix: a new-feedback empty-selection assertion fails because the current code selects the whole message; focus/selectability assertions otherwise establish the native preconditions. Retain the exact failure, command and exit status. A compilation error, missing native editor/window, locked-session skip or unrelated dialog issue is not the intended red. Investigate such an issue without weakening assertions. Do not run an unnecessary unchanged full baseline suite.

- [x] **Step 4 — Correct selection inside the existing focus operation.** In SetupFeedbackText.updateNSView, replace the automatic select-all behavior with an empty native text selection after successful first-responder acquisition, using a zero-length field-editor range such as `NSRange(location: 0, length: 0)`. Native focus can itself affect selection; verify the field editor rather than assume removal of one call is enough. Preserve selectable/read-only behavior, identical-text handling, focus callback timing/ownership, revision comparison, weak references, window/message guards and the existing accessibility announcement call. Do not clear selection on ordinary updates, wrap the component in a special Step 1 variant or add a production test-only notification seam. Explain any non-obvious AppKit tradeoff briefly in a comment. Run `swift test --package-path companion --filter FeedbackTextSelectionTests` again. Expected: exit 0, all new assertions pass, no required native skip. If retaining focus and empty selection needs a material design change, stop for the applicable approval rather than silently changing focus policy.

- [x] **Step 5 — Run affected behavior and the ordered final sequence.** The full native command below includes the extended AccountSetupActionTests and QuitGuidanceTests; do not replace it with a synthetic source check. Retain exact commands, exit codes and decisive lines. Run serially: `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, `node --check src/cli.js`, `git diff --check`. Expected: all exit 0, no new failures or required native skips; distinguish inherited privilege skips and intentional file-backed Security SDK deprecations. In the full native results, inspect the automatic/manual lookup/confirmation and minimum-size error cases, the real changed-blocker guidance case, native copy tests, and held-lookup/role/context/navigation cancellation cases. Inspect their native evidence for feedback visibility, no highlight on delivery and preserved focus. Review that the unchanged announcement and deferred-focus guard path still applies to all consumers; do not claim actual listening. Then run `codesign --verify --deep --strict "dist/Codex Project Router.app"`; expected exit 0. Record the actual dirty source-file SHA manifest, executable SHA and byte agreement for all bundled router modules. Head SHA alone is insufficient.

- [x] **Step 6 — Reopen and observe isolated Step 1.** Use the documented owned copied-bundle/dual-HOME/Seatbelt/native-observer procedure, preserving prior homes/drafts and the owned Keychain helper. Verify exact process/executable/signature, source hashes, disposable instance.lock and absence of real lock, unchanged provider and intended empty initial selection before interaction. Through the native chooser, prepare the exact owned manual Keychain scope; only query public synthetic metadata. Exercise automatic lookup and confirmation to show no automatic text highlight, and deliberately select/copy a message to demonstrate retained behavior while restoring the user's clipboard. Clear only the operator's final test selection deliberately, then leave expanded automatic Key details on Step 1 without final Save/Start. Confirmation may be exercised for this check; do not click Next. Record each operator action as assistance, not user success. Write validation evidence separating observed native selection/focus/metadata, automated regressions and unobserved physical/VoiceOver/provider checks. Expected: correct rebuilt isolated app and the desired behavior available for the user's visual check.

- [x] **Step 7 — Complete the single sequential final gate and uncommitted handoff.** Freeze one integrated package containing the approved pair, complete dirty-tree diff against `c53627b`, changed-file list and contents including untracked documents, red/green and final-check logs, source/build/native/isolation evidence, and the feedback-only delta against Step 1's saved dirty baseline. Include prior approved footer/details artifacts and their completed review evidence as preserved dependencies. Invoke personal-workflows:code-review once as the sole final seat: unique gate/state IDs and out-of-band package SHA; specification reviewer first, quality reviewer only after a fresh identity-matching PASS on the unchanged package. Retain the native workflow's one Critical/Important fix-pass limit; no duplicate generic reviewer, artificial commit or review-range workaround. Record findings, all Declined-to-judge limits/rulings and any deferred minors. After the gate, recheck source/build/process/provider/owned-state identity; finalize lifecycle evidence only, archive receipts, end any temporarily owned awake assertion and retain the exact app/helper supervisors. Run `git diff --check`, `git diff --cached --name-only` and `git status --short --branch`. Expected: whitespace clean, empty index, unchanged baseline HEAD and only intended prior/current work. Report result, actual evidence and limits, then stop with no commit/push/merge/Step 2.

## Self-review and execution endpoint

One task is sufficient: tests, the small shared-component correction, required consumer regressions, packaging and safe reopening form one verifiable outcome. AC-01–AC-04 are covered by Steps 2–5; AC-05 by the minimal production boundary, existing consumer/guard checks and preserved baseline; AC-06 by observed red/green and the full serial sequence; AC-07 by Steps 1 and 6–7. Every Review Focus condition has an explicit native test or existing affected regression. No new cross-task interface, unresolved product decision, architecture regeneration or wider delivery increment is required. This plan has been checked against the approved specification; no coverage gap is deferred.

**Execution endpoint:** The verified, reviewed, correctly rebuilt isolated app remains on Step 1 for the user's visual check of feedback without automatic selection. Manual selection/copying, keyboard focus and the existing accessibility announcement path are preserved. All work remains unstaged/uncommitted; stop before Git integration, Step 2 or another increment.

## Completion checkpoint

2026-12-30: All seven steps completed. Intended native red, corrected focused green, full ordered checks, signing/source/resource identity, 72 native captures and actual isolated-app focus/selection/copy inspection are recorded in [validation](../../validation/companion-feedback-text-selection.md). The first focus-only attempt failed and remains disclosed. The sequential spec/quality gate passed; one Minor test-only clipboard-concurrency risk is deferred under the gate policy, with no Critical/Important fix pass used. Post-gate identity checks matched and the owned awake assertion ended. Product/tests/package remain unchanged; only lifecycle evidence was finalized. Isolated Step1 is open, all work unstaged/uncommitted; human visual acceptance of this final fix is next. No Git integration, Step2 or further increment.
