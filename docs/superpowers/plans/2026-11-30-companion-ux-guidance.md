# Companion UX Guidance Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `personal-workflows:spec-implement`, applying `superpowers:executing-plans` for Native execution or `superpowers:subagent-driven-development` if the user selects separate helpers. Steps use checkbox (`- [ ]`) syntax for tracking. This plan requires separate explicit approval before implementation.

**Goal:** Make the agreed companion UX standard, review context and provisional release direction discoverable to future repository chats.

**Architecture:** A concise root `AGENTS.md` requires reading `docs/ux-principles.md` for relevant companion work. The supporting document contains the complete standard, review checklist, current observations and remaining release direction, linking to existing behavior/evidence and Apple guidance. No application behavior changes.

**Tech Stack:** Markdown and existing Git tooling; existing SwiftUI/AppKit documentation as context. No dependencies, application builds or new test infrastructure.

**Spec:** [Approved companion UX guidance specification](../specs/2026-11-30-companion-ux-guidance.md)

**Slug:** `companion-ux-guidance`

**Status:** APPROVED

**Created:** 2026-11-30

**Updated:** 2026-11-30

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Native. The user approved this separately presented plan and its recommended Native execution. The required final sequential specification/quality review remains independent.

**Provenance:** The scope/design proposal was confirmed by “the scope is ok”. The saved DRAFT specification was then presented separately; the user's following “approved” approved that specification only. This separate Stage 3 plan was subsequently saved and presented with Native execution recommended. The user's next “approved” explicitly approved this plan and the recommended execution, authorizing Stage 4 for this documentation increment. No authorization is inferred from earlier approvals for guided account setup.

## Global Constraints

- Deliver only root `AGENTS.md`, `docs/ux-principles.md`, and lifecycle/evidence updates to this increment's specification and plan.
- Preserve inherited personal instructions, separate approval/Git stages, existing approved artifacts, application safeguards and delivery boundaries.
- Introduce no app copy/layout change, startup fix, connection-management implementation, dependency, artwork change, runtime/user-setting change, packaging work, push or merge.
- Use native SwiftUI/AppKit and Apple's applicable macOS design guidance as the documented direction; select no third-party UI library, final vocabulary, screen layout or fixed palette.
- Keep later UX, maintenance, human validation and packaging work provisional. A roadmap item does not authorize implementation.
- Do not include real keys, private endpoints, operational Keychain references or user configuration.
- Preserve the existing checkout and commits; do not create a worktree. Keep artifacts uncommitted until the approved implementation branch exists.

## Review Focus

1. **A new repository chat:** Root instructions clearly require the supporting document; no claim implies that unrelated chats automatically inherit it. Verify through an explicit instruction-discovery reading in Task 1.
2. **An unfamiliar term:** “AI account” and similar labels are recorded as unresolved concepts, not approved simpler terminology. Check their treatment against specification sections 4–5 in Task 1.
3. **A pending observation:** Welcome/startup recommendations cannot be mistaken for implemented fixes or approved designs. Check each observation's evidence and status in Task 1.
4. **A release claim:** Connection maintenance, live walkthrough and installation prerequisites remain visible; prior synthetic/ready-to-start evidence is not presented as completed live validation. Check each release item in Task 1.
5. **An existing workflow or newer file:** New guidance preserves inherited approvals and existing content; it must not silently expand scope or overwrite a deliverable created since planning. Inspect the allowed paths before writing in Task 1.

---

## Repository evidence and artifact resolution

