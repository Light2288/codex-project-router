# Companion Default Save Folder Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking. Enter through personal-workflows:spec-implement; preserve the user's native execution preference and explicit current-branch directive.

**Goal:** Show welcome's actual default configuration-parent folder dynamically, as selectable, wrapping text, without changing storage behavior.

**Architecture:** Derive the informational path directly from the existing RouterController.setupWorkspaceRoot plus `setups` in SetupEntryView. Reuse its existing selectable monospaced path style; preserve all allocation, selection and saving code. Verify the rendered location against controlled roots and keep the preceding completed increment intact.

**Tech Stack:** Existing SwiftUI/AppKit/XCTest, macOS 14 minimum, current installed Node 24 and ad-hoc-signed local bundle; no dependencies.

**Spec:** [Approved default save folder specification](../specs/2026-12-10-companion-default-save-folder.md)

**Slug:** `companion-default-save-folder`

**Status:** APPROVED

**Implementation:** Completed locally on 2026-12-10. [Validation and review disposition](../../validation/companion-default-save-folder.md). Human welcome review remains pending; no push or merge.

**Approval:** The user replied “approved” on 2026-12-10 after the separate Stage 3 presentation. Implementation is authorized on the current branch, retaining native execution.

**Provenance:** The user separately approved the specification with “i approve this spec” on 2026-12-10 and explicitly requested continuing on the current branch. Earlier in this continuing review the user selected native execution; no change of execution method was requested. Current source/command evidence is recorded below.

**Created:** 2026-12-10

**Updated:** 2026-12-10

**Execution tier:** lite

**Implementation model role:** light

**Execution method:** Native (inline), retaining the user's explicit preference in this chat. Inline execution does not switch the parent model or imply model savings. The personal sequential final-review route remains unchanged.

## Global Constraints

- Display the “actual absolute path, derived from the current `router.setupWorkspaceRoot` plus `setups`”. No fixed username, Home/tilde placeholder, invented UUID or premature allocation.
- “Retain the rest of the existing paragraph and the separate key-reference explanation.” Keep the existing custom-location action and native appearance.
- Keep the full path selectable/copyable and wrapping; no new button, path editor, abstraction, storage behavior or unrelated fix.
- Preserve macOS 14, installed Node 24, real settings/credentials/processes and existing routing/recovery guards. No VoiceOver or live-provider testing.
- Retain the current branch as explicitly requested. Do not switch branches, reset/update main, create a worktree, push or merge for this follow-up. Preserve all earlier approved commits and artifacts.
- Commit this pair only after the separate plan approval. Stop after the verified, reviewed local result; later screen changes remain unapproved.

## Review Focus

1. Another username or nonstandard workspace root must change the displayed path; using the normal FileManager home would misrepresent the disposable app (Task1).
2. A long path with spaces/non-ASCII characters must wrap and remain reachable inside the existing minimum-size scroll view (Task1).
3. Welcome before creation must show the future parent without creating `setups`, a UUID directory or runnable configuration (Task1).
4. Copying the path must yield the exact absolute path without sentence punctuation or an abbreviation (Task1).
5. Updating the signed build must not leave the user reviewing an older retained instance or imply that its disposable HOME isolates Keychain (Task2).

---

## Resolution and repository evidence

- Specification resolution is `NEW_ONLY` at the linked path; plan resolution before creation is `MISSING` by exact Slug/legacy/linked-plan lookup. This plan uses the specification's exact basename.
- Baseline: `633704a5326d77a60d98ca534ef5a7de4c4e55e7`, current branch `refactor/companion-welcome-and-window-stability`. Only this new specification was untracked before planning. The user's current-branch directive supersedes the normal new-branch setup for this follow-up; the preceding unmerged increment stays intact.
- Architecture map `docs/architecture/map.md` is **MISSING** at that HEAD; no map HEAD/freshness assertion applies. Key-path checks confirmed the source/test/build paths below. No ADR/decision artifacts were found in the repository inventory, so no accepted/proposed ADR constraint is identified. Do not generate a map/ADR.
- `RouterController.setupWorkspaceRoot` already exposes the store parent. `SetupWorkspaceStore.allocateConfigurationDestination()` allocates `setups/<UUID>/config.json`. It must not be called to render this label.
- `SetupEntryView` already uses selectable `.callout.monospaced()` path text with vertical wrapping for missing setups. Reuse that presentation locally without a helper/API.
- `SetupNavigationTests.testWelcomeExplainsAPIOnlySupportAndStorageWithoutBrowse()` currently expects the generic paragraph. Its existing synthetic backend/security counters support a meaningful root-binding/no-allocation regression. `CompanionRedesignTests` already has a foreground Copy/keyboard fixture and minimum-size scroll reachability checks.
- No unresolved material product question remains. Showing the path on its own line is a punctuation/layout refinement permitted by the approved specification, enabling exact copy without a trailing sentence period.

