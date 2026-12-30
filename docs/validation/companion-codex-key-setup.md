# Companion Codex key setup validation

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Current status:** Completed locally with the user's explicit Tab/Space
verification deferral. The full automated sequence and sequential specification
and quality reviews passed. The fresh signed synthetic app is open on unconfirmed
Step 1 for human review. No push or merge occurred. Historical failed checkpoints
remain qualified below; they are not the latest result.

## Scope and authorization

The user confirmed scope/design, separately approved the
[specification](../superpowers/specs/2026-12-15-companion-codex-key-setup.md), then
separately approved the [plan](../superpowers/plans/2026-12-15-companion-codex-key-setup.md)
with “plan approved”. Native inline/full execution preserves the existing checkout
and preceding local increments. No parent-model switch occurred.

Dependency baseline: `6a2f50560c3b312bd0f9418d6b8d1170eede6187`. Approved artifacts were
committed as `126c2a5` before product edits. Implementation is on
`refactor/companion-codex-key-setup`, including `b0a0ab8` (first-step explanation),
`848e2d6` (shared search) and `75a0b5f` (prerequisite guidance). Main was fetched
without force before branching; no unrelated work was merged. No push or merge
is authorized.

## Behavior and focused evidence

- Incoming Codex authentication remains distinct from outgoing project/default
  connections. Finding a candidate requires separate confirmation. Manual choice
  is initially collapsed and does not search merely by opening.
- The shared picker explains exact optional Service/Account filters and shows
  options before Search. A native existing-file chooser supplies the same scoped
  path as direct entry. Cancellation preserves prior results/reference; delayed
  searches and chooser callbacks cannot overwrite changed roles or context.
- Primary feedback distinguishes no default Keychain, access failure,
  cancellation, unsupported scope, ambiguity and successful zero matches. Raw
  native status is selectable in secondary Technical details.
- Initial provider problems receive conditional prerequisite advice with a
  recheck. The original error and operational/private-state/recovery priority
  remain. Pausing saves an unfinished non-secret draft; pasted values clear.
- Native testing exposed an existing lazy-handle case: `SecKeychainOpen` accepted
  a public ordinary file and metadata returned an empty list. A direct native
  probe returned `errSecInvalidKeychain` from `SecKeychainGetStatus` for that file
  and success for an owned Keychain. The approved ordinary-file regression first
  failed, then passed after adding status validation to the existing native open
  boundary. No unlocked-state flag, new query scope, provider method or public
  protocol was introduced. Other native errors propagate.

| Focused check | Observed result |
| --- | --- |
| Task1 action RED → GREEN | 20 cases; missing disclosure/hierarchy/footer assertions failed before implementation, then 20/20 passed |
| Task1 compatibility | Flow 18/18; navigation 33/33; zero skips |
| Task2 feedback RED → GREEN | 14 cases; missing-default/cancellation assertions failed first, then 14/14 passed |
| Task2 native action final | 26/26, zero failures/skips, 66.913s |
| Task3 navigation RED → GREEN | Missing conditional help failed first; final 35/35, zero skips |
| Task3 compatibility | Controls presentation 26/26; guarded Quit 20/20; zero skips |
| Real Node/native Keychain integration | 5/5, zero failures/skips, 30.242s |

The real integration exercises automatic suggestion/confirmation, native manual
selection of the exact owned file, ordinary-file rejection without fallback,
missing/unsupported synthetic provider configuration and recovery through recheck,
saved/pasted completion, import, pause/relaunch and later additions. Provider
bytes and default Keychain handle/search-list preservation are checked. No Start,
activation or provider request is performed.

## Native presentation and evidence limits

Task2 captured 32 states across Aqua, Dark Aqua and both increased-contrast
appearances, at 600×560 and 800×820. Automatic success/failure, expanded options,
long space/Unicode paths, manual results and footer were inspected directly via a
contact sheet and representative full-size captures. Long informational paths
wrap; direct-entry fields retain native horizontal editing. The final native
suite repeated these captures after Task3's prerequisite paragraph; the refreshed
contact sheet and representative full-size images were inspected again.

The native disclosure's accessibility hit bounds extend into the leading scroll
margin, while its visible triangle/label are inside. Geometry therefore checks
full window containment plus vertical scroll containment for that disclosure;
text/results retain full viewport containment. Direct visual inspection supplies
the remaining horizontal evidence.

