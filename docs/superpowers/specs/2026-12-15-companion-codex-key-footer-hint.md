# Companion Codex key footer hint — specification

**Slug:** `companion-codex-key-footer-hint`

**Type:** refactor

**Status:** APPROVED

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Approval state:** The user confirmed the previously presented footer design
with “apply this change to step 1”, after accepting the rest of the step. The
separately presented DRAFT specification was then approved with “approved”, on
2026-12-15. The separately presented implementation plan then received the user’s explicit
“approved”. Native implementation and its planned verification/review/reopening
are authorized, with all increment changes unstaged and uncommitted.
Definition-stage observations below remain historical checkpoints.

**Provenance:** The user proposed moving the prerequisite message beside disabled
Next and asked about red. The assistant recommended ordinary readable text beside
Next, wrapping immediately above it when space is tight and disappearing after
confirmation. The user accepted the rest of Step 1 and requested this change,
with commit/push/merge to be performed by the user after visual checking.
Repository AGENTS.md, supplied personal workflow instructions and
[UX principles](../../ux-principles.md) govern this increment. The completed
[Step 1 follow-up](2026-12-15-companion-codex-key-step-followup.md) remains intact.

## Artifact identity and current evidence

Exact Slug lookup found no specification or plan in the Superpowers directories
or exact legacy locations (`MISSING` independently). This new specification is
canonical at its current path; an eventual separate plan must use this exact
basename in `docs/superpowers/plans/` and explicitly reference it.

Before this draft, the checkout is clean at `c53627b` on
`refactor/companion-codex-key-step-followup`. No branch/main update, commit, app
interaction or product edit belongs to this specification stage. The native
interactive-input tool is present in the supplied catalog; no material product
question remains after confirmation of the displayed design.

## Problem and current behavior

The user accepts the remainder of Step 1. Its existing message,
“Confirm Codex's key to continue.”, sits in a full-width footer paragraph above
the action row, next to general save/pause guidance. Its connection to disabled
Next is therefore weaker than the user wants.

`AccountSetupView.footer` already displays the message only while setup is ready,
the step is `.codexKey`, and `flow.confirmedCodexKey` is nil. The Next button
uses that same prerequisite for its disabled state. This increment changes
presentation only; those predicates and independent validation remain the same.

## Desired outcome and selected design

The wider direction is the continuing screen-by-screen companion review. This
increment delivers one visibly verifiable outcome: the prerequisite explanation
is grouped directly with the Next button that it explains.

- Keep the exact text **Confirm Codex's key to continue.**
- At sufficient width, place it immediately to the left of Next in the same
  right-hand navigation group, with a small consistent gap.
- When that arrangement cannot fit, wrap/place the text directly above Next,
  aligned with the right-hand group. Preserve legibility and access to Close and
  Save and finish later; do not truncate the message or squeeze the button.
- Use ordinary readable system text with appropriate light/dark/contrast
  adaptation. Missing a prerequisite on initial entry is expected; red would
  wrongly frame that state as an error. Do not add an error icon or warning state.
- Keep the hint selectable and displayed only under the existing prerequisite
  condition. Once confirmed, remove it and retain the existing enabled Next.

Keeping the current full-width paragraph leaves the reported grouping problem.
Red would add severity without a failure. The confirmed approach relies on
proximity and layout while preserving the existing wording and behavior.

## Acceptance criteria

| ID | Verifiable outcome |
| --- | --- |
| AC-01 | On unconfirmed Step 1 at the normal review width, the exact hint is immediately left of disabled Next in the same navigation group, rather than a separate general-guidance paragraph. |
| AC-02 | At constrained supported widths, the hint remains fully readable beside or directly above Next, right-aligned as a group; the footer controls remain visible, operable and non-overlapping. |
| AC-03 | The hint uses readable system text in light/dark and increased-contrast appearances, remains selectable, and disappears under the same existing confirmation condition. No red/error treatment or validation change is introduced. |
| AC-04 | Existing Next/default-action guards and later-step navigation remain intact. Native visual checks establish actual placement/wrapping; reuse meaningful existing behavioral regressions without adding tests that merely mirror layout code. Record actual checks/review and their limits. |
| AC-05 | Safely rebuild/reopen the correct isolated Step 1 using the documented owned public fixture and guarded Quit procedure. Preserve prior draft/settings/credentials/process safeguards. Leave this increment's specification, plan and product changes uncommitted for the user's visual check and Git actions; perform no commit, push or merge. |

## Constraints and completion boundary

Keep the accepted remainder of Step 1, current native stack/macOS support,
credential semantics, search scope, save/recovery guards and five-step flow.
No new dependency, authentication support or later-screen redesign belongs here.
Preserve completed artifacts and all existing local commits. The user's current
instruction to handle committing overrides the usual automatic commit steps for
this increment; implementation planning must retain that instruction.

Visual verification uses the existing owned disposable state. HOME alone does
not isolate Keychain. Revalidate the running review instance before using guarded
Quit; never force-terminate it or substitute normal-home launch. Do not start
routing, contact real providers, enable VoiceOver or reopen the deferred physical
Tab/Space checks. Automated checks do not replace the user's requested visual check.

There is no material implementation uncertainty in relocating this message.
Whether its new grouping meets the user's preference remains for the next visual
check. Step 2 and any further product increment remain deferred.

**Execution endpoint:** Deliver the verified/reviewed footer adjustment in the
rebuilt isolated Step 1, report evidence and limits, leave all changes for this
increment uncommitted, and stop for the user's visual check and their own
commit/push/merge. Resume Step 2 only when the user explicitly asks to continue.

## Implementation checkpoint

The separately approved plan was executed through its native/build/Node/package checks, sequential specification and quality review (both PASS, no findings), and identity-bound isolated Step 1 reopening. The footer-only product change and this increment’s documents remain unstaged and uncommitted. See the [validation record](../../validation/companion-codex-key-footer-hint.md) for current build identity, observations and unverified/deferred items. Human visual acceptance and the user’s commit/push/merge remain pending; Step 2 is outside this execution.
