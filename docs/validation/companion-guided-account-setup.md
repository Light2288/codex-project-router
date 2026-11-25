# Companion guided account setup — validation

Created: 2026-11-25
Updated: 2026-11-25

Status: **COMPLETE — VERIFIED AND REVIEWED**. The rendered saved-key, pasted-key
and import paths, native destination callback, signed clean welcome and ready
controls pass. The final ordered native/build/full Node/package/whitespace sequence
passes, and the sole sequential whole-branch specification then quality review
passes with no quality findings. One native ownership fixture is privilege-dependent
and skipped; all required package cases pass with zero skips. This increment is
ready for the user's merge and fresh walkthrough, with the limits below retained.

The approved [specification](../superpowers/specs/2026-11-25-companion-guided-account-setup.md)
and [plan](../superpowers/plans/2026-11-25-companion-guided-account-setup.md) govern this
increment. Its endpoint is ready to start, with explicit Start/activation and the
user's later fresh walkthrough separate. No push, merge or subsequent increment
is authorized by this delivery.

## Product and artifact identity

| Item | State at this documentation checkpoint |
| --- | --- |
| Branch | `feat/companion-guided-account-setup` |
| Original product baseline | `68d4b93c999e935b92f760141e9971e5b6af4d97` |
| Approved artifacts | `ede6d04` |
| Product changes | `59762b9`, `633619d`, `04fb8c8`, `a08a828`, `782c448`, `5f0f249`, `6eeeebf`, `c342471`, `4b2b649`, `214afce` |
| Current committed product | `214afce` — captured-selection save guard |
| Task 7 integration/test changes | `1139d6eed999fc798856b3cd41e0ea3254be499a` — seven test/helper files; no production-source changes |
| Signed bundle | `dist/Codex Project Router.app`; fresh ad-hoc signed build on product source `214afce97d069bf9ae4d5fa9fe5bb9724b9078d2`, unchanged by the test commit |
| Signed executable SHA-256 | `1e2815cfeb988bf1a3ca51352ee8152b2024f148ef7f3af15c521243e54d1bad` |
| Platform | Local Apple silicon; observed macOS 27.2.1; declared macOS 14 minimum is not an all-version verification claim |
| Documentation | `2f8fe918cfac57098898083374fe5cadd2943e22` — guided setup usage, isolation and validation |
| Final review and delivery | Specification PASS, then quality PASS with findings NONE on reviewed HEAD `2f8fe918cfac57098898083374fe5cadd2943e22`; ready for user merge/fresh walkthrough |

## Evidence boundaries

The real rendered integration fixture uses production `ControlsView`, shared guide,
`SetupNavigation`, `AccountSetupController`, `ProcessBackend`, the actual Node bridge
and production native Security APIs. Its private canonical Caches root contains
only synthetic Codex/provider/configuration state and a positively owned disposable
file-backed Keychain. It never starts the router, invokes the provider helper,
changes real provider settings or sends a real-provider request.

The signed package probe independently used the production native default-path
lookup and queried that exact supported default with unique absent synthetic
filters. Actual System-Keychain membership in the native search list was observed;
the System Keychain was not queried or changed. Explicit owned-Keychain metadata,
creation, duplicate rejection and the bundled fixed reader passed. Controlled
Security/controller tests cover unsupported/denied/ambiguous/omitted rows and
whole-query failures; those are deterministic fault coverage, not observed native
consent denial. The default query's synthetic filters prove scope and empty-result
handling without enumerating real items; they do not independently demonstrate
an unfiltered live-user listing.

Native creation plus the bundled reader establishes fixture reader compatibility.
The native probe is a separate executable: this does not prove packaged-app consent
identity or every future consent prompt. Thirteen intentional file-backed
Security deprecation diagnostics were observed in the passing focused package run.
The native foreign-owner fixture requires a privilege unavailable to uid 501 and
has one documented environmental skip; ownership enforcement was not weakened.
All 32 required package cases passed with zero skips in final verification.

