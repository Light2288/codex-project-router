# Companion default save folder — validation

**Created:** 2026-12-10

**Updated:** 2026-12-10

**Slug:** companion-default-save-folder

**Status:** Local delivery verified; specification and quality reviews passed with no new findings.

**Spec:** [Approved specification](../superpowers/specs/2026-12-10-companion-default-save-folder.md)

**Plan:** [Approved implementation plan](../superpowers/plans/2026-12-10-companion-default-save-folder.md)

## Identity and scope

This follow-up begins at `633704a5326d77a60d98ca534ef5a7de4c4e55e7` on
`refactor/companion-welcome-and-window-stability`. The user explicitly requested
continuing on that branch. The preceding increment and its validation remain
historical evidence for their own source. Main was not updated; no new branch,
worktree, push or merge was used.

The specification approval was “i approve this spec”; the separately presented
plan approval was “approved”, both on 2026-12-10. Native execution retained the
eligible lite tier without switching the parent model or claiming model savings.
Approved artifacts were committed as `c6ec5c5`; source/tests as `6746543`.

Welcome now explains that each configuration gets its own folder inside the
displayed absolute parent. That value uses the current router workspace root
plus `setups`, so it follows another user's home or a disposable review home.
The separate selectable monospaced path wraps and contains no sentence period.
The remaining advice, key-reference explanation and custom-location action stay
in place. Allocation, storage validation, permissions, credentials and routing
code are unchanged.

## Focused native evidence

Before implementation, the existing SetupNavigation suite passed32/32. The new
root-dependent regression compiled and produced three expected failures across
33 cases because the welcome lacked the two fixture paths and new introduction.
After the change, SetupNavigation passed33/33 without skips; CompanionRedesign
passed12/12 without skips. Task1's final SetupNavigation run passed33/33 in14.173s.

The new regression independently forms each expected path from the injected root
plus the literal `/setups`. It covers an ordinary alternate root and a long root
with spaces, `開発` and repeated path text. Before and after rendering, `setups`
is absent; no destination is allocated, and commit/start/control/default-key
read/key-creation counters remain zero. The native Copy case compares the actual
clipboard result to the full expected path and restores the previous clipboard.

Two directly inspected contact sheets, `default-save-folder-contact-0.jpg` and
`default-save-folder-contact-1.jpg` under `companion/.build/project-list-qa/`,
contain16 native frames: two roots, Aqua/Dark Aqua/both increased-contrast
appearances, and600×560/800×820 content sizes. The complete long path wraps inside
the viewport without horizontal clipping. The location action remains reachable
by scrolling. Small frames intentionally show the storage section after scrolling.
These hosted images establish fixture layout, not the user's current screen or
human comprehension.

## Current integrated verification and build

Commands run strictly in native → build → Node → package order without another
GUI suite. The user's existing explicit permission allowed a temporary
process-scoped keep-awake assertion, ending with the checks; no macOS setting
was changed.

| Command | Observed result |
| --- | --- |
| `npm run companion:test` | Exit0: core327 with one inherited foreign-owner privilege skip; app207 with zero skips; zero failures |
| `npm run companion:build` | Exit0: rebuilt and ad-hoc signed current local bundle; existing Security/ACL deprecation warnings |
| `npm test` | Exit0:1,153 passed, zero failures/cancellations/skips,63.374s |
| `npm run companion:package-test` | Exit0:31/31 passed, zero failures/cancellations/skips,34.722s |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | Exit0 |
| `git diff --check` | Exit0 |

Delivered bundle: `dist/Codex Project Router.app`, built from source commit
`6746543506b92e20e69ca0dc275a59a998d4c825`.
`companion/Sources` tree: `ed0c22519e872a0a352dd52591c64660613a7314`.
Unchanged Node `src` tree: `59f898088b8982273dc2e7364fd3c861bcae4c9d`.
Executable SHA-256:
`f3366b82049d365f87193d1ae8df01128cf421ac1e37838829b0c3b3959bda88`.
All20 bundled router modules match checkout source. Environment: macOS27.2.1,
Apple silicon, Node24.21.0. No production source changed after the build.

The core foreign-owner fixture cannot set another uid without privileges. This
skip is inherited and does not relax production ownership validation. The app
suite exercised the new case and the existing production-window cases without
skips. Hosted Copy/layout evidence remains distinct from human usability.

## Acceptance mapping

| Criterion | Evidence and limit |
| --- | --- |
| AC-01 | Controlled ordinary/long roots render their own absolute `setups` parent; retained disposable copy observation below |
| AC-02 | Local welcome change preserves remaining advice, key-reference explanation and location action; no premature UUID/file |
| AC-03 | Exact native Copy, four-appearance/two-size geometry and inspected images; existing window behavior covered by integrated suite |
| AC-04 | No destination/directory allocation or native-key/backend calls in the rendering fixture; unchanged storage/provider code |
| AC-05 | Updated affected expectations; RED/GREEN observations, current build identity and final review recorded here; human review remains pending |

