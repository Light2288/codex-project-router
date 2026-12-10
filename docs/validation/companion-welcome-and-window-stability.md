# Companion welcome and window stability — validation

**Created:** 2026-12-10

**Updated:** 2026-12-10

**Slug:** companion-welcome-and-window-stability

**Status:** Local delivery verified; specification review passed and quality review completed with two deferred Minor test findings.

**Spec:** [Approved specification](../superpowers/specs/2026-12-10-companion-welcome-and-window-stability.md)

**Plan:** [Approved implementation plan](../superpowers/plans/2026-12-10-companion-welcome-and-window-stability.md)

## Identity and boundary

Branch: `refactor/companion-welcome-and-window-stability`, based on
`b93e9346c4e6098e2d1794d7cdc65adc4f50d7c8`. Main was safely checked against fetched
origin after both approvals and was already current. No worktree, push or merge.
Specification approval was “approved”; separate plan/method approval was
“approved, proceed with native execution”, both on 2026-12-10. Native/full
execution did not switch the parent model.

Product/test commits: `1f1a891` (welcome), `b80e042` (window), `9c7d945` (browse).
Delivered bundle: `dist/Codex Project Router.app`, rebuilt from this source.
The `companion/Sources` tree is `151cacd2692b5a4e4643300b43a97c5b3844e032`;
the unchanged Node `src` tree is `59f898088b8982273dc2e7364fd3c861bcae4c9d`.
Executable SHA-256:
`158222131c64539e6a1b42cec25e2fce8c9e0c0b34f6687b3a8cdee4067cfdd4`.
Strict signature verification passed, and all20 bundled router modules match
the current checkout. Environment: macOS27.2.1, Apple silicon, Node24.21.0.
The previous first-redesign bundle is historical evidence for its own source.

This increment clarifies welcome, preserves its save-location choice, removes
welcome's Browse entry, stabilises the main window and top-aligns/scrolls the
retained browse screen. It adds no authentication/provider/routing support.
Resume browsing, ready Projects, setup and recovery eligibility remain intact.

## Reproduction and cause

Three evidence levels are distinct:

1. The user reported sparse centered browse content and a smaller welcome window
   after returning. No before/after screen captures were supplied.
2. A read-only CoreGraphics observation of the retained earlier review copy found
   an 800×588-point outer frame. It did not inspect contents or reproduce the
   preceding navigation.
3. New tests construct the actual production RouterAppDelegate window and adopt
   its existing content view without replacing hosting or setting its frame
   between transitions. The unlocked pre-fix run reproduced 800×820 content
   shrinking to 800×560 on an equivalent welcome/browse/Back path. The retained
   resume/browse/Back route also reproduced the shrink at a manually chosen
   900×760 content size. There were four cases with 41 failing assertions.

The hosting view's default sizing options propagated each destination's minimum
and ideal size into the window. Its declared 760×680 outer minimum became
600×592 for entry or 720×672 for everyday content in the test environment.
The exact title-bar height differs from the earlier packaged observation; the
correction derives content dimensions from the actual window rather than using
a hard-coded title-bar subtraction.

A single-factor trial disabling all automatic sizing stopped the shrink, but
cleared the minimum (0×32 outer / 0×0 content); the same suite retained 21 failing
minimum assertions. The delivered correction propagates only `.minSize` from one
stable root minimum computed for the intended 760×680 outer size. It suppresses
destination ideal/max-size propagation and uses no navigation-time frame resets.
All four production-window cases then passed with no skips, covering late
checking→welcome, default/user sizes, guide, resume, projects/setup/recovery,
remembered-missing/attention and same-process close/reopen. Existing controls26
and QuitAlert20 cases also passed.

Browse layout had a separate failing measurement: its Back row started about
150 points below the content top, and a 200-row catalog had no scroll viewport.
After correcting an invalid test assumption about forcing AX focus onto a
standard SwiftUI button, the suite had 25 intended layout failures. The fix keeps
Back/header at the top and gives the list a scrollable area. All 11 then-current
redesign cases passed unlocked; project-layout6 and production-window4 passed.