## Executed evidence

All reported native/GUI/package runs were sequential. Logs and raw diagnostic
iterations remain private in the ignored task workspace; this committed record
contains sanitized outcomes. Earlier failed runs remain failures.

| Exact command | Verified result at checkpoint |
| --- | --- |
| `swift test --package-path companion --filter GuidedSetupIntegrationTests` | Exit 0; 3 tests, 0 failures, 18.010 s. Saved-key setup, pasted-key pause/relaunch/final creation, exact legacy import |
| `node --test --test-name-pattern='relocated signed app runs bundled inspection' test/companion-package.test.js` | Exit 0; 1 case, 0 failures, 0 skips, 19.517 s. Bundled/native Keychain, reader and retained routing/import/assignment/lifecycle probes |
| `node --test --test-name-pattern='native clean signed\|native relocated app' test/companion-package.test.js` | Exit 1 overall; 1 pass, 1 failure, 0 skips, 14.120 s. Ready controls passed; clean welcome failed before canonical-home fixture correction |
| `swift build --package-path companion --build-tests` | Exit 0, no diagnostics after fixture preconcurrency import; compilation does not prove native Save |
| `npm run companion:build` (earlier run) | Exit 0; local ad-hoc signed app produced; final sequence below rebuilds the same product state |
| Explicit 15-file non-package Node test command | Exit 0; 1122 passed, 0 failures, 0 skips, 63.766 s. This was not `npm test` |
| `node --check test/companion-package.test.js` | Exit 0 after canonical-home fixture correction |
| `git diff --check` (earlier checkpoint) | Exit 0; later final sequence also passes |

The 15-file command above was:

```sh
node --test test/account-setup.test.js test/activation.test.js test/admission-diagnostics.test.js test/cli.test.js test/companion-cli.test.js test/companion.test.js test/config-identity.test.js test/credentials.test.js test/managed-serve.test.js test/project-activity.test.js test/project-assignments.test.js test/proxy.test.js test/request-metadata.test.js test/title-policy.test.js test/title-state.test.js
```

Task 5's whole native run exited 1: core 319 tests, one ownership skip, zero
failures; app 146 tests, one native Save-panel failure. Task 6's whole native run
also exited 1: 496 combined tests, one ownership skip and the native Save failure.
Focused later regressions passed, including the captured-selection fix. These
failed runs remain historical even though the later final whole native run passes.

The final same-state sequence ran sequentially in this exact order, without
another native/GUI runner. Product sources remained at `214afce`:

| Exact command | Exit / decisive final result |
| --- | --- |
| `npm run companion:test` | 0; CompanionCore 327 cases, one inherited ownership-fixture skip, zero failures (122.278 s); CompanionApp 174 cases, zero skips/failures (87.510 s). Total 501 cases, 500 pass and one skip |
| `npm run companion:build` | 0; current ad-hoc signed bundle, seven retained Security API deprecation diagnostics only |
| `npm test` | 0; 1154 passed, zero failures/skips, 63.514 s, including package cases |
| `npm run companion:package-test` | 0; 32 passed, zero failures/skips, 36.697 s |
| `git diff --check` | 0; no output |

The native skip is
`SetupWorkspaceStoreTests.testForeignOwnedEvidenceIsRejectedWhenFixtureCanSetOwnership`:
the unprivileged fixture cannot change file ownership. Production uid validation
remains enforced. This is distinct from the required package cases, all of which
executed. The standalone native package harness emits 13 intentional Security
API deprecation diagnostics; the signed app build emits seven.

The focused final native callback command,
`swift test --package-path companion --filter AccountSetupActionTests.testNativeDestinationConfirmationInvokesExistingSelectionCallback`,
passed one case with zero failures in 7.327 s. The first corrected clean-welcome
command, `node --test --test-name-pattern='native clean signed' test/companion-package.test.js`,
passed one case with zero failures/skips in 1.709 s; both final package executions
then repeated that signed welcome and ready-content proof. No suites were repeated
solely to transfer this evidence into documentation.