- Specification: NEW_ONLY at `docs/superpowers/specs/2026-11-30-companion-ux-guidance.md`, explicitly approved in the immediately preceding user message. Plan: MISSING before creation; no exact legacy counterpart or conflicting pair found. The shared slug, basename and Spec reference agree.
- Inspected HEAD: `d5d54841f4bc400d93414d8a2bad3dba2960cea3` on `feat/companion-guided-account-setup`. Before planning, only this increment's untracked specification was present; no unrelated working changes were observed.
- Local `main` and last-fetched `origin/main` both resolve to `68d4b93c999e935b92f760141e9971e5b6af4d97`. The guided-setup branch contains later reviewed work; its integration is not assumed.
- `AGENTS.md` and `docs/ux-principles.md` are absent. No ancestor repository instruction file was found during specification discovery; the user-supplied personal instructions remain applicable.
- Architecture map: `docs/architecture/map.md` is absent, so it has no recorded HEAD or freshness assertion. No architecture/ADR files were found by the bounded repository filename search. No map regeneration or architecture decision is needed for these two documents.
- Key paths checked at the inspected HEAD: `ControlsView.swift`, `SetupNavigation.swift`, `companion/README.md`, `docs/operating-guide.md`, and the guided-setup specification/validation record. They support the existing welcome actions, startup state, supported account tasks and distribution limits.
- `package.json` declares Node/native/build/package checks but no documentation linter or link checker. Use the manual content/link checks required by specification AC-01–06; do not add prose-mirroring tests. `git diff --check` is an existing verification command in `README.md` under Development checks and the selectable-text implementation plan's final verification step.
- Execution tier is full because drafting and evaluating instruction semantics is not mechanical; this does not imply product-code risk or a large implementation.

## File responsibilities

| File | Responsibility |
| --- | --- |
| `AGENTS.md` — create | Concise repository instruction entry point and mandatory link to supporting UX guidance. |
| `docs/ux-principles.md` — create | Full principles, Apple references, review checklist, evidence/status-labelled current observations, and provisional release direction. |
| This specification/plan pair — lifecycle/evidence only | Record explicit approvals, progress, verification and final review identity without changing approved requirements. |

## Git preparation after plan approval

1. Record both approval messages and resolve this exact approved artifact pair. Preserve any new user changes. If a material conflict appears, report it without resetting or discarding work.
2. Record the existing reviewed guided-setup tip as the predecessor. Safely update `main` from the remote using a fast-forward-only operation after approvals; if that is unavailable or would discard/diverge local work, preserve the state and report the issue.
3. Create `docs/companion-ux-guidance` in the existing checkout, stacked on the preserved guided-setup tip. This deliberately retains the current source/evidence context instead of dropping unmerged work. If that branch already exists, inspect it rather than resetting it. No predecessor push or merge is authorized or required here.
4. Record the exact branch base for this increment's diff and final review. The predecessor's already-reviewed changes are context, not a second review target. If later remote integration makes this strategy invalid, resolve the material plan change before proceeding.
5. After recording plan approval in lifecycle metadata, commit only this increment's specification/plan with `docs: record companion UX guidance specification and plan`.

These are preparation steps within Task 1, not new approval gates or independently delegated tasks.

### Task 1: Persist and verify the project UX standard [size: S | risk: none | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-04, AC-05, AC-06, AC-07, AC-08.

**Files:**

- Create: `AGENTS.md`.
- Create: `docs/ux-principles.md`.
- Modify lifecycle/evidence only: `docs/superpowers/specs/2026-11-30-companion-ux-guidance.md` and this plan.
- Read-only evidence: `companion/Sources/CodexProjectRouter/ControlsView.swift`, `companion/Sources/CodexProjectRouter/SetupNavigation.swift`, `companion/README.md`, `docs/operating-guide.md`, `docs/superpowers/specs/2026-11-25-companion-guided-account-setup.md`, and `docs/validation/companion-guided-account-setup.md`.

**Interfaces:**

- Consumes the approved specification's thirteen principles, five current-observation groups, four release-direction items and AC-01–08.
- Produces a root relative link `[Companion UX principles](docs/ux-principles.md)` with an explicit instruction to read it for relevant companion evaluation, specification, implementation and review work.
- Produces supporting headings `UX principles`, `Review checklist`, `Current observations`, `Remaining release direction`, and `References`. No downstream code or API depends on these documents.

- [x] **Step 1: Establish the preconditions and missing deliverable.** Re-read both approved artifacts, confirm the approval evidence, inspect the two target paths and check applicable inherited guidance. Expect absent deliverables at the planned baseline; if new files exist, preserve and reconcile their content. Confirm the missing-guidance problem by checking that root instructions cannot yet direct a new chat to the supporting standard. Complete the Git preparation above before creating deliverables.

