# Companion Codex Key Details Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans through personal-workflows:spec-implement. Steps use checkbox syntax. Retain the user's native inline execution choice. The explicit uncommitted handoff overrides all automatic staging/commit steps.

**Goal:** Make both Step 1 key-detail disclosures use the manual results' explanation-first/card presentation, verify them and leave the correct isolated app ready for the user's visual check.

**Architecture:** Add one small private rendering function to AccountSetupView and use it in the two existing disclosure contents. It composes the existing explanation and SavedKeyDetails with the established manual card styles; all confirmation controls, state and search behavior remain where they are. Preserve the existing uncommitted footer adjustment.

**Tech Stack:** Existing SwiftUI/AppKit, macOS 14 minimum, XCTest, installed Node 24 and the current signed companion packaging. No new dependency.

**Spec:** [Approved key-details specification](../specs/2026-12-30-companion-codex-key-details.md)

**Slug:** `companion-codex-key-details`

**Status:** APPROVED

**Created:** 2026-12-30

**Updated:** 2026-12-30

**Approval state:** The user confirmed Stage 1 with “confirmed”, then approved the separately presented specification with “approved”. The separately presented Stage 3 plan then received the user’s explicit “approved”. Native implementation, verification, sequential review and isolated reopening are authorized; all current and prior increment changes remain unstaged/uncommitted.

**Provenance:** Linked approved specification, user screenshots/confirmation, supplied AGENTS.md approval/Git rules, [UX principles](../../ux-principles.md) and repository evidence below.

**Execution tier:** lite

**Implementation model role:** light

**Execution method:** Native inline, retaining the user's explicit choice from this continuing review. All routing fields below meet lite eligibility. Inline cannot switch the parent model; report that limitation before implementation. The normal sequential specification/quality final review still applies.

## Global Constraints

- Apply the change to **Key details** and **Confirmed key details** on Step 1 only; the manual result card is the reference. Keep the shared SavedKeyDetails presentation elsewhere unchanged.
- Use the existing explanation verbatim: “Service is the label saved by the app or service. Account identifies the entry within it; it is not necessarily your sign-in account or email.”
- Explanation first: callout, CompanionStyle.secondaryText, selectable. Metadata card second: 10-point inset, full-width leading alignment, native quaternary background and 8-point rounded corner; retain existing caption metadata and multiline selection/wrapping.
- “Keep Confirm this is Codex's key / Confirmed outside the automatic disclosure.” Preserve labels, IDs, default disclosure state, selected key, confirmation ownership/feedback, searches and Next prerequisites, including the prior footer change.
- This reversible cosmetic change needs native visual evidence and existing meaningful regressions. Add no test that mirrors SwiftUI structure/spacing; a capture-only extension of the existing fixture may expose the otherwise uncovered retained-details state.
- “Leave this increment and the existing footer work unstaged and uncommitted, with no push/merge or advance to Step 2.” Preserve prior approvals/artifacts and existing local commits; no worktree or cleanup of unrelated work.
- Use positively owned disposable HOME/Keychain state. Revalidate process/build ownership; guarded Quit/Finish later only. No real settings/credential/provider change, routing activation, live-provider check or VoiceOver. Existing physical Tab/Space deferral remains.

## Review Focus

1. A long path with spaces/non-ASCII names must wrap inside the card while its explanation and confirmation remain reachable (Task 1, Steps 3–4).
2. Retained confirmed details after manual results disappear must match automatic details and keep exactly one current confirmation (Steps 3–4).
3. Collapsing details must keep confirmation available, preserve selection and avoid queries; Next must retain its guard (Step 3).
4. Light/dark/increased-contrast appearances and both guide sizes must retain readable/selectable explanation and metadata (Steps 3–4).
5. The dirty-tree rebuilt app must contain both this change and the earlier footer edit, while later screens/manual results remain unchanged (Steps 1, 4–5).

---

## Repository evidence and files

Specification resolution is `NEW_ONLY`, exact shared Slug and explicit linked path. Plan lookup before creation is `MISSING`, including exact legacy locations. Pair uses the same original creation-date basename. The native interactive-input tool is in the catalog; no material product decision remains unresolved.