Technical-detail and scoped-path selection/Copy, with clipboard restoration,
pass. AX Press checks do not establish keyboard activation. The in-process
synthetic focus attempt could not reliably transfer keyboard focus between
SwiftUI controls; its experimental product changes were removed. The signed app
accepted Command-Shift-G and Return through actual folder/file navigation, and
Return invoked the guide's native default action. Ordinary Tab did not reach
controls with macOS Keyboard navigation Off (`AppleKeyboardUIMode=0`). A separate
child with the process-only Cocoa argument did not establish Tab/Space control
activation either. The user explicitly said “defer those checks” on 2026-12-15. Tab/Space control
activation therefore remains unverified by agreement. No global preference was
changed; Keyboard navigation remains Off. VoiceOver was not enabled
or requested; no listening result is inferred.

A test-scaffolding crash before NSApplication initialization left one owned public
fixture. Recovery positively identified the exact private root, its synthetic
provider/reference and the single public metadata item, rechecked file/directory
identities, deleted only that native Keychain/search-list entry and verified the
default handle and other search-list entries. Cleanup completed; real credentials
were neither retrieved nor changed. Subsequent fixtures clean up normally.

## Final integrated commands

Run serially on final source/tests; record actual exits and decisive counts.

| Command | Latest result |
| --- | --- |
| `npm run companion:test` | Exit 0; core 327 executed with one inherited foreign-owner privilege skip, zero failures; app 220/220, zero skips; 329.051s total |
| `npm run companion:build` | Exit 0; rebuilt and ad-hoc signed; 17.202s |
| `npm test` | Exit 0; 1,153/1,153, no failures/cancellations/skips; 63.204s |
| `npm run companion:package-test` | Exit 0; 31/31, no failures/cancellations/skips; 32.241s |
| `node --check src/cli.js` | Exit 0; 0.030s |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | Exit 0; original and copied signed bundles |
| `git diff --check` and changed-document local links | Exit 0; local links resolved; repeated at documentation closeout |

Built companion source tree: `3a10f90fafed0f8b32c74c2728d7074b28951e0b`.
Node `src` tree: `59f898088b8982273dc2e7364fd3c861bcae4c9d`.
Executable SHA-256:
`ec2b76f5fb6bcb465f351bb066285862f8ea63e64bedf1d13f89ab37dd3f45f0`.
All 20 bundled router modules are byte-equal to checkout source. The copied app
has the same executable hash and passes strict codesign verification.
Existing file-backed Security/ACL deprecation warnings are an intentional retained
compatibility cost.

## Retained human review and feedback

The signed app is copied outside the checkout. Separate canonical Caches homes
and a positively owned disposable Keychain contain only public synthetic state.
The recognised helper explicitly names that file. Seatbelt denies the real
Codex/router and lexical/resolved checkout paths plus outbound network. Native
window observation and lsof verified the exact child and disposable instance lock,
with no normal-home lock, empty initial selection and byte-exact provider.

Verification child PID 4352 found the owned item automatically and manually,
confirmed the incoming reference, and exercised actual native file navigation.
Quit → Finish later returned exit 0/no signal and was reaped by its retained
supervisor. Its provider stayed byte-identical and only an unfinished draft was
saved; no runnable setup or Start/activation occurred. The separate keyboard-only child PID 7586 also exited normally through
Quit → Finish later (exit 0/no signal) and was reaped. Its process-only Cocoa
argument did not establish the deferred checks. Finish later first left the resume
view; a second ordinary Quit exited. This one-session observation is recorded
without assigning a product cause; no recovery guard was bypassed. The owned Keychain remains with
its retained helper. The fresh human-review child PID 27794 is open on unconfirmed Step 1. Through
the ordinary native chooser, the operator preselected only the owned Keychain
file. A final collapse/reopen check showed that the chosen location resets to the
default when this alternative is reconstructed. The operator selected the owned
file again and left the manual alternative **open** to preserve its safe scope.
This is a verified minor presentation-state issue, discovered after the frozen
review, and remains deferred. No search, suggestion, confirmation,
final Save or Start occurred in that child. This is operator assistance, not a
user-completed task. Its exact home/instance lock, unchanged provider, initial
empty selection and copied executable hash were independently verified.