An additional unattended minimum-size case verifies that scrolling reaches the
custom-location action and returns to the primary action with long feedback.
It passed1/1. The native key-input case independently passed, including Return
opening the welcome default action. Its Tab assertion establishes only that a
responder exists after the event, not that focus moved; this is a deferred Minor
coverage finding below. No VoiceOver was enabled or requested.

## Verification record

| Command / phase | Observed result |
| --- | --- |
| Baseline `npm run companion:test` | Exit0: core327 with one inherited foreign-owner privilege skip; app196 with zero skips; no failures |
| Task1 `swift test --package-path companion --filter SetupNavigationTests` | RED: five expected welcome assertions; GREEN32/32, zero failures |
| Task2 `swift test --package-path companion --filter CompanionWindowTests` | Initial locked run skipped4/4, not acceptance; after user unlocked, RED4 cases/41 failures, intermediate minimum trial4/21, final GREEN4/4 with no skips |
| Task2 compatibility | ControlsPresentation26/26 and QuitAlert20/20; no skips |
| Task3 `swift test --package-path companion --filter CompanionRedesignTests` | RED11 cases/25 intended failures after test-harness correction; GREEN11/11 unlocked; later 12-case run had two locked foreground skips, zero failures, and does not replace the unlocked evidence |
| Task3 layout/window compatibility | ProjectListLayout6/6 and CompanionWindow4/4; no skips |
| Added unattended welcome reachability | Exit0:1/1; lower storage action and primary action with long feedback reachable at minimum size |

### Current integrated sequence

These commands completed strictly in native → build → Node → package order,
without another GUI suite running. The user explicitly allowed temporary
process-scoped display/system keep-awake assertions for these checks; they ended
with the checks. No macOS setting was changed.

| Command | Current observed result |
| --- | --- |
| `npm run companion:test` | Exit0,277.519s: core327 with one inherited foreign-owner privilege skip; app206 with zero skips; zero failures |
| `npm run companion:build` | Exit0,15.817s: rebuilt and ad-hoc signed current local app; existing file-backed Security/ACL deprecation diagnostics retained |
| `npm test` | Exit0,64.046s:1,153/1,153 passed, zero failures/cancellations/skips |
| `npm run companion:package-test` | Exit0,35.208s:31/31 passed, zero failures/cancellations/skips |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | Exit0 |
| `git diff --check` and changed Markdown local-link check | Exit0; all checked local targets exist |

The final native run supersedes the earlier locked foreground skips. The
foreign-owner fixture still requires unavailable privileges; production owner
validation remains mandatory. Package checks passed their owned native Keychain,
sidecar/search-list/default-handle and process/port cleanup assertions. Deliberately
unresponsive synthetic reader cases used their existing bounded owned-process
cleanup; no unrelated process was signalled. Review results are recorded below.

### Specification-stage input repair

The initial specification reviewer returned BLOCKED before quality review:
append-only ledger checkpoints needed explicit historical labels, and the supplied
tests checked draft/browse retention and close/reopen separately rather than in
one combined sequence. No quality reviewer was dispatched for that input state.

The ledger now distinguishes its initial/locked checkpoints from current results.
The production-window close/reopen case was strengthened to pause a draft, resize,
browse, go Back, close and reopen, then assert the same frame, resumed presentation,
in-memory draft ID and persisted draft ID. The updated window suite passed4/4
without skips against unchanged product code. This adds the missing combined
coverage; it does not claim a newly reproduced runtime defect. The affected app
suite was rerun before the same final review seat continued:
`swift test --package-path companion --filter CompanionAppTests` exited0 with
206/206 passing, zero skips, in150.109s. The signed
product source/binary identity and Node/package results above remain unchanged.

## Visual/native observations

Native images are under `companion/.build/project-list-qa/`. Four
`welcome-review-contact-<appearance>.jpg` sheets show 36 images: welcome, empty
browse and unavailable browse at 760×648, 800×820 and 1000×850 content sizes in
Aqua, Dark Aqua and both native increased-contrast appearances. All four contact
sheets were directly inspected. The generated image names use AppKit's actual
`NSAppearanceNameAccessibilityAqua` and `NSAppearanceNameAccessibilityDarkAqua`.