## Development failure ledger

Earlier expected RED cases drove timing recognition, scoped search, private draft
publication, guided navigation/secret lifetime, custom-location retention and
captured-selection guards. Those failures remain regression evidence; focused
GREEN results do not erase the failed full runs above. Task 1's initial `npm test`
failed one package source-equality case because the ignored signed bundle was
stale (1150 passes, one failure); rebuilding then rerunning passed 1151/1151.

Task 7's additional failed iterations are retained here separately:

| Exact command / investigation | Failed results retained |
| --- | --- |
| `swift test --package-path companion --filter GuidedSetupIntegrationTests` | First compile failed: nonexistent `.defaultChoice`; next run had two tests/five assertions from radio return-value and retained fixture-lock assumptions. Corrected fixtures subsequently passed two cases, then all three strengthened cases |
| `swift test --package-path companion --filter AccountSetupActionTests.testNativeDestinationConfirmationInvokesExistingSelectionCallback` | Before unlock: seven runs exited 1 (one missing-AX assertion; external timeout with unwind `InvalidTransition`; then five four-assertion failures across event-loop, structure, keyboard/settle/directory attempts). No Save success inferred |
| Same native Save command after unlock | Eleven failed iterations: actual public destination, collapsed directory preparation, missing Go to Folder sheet, an uninitialized-NSApp signal-5 crash, failed navigation after initialization, full-path filename normalization, missing sheet with key/focus, chooser-structure investigation, synchronous disclosure -25204, then locked-session panel discovery. Later asynchronous attempt also failed; final callback scope and independent navigation proof are recorded below |
| Same native Save command during final unlocked interval | Two exit-1 runs: background disclosure/Save selected Documents and failed privateState (three assertions, 16.785 s); canonical mutable-state correction then produced the normal pending callback but failed two strict requested-folder URL assertions (16.550 s). Post-show folder-setting workaround removed |
| `node --test --test-name-pattern='native destination Save' test/companion-package.test.js` | Three exit-1 runs: unavailable welcome AX, menu-only/root-aliased window, unsuccessful activation experiment; zero skips. This fixture was renamed to the current clean-welcome case |
| `node --test --test-name-pattern='native clean signed' test/companion-package.test.js` | Exit 1 compile error (ScreenCaptureKit Void/CGImage overload), then exit 1 SIGABRT/CoreGraphics initialization assertion; removed capture experiment |
| `node --test --test-name-pattern='native clean signed\|native relocated app' test/companion-package.test.js` | Exit 1: one ready pass, one clean-welcome failure, zero skips; later corrected canonical-home welcome and both final package executions passed |

## Native failure history and corrective evidence

`AccountSetupActionTests.testNativeDestinationConfirmationInvokesExistingSelectionCallback`
now passes within the explicit scope below. Initially self/external AX saw
application-root aliases in place of actual windows; read-only session evidence established that macOS was
locked. Supported-name/Return and directory experiments did not accept the panel.
An owned-window-only ScreenCaptureKit experiment failed compilation, then hit a
CoreGraphics initialization assertion; it was removed, with no content assertion,
whole-desktop/unrelated-window capture or shipped workaround.

After the user unlocked, genuine AX filename/Save actions worked, but native Save
selected Documents and production correctly rejected the public destination.
Collapsed-panel directory setters, Go to Folder attempts and full-path filename
experiments did not resolve it; one activation experiment first crashed because
NSApp was uninitialized, and was removed after initialization still failed to
navigate. Synchronous self-process disclosure returned `cannotComplete` (-25204).
A subsequent asynchronous disclosure/Save attempt genuinely closed the panel but
still selected Documents. Moving mutable fixture state to canonical Caches fixed
the private-state rejection; it did not make post-show `directoryURL` navigate the
remote browser. Those failed runs remain in the ledger above. All post-show
folder/disclosure workarounds were removed. No direct callback, fake completion,
widened deadline or skip substitutes for observed native completion.

