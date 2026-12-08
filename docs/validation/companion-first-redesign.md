# Companion first redesign — validation

**Created:** 2026-12-06

**Updated:** 2026-12-08

**Slug:** companion-first-redesign

**Status:** Local delivery verified; sequential specification and quality reviews passed, with two deferred Minor findings.

**Spec:** [Approved specification](../superpowers/specs/2026-12-06-companion-first-redesign.md)

**Plan:** [Approved implementation plan](../superpowers/plans/2026-12-06-companion-first-redesign.md)

## Identity and boundary

The redesign starts at `f63f5c188a21417a042d27b5388ebdf1feba82d6` on
`refactor/companion-first-redesign`, retaining the earlier guided-setup work.
Specification approval was “approved”; the separate plan/execution approval was
“accepted, implement with native execution”. Execution is inline/full; no parent
model switch is claimed. No worktree, push or merge was performed.

The review artifact is `dist/Codex Project Router.app`, rebuilt with the existing
installed Node 24 and local ad-hoc signing. Product source commit: `e0e2813`. Its
`companion/Sources` Git tree is `bce2340c1e6666bd2f2ab93c682f7f8ad014e54f`.
The final rebuilt executable SHA-256 is
`070ed823462d2fc85de9331b9d4d6285e18a82db45a4ebb9345397bdf4188283`.
Later usage/validation commits do not change product source. Environment:
macOS27.2.1 (26B131), Apple silicon, Node24.21.0. Compilation
alone does not establish interaction acceptance.

All native hosts use production views with controlled backends and disposable
private state. Complete saved/pasted-key integration uses the documented owned
scratch Keychain, actual Node persistence and native creation, with reader access
and cleanup assertions. Synthetic HOME alone is never treated as Keychain
isolation. Package children receive isolated HOME/CFFIXED_USER_HOME, exact PID/
instance-lock tracking, live-state/checkout denial and nonlocal-network denial.
Real provider settings, keys, chats and app windows were not used as fixtures.

## Surface inventory and observations

Images are generated locally under `companion/.build/project-list-qa/` and
`companion/.build/text-selection-qa/`; names below identify fixture artifacts,
not user state. The matrix images render actual Aqua, Dark Aqua and both native
high-contrast appearances, at 720×640 and 1000×850; guide forms use their supported
600×560 minimum, assignment editor 500×440. A clipped final row at a scroll-view
edge is scrollable content, not a missing task. No animation or transparent custom
material was introduced; system accent controls and semantic backgrounds remain.