- [x] **Step 2: Create the supporting UX document.** In `docs/ux-principles.md`, write the thirteen principles from specification section 4 in plain language. Add the review checklist from section 5. Record welcome wording/actions, diagnosed startup presentation, visual direction and incomplete walkthrough coverage with clear evidence/status labels. Explain that the previous “AI account” phrase did not resolve the user's confusion; leave final vocabulary/layout undecided.

- [x] **Step 3: Complete the supporting context and references.** Add the four provisional release-direction items from specification section 6, retaining connection-maintenance gaps, the ready-to-start/live-validation distinction and current Node/signing limitations. Keep subscription-only routing and other deferred capabilities outside current scope. Link to the existing companion reference, operating guide, guided-setup specification/validation and source files using paths relative to `docs/`. Include Apple's official Human Interface Guidelines pages for `writing`, `onboarding`, `color`, `accessibility` and `designing-for-macos`. Check the intended official pages directly; distinguish a verified source destination from unobserved user behavior. Do not copy technical operating procedures or private state into the guide.

- [x] **Step 4: Create the concise root instructions.** In `AGENTS.md`, state the audience, mandatory supporting-document read, core UX expectations, and preservation of inherited workflow/safeguards. Explain the repository scope and the need to explicitly tell existing chats to read new guidance. Keep detailed principles, observations and Apple references in the supporting document. Preserve any applicable existing content discovered in Step 1; do not copy or modify the personal managed block.

- [x] **Step 5: Check content, discovery and links against AC-01–06.** Manually read the root instructions as a future chat would: they must lead unambiguously to the supporting guide without conversation context. Compare all thirteen principles, checklist items, five observation groups and four release items against the approved specification. Check each local Markdown destination resolves relative to its containing document, including optional fragments, and that online links identify the intended official Apple topics. Review Focus 1–5 must each have a recorded pass or a concrete correction. Expected: complete coverage, working local references, no premature approval/completion claims, and no inherited-instruction conflict. Do not launch another chat, run an app or inspect real keys to simulate instruction discovery.

- [x] **Step 6: Verify the allowed diff and whitespace.** Inspect the complete increment diff against the recorded branch base and confirm the changed-file set is limited to the four allowed files. Run the repository's existing `git diff --check` after the new documents are staged so they are included in the normal working-tree/index comparison as appropriate; also run `git diff --cached --check` for the staged additions. Expected: no whitespace diagnostics and zero exit status. The staged variant uses the same documented Git check on the actual staged deliverable. Do not add a persistent lint script, native build, Keychain operation or application test run for these documentation-only requirements.

- [x] **Step 7: Commit the guidance and run the final scoped review.** Commit the two deliverables with `docs: establish companion UX principles and review guidance`. Invoke `personal-workflows:code-review` in integrated mode, specification review first and quality review only after PASS, using one immutable scratch package. It must include both approved artifacts, the complete four-file increment diff/list, complete new document contents, necessary cited evidence, observed verification, the recorded predecessor base/current state, and the enclosing Native or subagent execution policy. Use the required dedicated reviewers and package identity checks. The review covers this complete documentation increment, not the predecessor's app implementation. Address feedback under the selected workflow's permitted fix limit and repeat only affected checks; material scope changes return through the user's approval gates.

- [x] **Step 8: Record evidence and finish.** Update only this pair's lifecycle/evidence fields with completed checks, review results/identity, local commits, remaining limits and final status; preserve approval provenance and approved requirements. Commit with `docs: record companion UX guidance verification`. Check the final repository state and allowed diff again. Report the two guidance files, how a future or existing chat should use them, verification/review outcomes and the next provisional walkthrough step. Stop before app edits, any later specification, push or merge.

## Acceptance traceability

