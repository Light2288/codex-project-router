# Companion first redesign — validation

**Created:** 2026-12-06

**Updated:** 2026-12-08

**Slug:** companion-first-redesign

**Status:** Native and human-observed VoiceOver checks recorded; final packaged AX verification and independent review pending.

**Spec:** [Approved specification](../superpowers/specs/2026-12-06-companion-first-redesign.md)

**Plan:** [Approved implementation plan](../superpowers/plans/2026-12-06-companion-first-redesign.md)

## Identity and boundary

The redesign starts at `f63f5c188a21417a042d27b5388ebdf1feba82d6` on
`refactor/companion-first-redesign`, retaining the earlier guided-setup work.
Specification approval was “approved”; the separate plan/execution approval was
“accepted, implement with native execution”. Execution is inline/full; no parent
model switch is claimed. No worktree, push or merge was performed.

The review artifact is `dist/Codex Project Router.app`, rebuilt with the existing
installed Node 24 and local ad-hoc signing. Product source commit: `3bb434bceeeb1d00508bd7582ed7600f23aa3c13`. Its
`companion/Sources` Git tree is `7df0d6b49f9185f73e78de7f4aa31d8c2aaadaa8`.
The final rebuilt executable SHA-256 is
`7adf21a2d79f587ea8a6e06689d2803f38e13e0114aac05da0591ff6768af2ca`.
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
| Checking, welcome, remembered missing — SetupEntryView / SetupNavigation | Held inspection and superseded-result regressions; `setup-welcome-*`, `redesign-missing-setup`; selectable missing explanation; no allocation on missing inspection | Packaged welcome/missing AX observation blocked by locked session; missing package branch has not yet run |
| Resume and discard — SetupEntryView | `setup-resume-*`; schema-1 saved/new-key drafts, exact destination/identity and cleared secret; draft-conflict and no automatic replacement tests | Nontechnical understanding unobserved |
| First create / original key — AccountSetupView | Explicit suggestion consent; original and outgoing roles remain separate; scoped found/empty/denied/ambiguous lookup actions | Final foreground/VoiceOver smoke pending |
| Connection details and field errors — AccountSetupView | Native name/address entry, validation and field focus; `guide-field-error-*`, `matrix-form-error-*` in four appearances/minimum/larger sizes | Placeholder/control rendering is native; no claim of human comprehension |
| Saved and pasted keys — SavedKeyPickerView / CompanionRadioChoice | Actual native radio controls; concealed field and non-copyable secret; scoped result selection, omitted rows, lookup feedback/announcements and stale-search invalidation; `guide-paste-*`, `guide-error-*` | Observed VoiceOver announcements pending; AX assertions are not VoiceOver use |
| Default and final review — AccountSetupView | Explicit default even for one connection, full addresses/path/key roles; `guide-review-*`; back/correction and no writes before final Save | Real-provider acceptance unobserved |
| Addition, completion, import, default change — SetupSettingsView / AccountSetupView | Three rendered integration paths cover saved/pasted creation, pause/relaunch, import, later addition and separate default save; actual persisted IDs/default/checkpoints and no activation; `integrated-setup` fixture images | Editing/deletion remains excluded |
| Destination Save / Open panels — ControlsView | Native accessory selection/Copy/Cancel; actual Save callback had passed while unlocked earlier in this increment | Two foreground panel tests now explicitly skip while locked; fresh final-source run required |
| Overview next actions — RouterOverviewView | Start Off, Connect consent, explicit routed reply, known/pending/uncertain/unavailable; retained active recovery context does not hide routed check; `matrix-*-overview` | Hosted controlled backend; packaged ready check blocked |
| Activation native alert — RouterOverviewView | Actual Cancel/Return, selectable heading/message and zero activation on cancellation; provider-wide consequence and manual restart/listener dependence retained | No live Codex/provider activation performed |
| Projects, search, groups, inactive/problem details — ProjectListView | 200-project Unicode matrix in all four appearances, counts, collapsed previews, query retention through navigation/refresh, no-results/unavailable; `matrix-dense-*`, `collapsed-problems`, `expanded-inactive` | Content outside viewport verified through existing scrolling/search tests, not all rows visible simultaneously |
| Assignment sheet — ProjectAssignmentView | Native 500×440 long-label image, explicit default ID versus inherited nil, safe save/apply and pending dismissal; `assignment-long-connection`, `assignment-native-keyboard` | Physical Space-key case passed before lock on unchanged radio code; final unlocked run still required |
| Setup and Advanced — SetupSettingsView | Named connections/default, file path/Open and runtime selection; four-appearance `matrix-*-setup`; required runtime guidance outside Advanced | No connection edit/delete or automatic startup added |
| Restore/check/stop — RouterRecoveryView | Required actions outside disclosures, idle and start-only exceptions, separate port/child results; four-appearance `matrix-*-recovery`; long-feedback recovery remains reachable | Foreground changed-blocker focus check currently skipped |
| Manual recovery and external listener — RouterRecoveryView | Current blocker reveals manual details; retained original context, exact local paths, no adoption/stop/retry/lock deletion; core evidence permutations retained | No real listener was signalled |
| Uncertain save / created but unlinked — RouterRecoveryView / AccountSetupView | Existing receipt, phase and identity shown after explicit recovery navigation; reconcile action only; no duplicate creation invitation | Synthetic interrupted receipts, not a real partial user save |
| Close and unfinished work alert — SetupNavigation / RouterAppDelegate | Native Escape/decision, failed pause, cancel/discard/reopen; shared single-flight close path; `setup-close-*` and existing native tests | Final broad run records current outcomes below |
| Blocked Quit alert and current target — QuitAlert / QuitGuidance / RouterAppDelegate | Actual held NSAlert, evidence changed while open, native button opens current manual recovery task with no retry/mutation; repeated Quit/cancel/Return/Escape and safe idle exceptions | Simulated Return on one held alert stalled under lock; test changed to native NSButton click, existing keyboard checks retained; foreground refocus/identical-poll check pending |
| Menu-bar, Dock, minimize and return — RouterApp / RouterAppDelegate | Owned-window delegate tests preserve regular/accessory presence, close leaves owned router running, minimize/reopen same window | Live foreground menu-bar/VoiceOver smoke pending |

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
accessibility announcements are exercised. Observed VoiceOver reading order,
spoken results and recovery focus remain **unobserved**, because
`CGSSessionScreenIsLocked=true` and the session is off-console. Foreground keyboard
and remote native-panel acceptance is pending, not waived by explicit skips.

