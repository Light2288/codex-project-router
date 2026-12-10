# Companion default save folder — specification

**Slug:** `companion-default-save-folder`

**Type:** chore

**Status:** APPROVED

**Implementation:** Completed locally on 2026-12-10. [Validation and review disposition](../../validation/companion-default-save-folder.md). Human welcome review remains pending; no push or merge.

**Approval:** The user replied “i approve this spec” on 2026-12-10 after its separate Stage 2 presentation. The separate plan was subsequently approved by “approved” on 2026-12-10; native execution and the user's current-branch directive are retained.

**Git directive:** In the same message, the user explicitly requested “continue working on the current branch”. Retain `refactor/companion-welcome-and-window-stability` for this follow-up; this later instruction overrides the default new-branch setup without waiving the plan-approval gate.

**Provenance:** The user's follow-up visual review request to replace welcome's generic save-folder description with the actual default folder; Stage 1 reply “confirmed” on 2026-12-10; subsequent question about a dynamic path versus a Home placeholder; repository `AGENTS.md`, the personal workflow instructions supplied in this chat, and `docs/ux-principles.md`. Builds on the completed `docs/superpowers/specs/2026-12-10-companion-welcome-and-window-stability.md` increment without changing its historical artifacts.

**Created:** 2026-12-10

**Updated:** 2026-12-10

## Historical specification-stage evidence

At specification drafting, Stage 1 and the specification were separately
approved; product changes still required the separate implementation-plan
approval. That approval is now recorded above.

Exact-slug lookup returned `MISSING` for both specification and plan before this
document. This is the canonical new specification; no plan existed when it was created.
The inspected checkout is clean at `633704a5326d77a60d98ca534ef5a7de4c4e55e7`
on `refactor/companion-welcome-and-window-stability` before this file. That completed
local increment is an existing dependency, not permission to discard it or
rewrite its approval/build/review record. No branch/main update or commit occurs
at this stage.

## Problem and current behavior

Welcome's **Save location** says that configuration will be saved in a private
folder without naming it. The user wants the actual default location made explicit.

`SetupEntryView.swift` owns this paragraph. `RouterApp.swift` places the normal
private store under the current Foundation home at `.codex-project-router/companion`.
`RouterController.setupWorkspaceRoot` returns that store directory's parent.
`SetupWorkspaceStore.allocateConfigurationDestination()` allocates a unique folder
under that root's `setups` directory and returns its `config.json` path.

Thus the normal parent is `/Users/davide/.codex-project-router/setups/` for this
user's normal home. Other usernames, home locations and disposable review homes
produce different paths. The actual per-setup UUID is not known before creation.

## Desired outcome and design

Replace only the first storage sentence with:

> Your Project Router configuration will be saved in its own folder inside {default parent folder}.

Render `{default parent folder}` as the actual absolute path, derived from the
current `router.setupWorkspaceRoot` plus `setups`. It is notation in this
specification, not literal UI text. For the normal home above, the sentence reads:

> Your Project Router configuration will be saved in its own folder inside /Users/davide/.codex-project-router/setups/.

Use the real dynamically generated path rather than a fixed username, `Home`,
`~`, an invented setup UUID or a placeholder. This follows the confirmed dynamic
path proposal: a full path is precise and can be selected for copying into Finder's
Go to Folder. A Home label is friendlier but would need explanation to identify
the same location; no extra label/control is necessary for this small change.

Retain the rest of the existing paragraph and the separate key-reference
explanation. Keep the path informational, selectable and able to wrap within the
existing readable column. Do not allocate or check a directory merely to display
it, claim the directory already exists, or alter destination selection or saving.
The disposable review app must show its own actual location, not the normal home.
Minor punctuation/trailing-slash formatting may follow existing URL presentation;
the selected path itself must be valid.

### Delivery boundary

- **Wider direction:** Continue the collaborative companion review in small,
  separately approved increments; later screens remain provisional.
- **Selected increment:** One accurate default-parent path in welcome's existing
  storage explanation, with necessary scoped verification, review and rebuild.
- **Uncertainty:** Confirm that a real, potentially long path remains readable,
  selectable and correctly tied to the active workspace; human comprehension is
  assessed in the following visual review.
- **Safeguards:** Preserve configuration/Keychain/routing behavior and the earlier
  completed work. Use synthetic roots for checks; do not reset real settings or
  touch the retained app during specification/planning.
- **Boundary rationale:** This is a bounded presentation follow-up with no storage
  migration, new navigation or dependency change.
- **Execution endpoint:** After separate specification and plan approvals, update
  this text/path presentation, verify the active-root value and wrapping, complete
  the required review, rebuild the local app, report the result and stop before
  another change, push or merge.

## Acceptance criteria

- **AC-01:** Welcome names the actual default `setups` parent derived from its
  current workspace root. It adapts to different usernames, nonstandard home
  locations and disposable review state without hard-coded user/home values.
- **AC-02:** The wording states that each setup gets its own folder inside that
  parent. The existing remaining storage advice, key-reference explanation and
  custom-location action stay in place. No UUID or filename is invented before
  the existing creation action.
- **AC-03:** The full path remains selectable/copyable, wraps without horizontal
  clipping at supported small sizes, and preserves the current native style,
  scrolling and stable main-window behavior. Include a long synthetic path with
  spaces/non-ASCII characters in the relevant native inspection.
- **AC-04:** Rendering the path performs no directory allocation, setup commit,
  credential access or routing/provider operation. Existing storage validation,
  private permissions, create/save timing and guards are unchanged.
- **AC-05:** Update any existing native expectation affected by the text, verify
  the rendered root-dependent location with controlled input, inspect its layout,
  and record the rebuilt source/app identity and required review disposition.
  Do not add tests that only mirror human prose. Distinguish these observations
  from the pending human review and unperformed live-provider/VoiceOver checks.

## Constraints and out of scope

No change to the default directory, file format, storage allocation, saved state,
credentials, routing, other welcome wording or later screens. No Open in Finder
button, path editor, Home-abbreviation feature, new shared abstraction or new
dependency. The four previously recorded Minor findings remain separate.

Retain macOS 14 support, the current native presentation and installed Node 24
build model. Preserve the existing unmerged local increment when planning the
next branch; apply the user's approval/Git workflow before any implementation.
No worktree, VoiceOver, live-provider test, push or merge is authorized.

## Notes

At specification drafting, there was no unresolved material product decision: the recommended
actual dynamic path is the same approach proposed at the confirmed Stage 1 gate.
The specification alone did not authorize implementation. Source and the
running review copy stayed unchanged until the separate plan approval recorded
above. Subsequent implementation evidence is in the linked plan and validation.
