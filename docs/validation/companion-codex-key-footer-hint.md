# Companion Codex key footer hint — validation

**Created:** 2026-12-15

**Updated:** 2026-12-31

**Status:** Implementation and sequential reviews passed. The user accepted the rest of Step 1 and requested a local commit after checking the final feedback-selection fix.

The separately approved [specification](../superpowers/specs/2026-12-15-companion-codex-key-footer-hint.md) and [implementation plan](../superpowers/plans/2026-12-15-companion-codex-key-footer-hint.md) govern this presentation-only increment. The user accepted the remainder of Step 1 and requested the prerequisite hint beside disabled Next. Human acceptance of this final adjustment is pending. Step 2 is not part of this increment.

## Scope and identity

Baseline HEAD is `c53627babe72ef861e243fd000e56ef819a25538`; branch is `fix/companion-codex-key-footer-hint`. The only product edit is [AccountSetupView](../../companion/Sources/CodexProjectRouter/AccountSetupView.swift): move the exact hint into the right-hand Next group using native adaptive stacks. The hint remains selectable and uses ordinary system text; button action, shortcut, identifier and confirmation guard are unchanged. All increment files remain unstaged and uncommitted for the user's visual check and subsequent Git actions.

The execution host clock differs from the client's supplied date. Document metadata uses the client date; raw test logs preserve host timestamps without asserting a different approval date.

## Observed native presentation

Before-change native captures showed the hint in a full-width paragraph above all footer actions. Current 800×820 and 600×560 captures show **Confirm Codex's key to continue.** immediately left of disabled Next. Close and Save and finish later retain readable intrinsic widths.

The existing settled capture fixture produced 64 states: eight states at two sizes in Aqua, Dark Aqua, increased-contrast Aqua and increased-contrast Dark Aqua. Their footer crops were inspected: no hint/button overlap or truncation, one visible Next, normal readable hint colour while Next is disabled, and no hint after confirmation. The original captures and four footer contact sheets are retained privately with the execution evidence. Both guide presentation styles remain covered by existing action/native captures.

Horizontal layout fits even at the supported 600-point minimum. The vertical fallback is implemented but was **not visually observed** at these sizes; no broader wrapping result is claimed. Post-review CUA inspection of the exact retained app found one Next AX node and one hint AX node. Next was disabled. Triple-click selected the complete hint text; selection was then cleared before handoff. These live checks were performed by the implementer after the prescribed review checkpoint.

## Verification checkpoints

- Baseline `swift test --package-path companion --filter AccountSetupActionTests`: exit 0; 37 tests, no failures or skips.
- Changed `swift test --package-path companion --filter AccountSetupActionTests`: exit 0; 37 tests, no failures or skips. Includes automatic/manual readiness, disabled AX/Return attempts, confirmation, Back/resume/context changes and both guide styles.
- `swift test --package-path companion --filter SetupNavigationTests`: exit 0; 35 tests, no failures or skips.

The final commands ran serially in the operating guide's required order:

| Command | Observed result |
| --- | --- |
| `npm run companion:test` | Exit 0; core 327 cases, 1 inherited privilege skip, 0 failures; app 232/232, no skips/failures |
| `npm run companion:build` | Exit 0; signed app built; existing file-backed Security deprecation warnings remain |
| `npm test` | Exit 0; 1,153/1,153, no skips/failures |
| `npm run companion:package-test` | Exit 0; 31/31, no skips/failures |
| `node --check src/cli.js` | Exit 0 |
| `git diff --check` | Exit 0 |

The inherited skipped case is `SetupWorkspaceStoreTests.testForeignOwnedEvidenceIsRejectedWhenFixtureCanSetOwnership`; its disposable fixture lacks the required privileges. No required native acceptance was skipped. The native automatic/manual integration case took 467.376 seconds, including a long file-panel AX read, and then passed without intervention. A stack sample and unlocked-console check were retained; no cause was conclusively established, no harness/product patch was made, and its test-owned cleanup completed. This latency is a validation caveat, not a verified footer defect.

`codesign --verify --deep --strict "dist/Codex Project Router.app"`: exit 0. All 20 bundled router source modules match the working tree. The executable SHA-256 is `270bf059e56cb017c3c8393c08d4e22f320332f55424d6d16726046448d7bd49`.