### Final native callback and separate folder-navigation proof

The in-process callback test independently captures the panel's actual initial
folder before choosing a unique filename. It checks canonical owner-only 0700
directory metadata, folder identity and absent candidate/fixed receipt/lease names
using `lstat`, without reading displayed-folder file contents. Its mutable provider,
journal and preview state remain in the fixture's owned canonical Caches root.
Guarded fake Security asserts zero metadata queries, default discovery or creation.
The real AX filename setter and Save action produce the exact normal pending-guide
callback, final native URL and closed panel. Active selection, owned provider and
journal bytes remain unchanged; no configuration/receipt/file, commit, Start or
activation occurs. It does not perform final guide Save in the displayed folder.
**Physical folder navigation is not established by this in-process test.**

A separate standalone native diagnosis establishes folder navigation on an owned
normally launched `.app`. Direct test-style processes remained inactive/non-key
even with regular activation policy and a normal AppKit event loop. An owned app
launched via LaunchServices became active/key; an already trusted external AX
controller independently verified its exact bundle/PID, foreground status, native
panel/control ownership and event-posting access. PID-targeted Command-Shift-G
still failed and the app cancelled itself at its eight-second watchdog. Changing
only to foreground HID delivery opened a positively identified Go to Folder sheet.
Only that sheet's known path field received the owned canonical directory, then
foreground Return navigated it. The known filename field and Save button produced
ordinary `NSSavePanel.begin` OK completion with exact owned URL, closed panel and
no file creation. No URL injection/property navigation or callback invocation was
used. AXPress returned `cannotComplete` (-25204) while the normal completion
succeeded; this is not reported as AX success. Remote-element destruction is a
possible explanation, not independently proven. This standalone proof does not
claim an integrated foreground navigation route in XCTest or a human walkthrough.

One early diagnostic made an input mistake: after no Go to Folder sheet appeared,
a broad own-panel text-field fallback sent one AXValue setter to a browser-row
field; it returned success, followed by a PID-targeted Return while inactive. The
original directory still existed in a Boolean check; no rename or selected-file
creation was evidenced. Unrelated filesystem metadata preservation cannot be
proven from that check. The fallback was removed, browser-row values were sanitized
from logs, and all later path input required a positively identified Go to Folder
sheet. No blind rollback or broader filesystem inspection was attempted. This
limited diagnostic observation is separate from the exact owned-target final proof.

The clean signed welcome failed while unlocked with `setup-welcome-missing`;
ready native controls passed in the same run. An independent non-GUI production-core
probe isolated the cause without relaxing product guards:

| Disposable-home kind | Actual production workspace result |
| --- | --- |
| Temporary-directory spelling normalized by Foundation | Load failed; canonical and descriptor match false |
| Canonical Caches directory | Load passed; canonical and descriptor match true |

The clean fixture now allocates its home beneath canonical `realpath(~/Library/Caches)`
and preserves all real-home/source/network denial, exact-PID window/lock evidence,
initial absence, bounded startup, child reaping and identity-checked cleanup.
Its corrected native welcome and both final package executions passed. This is
a fixture correction; production path/privacy guards are unchanged.

## Acceptance map

Rows identify retained automated coverage and actual observations. All referenced
current suites pass in the final sequence, subject to the one ownership-fixture
skip and the explicit native/manual evidence limits.