| Surface / production owner | Evidence actually exercised or inspected | Limit / follow-up |
| --- | --- | --- |
| Checking, welcome, remembered missing — SetupEntryView / SetupNavigation | Held inspection and superseded-result regressions; `setup-welcome-*`, `redesign-missing-setup`; selectable missing explanation; no allocation on missing inspection | Packaged welcome/missing/recheck observed in the prior32/32 manual AX run; excluded from routine testing |
| Resume and discard — SetupEntryView | `setup-resume-*`; schema-1 saved/new-key drafts, exact destination/identity and cleared secret; draft-conflict and no automatic replacement tests | Nontechnical understanding unobserved |
| First create / original key — AccountSetupView | Explicit suggestion consent; original and outgoing roles remain separate; scoped found/empty/denied/ambiguous lookup actions | Native actions and representative listening observed; no full usability study |
| Connection details and field errors — AccountSetupView | Native name/address entry, validation and field focus; `guide-field-error-*`, `matrix-form-error-*` in four appearances/minimum/larger sizes | Placeholder/control rendering is native; no claim of human comprehension |
| Saved and pasted keys — SavedKeyPickerView / CompanionRadioChoice | Actual native radio controls; concealed field and non-copyable secret; scoped result selection, omitted rows, lookup feedback/announcements and stale-search invalidation; `guide-paste-*`, `guide-error-*` | User heard the actual empty-key search result; other AX assertions remain programmatic evidence |
| Default and final review — AccountSetupView | Explicit default even for one connection, full addresses/path/key roles; `guide-review-*`; back/correction and no writes before final Save | Real-provider acceptance unobserved |
| Addition, completion, import, default change — SetupSettingsView / AccountSetupView | Three rendered integration paths cover saved/pasted creation, pause/relaunch, import, later addition and separate default save; actual persisted IDs/default/checkpoints and no activation; `integrated-setup` fixture images | Editing/deletion remains excluded |
| Destination Save / Open panels — ControlsView | Native accessory selection/Copy/Cancel; actual Save callback had passed while unlocked earlier in this increment | Both panels passed in the unlocked18/18 setup-action run |
| Overview next actions — RouterOverviewView | Start Off, Connect consent, explicit routed reply, known/pending/uncertain/unavailable; retained active recovery context does not hide routed check; `matrix-*-overview` | Hosted controlled backend; packaged ready Setup/Overview return observed in the manual AX run |
| Activation native alert — RouterOverviewView | Actual Cancel/Return, selectable heading/message and zero activation on cancellation; provider-wide consequence and manual restart/listener dependence retained | No live Codex/provider activation performed |
| Projects, search, groups, inactive/problem details — ProjectListView | 200-project Unicode matrix in all four appearances, counts, collapsed previews, query retention through navigation/refresh, no-results/unavailable; `matrix-dense-*`, `collapsed-problems`, `expanded-inactive` | Content outside viewport verified through existing scrolling/search tests, not all rows visible simultaneously |
| Assignment sheet — ProjectAssignmentView | Native 500×440 long-label image, explicit default ID versus inherited nil, safe save/apply and pending dismissal; `assignment-long-connection`, `assignment-native-keyboard` | Unlocked editor17/17 includes physical Space-key selection |
| Setup and Advanced — SetupSettingsView | Named connections/default, file path/Open and runtime selection; four-appearance `matrix-*-setup`; required runtime guidance outside Advanced | No connection edit/delete or automatic startup added |
| Restore/check/stop — RouterRecoveryView | Required actions outside disclosures, idle and start-only exceptions, separate port/child results; four-appearance `matrix-*-recovery`; long-feedback recovery remains reachable | Unlocked QuitGuidance13/13 includes actual native changed-blocker focus and no refocus on identical poll |
| Manual recovery and external listener — RouterRecoveryView | Current blocker reveals manual details; retained original context, exact local paths, no adoption/stop/retry/lock deletion; core evidence permutations retained | No real listener was signalled |
| Uncertain save / created but unlinked — RouterRecoveryView / AccountSetupView | Existing receipt, phase and identity shown after explicit recovery navigation; reconcile action only; no duplicate creation invitation | Synthetic interrupted receipts, not a real partial user save |
| Close and unfinished work alert — SetupNavigation / RouterAppDelegate | Native Escape/decision, failed pause, cancel/discard/reopen; shared single-flight close path; `setup-close-*` and existing native tests | Final broad run records current outcomes below |
| Blocked Quit alert and current target — QuitAlert / QuitGuidance / RouterAppDelegate | Actual held NSAlert, evidence changed while open, native button opens current manual recovery task with no retry/mutation; repeated Quit/cancel/Return/Escape and safe idle exceptions | Held alert uses actual NSButton action; independent Return/Escape checks retained; unlocked refocus/identical-poll passed |
| Menu-bar, Dock, minimize and return — RouterApp / RouterAppDelegate | Owned-window delegate tests preserve regular/accessory presence, close leaves owned router running, minimize/reopen same window | Delegate/owned-window return exercised; representative listening covered search/results/recovery, not every menu item |

Directly inspected matrix images show readable hierarchy, wrapped private fixture
paths and Unicode, reachable form footers, native scrollable dense lists and
consistent light/dark presentation. Four contact sheets cover Overview, Setup,
Recovery, dense Projects and error forms; representative full-resolution images
were also inspected. These observations do not establish that nontechnical people
understand the terminology or can complete tasks without help.

## Contrast and accessibility

