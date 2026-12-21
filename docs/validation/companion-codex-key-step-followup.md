# Companion Codex key step follow-up validation

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Current status:** Implementation and final ordered verification passed locally,
including the rebuilt signed app and package checks. The sole sequential final
review and isolated reopened-app closeout are pending, as scheduled in the plan.
No push or merge has occurred. Failed checkpoints below are historical and
explicitly qualified.

## Scope and approval evidence

The user confirmed the five-part proposal with “scope/design confirmed”, then
separately approved the presented
[specification](../superpowers/specs/2026-12-15-companion-codex-key-step-followup.md)
and [implementation plan](../superpowers/plans/2026-12-15-companion-codex-key-step-followup.md)
with separate “approved” messages. Native inline execution preserves the existing
checkout and earlier local increments. Full tier was selected; no parent-model
switch occurred.

Dependency: `60383de170a64f55b740bf7bebf2d8f64c628914`.
Approved artifacts were committed as `5905680` before product changes, on
`refactor/companion-codex-key-step-followup`. Product commits are `f4b21ac`
(scope/location) and `2d27587` (confirmation/readiness). Main was safely fetched
without force before branching; earlier local work remains included.

This increment refines Step 1 and necessary shared-picker presentation. It does
not change authentication methods, Keychain scope, persistence formats, routing
or later-step validation. The accepted introductory wording remains intact.

## User evidence and intended corrections

- The user identified automatic lookup as the intended next action. Procedural
  coaching was subsequently supplied before the click; this was not a completed
  uncoached first-use task.
- The user could not tell whether choosing a Keychain was required before Search
  and found the default-location caption easy to overlook. The revised picker
  gives the target normal body prominence, explains the existing default and
  makes choosing another file explicitly optional.
- Service/Account required explanation. Automatic metadata is now under
  collapsed Key details; manual cards retain identifiers and their meaning so
  several items remain distinguishable.
- The user reported confirmation appearing above the action and being easy to
  miss. One persistent checkmark/text status now follows the action used, with a
  compact current-choice summary when its row is hidden. Completed actions are
  labelled Confirmed; a new search does not silently replace that choice.
- The user's reported manual result matched all identifying fields of the
  automatic synthetic result. This establishes the same saved-item identity,
  not a real provider response or successful secret access.
- Source inspection established that Next was initially clickable but flow
  validation prevented advancement. Next now reflects that same prerequisite;
  search results alone do not enable it. Independent flow/save guards remain.
- The previous validation documented location reset on manual collapse. The new
  tests reproduced the reset and unintended default target, then verified exact
  path retention within the open guide. This browsing state is not persisted.

Earlier operator fixture preparation remains assistance. The rebuilt screen has
not yet received human acceptance, and later screens remain unreviewed here.

## Focused verification and historical failures

| Check | Observed evidence |
| --- | --- |
| Baseline native action suite | Exit 1 before product edits; 26 cases, 2 failures in the existing native chooser selection case |
| Task 1 RED | New scope/explanation/retention assertions failed; a collapsed explicit path reverted to the default target. Native chooser failures were tracked separately |
| Task 1 final action suite | Exit 0; 31/31, no skips; 77.603s |
| Task 1 presentation | Exit 0; 14/14, no skips |
| Task 2 flow RED → GREEN | Declaration-only predicate scaffold produced two expected failures; final 19/19, exit 0 |
| Task 2 action RED → GREEN | 36 cases with 12 expected presentation/readiness failures, then 36/36, no skips; 92.191s |
| Task 2 navigation | Exit 0; 35/35, no skips; 16.749s |
| Owned Node/native Keychain integration | Exit 0; 5/5, no skips; 32.526s |
| Expanded native presentation first pass | Four minimum-size reachability checks used intermediate disclosure geometry; 37 cases, four failures, not a pass |
| Presentation with fresh geometry | Exit 0; 37/37, no skips; 120.136s; final pixel-stability refinement is covered by the ordered native run below |

The inherited chooser failure was reproduced independently. Diagnostics showed
an inactive XCTest app with visible NSWindows but an empty AXWindows list. The
test helper now brings its owned native panel forward before remote accessibility
selection. The originally failing test then passed, followed by the full action
suite. No product behavior, macOS preference or permission was changed.