| AC | Tests / observed evidence | Limit or remaining obligation |
| --- | --- | --- |
| 01 | `SetupNavigationTests` clean/ready/normal-path entry; signed ready AX observes named default, Stopped, enabled Start and Add account | Signed clean welcome independently observed under exact-child isolation |
| 02 | `AccountSetupFlowTests.testFirstCreateIsBlankAndRequiresSeparateOriginalKeyDetailsKeyAndDefaultActions`; real rendered saved/pasted guides | Named steps, native editing, separate choices and final persistence observed |
| 03 | Native original suggestion and deliberate confirmation; same-key reuse in real saved flow; distinct original/outgoing import references | No auth-helper execution or automatic confirmation; real provider not contacted |
| 04 | Native empty name/address fields and edits; form/Node validation; complete prefixed URL retained by rendered import | Synthetic inputs only |
| 05 | `AccountSetupActionTests.testGuideUsesNativeFieldsRadioChoicesAndConcealedPasteInBothStyles`; real saved/pasted flows | Native horizontal choices, relevant controls, secure field and review observed |
| 06 | Explicit native default choice; ready-plus-paused-second-account integration; form incomplete-add/default tests | No default/assignment mutation from the later draft |
| 07 | Real rendered final Save → ready schema 2, absent child/activation; signed ready controls; review copy | Start/activation/reply intentionally outside guide endpoint |
| 08 | Production native exact-default query passed with actual System membership present; controller default-scope regression | Absent unique filters used natively; fake Security tests separately prove no search-list query |
| 09 | `KeychainStoreTests` omission, strict ambiguity, exact/filter scope and whole-query failures; native owned explicit metadata | Denial/unsupported failure injection is controlled coverage, not manufactured real consent denial |
| 10 | `test/account-setup.test.js` valid/invalid timing metadata; typed controller hint tests; rendered native suggestion action | Parser timing grammar and rendered actions are separate evidence; no claim of executing helper |
| 11 | Native minimum-size feedback/focus/scroll tests; `testChangedFiltersAndStepsDiscardHeldResultsAndKeepRequestedScope`, cross-account/method generation tests | Final suite passes; human screen-reader narration unobserved |
| 12 | Real pasted flow Finish later/reconstruct/re-enter/save; ready setup plus paused addition; `SetupNavigationTests` | Private non-secret pending ID and custom Keychain path retained; no partial runnable config/item before final Save |
| 13 | Flow secret lifetime/projection tests; native concealment/copy tests; integration persisted-file assertions and empty restored secret | Assertions use public synthetic sentinels, no operational secrets |
| 14 | Draft/source/concurrent-replacement/publication tests; flow changed-import/source tests; controller fresh-preview tests | Unsafe/recovery evidence preserved; no automatic cleanup bypass |
| 15 | Workspace private UUID allocation/canonical-path tests; recognized normal-path and renamed-config navigation tests | Automatic storage and native pending-destination callback observed; physical folder navigation proven separately in an owned foreground app |
| 16 | Real exact legacy import; form multi-account/unused-target/unresolved-map tests; shared add/default/completion flows | Exact references/alias/API prefix/optional absence/byte checkpoint observed in rendered import |
| 17 | `SetupNavigationTests` recovery, corrupt journal, close/Quit/cancel, projects and created receipt precedence | Guarded close/Quit simulated native controls/state; no real user's listener stopped |
| 18 | Actual signed ready default/Stopped/enabled Start/Add account observation; native everyday/assignment/routing presentation tests | Observation alone does not prove a GUI Start/On action |
| 19 | `MissingConfigurationIntegrationTests`; `testSelectionChangeDuringCandidatePreviewCannotAuthorizeDestinationSave`; fresh Direct/lease/port/controller guards | Actual Node boundary and held-source regressions retained; no real-user listener manipulation |
| 20 | `testContextChangeDuringNativeConsentRetainsCreatedButUnlinkedReceipt`, timeout/prepared/inaccessible receipt tests; navigation saved-cleanup-failure and interrupted receipt tests | Deterministic fault coverage; never blind retry/create or automatic item deletion |
| 21 | 1122-case non-package Node pass; bundled original/default/override/import/assignment probes and zero provider connections | Full fresh Node/package sequence passes; no fallback/retry/redirect introduced |
| 22 | Native entry/resume/everyday and both guide styles, key events, actual responder focus, selection/copy/concealment and scroll tests; reviewed 650×690/600×560 captures | Signed welcome/ready and callback observed; standalone owned-app HID navigation proven separately; no human keyboard/VoiceOver walkthrough or other OS verification |
| 23 | Real three-path integration plus native/package evidence above | Final sequence passes; one privilege-dependent native skip, zero required package skips |
| 24 | Updated README/reference/operating guide, isolated repeat procedure and this evidence map | Verification and sequential whole-branch spec → quality review pass; documentation committed and delivery endpoint reached |