Private manifests retain copied-bundle/hash, root/home file identities, explicit
synthetic reference, dependent PIDs, supervisor/session ownership and native
cleanup helper. These remain outside Git until all dependent children exit and
identity-checked cleanup is complete. HOME overrides alone do not isolate
Keychain. No real credential value was retrieved.

The welcome screen was accepted by the user before this increment. They
independently chose Create a new setup and expected a step-by-step guide. Their
original first-step observations covered unclear purpose/key roles, competing
headings/manual actions, pause consequences, assumed prerequisites, unexplained
lookup failures and advanced fields placed after Search. Those observations
motivated this scope; the revised screen is not yet a human usability success.
Any operator-prepared manual location must be recorded as assistance, with no
search/confirmation counted as the user's independent action. Later screens and
real-provider routing remain outside this review checkpoint.

## Final review and endpoint

The sole integrated final gate passed both sequential stages on identical frozen
package bytes. Review range: dependency `6a2f505` through product commit
`ce0cadd8b1ba6109ceb84f5435d8b3ac5c59f939`, plus the explicitly identified
tracked documentation updates recording the user-directed verification exception.

- GATE_RUN_ID: `0d2977b5-1df9-478e-a872-adf56d6893f6`
- REVIEWED_STATE_ID: `ce0cadd8b1ba6109ceb84f5435d8b3ac5c59f939-docs-8a1c3db03d1fa796-3e20c936-27f2-4ff9-b069-94f04553f729`
- PACKAGE_SHA256: `623a7aebd949f99566e7ea213695203a6e2c9b51c1ed8afd20698fc9309da894`

Specification review (`gpt-6-luna`) returned PASS before quality
(`gpt-6.1-sol`), which returned PASS with no code findings. Both recomputed and
echoed the package identities. No Critical/Important fix pass or repeated final
review was needed. Their evidence assessment does not claim rerunning suites,
user comprehension, real-provider success or the deferred keyboard checks.

The parent dispositions of the quality review's declined judgments are:

- Honor the explicit Tab/Space deferral; a possible keyboard-accessibility issue
  remains undiscovered until those checks are performed.
- Keep the reviewed code after the one-session extra-Quit observation: progress
  was preserved and a second normal Quit exited; cause/repeatability and relation
  to this contribution are unproven. Treat the extra action as a minor lifecycle
  investigation. If broader than this observation, that issue remains open until
  separately investigated.
- Deliver the prepared screen for the next human review without counting native
  operation as comprehension. Wording/navigation uncertainty remains until the
  user reports their interpretation and experience.

## Execution decisions and remaining limits

These decisions preserve the approved scope; none starts another increment.
They include the post-gate fixture-only presentation adjustment below.

1. After Quit, check retained supervisor/PID evidence rather than retrieving the
   app through CUA, which can relaunch it with the normal home. If this safeguard
   is wrong, normal-home inspection or another launch could disturb the review.
2. For native disclosure hit bounds, combine full window containment, vertical
   scroll containment and direct visual inspection. Horizontal disclosure clipping
   therefore relies partly on manual evidence.
3. Replace the harness's unreliable synthetic focus transfer with direct native
   app checks, then honor the user's explicit remaining Tab/Space deferral. A
   keyboard-accessibility issue may remain undiscovered; no pass is inferred.
4. In the stale chooser test, select the owned row, change role, then perform
   actual native Open. Late acceptance is covered; browsing specifically after
   unrelated guide navigation is not established.
5. Reject lazy invalid Keychain handles with a native status check. If a supported
   file is rejected by that native status, it becomes unavailable. Owned valid-key
   integration and full suites passed with this check.
6. Keep the retained manual alternative open with its owned location selected,
   because collapsing it resets the location. This changes fixture presentation
   and cannot establish independent discovery of the collapsed alternative; it
   avoids a post-review product edit and an unintended default search.

Private review package/reports, exact command logs, identity receipts, native
cleanup evidence and all 32 layout captures are retained with the owned review
fixture. Final closeout changes only lifecycle/validation documentation, preserving
the reviewed product source tree and signed binary.

Previously deferred minors remain: transient native radio draft changes while
disabled (save guards intact), the unrelated stale README focus sentence, the
test-teardown timer and the weak inherited Tab assertion. The one-session extra
Quit investigation above and the verified manual-location reset on collapse are
also deferred. No later increment,
push or merge begins at completion. Stop with the verified first step available
for the user's screen-by-screen review.