| Criteria | Delivery and verification |
| --- | --- |
| AC-01, AC-06 | Steps 1, 4–5: mandatory root link, future-chat reading, inheritance/approval and repository-scope checks. |
| AC-02, AC-03 | Steps 2, 5: thirteen principles, review checklist, five observation groups, unresolved terminology/design. |
| AC-04 | Steps 3, 5: provisional release direction, functional gaps, actual validation and packaging limits. |
| AC-05 | Steps 3–5: relative local targets and intended official Apple references. |
| AC-07 | Git preparation, Steps 1, 6–8: preserved predecessor/user work, four-file boundary and no product/runtime changes. |
| AC-08 | Steps 5–8: content/link/whitespace checks, final sequential review, local commits and result report. |

## Plan self-review

All specification requirements map to Task 1. The two new documents form one coherent delivery; verification/review are folded into that task. No product interface or test helper is introduced. Review Focus 1–5 have explicit manual assertions in Steps 1–5, with the final independent gate checking the whole increment. The plan specifies required content and evidence without prewriting the deliverables or future screen designs. No material clarification is needed before presenting this plan; execution method remains a user choice at plan approval.

**Execution endpoint:** Deliver the two guidance files, complete proportional verification and the required sequential review, commit locally, report evidence and limitations, then stop before app changes, later increments, push or merge.

## Implementation evidence and final review

- Approved artifacts: `019a30ff67a15b4889444ef2813f4b49be08d89b`.
- Guidance delivery / reviewed HEAD: `e4ebe276978438104445234c3946feb2667cf35a`.
- Preserved predecessor / whole-increment review base: `d5d54841f4bc400d93414d8a2bad3dba2960cea3`.
- Fresh remote/main synchronization succeeded; local main was already current. The new documentation branch retains the predecessor's guided-setup work. No worktree, reset, push or feature merge.
- Manual requirement/content/discovery review: AC-01–06 and Review Focus 1–5 checked; all thirteen principles, twelve checklist prompts, five observation groups and four provisional release items present. No final vocabulary/layout/palette or pending app remedy presented as approved or implemented.
- Relative local links and optional fragments: all ten references in the two deliverables resolve. New files have final newlines and no trailing whitespace.
- Official Apple writing, onboarding, color, accessibility and designing-for-macos destinations opened directly through the web tool using their Markdown variants; all five returned the intended HIG content. Canonical browser URLs are in the guide. This verifies sources, not application accessibility or usability.
- `git diff --check`: exit 0, no diagnostics before/after the guidance commit.
- `git diff --cached --check`: exit 0, no diagnostics on staged deliverables and final lifecycle updates.
- `git diff --check d5d54841f4bc400d93414d8a2bad3dba2960cea3 HEAD`: exit 0, no diagnostics on the complete committed increment.
- Complete changed-file set: exactly `AGENTS.md`, `docs/ux-principles.md`, this specification and this plan. Application code/dependencies/artwork and unrelated documentation unchanged.
- Final integrated gate: specification PASS, then quality PASS; findings NONE. One immutable package; both reviewers verified and echoed matching identities. No remediation pass or deferred findings.
- `GATE_RUN_ID`: `f1512ae3-36f7-4b80-99c7-8677c1cf4b11`.
- `REVIEWED_STATE_ID`: `e4ebe276978438104445234c3946feb2667cf35a:e21b9e0b-5cbb-4965-a6b0-0551dab9b4eb`.
- `PACKAGE_SHA256`: `920eca97e917b3b7d270dd006c7f3caed04ec808b53b20c6d4d971a3f4f03005`.
- Post-gate changes are limited to this pair's completion/evidence metadata and checkboxes, as disclosed to both reviewers. Neither guidance deliverable changed after review.
- App builds/application suites, new-chat execution, live credentials/provider routing, human comprehension and VoiceOver were not performed or claimed. Existing test/Keychain isolation guidance is linked; no real configuration was accessed or reset.
- Rulings and deferred minors: none. The approved documentation-only verification boundary and existing-checkout/local-delivery endpoint were preserved.

**Current stage:** Stage 4 complete — both approved deliverables, proportional verification, final sequential review and local evidence closeout are complete. Keep `docs/companion-ux-guidance` and the existing checkout for the user. This increment stops here; no app redesign, later specification, push or merge is authorized.