Because the change is uncommitted, HEAD alone does not identify this build. The manifest of 51 actual Swift/Node/Package source files has SHA-256 `0ce0c17fa1df9ae24a2faccec928f4c9a930aa62704b6227b67bbf777f58e01b`. The frozen review package includes that manifest, complete tracked diff, and full new specification/plan/validation contents. Raw logs, manifests, before/after captures and package identities are retained in this increment's private execution evidence.

No new tests were added for this reversible layout change. Existing meaningful behavioral regressions and actual native captures were reused. Synthetic test success is not human usability acceptance or real-provider success.

## Isolation, review and remaining limits

The retained review instance and its public synthetic Keychain/helper/directory identities were freshly checked. Its live UI had progressed beyond the older manifest snapshot to confirmed automatic/manual selection. Guarded **Quit → Finish later** preserved that setup and its home; its supervisor reported normal exit 0, no signal. No force termination or normal-home relaunch was used.

The new signed build was copied outside the checkout and reopened after the sequential gate with a fresh canonical disposable HOME, both `HOME` and `CFFIXED_USER_HOME`, live-home/checkout/network denial and the existing positively owned public Keychain/helper. The native observer matched the exact on-screen child; before and after interaction its executable hash, process, synthetic lock and provider bytes matched. Initial selection was empty. Dependency manifests protect the retained public Keychain while the review app is live. Private fixture/process/home receipts are retained with the Caches review root and this increment's evidence archive; do not trust an old PID without fresh identity checks.

The implementer opened Create a new setup, verified the live footer, and prepared only the exact owned public Keychain path through the native chooser before collapsing the manual alternative. This is recorded operator assistance. No automatic lookup, manual metadata search, key confirmation, final Save or Start was performed in the retained review app. Previous review homes and the preceding setup/draft remain intact. The temporary display-awake assertion ended; the review app and owned-Keychain helper intentionally remain running.

Sequential review used one immutable package over the uncommitted working tree:

- `GATE_RUN_ID`: `ac223568-35cc-4e12-ac2e-1114a2dd0eb3`
- `REVIEWED_STATE_ID`: `working-tree-c53627b-76545e8f-77dc-4ef0-89c5-b00eb42857d7`
- `PACKAGE_SHA256`: `957b088529e768c9c19aecf5f0c6a7b958ff44c4572845921e5a5ce9c7d5e08c`
- Specification review: **PASS**, then quality review: **PASS**, with no findings. Both stages recomputed/matched the package identity; quality also checked all 51 source hashes. No fix pass or extra final reviewer was needed.

The reviewers deliberately left the planned post-gate relaunch/AX/selection checks to the implementer; the observations above close those obligations without product/test changes. Only approval/progress/validation lifecycle fields changed after the frozen review package. Vertical fallback rendering remains unobserved because both supported widths fit horizontally; a tighter environment could reveal a layout issue and needs its own observation. Human usability, the already deferred physical keyboard checks, unrequested VoiceOver listening and live-provider behavior remain outside this evidence; automated or coached completion does not establish those outcomes.

No new minor findings were deferred by this gate. The existing unrelated minor findings are unchanged. All increment files are unstaged and uncommitted. Execution stops here for the user’s visual check and their commit/push/merge; no Step 2 work has begun.

The previously deferred physical Tab/Space checks remain deferred. VoiceOver listening was neither requested nor run. No live provider, routing activation, real settings, real credentials or unrelated process changes are authorized by this validation. Operator preparation is assistance, not independent task completion. Existing unrelated minor findings remain outside this increment.

## Latest integration checkpoint — 2026-12-31

The user had accepted the rest of Step 1, then reported “now it seems fixed” after checking the rebuilt feedback-selection fix and explicitly requested “commit everything”. This records the reported visual result and authorization for a local commit of all current Step 1 source, tests, specifications, plans and validation documents. Earlier pending-visual-check and unstaged/uncommitted handoff statements above describe their historical checkpoints. Product/test files still match the verified and reviewed completion hashes. The existing evidence limits and deferred findings remain in force; this report does not establish independent task completion, live-provider success or completion of previously deferred checks. Push, merge and further increments remain outside this instruction.
