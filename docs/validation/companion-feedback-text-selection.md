# Companion feedback text selection — validation

**Created:** 2026-12-30

**Updated:** 2026-12-31

**Status:** Implementation, full checks, packaged inspection and sequential reviews passed. The user reports that the fix appears resolved and requested a local commit. One Minor test-only finding remains deferred.

The separately approved [specification](../superpowers/specs/2026-12-30-companion-feedback-text-selection.md) and [plan](../superpowers/plans/2026-12-30-companion-feedback-text-selection.md) govern this increment. The user confirmed scope/design, separately approved the draft specification, then explicitly replied “plan approved”. Native inline execution retains the full tier without switching the parent model. The rest of Step 1 was accepted by the user; this increment addresses the remaining automatic-selection issue.

## Source boundary and observed red/green

Current branch: `fix/companion-feedback-text-selection`; baseline HEAD: `c53627babe72ef861e243fd000e56ef819a25538`. Prior local commits and uncommitted footer/details work were preserved. AccountSetupView remains byte-identical to the prior dirty baseline (SHA-256 `efd68ec6509f3f09750a484cdd19e99a54a7b2cdf5d46e7165b851d9f1cbd94e`). The prior capture-only test sequence remains present.

The production change is confined to SetupFeedbackText's successful-focus block: initialize the existing native field editor through the cell with start 0/length 0 instead of selecting the whole message. The component's interface, read-only/selectable configuration, message/revision/window guards, callback and accessibility announcement path are unchanged, as are all consumer controls, scrolling and data behavior.

`swift test --package-path companion --filter FeedbackTextSelectionTests` first exited 1 with the intended regression: four cases, five assertions observing native selected lengths 25/28 instead of 0. Initial focus and deliberate Unicode copying/redraw already passed. The first minimal implementation exposed the native editor requirement: merely removing select-all left no current editor, with focus falling back to the window despite the callback. That failed attempt and its diagnostic rerun are retained, not counted as successful verification. SDK inspection identified native cell selection with an explicit zero-length range.

The corrected native operation passed the focused command: **exit 0, 4/4, no failures/skips**, 3.922 seconds. It covers initial presentation, ordinary/emphasized feedback, actual editor focus with empty selection, manual Unicode substring/select-all copying, selection preservation across redraw, and repeated/replacement events without repeated focus on unchanged updates. Additional direct native editor read-only/selectable assertions were then added for the full suite. Existing action and real Quit-guidance tests now assert empty selection at fresh feedback events alongside their original focus/guard checks.

## Ordered checks and build identity