Baseline HEAD: `c53627babe72ef861e243fd000e56ef819a25538`, current branch `fix/companion-codex-key-footer-hint`. AccountSetupView already contains the uncommitted approved footer adjustment; its pre-details-change SHA-256 is `e986ba24ee3fef01f019e92ecd13f6989a20eccb7ca4c6208fc59152a6d5add9`. Preserve it and its three untracked documents. The approved key-details spec is also untracked. No architecture map exists at `docs/architecture/map.md` at this HEAD; therefore no map HEAD/freshness metadata exists. Direct source/test/package paths were checked; the docs inventory has no ADR/decision artifact or accepted ADR constraint. Do not generate a map.

AccountSetupView currently repeats metadata-then-explanation inside its two Step 1 disclosures. SavedKeyPickerView already defines the explanation and card treatment. Existing AccountSetupActionTests covers optional automatic details without queries, retained manual confirmation/details, Next/default action, both presentation styles and a settled 600×560/800×820 four-appearance capture matrix. That matrix does not currently capture the retained-details disclosure.

| Files | Responsibility |
| --- | --- |
| Modify `companion/Sources/CodexProjectRouter/AccountSetupView.swift` | One reused Step 1 details composition; preserve footer and all controls/state |
| Read `companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift` | Reuse explanation, SavedKeyDetails and visual reference; no edits |
| Reuse `companion/Tests/CompanionAppTests/AccountSetupActionTests.swift` | Existing regressions; capture-only addition for retained details in its existing matrix |
| Create `docs/validation/companion-codex-key-details.md` | Observed checks, captures, review/build identity, safeguards and limits |
| Current spec/plan | Approval/progress metadata; remain uncommitted |