## Sequential review and disposition

The sole integrated gate reviewed the complete seven-file contribution from
`633704a5326d77a60d98ca534ef5a7de4c4e55e7` through
`93fa6522c7892e822f98258621132313b0ed0829`, preserving the preceding increment.

- GATE_RUN_ID: `1902cd70-6d5d-4829-9d24-07f92f3c7659`
- REVIEWED_STATE_ID: `93fa6522c7892e822f98258621132313b0ed0829-5a59bdb8-0645-4bb4-aa24-1791aa036450`
- PACKAGE_SHA256: `d74ee0524be5c4731ee9f66b69837c654b1c18c1b6840d479c1964227a1cb4cc`

`review-spec` (gpt-6-luna, high) returned **SPEC REVIEW: PASS** for all five
acceptance criteria and all five Review Focus conditions, with no extra scope.
Only afterward, `review-quality` (gpt-6.1-sol, high) returned **QUALITY REVIEW:
PASS**, **Findings: NONE**. Both recomputed and echoed the identical gate, state
and package SHA; the caller rechecked the unchanged hash after each result.
No generic final reviewer or second whole-branch seat ran. No fix pass or new
Minor deferral was necessary. Post-review edits only record lifecycle/disposition;
product/tests and signed build identity remain the reviewed state.

### Caller rulings on declined judgments

The reviewers’ declined judgments are accepted with these explicit limits:

1. **Human comprehension, whole-app usability and later screens:** leave these for the user’s paced walkthrough; the change is ready for that review. Cost if wrong: wording or task-understanding problems may remain.

2. **VoiceOver listening:** honour the explicit boundary and make no listening claim. Cost if wrong: listening/accessibility issues may remain undetected.

3. **Live-provider access and routed replies:** retain synthetic-only verification and no routing activation. Cost if wrong: actual provider/routing success is unproven.

4. **Independent reviewer runtime/GUI reproduction and screenshot inspection:** accept code review against supplied observed evidence; the caller executed checks and inspected native images. Cost if wrong: reviewers did not independently reproduce possible runtime/visual issues.

5. **macOS14 and other untested environments:** retain existing support and APIs without claiming runtime certification beyond macOS27.2.1. Cost if wrong: environment-specific compatibility issues may remain.

6. **Inherited privileged foreign-owner case:** accept its explicit privilege skip; unchanged production owner validation stays mandatory. Cost if wrong: that fixture’s runtime ownership-rejection result remains unproven.

7. **Four earlier Minor findings:** preserve their existing deferred/out-of-scope disposition without expanding this presentation increment. Cost if wrong: their documented limitations remain.

There were no implementation deviations or other conflict rulings. The four
inherited Minor findings remain separately recorded; neither reviewer reported
a new finding in this increment.

## Disposable review copy and limits

The earlier owned review child exited through normal guarded Quit with code0 and
no signal. Its supervisor reaped it; PID absence and both allocated-directory
identities were checked before cleanup. Its synthetic provider remained unchanged
and it had no setup-creation receipt or provisioned scratch Keychain.

A fresh copied signed app is retained on welcome using the documented
disposable-home/Seatbelt procedure. The exact owned-PID observer confirmed its
regular on-screen window. Its disposable instance lock was held and the real-home
lock absent; selection was exactly schemaVersion1 and provider bytes unchanged.
A read-only native AX inspection found the exact absolute path inside this
copy's disposable `.codex-project-router/setups` parent and its Create action.
The parent was still absent afterward. The copied executable matches the delivered
binary, and its strict signature verified. Checkout/real Codex and router paths
(including resolved targets) and outbound network are denied by Seatbelt.
Directory uid/device/inode ownership and the retained supervisor identity are
recorded privately outside Git. The exact copied bundle/PID identity was rechecked
before activation in an unlocked session. It remains on welcome. After review,
use guarded Quit, reap that child
and recheck those identities before cleanup.
A disposable HOME does not isolate macOS Keychain; welcome-only review provisions
no Keychain and takes no key-selection, Save, Start or activation action.

No live-provider request, routed response, VoiceOver listening or whole-app human
usability success is claimed. The user must still inspect this welcome change;
later screens remain unreviewed in this walkthrough. The four prior Minor findings
(disabled radio draft selection, stale README focus sentence, test teardown timer,
weak Tab traversal assertion) remain outside this increment and unchanged.


## Local endpoint

Both tasks are complete. The approved specification/plan and this evidence are
committed locally on the existing branch. The copied app is intentionally retained
for human review on welcome. No later increment, push or merge was started.
Historical validation for the preceding increment was not rewritten.