## Files and interfaces

| File | Responsibility |
| --- | --- |
| `companion/Sources/CodexProjectRouter/SetupEntryView.swift` | Existing Save location section only: introductory sentence, computed path line and retained advice |
| `companion/Tests/CompanionAppTests/SetupNavigationTests.swift` | Update the affected expectation; actual root binding/no allocation; long synthetic path geometry/images |
| `companion/Tests/CompanionAppTests/CompanionRedesignTests.swift` | Extend the existing foreground selection/Copy case to the displayed path; retain all prior tests/known findings |
| `companion/README.md` | One directly affected storage-description update if needed |
| `docs/validation/companion-default-save-folder.md` — new | Scoped evidence, build/review identity, limits and owned review-instance disposition |

No production API changes. Consume `RouterController.setupWorkspaceRoot: URL`, `SetupEntryView.body: some View` and current native host/clipboard helpers. Keep the prior specification, plan and validation record historical.

### Command provenance

Focused `swift test --package-path companion --filter <Suite>` commands follow the existing companion plans and current SwiftPM test classes. `npm run companion:test`, `npm run companion:build`, `npm test`, and `npm run companion:package-test` come from `package.json`; their final native→build→Node→package order comes from `docs/operating-guide.md` Development checks. Strict `codesign` and `git diff --check` follow the completed validation records. The copied-bundle/retained-child procedure is documented under operating-guide Repeat first use with disposable state. Commands below are planned checks, not planning-stage executions.

## Before Task 1

- [x] **Confirm execution preconditions.** Before execution, identify both separate approvals and the current-branch instruction. Commit this approved pair on the existing branch without checking out/updating main or creating another branch. Record this increment's review baseline as `633704a`, preserving the already-reviewed preceding work. Inspect the retained review instance's exact identity/status; use guarded Quit and owned-child reaping/identity-checked cleanup as needed before foreground suites or replacing its review copy. No force-quit shortcut or real-state reset.

### Task 1: Display and verify the active default parent [size: S | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01, AC-02, AC-03, AC-04, AC-05.

**Files:** Modify the three source/test files in the table above.

**Interfaces:** Consume the existing root URL and `NativeProjectHost` rendering, selection, Copy and snapshot methods. Produce the same SetupEntryView/controls behavior; no new production signature or wrapper.

- [x] **Step 1 — Add a root-dependent regression before implementation.** In `SetupNavigationTests`, update the existing welcome expectation and add `testWelcomeShowsWorkspaceSaveParentWithoutAllocatingDestination()`. Render controlled ordinary and long roots under the owned fixture, the latter containing spaces, non-ASCII text and a long directory component within filesystem limits. Expected text is independently formed as the input root path plus the literal `/setups`. Assert the displayed path, preserved custom-location action, absent destination/setup allocation and zero backend commit/start/control/native-key calls. The expected path must not come from a new production formatter.

  ```swift
  let expectedParent = fixtureRoot.path + "/setups"
  XCTAssertTrue(host.text.contains(expectedParent))
  XCTAssertFalse(FileManager.default.fileExists(atPath: expectedParent))
  XCTAssertNil(fixtureNavigation.destination)
  XCTAssertEqual(fixtureBackend.commits, 0)
  XCTAssertEqual(fixtureBackend.starts, 0)
  XCTAssertEqual(fixtureBackend.controls, 0)
  XCTAssertEqual(fixtureSecurity.defaultReads, 0)
  XCTAssertEqual(fixtureSecurity.creates, 0)
  ```

  Add minimum-size geometry assertions and snapshots for the long root: scroll the existing native viewport to the storage section, assert the path stays within its horizontal bounds and wraps onto multiple lines. Cover light/dark and both increased-contrast appearances at minimum/default sizes. Do not add tests merely asserting all prose strings.