The initial measured secondary text was 3.949:1 on the light background; native
lookup error red was 3.570:1. Both failed the 4.5:1 test before adjustment. Shared
secondary text now uses adaptive label colour at 80% opacity; native lookup
feedback uses label colour and semibold error text. Tests resolve actual colours
in all four appearances, composite alpha and assert 4.5:1 normal text and 3:1
focus-boundary thresholds. The teal heading capsule is decorative and hidden
from accessibility; status retains text/symbols. Sidebar selection has stronger
weight, a selected trait and a “Current section” value.

Native selection/Copy, key concealment, scoped lookup feedback and posting of
accessibility announcements are exercised. Human listening confirmed representative search-field context, actual saved-key
empty results and recovery guidance. Native panels, physical keyboard and changed-
blocker focus passed unlocked. Listening is manual and not a recurring gate.

## Historical command and failure record

| Command / phase | Observed result |
| --- | --- |
| Baseline `npm run companion:test` | Exit 0: core327 + app174, zero failures; inherited privilege-dependent foreign-owner skip |
| Task 1 broad `npm run companion:test` | Exit 1: unchanged `ProcessBackendTests.testRuntimeDiscoverySharesInspectionDeadline` lost the second candidate marker before shared deadline (two assertions). Exact isolated same-source rerun passed1/1 in5.024s; no core/fixture change. Two app failures exposed missing custom-location access and were repaired |
| Focused Tasks1–6 | Navigation30, flow18, setup presentation13, action18, project presentation23, layout6, editor17, controls26, QuitAlert20, QuitGuidance13, redesign3. Last locked runs skipped editor physical keyboard1, native panels2 and Quit focus1. These are per-suite counts, not one final full run |
| Task7 `swift test --package-path companion --filter CompanionRedesignTests` | Latest8 cases: one locked foreground skip, zero failures; 48 minimum/larger native matrix images and contrast tests |
| Task7 `swift test --package-path companion --filter GuidedSetupIntegrationTests` | Exit0:3/3,22.328s; saved/pasted/import/add/default and owned Keychain cleanup |
| Task7 `npm run companion:build` | Exit0: “Built and ad-hoc signed dist/Codex Project Router.app”; existing file-backed Security/ACL deprecation diagnostics retained |
| Task7 `npm run companion:package-test` | Exit1:32 tests,30 pass,2 fail,0 skip. Clean-window and source-denied ready-window AX checks failed with `setup-native-session-locked-true`; remembered-missing/return-navigation branches not reached. Native Keychain/create/reader, source-denial, bundled routing/projectless/catalog checks and owned cleanup passed where reached |
| `node --check test/companion-package.test.js` | Exit0 |
| Initial closing `npm run companion:test` | Exit0:327 core cases with1 inherited ownership-privilege skip,196 app cases with5 locked-session skips, zero failures. The earlier shared-deadline regression passed in this full run |
| Initial closing `npm run companion:build` | Exit0: rebuilt/ad-hoc signed the current source; existing Security/ACL deprecation warnings |
| Initial closing `npm test` | Exit1:1,154 tests;1,152 pass,2 fail,0 skip. The two failures are the same locked packaged welcome/ready AX checks |
| Initial closing `npm run companion:package-test` | Exit1:32 tests;30 pass,2 locked AX failures,0 skip. Remembered-missing and return-navigation remain unobserved |
| Initial closing `git diff --check` | Exit0 |

The earlier locked held-alert test process was sampled waiting in the main run
loop and only its positively owned test PIDs were terminated. No product change
was made to accommodate the lock. Failed logs are retained in this plan's local
scratch workspace until closeout. Timing may include Mac sleep/lock pauses.

## Acceptance mapping

“Covered” refers to the stated synthetic/hosted/manual evidence. It does not
establish nontechnical comprehension or real-provider success.