The owned integration exercises automatic discovery, separate confirmation,
completed-row state, exact native chooser location through collapse/reopen and a
fresh independent manual-selection flow. It also retains ordinary-file rejection,
provider byte equality and default-handle/search-list preservation. No Start,
activation or provider request is performed.

## Native presentation and evidence limits

The native test covers eight states in Aqua, Dark Aqua and both increased-contrast
appearances, at 600×560 and 800×820: initial, suggested, expanded details,
confirmed, multiple manual results, manual confirmation, reopened location and
error with an existing confirmed choice. Long space/Unicode paths wrap in
informational text; direct-entry fields retain native horizontal editing.

The 64-state contact sheet and representative full-size images were inspected.
Fresh-frame scrolling established that expanded details and Confirm remain
reachable. A subsequent capture showed a fading native transition rather than a
settled state, so the test now waits for consecutive identical rendered frames
before capture. The final native run passed that check (76.327s), and its
regenerated contact sheet and representative full-size images were re-inspected;
the fading ghost was absent from the settled reopened-location capture.
The disclosure's existing leading AX hit-bound qualification remains: full-window
and vertical-viewport checks plus direct visual inspection, rather than an
untrue full-horizontal-hit-bound claim.

Checks establish adjacent confirmation, a single effective native status,
selectable/copyable feedback with clipboard restoration, exact-reference
replacement, no editor-focus theft on filter edits, late-result rejection and
disabled Next/default-action handling. Native Return event dispatch does not
establish physical keyboard use. The user's earlier Tab/Space deferral remains
in force. VoiceOver was neither enabled nor requested; no listening or new human
comprehension result is inferred.

## Final ordered commands and build identity

Commands run serially in the operating guide's order. Pending means unobserved.

| Command | Latest result |
| --- | --- |
| `npm run companion:test` | Exit 0; core 327 cases, one inherited foreign-owner privilege skip, zero failures (114.424s); app 232/232, no skips (298.130s) |
| `npm run companion:build` | Exit 0; rebuilt and ad-hoc signed |
| `npm test` | Exit 0; 1,153/1,153, zero failures/cancellations/skips; 63.282s |
| `npm run companion:package-test` | Exit 0; 31/31, zero failures/cancellations/skips; 31.945s |
| `node --check src/cli.js` | Exit 0 |
| Strict codesign, bundled-module comparison and final diff/local links | Exit 0; all 20 modules equal current source; changed-document local links resolve |

Source identity before final build: companion/Sources tree
`de781f57fd709b7bb2e0ce5b759817cf5663b819`; Node src tree
`59f898088b8982273dc2e7364fd3c861bcae4c9d`; runtime Node `v24.21.0`.
Executable SHA-256: `d3212240a17a589a878daffb97ead2542019356ce205fd261677a47360a9f306`. Strict
codesign verification returned exit 0. All 20 bundled router modules are byte-equal
to checkout source. These are results of the new build, not the earlier bundle.

Dates in this document use the client's Europe/Rome date. Retained raw command
logs keep the execution host's timestamps, which report a different date.

## Retained fixture and final review

The exact old review child was identified from its private manifest and observed
on Step 1. Command-Q → Finish later exited normally (code 0, no signal), and its
supervisor was reaped. Its unfinished draft/home and public synthetic Keychain
helper remain preserved. The synthetic provider bytes stayed unchanged.

Before reopening, revalidate ownership, file/process identities, copied bundle,
isolated home/instance lock and provider bytes. A home override alone does not
isolate Keychain. The documented owned explicit scope and sandbox deny real
Codex/router/checkout state and outbound network. Do not retrieve real secrets,
force-terminate an app or bypass recovery to prepare the review.

Final sequential specification/quality review and the fresh isolated Step 1
launch are pending. There is no final-review or reopened-app success claim yet.
Private command logs, ownership manifests and native captures stay outside Git.
The temporary display-awake assertion ends with verification/review preparation.

**Execution endpoint:** Finish the approved checks and sole final review, safely
reopen isolated unconfirmed Step 1, report evidence/limits, then stop for the
user's report. No Step 2, later increment, push or merge is authorized.
