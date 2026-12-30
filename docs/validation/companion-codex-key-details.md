# Companion Codex key details — validation

**Created:** 2026-12-30

**Updated:** 2026-12-31

**Status:** Implementation, ordered checks, packaged inspection and sequential reviews passed. The user accepted the rest of Step 1 and requested a local commit after checking the final feedback-selection fix.

The separately approved [specification](../superpowers/specs/2026-12-30-companion-codex-key-details.md) and [plan](../superpowers/plans/2026-12-30-companion-codex-key-details.md) govern this increment. Scope/design was confirmed, the DRAFT specification separately approved, then the plan separately approved, each by explicit user messages. Native inline execution retains the eligible lite tier without switching the parent model.

## Current source and preserved work

Branch: `fix/companion-codex-key-details`; baseline HEAD: `c53627babe72ef861e243fd000e56ef819a25538`. All existing local commits and the [uncommitted footer increment](companion-codex-key-footer-hint.md) were preserved. The pre-details AccountSetupView SHA-256 is `e986ba24ee3fef01f019e92ecd13f6989a20eccb7ca4c6208fc59152a6d5add9`.

The product edit introduces one private composition used by Step 1's automatic and retained confirmed-key disclosures: existing secondary explanation first, then the existing caption metadata in the manual result card's rounded inset styling. The shared picker and its manual results have no diff; later detail uses remain unchanged. The complete footer/Next-button region is byte-identical to the saved dirty baseline. Confirmation controls, ownership, feedback and queries were not changed.

Only a capture sequence was added to the existing native matrix for the retained-details state. No new test case or view-structure/spacing assertion was added. Complete initial diff/artifact contents, scoped details-only diff and build-source manifest are retained in this increment's private execution evidence.

## Observed checks and presentation

`swift test --package-path companion --filter AccountSetupActionTests`: **exit 0**, 37/37, no failures/skips. This includes optional automatic details without queries, retained confirmed details, one confirmation owner, Next/default-action guards and both guide presentation styles.

The settled native matrix produced **72 captures** across nine states, two content sizes (600×560 and 800×820) and four appearances (Aqua, Dark Aqua and both increased-contrast variants). The automatic and retained detail frames were directly inspected in all 16 combinations: explanation first in secondary text, one rounded metadata card, complete wrapped long Unicode/spaced paths, no trailing duplicate explanation, no card/control overlap or truncation. At minimum height the automatic screen scrolls to keep confirmation reachable. Automatic confirmation stays outside its disclosure; retained confirmation remains above its optional details. The earlier footer hint remains beside disabled Next before confirmation and disappears after confirmation.

Original captures, four contact sheets and the user's two visual reference images are retained privately. Synthetic native captures establish rendering/guard evidence, not independent user comprehension or provider success.

## Ordered verification and build identity