- [x] **Step 2 — Observe RED.** Run `swift test --package-path companion --filter SetupNavigationTests`. Expected: a behavioral assertion fails because the actual fixture-dependent parent is absent from the rendered welcome. Correct scaffolding errors rather than treating them as the required failure.
- [x] **Step 3 — Implement the local text change.** In the existing Save location VStack, use the introduction `Your Project Router configuration will be saved in its own folder inside:`, then a separate Text value from `router.setupWorkspaceRoot.appendingPathComponent("setups", isDirectory: true).path`, then the existing advice beginning `Most people can use this location.`. Style the path with the existing `.callout.monospaced()`, selectable, vertically wrapping pattern. Keep its data free of sentence punctuation. Preserve the existing key-reference paragraph/button, section order, permissions, guards and all allocation/save functions.
- [x] **Step 4 — Verify data, Copy and layout.** Extend `testMinimumWelcomeAndBrowseRetainSelectableTextAndKeyboardAccess()` to select/copy the path and compare it to the input root plus `/setups`, preserving/restoring the clipboard through the existing fixture. Run `swift test --package-path companion --filter SetupNavigationTests` and `swift test --package-path companion --filter CompanionRedesignTests` serially. Expected: all affected cases pass, no required native checks are skipped. Inspect the new long-path images directly; confirm complete wrapping, visible/reachable location action and unchanged primary action. If the session is locked, continue independent work and wait for an unlocked session before claiming foreground acceptance; never start VoiceOver.
- [x] **Step 5 — Commit.** Run `git add companion/Sources/CodexProjectRouter/SetupEntryView.swift companion/Tests/CompanionAppTests/SetupNavigationTests.swift companion/Tests/CompanionAppTests/CompanionRedesignTests.swift`, then `git commit -m "chore: show the actual default setup folder"`. Expected: only this task's changes committed on the existing branch.

### Task 2: Verify, review and present the rebuilt welcome [size: M | risk: none | mechanical: true | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-03, AC-04, AC-05; integrated AC-01–AC-02 evidence.

**Files:** New validation record and any directly affected companion README sentence; this pair's lifecycle/progress metadata only.

**Interfaces:** Consume Task1's unchanged runtime interfaces and current build scripts. Produce the signed local bundle, validation/build identity and local commits; final review follows the personal sequential gate independently of the lite implementation tier.

- [x] **Step 1 — Run integrated checks.** Run `npm run companion:test`, `npm run companion:build`, `npm test`, and `npm run companion:package-test` in that order, without another GUI suite running. Expected: exit0 throughout, current signed build used by Node/package checks, zero required package skips. Record actual counts and any inherited privilege skip; do not copy old results. Temporary process-scoped keep-awake assertions may use the user's existing explicit permission; an actual lock still requires an unlocked session for affected native checks.
- [x] **Step 2 — Verify the deliverable and evidence.** Run `codesign --verify --deep --strict "dist/Codex Project Router.app"` and `git diff --check`; expect exit0. Record current executable SHA-256, product source identity, scoped native data/layout/Copy observations and directly inspected images. Update the current storage description only as needed and create this increment's validation record; do not rewrite earlier evidence. Use the documented copied signed bundle, disposable home and retained-child ownership checks for the new visual review copy. Require its actual synthetic default path, private lock and unchanged provider; no key-selection, Save, Start or activation. A disposable HOME does not isolate Keychain. Record any intentionally retained child's ownership/cleanup information privately outside Git.
- [x] **Step 3 — Complete final review and local closeout.** Commit the reviewable code/evidence state and invoke personal-workflows:code-review once in integrated mode for this increment's complete contribution from `633704a`. Include complete governing artifacts/diff/changed files, current evidence and clearly labeled historical checkpoints. Run specification then quality review on the same immutable accepted input; apply native execution's finding policy. The four prior Minor findings remain outside this increment. Update lifecycle/evidence/checklists, run `git diff --check` again for closeout and commit `docs: record default save folder validation`. Expected: approved scope delivered, required findings disposition complete, clean current branch, no push/merge.
- [x] **Step 4 — Present and stop.** Show the rebuilt disposable welcome copy and report what was verified, its limits and any deferred review finding. Remain on welcome until the user explicitly asks to advance; do not start another change's specification/plan automatically.

## Traceability and endpoint

| Criterion | Decisive evidence |
| --- | --- |
| AC-01 | Task1 controlled-root rendering; Task2 disposable app displays its own root |
| AC-02 | Task1 local text/action preservation; current guide inspection |
| AC-03 | Task1 native long-path wrapping, Copy and reachability; Task2 current signed review copy |
| AC-04 | Task1 unallocated parent/destination and zero-operation counters; unchanged allocation/storage code |
| AC-05 | Task1 existing expectation updates/scoped regressions; Task2 build identity, current results, review and local report |

**Execution endpoint:** Deliver this one accurate default-folder presentation through verification, required review, local rebuild and report, then stop before another increment, push or merge.

Self-review: both tasks have complete lite-eligibility fields; the implementation is a mechanical use of existing URL/text patterns. Five Review Focus conditions map to explicit checks. No new production API, path allocation, generic abstraction, unrelated Minor fix or branch switch is planned. Native execution remains inline with no parent-model change. The separately presented plan is now approved; no material clarification remains.