The final sequence completed in the [documented order](../operating-guide.md#development-checks):

| Command | Observed result |
| --- | --- |
| `npm run companion:test` | Exit 0; 327 core cases with one inherited foreign-owner privilege skip; 236 app cases, no app skips/failures |
| `npm run companion:build` | Exit 0; rebuilt/ad-hoc signed app; documented file-backed Security SDK deprecation diagnostics |
| `npm test` | Exit 0; 1,153 passed, no skips |
| `npm run companion:package-test` | Exit 0; 31 passed, no skips; synthetic packaged/native checks |
| `node --check src/cli.js` | Exit 0 |
| `git diff --check` | Exit 0 |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | Exit 0; copied review bundle also passes |

The complete native run includes the final direct field-editor read-only/selectable assertions and all four new tests (4/4), extended fresh-feedback assertions in the 37-case action suite, and the real changed-blocker recovery guidance case. Existing focus, visibility, Next, copy and late-result/context/navigation guards passed. No additional test retry was needed for this final sequence.

The actual 51-file product-source/Package manifest and separate three-test-file hashes remained unchanged through verification and packaged inspection. All 20 bundled router modules byte-match the source. Dirty-build identity:

- Source-manifest SHA-256: `a931f0099f8547bc805fc1a3c59f95d6e861cf711ab5d04b8687a76c4475c233`.
- Executable SHA-256: `9b229c3e1b7ac56de10463ee250c46adbab44d195e0dc7205f3d20a32ca01901`.
- Baseline HEAD: `c53627babe72ef861e243fd000e56ef819a25538`; branch: `fix/companion-feedback-text-selection`.

The existing matrix produced 72 current native captures across nine states, 600×560/800×820 and four appearances. All 16 automatic/manual-confirmed frames were directly inspected via four contact sheets: no automatic selection highlight; confirmation remains readable/reachable, with accepted layout and long-path wrapping preserved. Native assertions establish the actual editor selection/focus; screenshots establish its visible presentation. The preserved accessibility announcement path was reviewed; actual listening is unobserved.

## Preserved review and safeguards

The exact previous fixture, copied executable/signature, disposable HOME/lock, provider bytes and owned Keychain/helper identities were freshly verified. At native inspection its UI had already reached Step 2 with blank connection fields; no operator navigation to that step occurred. Guarded **Quit → Finish later** preserved that draft/home; its supervisor collected normal exit 0/no signal. No force termination or lock removal was used. The original public synthetic Keychain helper remains retained.

The rebuilt app uses the documented copied-bundle, dual-HOME and Seatbelt procedure. Root: `/Users/davide/Library/Caches/codex-router-feedback-review-mkcvqbk_`; disposable HOME: `/Users/davide/Library/Caches/codex-router-clean-home-g64wcsl2`. Native observer identified exact child PID 31432, supervisor 31426/session 25409. Initial/post-interaction checks verified current source/build/signature, root/home/Keychain/helper ownership, synthetic lock and absence of the real-home lock, unchanged provider bytes, empty initial journal/selection and dependent PID registration. Original Keychain helper session 40477 remains retained.

The operator prepared the exact owned manual location through its native chooser, collapsed that alternative, then performed automatic metadata lookup and confirmation. Both new messages received their native accessibility focus with no selected text in AX state and no visible highlight in the corresponding screenshots. A deliberate triple-click then selected the confirmation message; native Command-C copied its exact text. The private clipboard check returned `expectedSyntheticTextCopied=true`, restored the original raw pasteboard items (`restored=true`) and exited 0. Original clipboard contents stayed in memory and were never logged or saved. The operator cleared only that final deliberate selection; the app remains on Step 1 with Key details expanded and the public synthetic item confirmed. Next was not clicked; no manual search, final Save or Start occurred.

This is operator assistance, not independent user success. No real provider, real credentials/settings or routing activation was used. VoiceOver listening remains unrequested/unobserved; preserving the announcement path does not establish listening success. Previously deferred physical Tab/Space checks remain deferred. Human visual acceptance of the rest of Step 1 remains recorded separately from acceptance of this final fix.

## Sequential review, remaining limits and handoff

One immutable integrated package was reviewed by the configured specification reviewer (`gpt-6-luna`), then the quality reviewer (`gpt-6.2-sol`) only after the fresh matching specification PASS. Both recomputed/matched the package SHA and IDs:

- Gate: `0fb2ea6c-b5cf-4904-9cb3-4bc1cca1e874`.
- Reviewed state: `working-tree-c53627b-feedback-selection-e510effa-7fd5-47b7-8545-9be2fb591eb0`.
- Frozen package SHA-256: `b61e288ee824e558c0d9a687253fd71fd6f0b720512080936c1bbd40a6af5677`.

**SPEC REVIEW: PASS. QUALITY REVIEW: PASS**, with one Minor finding and no Critical/Important finding or fix pass. The quality reviewer also verified the embedded hashes for all five changed Swift files. Product/test/package bytes remained unchanged after freezing; only current spec/plan/validation lifecycle evidence was finalized afterward, retaining original and completion hashes.

**Deferred Minor — concurrent clipboard changes during the Unicode copy test.** The new test retains a NativeClipboard snapshot across awaited updates and restores it unconditionally. Another app or the developer copying during those waits could have that newer clipboard content replaced by the saved snapshot. The reviewer recommends scoping snapshot/restore around each synchronous copy assertion after selection. This is a verified test-harness risk, with no observed concurrent overwrite in this run. It is deferred under the enclosing policy permitting Minor findings to be recorded without another fix pass; no product fix or extra increment was begun. The separate live-app copy check used a guarded in-memory helper and verified restoration before its normal exit.

The reviewers declined to establish final human visual acceptance, independent task completion, physical Tab/Space operation, VoiceOver listening, live-provider behavior, the inherited vertical footer fallback, and the skipped foreign-owner fixture case. These limit the corresponding claims: synthetic/native checks do not establish independent comprehension, attended listening, actual provider success, an unobserved footer fallback or the privilege-dependent ownership scenario. The existing physical-keyboard deferral stays in force; VoiceOver remains unrequested; production ownership validation remains mandatory. The caller completed the required post-gate live process/build/source/provider/owned-state identity check. No additional scope ruling or fix-pass cost was incurred.

The owned temporary display-awake assertion ended and its supervisor was collected, without changing macOS settings. Review-app session 25409 and original Keychain-helper session 40477 remain intentionally retained. The prior draft/home remains preserved. Complete frozen review/evidence and lifecycle receipts are archived in `/Users/davide/Library/Caches/codex-router-feedback-review-mkcvqbk_/feedback-selection-evidence`.

All prior and current work remains unstaged/uncommitted on `fix/companion-feedback-text-selection`, at unchanged HEAD `c53627babe72ef861e243fd000e56ef819a25538`. No commit, push, merge, worktree, operator Step 2 navigation or further increment was performed. Execution stops with isolated Step 1 open for the user's visual check of this final fix.

## Latest integration checkpoint — 2026-12-31

The user had accepted the rest of Step 1, then reported “now it seems fixed” after checking the rebuilt feedback-selection fix and explicitly requested “commit everything”. This records the reported visual result and authorization for a local commit of all current Step 1 source, tests, specifications, plans and validation documents. Earlier pending-visual-check and unstaged/uncommitted handoff statements above describe their historical checkpoints. Product/test files still match the verified and reviewed completion hashes. The existing evidence limits and deferred findings remain in force; this report does not establish independent task completion, live-provider success or completion of previously deferred checks. Push, merge and further increments remain outside this instruction.