| Criterion | Evidence / remaining boundary |
| --- | --- |
| AC-01 | Inventory above; connected view/navigation and owned-window tests; manual packaged entry/return |
| AC-02 | SetupNavigation held/late/superseded inspection regressions and checking state |
| AC-03 | Missing versus invalid/unavailable/recovery tests; manual packaged missing/recheck |
| AC-04 | Welcome images, native entry actions and purpose/concept copy |
| AC-05 | Common connection vocabulary, original/default/key-role tests; comprehension unobserved |
| AC-06 | Flow/navigation/action tests; both actual foreground panels passed unlocked |
| AC-07 | Scoped lookup/action outcomes, original-key consent and stale-result tests |
| AC-08 | Concealed entry, method switching, native add-only scratch integration and cleanup |
| AC-09 | Local field errors/focus and review/default/save boundaries |
| AC-10 | Schema1 drafts, native pause/relaunch/discard, saved-cleanup/interrupted-receipt tests |
| AC-11 | Rendered import/add/default persistence and existing core eligibility tests |
| AC-12 | Project presentation/layout200, Unicode and query/pin regression tests |
| AC-13 | Editor identity/default/live/Off/dismissal and physical keyboard tests passed |
| AC-14 | Controls nextStep and actual Start/Connect/explicit routed-response native actions |
| AC-15 | Mode/pending/default divergence/original exceptions tested without reply inference |
| AC-16 | Core lifecycle guards and visible Recovery task; no eligibility relaxation |
| AC-17 | QuitAlert/Guidance/delegate/close; actual changed-blocker focus and identical-poll tests |
| AC-18 | Runtime, receipts, unsafe journal, uncertain operations/listener/controller cases |
| AC-19 | Native four-appearance/minimum/larger matrix, long editor and200 projects inspected |
| AC-20 | Resolved text/focus contrast tests; native appearances; actual global preference toggling unobserved |
| AC-21 | Native selection, radio/fields/search/dialog/keyboard; representative human VoiceOver observations |
| AC-22 | Current unattended sequence below; earlier environmental failures retained separately; no Node/credential/schema semantics changed |
| AC-23 | Inventory separates model, hosted, packaged and unobserved comprehension/provider evidence |
| AC-24 | Companion reference, operating guide and root menu-label instructions updated |
| AC-25 | Current local build and native/package evidence; independent review disposition below |
| AC-26 | Private fixtures and local-only branch preserved; final disposition below |

## Execution rulings

1. Move project-state hoisting from Task4 to Task1: conditional navigation must
   preserve query/disclosure state. Cost if wrong: earlier call-site churn; the
   binding interface and scope stay the same.
2. Continue independent documentation and sequential checks while the Mac is
   locked, without declaring acceptance. Cost if wrong: refresh evidence/docs
   after an unlocked fix.
3. Archive attended listening code outside test discovery and move AX probes
   requiring VoiceOver into an explicit manual profile, per the user's request.
   Cost if wrong: manual coverage could be overlooked; the project instruction,
   separate command and profile inventory make that boundary visible.

## Unlocked continuation — 2026-12-08

The user reported that the Mac was unlocked and authorized continuation. The
unlocked run exposed a stale destination-instruction Copy expectation and a real
SwiftUI recovery-focus failure. The expected wording was updated without weakening
Copy/Cancel/no-write assertions. Recovery and Setup guidance now reuse the native
selectable feedback field and its announcement behavior. The changed-blocker test
failed before this change, then all13 QuitGuidance cases passed, including actual
native first-responder focus and no refocus on an identical poll. No core Stop/
Quit authority changed.

Unlocked scoped results: setup actions18/18 (both native panels), assignment
editor17/17 (physical keyboard), QuitGuidance13/13 and redesign8/8, with zero
skips in these runs. The rebuilt packaged app passed32/32, zero skips, including
actual welcome, safe remembered-missing/recheck, ready Setup/Overview return,
source denial, native Keychain/reader and owned cleanup. The first missing-file
fixture had an absent parent directory; core correctly retained recovery. Giving
it a canonical private existing parent made the intended safe-missing fixture
valid, without changing any production safeguard. The probe now inspects only
the exact app's window tree, excluding application menus.

VoiceOver AppleScript cursor/phrase/caption access returned unsupported/no-object
errors, and native reader-window queries returned AXCannotComplete. These failed
probes did not establish speech output. No scripting-security preference was
enabled. The listening fixture used production views with synthetic dependencies;
it is now archived as reference text outside all SwiftPM targets in
[`companion/ManualChecks`](../../companion/ManualChecks/README.md). It is neither
compiled nor discovered by normal tests. Do not reinstall it permanently or run
it without a specifically arranged attended session.