## Command and failure record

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
| Final `npm run companion:test` | Exit0:327 core cases with1 inherited ownership-privilege skip,196 app cases with5 locked-session skips, zero failures. The earlier shared-deadline regression passed in this full run |
| Final `npm run companion:build` | Exit0: rebuilt/ad-hoc signed the current source; existing Security/ACL deprecation warnings |
| Final `npm test` | Exit1:1,154 tests;1,152 pass,2 fail,0 skip. The two failures are the same locked packaged welcome/ready AX checks |
| Final `npm run companion:package-test` | Exit1:32 tests;30 pass,2 locked AX failures,0 skip. Remembered-missing and return-navigation remain unobserved |
| Final `git diff --check` | Exit0 |

The earlier locked held-alert test process was sampled waiting in the main run
loop and only its positively owned test PIDs were terminated. No product change
was made to accommodate the lock. Failed logs are retained in this plan's local
scratch workspace until closeout. Timing may include Mac sleep/lock pauses.

## Acceptance mapping

“Covered” refers to the stated synthetic/hosted evidence, not complete acceptance
where the listed native/environmental work remains pending.

| Criterion | Evidence / remaining boundary |
| --- | --- |
| AC-01 | Inventory above; connected view/navigation tests; packaged/menu-bar smoke pending |
| AC-02 | SetupNavigation held/late/superseded inspection regressions and checking state |
| AC-03 | Missing versus invalid/unavailable/recovery tests; packaged missing pending |
| AC-04 | Welcome images, native entry actions and purpose/concept copy |
| AC-05 | Common connection vocabulary, original/default/key-role tests; comprehension unobserved |
| AC-06 | Flow/navigation/action tests, explicit native panels; final foreground panels pending |
| AC-07 | Scoped lookup/action outcomes, original-key consent and stale-result tests |
| AC-08 | Concealed entry, method switching, native add-only scratch integration and cleanup |
| AC-09 | Local field errors/focus and review/default/save boundaries |
| AC-10 | Schema1 drafts, native pause/relaunch/discard, saved-cleanup/interrupted-receipt tests |
| AC-11 | Rendered import/add/default persistence and existing core eligibility tests |
| AC-12 | Project presentation/layout200, Unicode and query/pin regression tests |
| AC-13 | Editor identity/default/live/Off/dismissal tests; final physical keyboard pending |
| AC-14 | Controls nextStep and actual Start/Connect/explicit routed-response native actions |
| AC-15 | Mode/pending/default divergence/original exceptions tested without reply inference |
| AC-16 | Core lifecycle guards and visible Recovery task; no eligibility relaxation |
| AC-17 | QuitAlert/Guidance/delegate/close tests; final changed-blocker focus pending |
| AC-18 | Runtime, receipts, unsafe journal, uncertain operations/listener/controller cases |
| AC-19 | Native four-appearance/minimum/larger matrix, long editor and200 projects inspected |
| AC-20 | Resolved text/focus contrast tests; native appearances; actual global preference toggling unobserved |
| AC-21 | Native selection, radio/fields/search/dialog tests; final keyboard/VoiceOver pending |
| AC-22 | Full Swift regression zero failures; Node1,152/1,154 and package30/32 with locked native failures; no Node/credential/schema semantics changed |
| AC-23 | Inventory separates model, hosted, packaged and unobserved comprehension/provider evidence |
| AC-24 | Companion reference, operating guide and root menu-label instructions updated |
| AC-25 | Current local build exists and sequence ran; package/native acceptance and independent final review remain pending |
| AC-26 | Private fixtures and local-only branch preserved; final closeout pending |