The final native → build → Node → package → syntax → diff sequence completed in the [documented order](../operating-guide.md#development-checks):

| Command | Observed result |
| --- | --- |
| `npm run companion:test` | Exit 0; 327 core cases, one inherited foreign-owner privilege skip; 232 app cases with no skips; zero failures |
| `npm run companion:build` | Exit 0; rebuilt and ad-hoc signed app; documented file-backed Security SDK deprecation warnings |
| `npm test` | Exit 0; 1,153 passed, no skips |
| `npm run companion:package-test` | Exit 0; 31 passed, no skips; synthetic bundled/native checks |
| `node --check src/cli.js` | Exit 0 |
| `git diff --check` | Exit 0 |
| `codesign --verify --deep --strict "dist/Codex Project Router.app"` | Exit 0; copied review bundle also passes |

The actual manifest covers 51 Swift/Node/Package files; every source hash remained unchanged through verification. All 20 bundled router modules match checkout bytes. This uncommitted build is identified by more than HEAD:

- Source-manifest SHA-256: `5a004bc432cc429f10cc18b9f4815814f6e28c7a524d881f09faf8d0d6285723`.
- Executable SHA-256: `b43c62bfe5a9cb6602c4554d6df58aaaf19a0a1a0acab5d826a1044ddad44cc6`.
- Baseline HEAD: `c53627babe72ef861e243fd000e56ef819a25538`; current branch: `fix/companion-codex-key-details`.

The first full native run failed three existing Open/Save dialog checks: two could not find an enabled native Open button, and one received an AXSheets `-25204` read error while the session was unlocked. The exact three tests immediately passed unchanged (3/3, exit 0), followed by the full passing run above. No product or harness fix was made; the exact native-service cause is unproven. Original failures and both reproduction/full-run logs are retained rather than replaced by the passing result.

## Isolation and limits

The prior exact app, copied executable hash, disposable HOME/lock and owned public-Keychain helper/directory/file identities were revalidated before interaction. Its live UI held the synthetic automatic/manual candidates without confirmation, matching the user's screenshots. Guarded **Quit → Finish later** preserved that review home/draft; its supervisor reaped normal exit 0/no signal. The original owned-Keychain helper remains retained for the next dependent review instance. No forced termination or normal-home relaunch was used.

The rebuilt review uses the documented copied-app/owned-Keychain/dual-HOME/Seatbelt procedure. Root: `/Users/davide/Library/Caches/codex-router-key-details-review-ierftgn7`; disposable HOME: `/Users/davide/Library/Caches/codex-router-clean-home-lrectjce`. Native observer saw exact on-screen child PID 37168 (supervisor 37165, retained session 8831). Preflight and post-interaction checks verified the executable/source hashes, strict copied signature, root/home/Keychain/helper identities, synthetic lock ownership and absence of the real-home lock, provider byte preservation and both dependency registrations. Initial selection was empty; `state.json` remains `{"schemaVersion":1}`. The original helper remains retained under session 40477.

The operator prepared the exact owned manual location using its native chooser, collapsed that alternative, invoked automatic lookup against the explicit public synthetic reference, then expanded **Key details**. Live dark-appearance inspection confirmed the explanation/card hierarchy, complete wrapped path, one confirmation action outside the disclosure and disabled Next with its adjacent hint. Triple-click selection confirmed both the full explanation and an Account metadata line; selection was cleared before handoff. This preparation is assistance, not independent usability success. Other appearances/sizes and retained confirmed details come from the native matrix above.

The app is left on expanded automatic Key details, unconfirmed, with no manual search, final Save, Start or Step 2 navigation. No credential value was retrieved by these metadata actions. The final post-review native screenshot confirmed this same state. The temporary owned display-awake assertion ended and its supervisor was collected; no macOS setting was changed. Review-app session 8831 and Keychain-helper session 40477 are intentionally retained.

## Sequential final review and handoff

One immutable integrated package was reviewed sequentially by the configured specification reviewer (`gpt-6-luna`), then the quality reviewer (`gpt-6.2-sol`) only after the fresh matching specification PASS. Both recomputed and matched its hash and IDs:

- Gate: `6e9733d7-b82e-4c43-bf03-acc8560de84f`.
- Reviewed state: `working-tree-c53627b-key-details-69956197-39d1-44d9-ac44-4ed19c3cb7d8`.
- Frozen package SHA-256: `ae504c48583c364dda0f0c189c7a512b9b1f773de59c48f543581034e50c33b2`.

**SPEC REVIEW: PASS. QUALITY REVIEW: PASS. Findings: none.** No fix pass, scope ruling or new deferred minor was needed. The quality reviewer independently reproduced the preserved footer baseline by reversing the details-only delta. Product/test files and the package were unchanged after freezing. Subsequent edits only complete this specification/plan/validation lifecycle evidence; original and completion hashes are retained.

The reviewers declined to establish human visual acceptance, physical Tab/Space operation, VoiceOver listening, live-provider behavior, or the inherited footer fallback at widths absent from the captures. These are evidence limits, not discovered defects. The practical limit is that the captured sizes/appearances and synthetic checks do not establish independent user comprehension, every possible window width, physical keyboard operation or a provider response. Human visual acceptance remains pending; earlier physical-keyboard deferral stays in force, and VoiceOver remains unrequested. Existing unrelated minor findings stay recorded in their original evidence.

The frozen package, full review reports, initial failures and passing logs, source/build manifests, native captures, ownership/lifecycle receipts and completion hashes are archived in `/Users/davide/Library/Caches/codex-router-key-details-review-ierftgn7/key-details-evidence`. The previous home/draft and original owned helper remain preserved. This increment and the preceding footer work remain unstaged/uncommitted on `fix/companion-codex-key-details`, at unchanged HEAD `c53627babe72ef861e243fd000e56ef819a25538`. No push, merge or Step 2 work was performed. Next is the user's visual check before their Git actions.

Physical Tab/Space remains previously deferred; VoiceOver listening was not requested or run. No real-provider testing or real credential/settings changes are authorized. Existing unrelated minor findings remain outside this change. All current and prior increment files remain unstaged/uncommitted for the user's visual check and Git actions; no push, merge or Step 2 work.

## Latest integration checkpoint — 2026-12-31

The user had accepted the rest of Step 1, then reported “now it seems fixed” after checking the rebuilt feedback-selection fix and explicitly requested “commit everything”. This records the reported visual result and authorization for a local commit of all current Step 1 source, tests, specifications, plans and validation documents. Earlier pending-visual-check and unstaged/uncommitted handoff statements above describe their historical checkpoints. Product/test files still match the verified and reviewed completion hashes. The existing evidence limits and deferred findings remain in force; this report does not establish independent task completion, live-provider success or completion of previously deferred checks. Push, merge and further increments remain outside this instruction.