### Observed VoiceOver feedback

The user listened to the owned synthetic production views and reported:

- Navigation/search: the search label, “edit text”, and text-field/scroll-area
  interaction instructions were spoken.
- Recovery: “The previous blocker has cleared. Choose Quit again.”
- Saved-key result in the actual guide: “No saved keys found here. etc (the search
  result message)”.

An earlier separate footer-feedback sample was not accepted as result evidence:
the user heard “Running assignment unconfirmed. Refresh to check the owned
router”, so the check was repeated through the real Saved API keys screen with
an empty synthetic metadata source. No real Keychain was queried. The paced
fixture's final recovery reactivation asserted active/key-window after the user
returned to chat; macOS did not grant that activation, producing two fixture
assertion failures at closeout. This does not establish successful automatic
foreground activation, and the actual spoken observations above remain separate
from that fixture integrity result. The fixture is now excluded from automatic discovery, rather than reported as
a skipped or passing automatic check.

This is a representative screen-reader smoke check, not full assistive-technology
certification, a nontechnical usability study, or real-provider validation. The
native keyboard/Copy/focus/role checks cover additional controls programmatically.


## Automatic and manual verification profiles

The user explicitly requested that VoiceOver checks never become a recurring
release/commit/push obligation. The representative listening work above is complete;
no further attendance is needed for this increment. No normal command enables
VoiceOver or requires a listener. There is no repository hook invoking the manual
profile, and no custom `core.hooksPath` was configured.

| Profile | Included evidence | Invocation / boundary |
| --- | --- | --- |
| Unattended Swift | Core regressions, native keyboard/focus/selection, panels, contrast, rendered matrix and isolated Keychain integration | `npm run companion:test`; no listening fixture in targets |
| Unattended Node/package | Signing/resources/relocation, actual on-screen window, exact PID/instance lock, provider bytes, confinement, native Keychain/reader, routing/assignments/rollback and cleanup | `npm test` and `npm run companion:package-test`;31 package cases |
| Manual packaged AX | Welcome/missing/recheck labels/actions and ready Setup/Overview return, plus normal package checks | Explicit `npm run companion:manual-ui-check`;32 cases; not run automatically or rerun at this closeout |
| Manual listening | Representative actual speech as reported above | Explicitly arranged listener only; no automatic pass/fail claim |

On this Mac with VoiceOver off, SwiftUI's external AX window tree was empty even
though the CG window was present. Manual/enhanced AX setters returned unsupported
(-25205/-25208); supported observer registration did not change that. Experimental
observer scaffolding was removed. An earlier closing sequence therefore passed
Swift327 core +197 app (one privilege and one opt-in fixture skip) and build, then
failed2/1,154 Node and2/32 package cases. All were the two AX-dependent cases;
30 other package cases passed. The prior32/32 AX pass occurred with VoiceOver
active, on the same current product source. Those observations remain separate
from the current unattended31-case profile. Removing them from routine discovery
does not turn them into automatic passes. No additional VoiceOver startup or
listening request is needed.

## Current sequential verification — 2026-12-08

Commands completed strictly in native → build → Node → package → whitespace order,
with VoiceOver off and no listening fixture discovered. No concurrent GUI suite
ran. The product source/build identity at the start of this record is unchanged.

| Command | Current observed result |
| --- | --- |
| `npm run companion:test` | Exit0;327 core cases,1 inherited privilege skip,0 failures;196 app cases,0 skips,0 failures |
| `npm run companion:build` | Exit0; built and ad-hoc signed the local bundle; existing file-backed Security/ACL deprecation warnings |
| `npm test` | Exit0;1,153/1,153 pass,0 failures/cancellations/skips |
| `npm run companion:package-test` | Exit0;31/31 pass,0 failures/cancellations/skips; manual AX case excluded from discovery |
| `git diff --check` | Exit0 |
| `node --check test/companion-package.test.js` | Exit0 |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | Exit0 |
| Changed Markdown local-link check | Exit0; all local targets exist |