## Remaining work before verified delivery

Unlock the Mac and leave the session available for foreground checks. Rerun the
required panel, keyboard and changed-blocker focus tests, inspect exact packaged
welcome/ready/missing return use, and perform the owned-app VoiceOver smoke. Then
repeat the prescribed sequential verification and complete independent specification/
quality review, record the current source/build identity and clean only owned
scratch artifacts. No real-provider run or nontechnical usability acceptance is
claimed or required as a substitute for those native checks.

## Execution handoff

Tasks1–6 are committed and complete. Task7 has implemented/committed native and
packaged checks, but its foreground acceptance is incomplete. Task8 usage docs
and the initial final verification sequence are complete; verified delivery and
independent review remain pending. The personal sequential final review gate has
not been started, because the required native evidence is unavailable. No review
pass, final acceptance or branch-finish claim is made.

Implementation-order rulings: project list state hoisting moved from Task4 to
Task1 to avoid losing query/disclosure state when the root gained destinations
(cost if wrong: earlier call-site churn). Documentation and sequential checks
continued during the lock (cost if wrong: refresh evidence/docs after any unlocked
fix). Scope and safeguards were preserved. No deferred review minors have been
recorded; independent review has not run.

Keep this plan's scratch ledger/logs until the final review is resolved. The
locked held-alert run was terminated; any uncertain leftover synthetic directory
must be inspected by exact identity before cleanup, never by deleting a broad
Caches/temp pattern. All completed native Keychain/package fixture cleanup
assertions passed. The rebuilt app is available locally, with verification still
incomplete. Do not push, merge or start another increment.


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

VoiceOver is enabled. Its AppleScript cursor/phrase/caption access returned
unsupported/no-object errors on this macOS; native reader-window queries also
returned AXCannotComplete. Attempts are failed probes, not spoken-output evidence.
One initial attempt was interrupted when the user accidentally stopped VoiceOver;
the same interface failures also occurred with it active. The new explicit
`testVoiceOverObservationFixture` presents only synthetic production views,
native saved-key lookup feedback and recovery guidance for actual listening. Its
normal-suite skip is intentional; a fixture pass proves integrity, not that the
speech was understood or even output. The listening observation is recorded
separately when received. No scripting-security preference was enabled.

To repeat that observation, enable VoiceOver, create a command file named
`voiceover-stage` in this plan's `.superpowers/sdd/` directory with `navigation`,
and run:

```sh
ROUTER_VOICEOVER_STAGE_FILE="$PWD/.superpowers/sdd/2026-12-06-companion-first-redesign/voiceover-stage" \
  swift test --package-path companion --filter CompanionRedesignTests/testVoiceOverObservationFixture
```

Wait for `voiceover-stage.ready` (SwiftPM buffers test stdout), then write `result`,
`recovery`, and finally `done`, allowing time to listen at each stage. The fixture
preserves initial app activation and VoiceOver state, creates no key, starts no
router and does not confirm a reply or Quit. Its1800-second bound accommodates
interactive observation. The readiness signal is removed on normal cleanup.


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
from that fixture integrity result. Normal automated suites keep the manual
observation fixture explicitly skipped; it is not an automatic VoiceOver pass.

This is a representative screen-reader smoke check, not full assistive-technology
certification, a nontechnical usability study, or real-provider validation. The
native keyboard/Copy/focus/role checks cover additional controls programmatically.


### Current closing-check prerequisite

The closing sequence passed Swift327 core +197 app cases with no failures (one
inherited privileged-owner fixture skip and one explicit manual-observation host
skip), rebuilt/signed the current app, then failed the two native packaged-window
cases in both `npm test` and `companion:package-test` while VoiceOver was off.
The other1,152 Node tests and30 package tests passed. The probe reports
`AXManualAccessibility=-25205`, `AXEnhancedUserInterface=-25208`, and an empty
window tree on this macOS. A real AX observer and three supported notification
registrations returned success but did not expose SwiftUI's window tree; that
experimental scaffolding was removed. Repeated flag-setting did not help either.
The earlier32/32 package pass occurred with VoiceOver active.

Use an unlocked session with VoiceOver enabled for the final native AX checks on
this Mac. This is a test-observation prerequisite, not a production requirement
for ordinary app use. Programmatic VoiceOver startup was attempted but did not
enable the service; the user was asked to enable it again. No further listening
report is needed. Re-run the required sequence, record its configured environment
and results, then complete the one independent final review gate. Until then,
this record does not claim verified delivery or an independent review pass.

Current product source is commit `e0e2813` with `companion/Sources` tree
`bce2340c1e6666bd2f2ab93c682f7f8ad014e54f`. Current local executable SHA-256:
`070ed823462d2fc85de9331b9d4d6285e18a82db45a4ebb9345397bdf4188283`.
Only test-observation and validation notes changed after that rebuild.