Commands below come from package.json and [Operating guide — Development checks](../../operating-guide.md#development-checks), with the focused Swift test form established by the prior approved companion plans. Native observation, strict signing and source/bundle comparison follow [the disposable procedure](../../operating-guide.md#repeat-first-use-with-disposable-state) and [footer validation](../../validation/companion-codex-key-footer-hint.md). Commands are planned, not results.

### Task 1: Match and verify the Step 1 key-details presentation [size: M | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-04, AC-05.

**Interfaces:** Consume SavedKeyPickerView.savedItemExplanation and SavedKeyDetails(reference: CredentialReference). Produce `private func codexKeyDetails(_ reference: CredentialReference) -> some View` in AccountSetupView, called only inside the existing `codex-key-details` and `codex-confirmed-key-details` disclosures. No new flow/controller/persistence/search interface.

- [x] **Step 1 — Preserve authorization, the dirty baseline and active review.** Identify the separate spec and plan approval messages before any product edit; mark this plan APPROVED then. Recheck `git status --short --branch`, HEAD and the pre-details AccountSetupView hash. Save the complete initial diff, untracked artifact contents and source hashes in this plan's private execution evidence. Confirm main is not checked out elsewhere, safely fast-forward-fetch with `git fetch origin main:main` without force, then `git switch -c fix/companion-codex-key-details` from the preserved dependency checkout (inspect/reuse if resuming). Expected: prior commits, unstaged footer work and documents retained, no index/commit changes. Revalidate the current fixture's own manifest/executable/home/Keychain/helper/dependencies rather than old PIDs. Preserve the live review through guarded Quit → Finish later and verify its normal exit receipt; preserve its home/draft. Keep the supplied screenshots and pre-edit source as baseline presentation evidence. No redundant baseline suite or invented failing cosmetic test.
- [x] **Step 2 — Compose the existing explanation and metadata card.** Implement the private function above as one leading VStack with spacing 10: the exact shared explanation in callout secondary selectable text, then existing SavedKeyDetails padded 10, full-width leading frame and quaternary RoundedRectangle background of radius 8. Use the existing native disclosure-content top inset of 8 for a clear gap below its label. Replace only the two disclosure contents with this function. Keep their labels, binding/IDs and all confirmation controls/feedback outside their existing disclosure boundaries. Expected: one explanation above one metadata card in each variant; SavedKeyPickerView and all other SavedKeyDetails uses unchanged; footer baseline preserved.
- [x] **Step 3 — Reuse behavior checks and expose both native detail variants.** In the existing four-appearance/two-size capture matrix, add only the missing retained-details capture: after manual confirmation, collapse the manual alternative, open `codex-confirmed-key-details`, capture the settled state, then close it/reopen the manual alternative to restore the existing subsequent sequence. Reuse the fixture's fresh-geometry/settled-frame mechanics; add no spacing/view-tree assertions or new test case. Run `swift test --package-path companion --filter AccountSetupActionTests`. Expected: exit 0, no failures or required native skips; `testAutomaticDetailsAreOptionalAndConfirmationFollowsItsAction`, `testManualConfirmationHasOneVisibleOwnerAcrossResultChanges`, `testCodexNextRequiresConfirmedReferenceForButtonAndDefaultAction`, both-style checks and the extended native capture case pass. Inspect automatic and retained-details captures at both sizes/all four appearances: exact explanation first, matching card, wrapping, full scroll access and visible confirmation; no old trailing explanation. Report anything not actually observed.
- [x] **Step 4 — Run the ordered final checks and bind the isolated build.** Run serially: `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, `node --check src/cli.js`, `git diff --check`. Expected: each exit 0, no new failures/required native skips; distinguish inherited privilege skips and intentional Security deprecation diagnostics. Then `codesign --verify --deep --strict "dist/Codex Project Router.app"`; expect exit 0. Record the executable hash, actual Swift/Node source-file SHA manifest and bundled-source comparison; HEAD alone cannot identify this dirty build. Reopen a copied signed bundle using the documented owned synthetic fixture/HOME/Seatbelt/native-observer procedure, preserving prior homes/drafts. Verify exact live executable/hash, synthetic lock and unchanged provider before UI. Perform only owned metadata lookup to display the automatic candidate and expanded **Key details**; verify readable/selectable explanation and metadata, wrapping and one visible confirmation action. Prepare the exact owned manual scope if needed, collapse the manual alternative and leave this review instance unconfirmed, without final Save/Start. Record operator assistance explicitly. Create validation evidence and complete local-link/whitespace checks. Expected: matching layout and correct isolated instance; no real/provider change or usability-success inference.
- [x] **Step 5 — Complete one sequential final gate and hand off.** Freeze one integrated review package with unique gate/state IDs and out-of-band SHA-256. Include the complete working-tree diff against `c53627b`, full changed-file list/contents including untracked artifacts, source/build/test/native evidence and the scoped details-only diff against Step 1's saved dirty baseline. Include the prior approved footer spec/plan and its existing review evidence to distinguish that authorized dependency from new scope. Invoke personal-workflows:code-review once: spec review, then quality only after matching PASS on the unchanged package. Preserve native execution's one-fix-pass policy; do not create commits to satisfy range helpers or dispatch another generic final reviewer. Expected: actual sequential judgments, findings handled under that policy, no missing inputs or fabricated pass. Afterward recheck product/source/copied-app/process/home identity; update lifecycle/validation evidence only, retain private receipts and end any temporary owned awake assertion. Run `git diff --check` and `git status --short --branch`; expect only intended current/prior uncommitted work and an unchanged index. Report result, actual evidence and limits, then stop for visual checking with no commit/push/merge/Step 2.

## Self-review and execution endpoint

The single task covers AC-01–AC-02 through the private composition and native comparisons; AC-03 through unchanged controls plus existing behavior checks; AC-04 through both disclosure variants in the reused native matrix and live selection inspection; AC-05 through identity-bound safe reopening, required checks and the sequential gate. Each Review Focus condition has an explicit existing regression, capture or live check. No shared task interface or material ambiguity remains. No new layout framework or implementation-mirroring test is planned.

**Execution endpoint:** The verified/reviewed isolated Step 1 shows expanded automatic Key details for the user's visual check, with explanation first, matching metadata card and visible unconfirmed action. Preserve all current work unstaged/uncommitted; stop before user Git actions, Step 2 or another increment.

## Completion checkpoint

2026-12-30: All five steps completed. Focused action suite, repeated full ordered sequence, strict source/build/signature checks, native appearance matrix and isolated packaged inspection passed. One sequential specification/quality gate passed with no findings or fix pass. The first run’s native dialog failures and unchanged passing retries remain recorded. Product/tests remain unchanged since verification. Only lifecycle evidence was finalized after the immutable gate. The exact isolated app is open on expanded automatic Key details, unconfirmed; all current/prior work remains unstaged/uncommitted. See [validation](../../validation/companion-codex-key-details.md) for identities, evidence and review limits. Human visual acceptance is next; execution stops here.