Welcome retains its readable column and a single prominent Create action. Default
and larger sizes fit the welcome sections; the smaller height scrolls to storage
controls rather than truncating them. Browse starts near the top in both sparse
states. The dense test scrolls the final row into the actual viewport, verifies
editing remains disabled, and retains search after Back/re-entry/refresh. Native
text selection/Copy and the welcome Return action passed in the unlocked host.
Tab input was dispatched but exact focus progression was not established by its
assertion. Shared contrast and existing recovery/layout tests passed in the final
native regression run; this does not certify the whole keyboard journey.

Hosted view snapshots do not substitute for production-window frame measurements,
the packaged smoke check or human comprehension. The user has not yet reviewed
the rebuilt result. All state/backend labels shown by these fixtures are synthetic.

## Acceptance mapping

| Criterion | Evidence / boundary |
| --- | --- |
| AC-01 | Rendered approved eligibility/mixed-auth limitation; current guides; no provider/auth capability change |
| AC-02 | Adjacent save/start reassurance; retained default Create, Open and destination actions; actual Return→guide |
| AC-03 | Rendered accepted storage explanation/key-reference distinction, unchanged destination guards, minimum-size reachability |
| AC-04 | Welcome Browse absent; resume browse/Back retains draft without mutation; ready Projects retained; manual probe expectation updated but opted-in profile not run |
| AC-05 | Production delegate/hosting RED measurements and causal trials above; equivalent pre-setup and retained resume routes distinguished |
| AC-06 | Actual window frame/minimum comparisons at default and user-selected sizes, late entry, destinations, close/reopen; copied signed bundle initial frame observed |
| AC-07 | Numeric top offset, dense final-row viewport containment, minimum welcome reachability; existing guide/recovery coverage retained |
| AC-08 | Four-appearance visual inspection, native selection/keyboard observations; final app206 passed without skips; no listening claim |
| AC-09 | Zero setup commit/key access/start/provider control/confirmation counters in relevant navigation fixtures; preserved ownership/Quit cases; final package isolation/cleanup passed |
| AC-10 | Current docs, signed build and identity, verification, sequential review disposition and retained welcome result; local endpoint reached |

## Sequential final review and disposition

The sole final review seat used native execution's integrated specification →
quality gate. The initial spec input returned BLOCKED for the ledger/combined-test
issues described above; after those input repairs, a fresh specification PASS
opened quality review on the same unchanged repaired package.

- GATE_RUN_ID: `d0c41b9b-a2ad-44c6-a71d-403233088cee`
- REVIEWED_STATE_ID: `99f4bf35327d5b6862ff141070ed6da39f6e16a9-cc87a9ab-3216-4c1f-ab3b-e7e010e7ec4a`
- PACKAGE_SHA256: `6427822e01877e0b7ddb97b7c1f01446c163140f290ce58a67e7a43fc998319d`
- Reviewed range: `b93e9346c4e6098e2d1794d7cdc65adc4f50d7c8` through
  `99f4bf35327d5b6862ff141070ed6da39f6e16a9`, fourteen changed files.

`review-spec` (`gpt-6-luna`, high) returned **SPEC REVIEW: PASS**: all ten
acceptance criteria and all five Review Focus conditions addressed, no extra
scope. Only afterward, `review-quality` (`gpt-6.1-sol`, high) returned
**QUALITY REVIEW: FINDINGS — 2 Minor findings; no Important findings**. It found
no supported production defect or Critical finding. Both verified and echoed the
same three identities; the caller rechecked the unchanged package hash.

The caller checked both findings against source and retained their Minor grading:

1. **Deferred — test teardown timer:** `CompanionWindowTests.tearDown()` invalidates
   polling before closing its delegate-owned window. Close schedules another
   repeating timer; its weak callback becomes a no-op after delegate release.
   Four cases can leave these unnecessary timers until the test process exits.
   Follow-up should invalidate polling after closing the window. No product
   lifecycle or user-owned process is affected by this test-only ordering.