The source tree is `bce2340c1e6666bd2f2ab93c682f7f8ad014e54f`; executable SHA-256 is
`070ed823462d2fc85de9331b9d4d6285e18a82db45a4ebb9345397bdf4188283`.
The inherited skip needs privileges to set a foreign fixture owner; production
owner validation remains mandatory. The prior manual32/32 AX observation and
human listening are separate evidence, not additional current automatic passes.
Synthetic cleanup checks passed, including owned Keychain/search-list, children,
ports and confined fixture state. Test-only unresponsive-child scenarios required
their bounded escalation and verified the exact PIDs/process group absent.

## Independent final review and local delivery

The sole integrated whole-branch review used one immutable self-contained package,
base `f63f5c188a21417a042d27b5388ebdf1feba82d6` through
`a3784e0b6a2c2163088a6932de75e2027dcf906e` (39 changed files). The package included
the approved artifacts, complete diff/changed contents, production Swift context,
UX instructions, observed evidence and execution rulings.

- GATE_RUN_ID: `2cdefa3c-f910-4a69-9a97-ac8ca8ab8bff`
- REVIEWED_STATE_ID: `a3784e0b6a2c2163088a6932de75e2027dcf906e-6ac145c2-49e6-46d7-bed7-01860188d714`
- PACKAGE_SHA256: `8f409c579a3f9db40e46d4aad1aa513fdef37a41bfb0db599861c2ca5a369dd5`

`review-spec` (`gpt-6-luna`, high) returned **SPEC REVIEW: PASS** with no missing or
extra scope. It verified matching39-entry diff/file lists, all acceptance areas,
the five Review Focus cases and preserved safeguards. Only after that PASS,
`review-quality` (`gpt-6.1-sol`, high) returned **QUALITY REVIEW: PASS**, with no
Critical/Important defect and two Minor findings. Each reviewer independently
verified and echoed all identities; the caller rechecked the unchanged package
hash. Both declined-to-judge lists were empty. Neither ran tests/GUI/VoiceOver,
edited files or dispatched another reviewer.

The caller checked the findings against actual code and graded their user effect:

1. **Minor, deferred — native disabled choices.** `CompanionStyle.swift:88` does
   not forward SwiftUI's enabled environment to its native radio button. In the
   assignment editor, keyboard/accessibility activation may change the transient
   draft selection during loading, saving or reconciliation. Presentation/core
   save guards remain authoritative, and the accepted save captures its account
   ID before awaiting; the observed risk is misleading interaction, not a changed
   in-flight target or authorization bypass. Follow-up should forward enabled
   state and cover disabled native activation.
2. **Minor, deferred — stale reference sentence.** `companion/README.md:178–179`
   still calls foreground focus validation pending. The unlocked observation and
   current evidence in this record supersede that sentence. Follow-up should
   align its wording with completed changed-blocker/identical-poll checks.

The selected native execution policy defers Minor findings and permits one fix
pass only for Critical/Important findings. No fix pass or repeated whole-branch
review was needed. No other findings or declined judgments were dropped. Final
closeout edits update only documentation/lifecycle; reviewed product/tests and
binary identity remain unchanged.

All eight plan tasks are complete at the approved local endpoint. The existing
checkout and branch `refactor/companion-first-redesign` are retained with local
commits; no push, merge, new worktree or later increment was started. Only this
plan's scratch workspace is removed after the committed closeout; local `.build`
images and the signed app remain available for review. Completed current fixtures
passed their own cleanup assertions; no broad cache deletion or real-state cleanup
was performed.

An existing companion process started on2026-11-25 is still running in its real
context and was left untouched. To review the rebuilt app, use its guarded
**Quit** command, resolve any genuine recovery obligation it presents, then open
`dist/Codex Project Router.app`. Closing its controls window leaves it running;
opening the bundle while that older instance is alive can show the old interface.
No force termination or automatic provider/routing change is part of delivery.

Installed Node24 and local ad-hoc signing remain prerequisites. Distribution
packaging, runtime bundling, notarization, full assistive-technology certification,
nontechnical comprehension, real-provider success and testing on every supported
macOS version remain outside this local verification's claims. No further attended
VoiceOver check is needed for this increment.