Task 5/6 native image review observed the minimum 600×560 and normal 650×690 views;
Task 7 inspected ten own-view minimum/normal captures plus the real integrated
minimum review view. Heading, original key,
account URL/reference, explicit default and fixed footer remain visible; long
fixture paths wrap and lower review details scroll. Native tests exercise actual
selection/copy, secure-field concealment, keyboard actions, feedback focus and
announcement invocation. These are native-view observations, not independent
packaged-window content proof or human VoiceOver narration.

## Isolation, cleanup and later walkthrough

The [operating guide](../operating-guide.md#repeat-first-use-with-disposable-state)
separates clean welcome from complete setup. The clean provider's helper is
nonexistent; completing the guide requires separately provisioning the original
fixture item. HOME alone is insufficient for Foundation home isolation. The child
must use both HOME/CFFIXED_USER_HOME, canonical Caches state, a relocated bundle,
real-home/source/network denial and independently verified synthetic lock ownership.
Neither home override isolates Keychain: both key demonstrations need the owned
file-backed Keychain and explicit scopes.

At the final Task 7 cleanup audit, owned Caches fixture candidate counts and retained
probe/app process counts were zero. Native cleanup verified owned Keychain
identity/sidecars, removed only its own inserted search-list entry, deleted its own
Keychain via Security and checked the opaque default handle stayed unchanged.
Changed identity or failed cleanup preserves evidence. No default replacement,
existing user-item change, real provider request, desktop restart, live-user reset,
push or merge occurred. The independent diagnostic app used owned LaunchServices
launch and exact bundle/PID verification; the production clean-home fixture used
its retained native child. All diagnostic target directories/processes were also
removed after uid/device/inode checks. The controller released its exact temporary
keep-awake process after testing (normal termination status 143); no persistent
power/security setting changed.

A real provider reply, billing attribution, cross-account continuation and
non-technical-user comprehension await the user's later walkthrough. Local tests
cannot establish those facts. No automatic next increment begins at delivery.

## Final review

The sole whole-branch `personal-workflows:code-review` gate completed in order:
**specification PASS**, then **quality PASS — findings NONE**. The quality stage
read the fresh specification PASS before reviewing the same unchanged package.
Both stages and the controller's fresh identity check matched:

| Identity | Verified value |
| --- | --- |
| Reviewed HEAD | `2f8fe918cfac57098898083374fe5cadd2943e22` |
| Gate run | `05780127-9210-4dbf-9cf7-e9ef497b31bc` |
| Reviewed state | `2f8fe918cfac57098898083374fe5cadd2943e22:7628f2a4-95f7-45cb-bc61-56b246088ad2` |
| Review package SHA-256 | `a8e3e98afc86eff40f279e38540a02ea0f50b98c8123cd41973eb363f7900045` |
| Scope | Complete 36-file branch diff from `68d4b93c999e935b92f760141e9971e5b6af4d97` through reviewed HEAD, approved pair, verification evidence and authoritative unchanged schema contracts |

The first specification package produced a candidate non-UUID import finding,
then stopped for insufficient package evidence because the unchanged configuration
and proposal contracts were absent. The second package retained identical
specification, plan and complete diff while adding those authoritative contracts.
They establish that supported schema-2 configuration and source-preview account
IDs are UUIDs, and legacy proposals generate UUID-shaped IDs; aliases remain
separate fields. The specification reviewer withdrew the candidate finding and
returned PASS. The historical Ruling 7 rationale is corrected below. No product
fix, remedy wave or changed acceptance requirement followed that concern.

For lineage, the first package used gate
`96039fe0-5922-464f-84a1-db28bfe2a94a`, reviewed state
`2f8fe918cfac57098898083374fe5cadd2943e22:4d1879b1-89e4-4041-800d-8491c9dedf79`
and package SHA-256
`748eee52d2f31dada5409ef0f9e79eff3c57fcc97fe9bce54be2893394621605`.
Its candidate finding and package-sufficiency BLOCKED outcome remain historical;
they are not presented as a product fix or a current gate result.

The first quality review passed with no findings. It inspected the complete
product/test/documentation change and retained the native/manual evidence limits;
it neither reran suites nor claimed additional native observations. This final
append changes validation and spec/plan lifecycle evidence only. Tested product
sources and the signed executable identity above remain unchanged. No additional
review or suite was needed for this factual evidence append.

Implementation, final verification and sequential final review are complete.
The user can merge and begin the fresh walkthrough. No push, merge, provider
request, desktop restart or later increment was performed as part of this finish.

## Recorded implementation rulings

These preserve all 15 literal ledger rulings and their stated costs. Historical
permission for an alternative native route does not claim that the experiment
passed or shipped. Ruling 15 defines the final in-process callback scope; standalone
folder navigation and the later human-walkthrough limit are recorded separately.

Ruling: Task 2 may minimally adapt AccountSetupView and its presentation/action fixtures for typed scoped results — keeping every intermediate commit compiling is required — final redesign remains Task 5 — cost if wrong: temporary adapters may need rework.

Ruling: Task 5 may minimally adapt ControlsView's sheet call sites for its new initializer — every intermediate commit stays buildable — welcome/close/everyday integration remains Task 6 — cost if wrong: caller integration may need rework.

Ruling: Scoped tasks run their relevant native/Node full suites once before commit, with package integration acceptance after a fresh final build; repeated GUI/package runs occur sequentially — avoid overlapping native sessions — cost if wrong: a cross-suite regression may be found only in final verification.

Ruling: Rebuild the ignored signed app before the Task 1 full Node rerun — package tests require bundled source to match checkout, so a source change makes the old artifact invalid — cost if wrong: extra build/test time; no live configuration change. This is the already authorized build, not a new feature or scope change.

Ruling: Permit temporary test-only, non-private AX/native visibility diagnostics in the existing destination fixture — native acceptance must remain real and its failure needs a cause before a fix — cost if wrong: extra diagnostic time; instrumentation removed and no real settings touched. No timeout widening, test skip or callback substitution is authorized.

Ruling: Keep Task 2's core/search deliverable bounded and carry the proven pre-existing/current-environment dialog-acceptance failure into Tasks 6/7 native integration — its failure is independent of Task 2 and the later guide changes touch these dialog/lifecycle paths — cost if wrong: integration finds a hidden regression later. Final native acceptance remains mandatory; no passing claim, test skip, or weakened Save action.

Ruling: Draft account/default IDs remain String and step state carries the affected account ID; include completion intent — imported stable IDs need not be UUIDs and Task 4 consumes String IDs — cost if wrong: local Codable/model adaptation before UI integration.

**Factual correction to historical Ruling 7:** The non-UUID rationale above was
incorrect. Supported existing configuration, legacy account proposals and validated
source previews use UUID account IDs. `String` storage preserves the original
supported ID spelling; it does not widen the schema to permit non-UUID IDs. The
unchanged configuration/proposal contracts resolved the review concern without a
product change. The literal historical ruling and its stated cost are retained.

Ruling: Permit one fixed private `.setup-draft-recovery.json` artifact containing the strictly validated prior draft during replacement; it is recovery evidence, never another resumable slot or scanned/imported candidate. Leftover evidence blocks normal draft operations with a typed publication-uncertain error, preserving both old/new outcomes for inspection — directory-sync failures can occur after atomic rename, and the spec requires recoverable evidence rather than false unsaved claims — cost if wrong: an extra private artifact and manual recovery path may need simplification. Tasks 6/8 must surface/explain the safe error.

Ruling: Make AccountSetupFlow.makeDraft(id:) throwing so strict Source(preview:) failures propagate instead of silently persisting an unbound guide draft; keep nonthrowing flow initialization and fresh-source restore validation — the user requires errors be handled and the draft must bind to validated source — cost if wrong: small consumer call-site adaptation; visible scope and navigation behavior unchanged.

Ruling: Extend add_account with an optional nonnull defaultAccountId only when the source has no default; ready additions omit it and cannot change an existing default. This is backward-compatible setup-wire support with unchanged router schema/CLI defaults — the approved incomplete-setup flow must choose a missing default and add its first account in the same explicit save, which the old add operation cannot express — cost if wrong: additional guarded wire/projection changes need rework. Task 4 ownership expands to AccountTypes/AccountSetupController, Node apply, and directly affected tests; preserve strict unknown-field handling and ready-default immutability.

Ruling: Permit a strictly validated explicit pending-account ID in the non-secret draft envelope (and focused draft/model tests) — pending identity must survive changes to the preserved account list without replaying its old snapshot — cost if wrong: a small pre-release draft schema detail needs revision. No runnable schema change or older approved artifacts changed.

Ruling: Task 5 may correct flow secret clearing with a focused regression so changing another account to saved-key mode cannot erase the one pending native account key; switching that key-owning account clears it as required — native rendering exposed account-scoped ownership, and the one-new-item transaction limit remains — cost if wrong: a small flow change needs rework; no multi-key transaction or unsupported import provisioning added.

Ruling: Task6 may add optional strictly validated Account.newKeychainPath to the non-secret draft and minimal flow/view mappings/tests — pausing should retain a custom key storage choice, and completed native receipts can then be compared with that choice when recognising a saved outcome. Existing retained complete receipt remains mandatory evidence; absent/mismatched evidence leads to needs attention, never creation — cost if wrong: a small pre-release draft/mapping extension needs revision. Pasted values remain absent and re-entry required; no item operation during restore.

Ruling: Native Save acceptance may set/read the supported NSSavePanel.nameFieldStringValue control property, then dispatch a real Return key event to the visible panel and verify its normal completion/pending-only destination result — external AX also returns aliased windows for a genuine signed app, so requiring that broken transport adds no user-action evidence. No panel.ok/direct completion/callback/fake response is permitted — cost if wrong: this proves native filename state plus keyboard Save, not physical typing through the remote field. Keep AX failure evidence and report the alternate native route honestly.

Ruling: Native pending-destination callback acceptance may enter a unique filename in the real panel's independently captured initial folder, then use genuine AX Save and assert the exact accepted folder/name, normal pending guide callback, unchanged active selection/provider/journal, and no configuration/receipt/start/commit. The canonical owned fixture still contains all mutable state. Preflight the displayed folder and absence of fixed sibling receipt/lease evidence without reading contents; reject unsafe preconditions, never skip or read keys. No configuration is saved there. Post-show directoryURL is not a supported effective navigation input in this XCTest environment, so stop pretending it selected an owned folder. Actual browser navigation remains separately observed or explicitly unobserved; production custom-location validation/final persistence remains covered by existing real-Node/model integration. This is a verification design ruling, not a product scope/guard change — cost if wrong: in-process native coverage misses a folder-navigation integration defect; the precise coverage limit must remain visible to review and the later human walkthrough.