2. **Deferred — Tab coverage:** the new welcome keyboard case sets a first
   responder, sends Tab and checks only non-nil first responder. That does not
   prove traversal. Follow-up should assert an intended focus target and its
   keyboard interaction. The Return→guide and text-selection observations remain
   valid; comprehensive welcome Tab traversal is not claimed.

Native execution policy defers Minor findings, so no runtime fix pass or new
quality review was performed. The two earlier disabled-radio/stale-focus-sentence
Minor findings remain separate and unchanged. Post-review edits only record
disposition, evidence limits and lifecycle closeout; product/tests/build identity
remain the reviewed state.

Reviewers did not independently execute tests, inspect the GUI/contact sheets or
judge human comprehension, live-provider success, routed replies, VoiceOver
listening or untested platform/display configurations. The caller accepts that
review boundary: reviewers assess code and supplied observed evidence; these
broader outcomes remain unclaimed and the human walkthrough remains pending.

### Implementation rulings

- Layout work was prepared while an unlock was pending; the user unlocked before
  any Task3 changes, so the original task order was resumed without a runtime
  effect. The contemplated reordering's cost would have been repeated checks.
- Hosting propagates a stable minimum instead of disabling all sizing: the latter
  cleared the minimum. The risk was shared-window compatibility; production
  geometry and lifecycle tests cover the selected correction.
- The keyboard check uses native Tab/Return events instead of forcing AX focus on
  a standard SwiftUI button. The remaining weak Tab assertion is now explicitly
  deferred; Return behavior is observed rather than inferred.
- Unattended scroll reachability is separate from physical keyboard acceptance.
  The risk was overstating locked-session evidence; the final unlocked app run
  executed all206 cases without skips.
- Spec-stage ledger labeling/combined coverage was repaired within the same gate
  before quality. This added verification/review overhead without a product
  behavior change or another whole-branch quality seat.
- Declined real-world/independent-runtime judgments remain outside the evidence
  claims; the cost is that recorded synthetic/native checks cannot establish
  those broader outcomes or replace the user's next visual review.

## Isolation, lifecycle and limits

The prior retained welcome-only review child exited normally with code0/no signal.
Its supervisor recorded exit; the PID was absent and both private directory
identities matched before cleanup. No scratch Keychain had been provisioned in
that welcome-only fixture. Real settings, credentials and unrelated processes
were not reset or terminated.

During implementation, macOS locked twice. Skipped interaction checks were not
counted as native success; the user explicitly unlocked for the successful
production-window/keyboard observations and again for the final sequence. The
final run's app cases had zero skips. No settings were changed to defeat locking.

A fresh copied signed bundle was then launched as a retained child using the
documented disposable-home/Seatbelt procedure. The exact owned-PID native observer
confirmed a regular on-screen window at startup. Independent lock inspection
confirmed only its disposable instance lock; state was exactly an empty schema-1
selection and the synthetic provider bytes were unchanged. A subsequent read-only
all-window geometry listing measured its main outer frame at800×848 points,
consistent with the intended800×820 content and that packaged window's title bar.
That listing also included non-main native windows; only the main-size frame is
reported here. It does not establish what the user currently sees.

This welcome-only child is intentionally retained for the user's next review.
Its exact PID, supervisor and directory identities are recorded privately outside
Git. No Keychain is provisioned or isolated by that home, and no key-selection,
save, Start or activation action was taken in the retained copy. After the user
finishes, use guarded Quit, reap that owned child and perform identity-checked
cleanup. Do not launch the normal real-state app as a substitute for this copy.

No live-provider request, routing activation, automatic Codex restart or VoiceOver
listening occurred. A disposable home alone is never treated as Keychain isolation;
standard integration suites use their existing owned scratch Keychain procedures.
The two earlier Minor findings remain deferred and unmodified. Packaging,
subscription routing, later UX increments and broader platform certification
remain out of scope.
