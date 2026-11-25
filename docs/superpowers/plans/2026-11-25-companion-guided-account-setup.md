# Companion Guided Account Setup Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `personal-workflows:spec-implement`, loading `superpowers:subagent-driven-development` or `superpowers:executing-plans` according to the user's execution-method choice. Implement this plan task-by-task using its checkbox steps. Specification approval, separate plan approval, and the user's Git rules remain authoritative.

**Goal:** Let a first-time user complete understandable, resumable account setup and reach the companion's everyday window ready for an explicit Start.

**Architecture:** Retain the existing Node setup/migration contract and native save/receipt/recovery machinery. Add a small native guided-flow model and a separate private non-secret draft store, then share the guided steps between main-window first setup and later account popups. Make ordinary metadata browsing explicitly target one supported default user Keychain, and recognize supported provider timing fields without executing authentication helpers.

**Tech Stack:** Existing SwiftUI/AppKit, Observation, Foundation/Darwin and Security APIs; macOS 14 minimum, Apple silicon packaging; SwiftPM/XCTest; Node `>=24 <25`, pinned `smol-toml` `1.9.1`, Node's test runner. No new dependency.

**Spec:** [Approved specification](../specs/2026-11-25-companion-guided-account-setup.md)

**Slug:** `companion-guided-account-setup`

**Status:** APPROVED

**Created:** 2026-11-25

**Updated:** 2026-11-25

**Execution evidence:** COMPLETE. Tasks 1–6 product changes are committed through `214afce`; Task 7 as `1139d6e`; Task 8 usage/isolation/evidence documentation as `2f8fe91`. Final native → build → full Node → package → whitespace checks pass on unchanged product sources: 501 native cases (500 passes, one privilege-dependent skip), 1154 Node passes and 32 package passes with zero package skips. The sole sequential specification then quality whole-branch review passes with quality findings NONE; exact reviewed identity and retained limits are in [validation](../../validation/companion-guided-account-setup.md). Ready for the user’s merge and fresh walkthrough. The approved task scope and execution endpoint are unchanged; no push, merge or later increment performed.

**Execution tier:** full

**Implementation model role:** full

**Execution method:** Subagent-driven, explicitly selected by “plan approve, use recommended implementation approach with separate helpers”.

**Provenance:** The separately presented, saved specification was approved by the user's following “approved”. This plan is based on that artifact and fresh read-only repository inspection. Specification resolution was NEW_ONLY; plan resolution was MISSING, with no legacy/conflicting candidate. The saved plan was subsequently presented separately; “plan approve, use recommended implementation approach with separate helpers” explicitly approved it and selected Subagent-driven execution. Both artifacts are saved before product changes. Requirements and task scope are unchanged.

## Global Constraints

- “The guide ends at **ready to start**, not at a first routed reply.” Saving never starts/activates routing, restarts Codex, or turns project routing On.
- “Next validates the current step” and creates no key or runnable configuration. New account name/address fields start empty; original-key confirmation and default designation remain deliberate separate choices.
- “Draft storage must be separate from router schema-2 configuration, operational recovery journals, and key-creation receipts.” No secret or secret-derived hash is persisted in drafts.
- “A complete existing setup remains usable while a later add-account draft exists.” Draft actions cannot alter its default, assignments, active selection or runtime state.
- “Account/default/configuration saves and native item creation require fresh same-context Direct settings, no owned child, independently empty selected port, no conflicting context/recovery/lock, and no unresolved/uncertain mutation.” Routing Off is insufficient.
- Preserve exact import pairs/mappings, aliases, optional-property absence, checkpoints, context-bound recovery, operation receipts and no-blind-retry rules. Preserve schema/CLI compatibility and existing live assignment Save and apply.
- Preserve separate incoming/default/override/original roles; projectless/shared original routing, request-mode capture, cancellation, and no automatic fallback/retry/redirect behavior.
- Preserve concealed key entry, bounded secret lifetime, selectable ordinary text, normal keyboard behavior, guarded Stop/Quit, and manual restart/real-response confirmations.
- “Do not scan renamed backups or arbitrarily import files.” Automatically allocated setups use fresh private directories isolated from old activation evidence.
- No worktree, push, merge, live-user reset, real-provider prompt, or automatic app restart. Deferred capabilities in specification §13 remain deferred.

## Repository evidence and execution preflight

Baseline: `68d4b93c999e935b92f760141e9971e5b6af4d97`, `main` matching local `origin/main`; only this increment's specification was untracked before planning. No architecture map or ADR directories/candidates exist under `docs/architecture`, `docs/adr`, `docs/adrs`, or `docs/decisions`, or the inspected documentation file list. Map HEAD/freshness and ADR statuses are therefore unavailable; do not generate them during planning. Direct key-path checks covered `RouterApp`, `ControlsView`, `AccountSetupView`, both setup controllers, `PrivateStore`, `SetupTransactionStore`, `KeychainStore`, Node account setup, native interaction fixtures, and packaging.

Important existing interfaces:

- `SetupPreview` already carries context, non-secret configuration revision, source kind, account candidates, mappings, original connection and optional recognized helper hint. Do not hash raw provider TOML/auth arguments.
- `AccountSetupController.save` already owns fresh authorization, the setup lease, native creation receipts, helper acknowledgement and reconciliation. It accepts at most one newly created item per operation. Current supported imports need no larger transaction: enabled imports already have references; legacy conversion has one missing global reference.
- `RouterController` selects configuration through a guarded method and shares inspection/mutation authority. Its initial selection recognizes the journal and historical normal path. Do not replace this with directory scanning.
- Native `browseMetadata` supports counted omission of unusable rows; strict `lookup` rejects ambiguous or unsupported exact evidence. A nil Keychain path currently means the broad native search list. Preserve that low-level meaning for existing explicit callers; make ordinary UI callers pass a resolved path.
- `NativeProjectHost`, `NativeClipboard`, and existing setup backend/keychain fixtures exercise rendered controls and the native responder chain. Reuse them rather than invent an accessibility automation framework.

Verification commands and provenance:

| Command | Current repository source | Passing meaning |
|---|---|---|
| `npm run companion:test` | `package.json`, `companion/README.md` | XCTest core/app suites pass, including native interaction tests |
| `swift test --package-path companion --filter KeychainStoreTests` and the same filter form for existing setup/controller/presentation classes | `docs/validation/keychain-lookup-fix.md`, `docs/validation/companion-project-assignment-editing.md` | Focused relevant suites pass; filter names for new classes may use the same SwiftPM facility |
| `npm test` | `package.json` | Full Node suite passes; final run uses a current built app |
| `node --test test/account-setup.test.js test/activation.test.js` | `docs/superpowers/plans/2026-11-16-companion-project-assignment-editing.md`, Task 3 verification | Focused Node setup/recovery suites pass |
| `npm run companion:build` | `package.json`, `scripts/build-companion.mjs` | Fresh release bundle at `dist/Codex Project Router.app`, ad-hoc signing succeeds |
| `npm run companion:package-test` | `package.json`, `test/companion-package.test.js` | All package cases pass, zero skipped, including relocated/source-denied checks and native Keychain probe |
| `git diff --check` | Prior plan and `docs/validation/companion-selectable-text.md` | No whitespace errors |

Run native/GUI suites and package checks sequentially. Do not freeze historical test counts: the latest package suite includes observer tests in addition to its artifact integration cases. Record actual totals and zero required skips. A previously documented serial Node diagnostic is not an excuse to silently replace a failing required command.

After plan approval only: identify both artifact paths and their separate approval messages, recheck status and remote configuration, safely fetch/fast-forward `main` without losing the uncommitted artifacts or other changes, then create `feat/companion-guided-account-setup` in this checkout. If fast-forward is unsafe, preserve work and report the concrete divergence. Commit only the approved specification and plan first (`docs: record guided account setup specification and plan`). Do not create a branch, update main, or commit during planning. Recheck changed key paths if main advanced; material plan changes need renewed approval.

## Review Focus

1. A late metadata/suggestion result arrives after the user changes steps, account, source, or key method: it must not install a key or clear a newer error. Add a gated async test in Tasks 2/5.
2. A draft's original-key confirmation outlives a changed or unrecognizable provider helper: it must require fresh confirmation without hashing/executing auth. Add resume/save evidence tests in Tasks 3/4.
3. The window close button, Escape, and menu Quit can bypass a visible form's buttons: they must preserve the save/discard/cancel choice and existing mutation/recovery priority. Add delegate/native tests in Task 6.
4. Native item creation succeeds but configuration acknowledgement or draft cleanup fails: show the saved/uncertain outcome accurately and never offer duplicate creation. Add tests in Tasks 6/7.
5. An existing configuration remains selected while an unfinished later account is saved: launch/resume must keep the working setup available and must not replay stale assignments. Add cross-launch tests in Tasks 4/6.

## File structure and interfaces

| File | Responsibility |
|---|---|
| Modify `src/account-setup.js` and `test/account-setup.test.js` | Narrow safe timing-field recognition and regression evidence |
| Modify `companion/Sources/CompanionCore/KeychainStore.swift`, `AccountTypes.swift`, `AccountSetupController.swift` | Explicit browser scope, supported default discovery, typed suggestion outcomes; retain strict exact lookup and transaction owner |
| Create `companion/Sources/CompanionCore/SetupDraft.swift` | Versioned non-secret draft/source/account records and resume comparisons |
| Create `companion/Sources/CompanionCore/SetupWorkspaceStore.swift` | Private atomic draft persistence and fresh managed configuration destinations |
| Create `companion/Sources/CodexProjectRouter/AccountSetupFlow.swift` | Extract current form/intent/secret-entry types from `AccountSetupView`; implement step navigation, relevant task steps, validation and draft conversion |
| Create `companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift` | Scoped metadata browser with fixed destination, nearby feedback and optional advanced filters/location |
| Modify `companion/Sources/CodexProjectRouter/AccountSetupView.swift` | Shared step content and footer for inline first setup and later popups |
| Create `companion/Sources/CodexProjectRouter/SetupNavigation.swift` | Small main-window welcome/resume/guide/browse/everyday presentation and close-decision state |
| Modify `ControlsView.swift`, `RouterApp.swift`, `QuitGuidance.swift` only as necessary in the same app directory | Mount the guide, account sheets, safe close/Quit handling and reachable recovery; keep existing project list |
| Modify `companion/Sources/CompanionCore/RouterController.swift` | Narrow first-destination preparation at final save; retain current operational authorization |
| Extend existing core/app setup, keychain, router and Quit tests; create matching `SetupDraftTests.swift`, `SetupWorkspaceStoreTests.swift`, `AccountSetupFlowTests.swift`, `SetupNavigationTests.swift` | Storage/state/native regressions owned by their respective tasks |
| Extend `test/helpers/keychain-package-probe.swift`, `test/companion-package.test.js`, and their existing explicit Swift compile list | Actual native scoped lookup/reader and isolated packaged launch evidence |
| Update `README.md`, `companion/README.md`, `docs/operating-guide.md`; create `docs/validation/companion-guided-account-setup.md` | Current user workflow, disposable first-use procedure, sanitized verification record |

All new Swift production files are found automatically by SwiftPM. The package Keychain harness has an explicit source list; update it if its imported production types gain a file dependency. Do not restructure unrelated files or create generic workflow/storage frameworks.

### Task 1: Recognize compatible provider key hints [size: S | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth]

**Acceptance criteria:** AC-03, AC-10, AC-21, AC-23.

**Risk:** Auth metadata must not become permission to execute a helper, inspect arbitrary command arguments, or choose a key automatically.

**Files:** Modify `src/account-setup.js` and `test/account-setup.test.js`.

**Interfaces:** Keep `previewAccountSetup({configPath,browseHome})` and `SetupPreview.incomingHint` wire shape unchanged. `incomingHint(auth)` continues to return only `{service,account,keychainPath?}` or null.

- [ ] **Step 1 — Add failing hint regressions.** Extend `fixtureSetup` provider TOML using synthetic numeric timing fields. Test `provider timing metadata preserves exact incoming hint`, asserting `assert.deepEqual((await f.preview()).incomingHint, ref)` with either/both `timeout_ms` and `refresh_interval_ms`. Test invalid numeric/type values, unknown auth keys, duplicate service/account/password flags, extra commands/flags and unsupported helper paths return null, and provider/configuration bytes remain unchanged. Retain the existing setup/activation no-credential-read checks; review the small recognizer change for absence of process/credential access.
- [ ] **Step 2 — Verify RED.** Run `node --test test/account-setup.test.js test/activation.test.js`. Expect the new valid-timing hint assertions to fail because the existing allowlist rejects the extra properties; distinguish unrelated environmental failures before proceeding.
- [ ] **Step 3 — Implement narrow recognition.** In `incomingHint(auth)`, permit only existing `command,args` plus optional `timeout_ms,refresh_interval_ms`; accept finite safe non-negative integer timing values. Keep the existing fixed absolute helper path, argument grammar, reference bounds and unknown-property rejection. Return no timing/auth data in the hint. Do not change provider compatibility, helper execution, routing authentication or configuration schema.
- [ ] **Step 4 — Verify GREEN.** Repeat `node --test test/account-setup.test.js test/activation.test.js`; expect new hint cases and existing setup/import/recovery tests to pass. The complete Node suite belongs to final verification after integration.
- [ ] **Step 5 — Commit the bounded fix.** Commit the two changed files with `fix: recognize provider timing settings in key suggestions`.

### Task 2: Make ordinary saved-key searches explicit and reliable [size: M | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth]

**Acceptance criteria:** AC-03, AC-08, AC-09, AC-10, AC-11, AC-23.

**Risk:** Narrowing the default scope must not silently weaken strict item matching, leak secrets, or claim a partial multi-Keychain result is complete.

**Files:** Modify `KeychainStore.swift`, `AccountTypes.swift`, `AccountSetupController.swift`; extend `KeychainStoreTests.swift`, `AccountSetupControllerTests.swift` and existing fake security fixtures.

**Interfaces:**

- Add `ScopedKeychainMetadataListing` with `keychainPath: String` and `listing: KeychainMetadataListing`.
- Change `AccountSetupController.listCredentials(service: String? = nil, account: String? = nil, keychainPath: String? = nil) async throws -> ScopedKeychainMetadataListing`. Resolve nil to the validated supported default path before calling native browsing; do not pass nil onward.
- Add `IncomingKeySuggestion` cases `.unrecognized` and `.searched(keychainPath: String, reference: CredentialReference?)`; change `suggestedIncomingCredential() async throws -> IncomingKeySuggestion`. Honor an explicit hint path; otherwise search only the supported default path and return its scope. Strict lookup still throws on ambiguity/unsupported exact evidence.
- Keep `KeychainStore.browseMetadata`, strict `lookup`, serialized Security operations and existing creation API intact. Validate reader compatibility when native default-path discovery returns a path, using existing `openKeychain` checks without reading items.

- [ ] **Step 1 — Add failing scoped-search tests.** Configure the fake native search list with default user plus unsupported system paths; assert `listCredentials()` queries only the default, returns that exact scope, preserves omission counts and creates nothing. Assert empty filters are absent from the native query, explicit other location is honored, failed/unsupported default does not fall back, and a requested query failure returns no partial listing. Retain exact-lookup duplicate/contradictory/secret-row rejection tests. Suggestion tests assert found, absent, unrecognized, explicit-path and ambiguity outcomes; lookup and suggestions never set a confirmed selection.
- [ ] **Step 2 — Verify RED.** Run `swift test --package-path companion --filter KeychainStoreTests` and `swift test --package-path companion --filter AccountSetupControllerTests` sequentially. Expect missing scoped/suggestion types or failing scope assertions.
- [ ] **Step 3 — Implement the interfaces.** Capture path and filters before awaiting native work. Keep global-list semantics only for explicit existing low-level callers, including receipt recovery; existing exact receipt checks must not become permissive browsing. Preserve counted omission policy and full failure of a requested scope. Adapt old tests to typed results, retaining their safety assertions.
- [ ] **Step 4 — Verify GREEN.** Repeat both focused commands. Expect all tests to pass and all metadata query assertions to specify `kSecReturnData: false`, no helper executions, and zero add/update/delete operations. Keep UI action generation/focus checks for Task 5, which owns their state.
- [ ] **Step 5 — Commit.** Commit these core changes and tests with `fix: scope companion key searches to a supported user keychain`.

### Task 3: Persist safe unfinished setup independently [size: M | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,data]

**Acceptance criteria:** AC-12, AC-13, AC-14, AC-15, AC-17, AC-23.

**Risk:** Private draft/location storage must not overwrite unsafe evidence, store secrets, or make abandoned activation directories appear clean.

**Files:** Create `SetupDraft.swift`, `SetupWorkspaceStore.swift`, `SetupDraftTests.swift`, `SetupWorkspaceStoreTests.swift` in their mapped core directories; leave `PrivateStore` journal format and `SetupTransactionStore` receipts unchanged.

**Interfaces:**

- `SetupDraft: Codable, Equatable`: `schemaVersion = 1`, `id: UUID`, task intent, current step, destination, source identity, incomplete account fields, saved-key references/key method, original-key/default selections and confirmations. Define draft-owned Codable enums for intent/step/key method in this core file; map app types to them explicitly, without importing the executable module into core. It has no secret field, arbitrary payload, routing-map snapshot, or credential hash.
- `SetupDraft.Source: Codable, Equatable`: `context: ActivationContext`, `configurationRevision: String`, `sourceKind: String`, `incomingHint: SetupPreview.IncomingHint?`, and `originalDirectURL: String`. Construct only from validated previews. A change to any relevant field invalidates affected confirmation; unknown helper identity requires fresh original-key review on resume.
- `SetupWorkspaceStore.init(root: URL)`, `loadDraft() throws -> SetupDraft?`, `saveDraft(_ draft: SetupDraft) throws`, `removeDraft(id: UUID) throws`, `allocateConfigurationDestination() throws -> URL`.
- Root is the existing private `~/.codex-project-router` root (injected for tests). Store one draft at `companion/setup-draft.json`; allocate new missing destinations at `setups/<UUID>/config.json`. Use a 1 MiB draft bound matching setup payload limits, strict version/nested-key validation, 0700 private directories, 0600 regular singly linked files, no-follow canonical paths, synced atomic replacement and compare-before-replace evidence. Retain the loaded file identity/content as the store's expected baseline, so a concurrent change cannot be accepted merely by rereading it immediately before replacement. Only create absent owned directories; never chmod existing unrelated paths. Remove only the expected draft ID and unchanged observed evidence.

- [ ] **Step 1 — Add failing storage tests.** Round-trip incomplete names/addresses, saved-key selections and confirmations. Assert encoded JSON has exactly allowlisted fields; injected `secret`/unknown nested fields, invalid version, oversized records, malformed references, symlinks, hardlinks, incorrect owner/mode and stale replacement are rejected without overwriting evidence. A failed write preserves the old draft. Allocation creates an empty private UUID directory separate from a fixture containing old `activation.json`; it never scans/imports that fixture or modifies its bytes. Tests use injected temporary roots and assert runnable config/journal/receipt bytes are unchanged.
- [ ] **Step 2 — Verify RED.** Run `npm run companion:test`. Expect missing draft/store types, then the corresponding new behavior failures once test declarations compile.
- [ ] **Step 3 — Implement bounded storage.** Follow the nearby descriptor-based Darwin/private-write patterns directly. Draft loading never executes processes or accesses Keychain. Store no provider TOML, arbitrary auth args or mappings to replay. Validate/remove by expected identity; expose failed draft deletion as a separate cleanup error. Do not abstract all existing stores behind a new framework.
- [ ] **Step 4 — Verify GREEN.** Run `npm run companion:test`; expect storage/security tests and existing private-store/receipt tests to pass. Confirm temporary roots are removed by their owning fixtures, without deleting any non-test data.
- [ ] **Step 5 — Commit.** Commit only new core draft/workspace files and tests with `feat: save unfinished companion setup privately`.

### Task 4: Model guided account decisions and resume behavior [size: M | risk: data | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: data,migrations,auth]

**Acceptance criteria:** AC-02, AC-03, AC-04, AC-05, AC-06, AC-12, AC-13, AC-14, AC-16, AC-20, AC-21.

**Risk:** Step conversion/resume can reset defaults, lose imported pairs or convert stale form data into a new configuration.

**Files:** Create `AccountSetupFlow.swift` and `AccountSetupFlowTests.swift`; extract/adapt form types and tests from `AccountSetupView.swift` and `AccountSetupPresentationTests.swift`. No router schema expansion.

**Interfaces:**

- Move `AccountSetupIntent`, `AccountSecretEntry`, `AccountFormError`, `AccountSetupForm` into the flow file. Retain `AccountSetupForm(preview:intent:)`, `change() throws -> SetupChange`, `prepareSave(entry:)`, `bindingPreview`, and `useNewCredential(for:keychainPath:)` where still used; replace `noDefault` ordinary-flow semantics with draft pausing. Extend intent with `.complete` to finish missing incoming/default choices without creating another account.
- Add `AccountSetupStep: Equatable` cases `.codexKey`, `.accountDetails(String)`, `.accountKey(String)`, `.defaultAccount`, `.review` (associated String is an account ID).
- Add main-actor observable `AccountSetupFlow.init(preview: SetupPreview, intent: AccountSetupIntent)`, `steps: [AccountSetupStep]`, `step`, `form`, `secret: AccountSecretEntry`, `next() throws`, `back()`, `selectKeyMethod(_:for:)`, `confirmCodexKey(_:)`, `confirmDefault(_:)`, `makeDraft(id: UUID) -> SetupDraft`, `restore(_ draft: SetupDraft, against preview: SetupPreview) throws`, and `clearSecret()`.
- Flow state owns the ephemeral pasted value; Codable draft state cannot own it. `prepareSave(entry:)` transfers it only to the existing `KeychainSecret`/controller path. Preserve the current one-new-item-per-operation rule; supported imports with existing pairs never re-create those keys.

- [ ] **Step 1 — Add failing decision tests.** Assert the exact first-create step sequence, one account with empty details, no implicit incoming/default choice, inline field validation and complete prefix preservation. Test same/different role references and explicit outgoing reuse. Add-account skips valid original/default steps, set-default shows only relevant steps, completion adds no account, and imports preserve every pair/ID/alias while requesting only missing keys. All step/navigation operations leave backend mutation counters at zero.
- [ ] **Step 2 — Add failing resume/lifetime tests.** Use a synthetic pasted sentinel: Back/Next retains it in the same session; changing to saved mode, finishing later, discard/close, and consumed failed/successful saves clear it. Draft encoding never contains it. Restoring a draft preserves non-secret progress and stable new-account IDs but needs pasted-key re-entry. Changed source revision/context/hint or unrecognized helper invalidates affected confirmation; require fresh imported preview and review rather than replaying mappings. Changing one choice invalidates its dependent review/default confirmation without erasing unrelated fields.
- [ ] **Step 3 — Verify RED.** Run `npm run companion:test`; expect missing flow APIs or the specified step/choice/lifetime assertions to fail. Keep existing save/import tests active rather than deleting contradictory tests without replacements.
- [ ] **Step 4 — Implement flow and projection.** New account starts blank even though preview offers an original-direct candidate. Existing/imported values are preserved. Build `SetupChange` only after required choices are complete. Keep existing enabled-import verifier and endpoint/reference immutability checks. Resume binds to fresh preview/source; unknown auth identity cannot be declared unchanged by hashing provider content. Default confirmation follows account key selection; one first account still requires an explicit action. No partial `SetupChange` is saved for finish-later.
- [ ] **Step 5 — Verify GREEN and commit.** Run `npm run companion:test`; expect all model/import/lifetime tests to pass. Commit with `feat: model guided companion account setup`.

### Task 5: Render clear reusable steps and nearby feedback [size: L | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth,concurrency]

**Acceptance criteria:** AC-02, AC-03, AC-04, AC-05, AC-06, AC-07, AC-08, AC-09, AC-10, AC-11, AC-13, AC-16, AC-22.

**Risk:** Focus/selection can expose a pasted value or apply a saved key to the wrong role. Async generations are a local containment mechanism, not another router concurrency subsystem.

**Files:** Modify `AccountSetupView.swift`; create `SavedKeyPickerView.swift`; extend `AccountSetupActionTests.swift`, `AccountSetupPresentationTests.swift` and native text/host fixtures only as needed.

**Interfaces:**

- `AccountSetupView.PresentationStyle` has `.inline` and `.sheet`. Use `init(router: RouterController, setup: AccountSetupController, flow: AccountSetupFlow, style: PresentationStyle, onSave: @escaping () -> Void, onFinishLater: @escaping () -> Void, onClose: @escaping () -> Void)`. Parent owns persistence and navigation; the view owns neither activation nor config switching.
- `SavedKeyPickerView.Role` has `.codexConnection` and `.account(String)`. Use `init(setup: AccountSetupController, role: Role, onChoose: @escaping (CredentialReference) -> Void)`. It captures scope/filter/generation for each query and discards obsolete completion. Selection never mutates another role. Advanced contains optional filter/location controls only.
- Use the existing `NativeProjectHost` native press/selection/clipboard helpers. Accessibility identifiers may identify step, key method, feedback, and primary navigation; do not expose secret values in identifiers.

- [ ] **Step 1 — Add failing native step tests.** Mount rendered steps in both presentation styles. Assert headings/help distinguish the original key from account key; name/address labels persist with empty initial values; radio controls switch methods; the concealed paste field is directly below its selection and in view. Assert no required key controls are hidden in Advanced and no destination/no-default dropdown is present. Native selection and ⌘C copy synthetic ordinary text while attempted secure-field copy/accessibility does not reveal the sentinel.
- [ ] **Step 2 — Add failing feedback/control tests.** Use gated lookups to change step/account/method while a result waits; assert it cannot install a key or overwrite current feedback. Exercise waiting/empty/found/unrecognized/ambiguous/denied/unsupported/omitted results and final save errors at minimum supported window size after scrolling. Assert visible feedback/focus, actual selected scope, clear manual fallback, no duplicated helper call, keyboard Back/Next/default confirmation, and zero backend mutations before final Save. Use native selected-key actions, not test-only direct form mutation, for the common paths.
- [ ] **Step 3 — Verify RED.** Run `swift test --package-path companion --filter AccountSetupActionTests` and `swift test --package-path companion --filter AccountSetupPresentationTests` sequentially. Expect the new native controls/nearby feedback behavior to be absent.
- [ ] **Step 4 — Render the shared guide.** Apply specification §§6–7 meanings with plain copy. Use a named progress indicator, fixed navigation/footer, labeled fields, per-role key browser, explicit original/default confirmation, review/edit links, and nearby scope/results/errors. Bring blocking feedback into view with native/accessibility focus. Keep pasted values native/in memory through same-session navigation; clear on specified boundaries. Respect `setup.canDismiss` and controller save authority; visible read-only guidance explains why Save is unavailable.
- [ ] **Step 5 — Remove replaced presentation.** Remove obsolete shared Advanced credential section, destination picker, “Leave incoming unset”, “No outgoing credential selected”, and normal-flow no-default option. Preserve exceptional exact-reference/path and receipt/reconcile information with understandable explanations, without adding unsupported provisioning capability.
- [ ] **Step 6 — Verify GREEN and commit.** Repeat the two focused commands, then `npm run companion:test`. Inspect captured synthetic native layouts for both key modes, review and errors; record unobserved accessibility/manual behavior honestly. Commit with `feat: guide users through account and api key choices`.

### Task 6: Integrate welcome, drafts, close handling and everyday controls [size: L | risk: concurrency | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: concurrency,data,auth]

**Acceptance criteria:** AC-01, AC-07, AC-12, AC-13, AC-14, AC-15, AC-16, AC-17, AC-18, AC-19, AC-20, AC-22.

**Risk:** Navigation/refresh/close must not bypass current router ownership, final-save authorization or uncertain-operation tracking. This task integrates already-tested storage/form/transaction components; it does not replace their safety mechanisms.

**Files:** Create `SetupNavigation.swift`/`SetupNavigationTests.swift`; modify `ControlsView.swift`, `RouterApp.swift`, `RouterController.swift`, `AccountSetupController.swift`, and only necessary Quit guidance code. Extend existing controller, missing-configuration integration, Controls, Quit alert/guidance and setup action tests.

**Interfaces:**

- Add observable `SetupNavigation` with presentation `.welcome`, `.resume`, `.guide`, `.projects`, `.everyday`, `.needsAttention`; `refreshEntry() async`, `beginNewSetup() async`, `resumeDraft() async`, `saveAndFinishLater() async`, `discardDraft() throws`, and `requestClose() async -> Bool`. It receives router, account setup and workspace stores through init. Recovery/uncertain operational evidence takes precedence over resume/welcome; browsing projects is read-only until ready.
- Add `AccountSetupController.refresh(configuration: URL? = nil) async`; an explicit pending destination can be previewed using the backend without changing the active selection. Existing no-argument calls retain their behavior. Bind outstanding lookup/preview work to source and generation.
- Extend `save` with optional `configuration: URL? = nil` (existing call sites stay valid). For a different new missing destination, only the final explicit Save may call `RouterController.prepareFirstSetupDestination(_ path: URL) async throws` before the existing same-selected-context save transaction. This method permits only first setup with no ready active setup and fresh safe current/candidate evidence; use existing guarded selection, then re-preview and compare context/revision/hint/original connection before creation. It is not a cross-configuration save API. Ready existing account tasks continue using the selected configuration.
- A selected pending destination may be retained after an attempted final Save so relaunch finds its receipt/recovery evidence. Preparing/viewing/saving a draft never switches a working setup. Do not roll back or conceal a selected uncertain context. Complete success returns to everyday controls; a post-success draft-cleanup error says setup was saved and cleanup needs attention, never offers key re-creation. On relaunch, recognize the exact already-saved account/default/receipt outcome before handling that leftover draft; do not resume it as another new-key creation.
- The single draft slot cannot silently replace another unfinished task. Offer to resume it, explicitly discard it before starting the new task, or cancel; a ready current setup remains usable throughout.
- Route window close/Escape and an otherwise permitted idle Quit through the same save/discard/keep-working decision. First apply existing in-progress/recovery/Quit guards; cancellation must not stop a router or dismiss its recovery guidance. Preserve the reusable single controls window, menu bar, Dock and activation-policy behavior.

- [ ] **Step 1 — Add failing launch/navigation tests.** Cover clean root, saved first-use draft, ready selected/default-path config, ready config plus add-account draft, a request to start a different task while a draft exists, incomplete/legacy import, missing selected path, corrupt private/draft state, renamed normal config beside activation evidence, and interrupted created-item receipt at a managed pending destination. Assert precedence, reachable recovery/read-only projects, preservation of the draft and working selection/default/assignments, no automatic config scan/migration and zero startup/activation counts.
- [ ] **Step 2 — Add failing close/finish-later tests.** Drive native close, Escape and menu Quit with unsaved progress. Assert save/discard/cancel outcomes, failed draft save leaves form/secret handling truthful, reopening retains intended non-secret steps, and existing blocked-Quit guidance retains its focus target. A running ready setup plus later draft can keep running; closing a guide cannot bypass controller restrictions. Test selection/lookup completing during close does not re-open or mutate the discarded form.
- [ ] **Step 3 — Add failing final-save boundary tests.** Use actual Node missing-configuration preview plus fake native credentials as in `MissingConfigurationIntegrationTests`. Assert preview/Next/draft saving leave current selection/config/provider unchanged. Final explicit Save selects only the permitted fresh destination, revalidates both source and safety evidence, and then uses the current lease/receipt/save path. Inject an occupied port, conflicting old context, lock, changed source/hint, active child and pending assignment. Assert no key creation/config write. Test item-created/commit-lost and saved/draft-delete-failed outcomes, including relaunch after failed cleanup; never retry creation automatically.
- [ ] **Step 4 — Verify RED.** Run `npm run companion:test`. Expect missing navigation/destination APIs or failed lifecycle assertions; retain existing recovery/import/assignment regression coverage.
- [ ] **Step 5 — Integrate the interfaces.** Allocate a fresh private candidate only from valid create-new entry; keep it in flow/draft until final Save. Refresh/reread draft/source evidence before resume/save. Opening a ready existing config uses normal guarded file selection and opens everyday controls; older/incomplete configs get relevant guide steps. Wire close callbacks once and serialize requests to avoid double dialogs. If menu Quit was requested, resolve unsaved input before any destructive idle-exit action while honoring higher-priority operational guards.
- [ ] **Step 6 — Update everyday presentation.** Put router status with separate Start/Stop and project routing On/Off controls at the top, show default and original-connection meaning, keep account actions easy to find, and put configuration switching in Advanced. Do not retain first-use create/import buttons as everyday primary actions. Retain project list grouping/search/hiding/editing, automatic refresh, assignment Save and apply, truthful unconfirmed state and recovery actions. Save success does not invoke Start or activation; missing Node prerequisite remains visible and actionable.
- [ ] **Step 7 — Verify GREEN and commit.** Run `npm run companion:test`; expect entry, close, first-save, import, recovery and all existing application/core suites to pass. Commit with `feat: integrate resumable first use and clearer router controls`.

### Task 7: Verify the native and packaged end-to-end setup outcome [size: M | risk: security | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: security,auth,data]

**Acceptance criteria:** AC-01–AC-23, with primary new integration evidence for AC-08, AC-10–AC-17, AC-19, AC-20, AC-22, AC-23.

**Risk:** Acceptance fixtures must prove the production native path without reading real secrets, changing the real default Keychain, or mutating live configuration.

**Files:** Extend existing setup native/core tests, `test/helpers/keychain-package-probe.swift`, `test/companion-package.test.js` and explicit production source lists. Extend synthetic fixtures in place; no product test-mode switches.

**Interfaces:** Consume completed setup views/navigation/core store and existing package lifecycle/native-window observer. Use production `KeychainStore` and the bundled fixed reader with positively owned disposable resources; only fixed pass/fail/count markers leave native probes. Keep `HOME`/`CFFIXED_USER_HOME` child launch isolation already implemented by package tests; do not repurpose global shell home variables.

- [ ] **Step 1 — Add failing integrated acceptance cases.** Drive complete saved-key and pasted-key guides through rendered controls with synthetic provider settings, finish-later/relaunch, explicit default and final Save. Route new-key storage to a positively owned disposable Keychain through the explained location choice. Assert resulting ready schema-2 records, correct references/prefix, no provider-byte changes, no starts/activations, cleared draft and no pasted secret in persisted files. Reopen the ready setup and add a paused second account without resetting it. Include import/recovery and failed-creation/reconciliation cases using existing deterministic fixtures.
- [ ] **Step 2 — Add native scope/reader coverage.** Extend the native probe to exercise production `KeychainStore.browseMetadata` on its owned explicit path and verify metadata scope, creation and bundled-reader compatibility. Pair this with the controller tests proving nil UI scope resolves before native calls. Separately call production native default discovery and query that exact path with a unique synthetic service/account filter that returns no real user's items; inspect native search-list membership metadata only to establish the System-Keychain condition where available. This uses the same native methods as the UI without compiling a new fake controller into the standalone probe. Do not change the user's default/search list to manufacture the condition. The fake native-list regression remains deterministic on machines without System in that list. A missing environmental observation is documented rather than asserted as observed. Preserve current cleanup ownership checks and no broad grants.
- [ ] **Step 3 — Verify the test additions.** Run `npm run companion:test`; new integration checks must first demonstrate the target missing behavior if not already covered, then pass against the implementation. If integration reveals a defect, add/retain its failing regression, fix the owning scoped code, and rerun affected checks. Do not introduce deliberate unrelated breakage merely to produce RED for already-working paths.
- [ ] **Step 4 — Exercise current packaged startup.** Run `npm run companion:build`, then `npm run companion:package-test`. Extend existing isolated relocated/source-denied native launch checks to observe welcome on a genuinely clean synthetic home and everyday controls for a ready synthetic setup, with real private-store lock and real-home untouched guards. Preserve native observer deadlines/owned-process cleanup and bundled routing/import/assignment checks. Expect fresh signed build, all required package cases passing and zero skips.
- [ ] **Step 5 — Inspect native interaction and commit.** Inspect synthetic native layouts at supported minimum and normal sizes, both key methods, lookup failure, review, resume prompt and later sheets. Verify Back/Next/Return/Escape/close, text selection and accessible feedback through native actions; record limits such as unobserved screen-reader narration or macOS versions. Commit test/scoped fixes with `test: verify guided setup with isolated native and packaged flows`.

### Task 8: Document, verify, review and deliver this increment [size: M | risk: none | mechanical: false | clear_pattern: true | objectively_verifiable: true | concerns: none]

**Acceptance criteria:** AC-01–AC-24, primary delivery obligation AC-24.

**Files:** Update `README.md`, `companion/README.md`, `docs/operating-guide.md`; create `docs/validation/companion-guided-account-setup.md`; update only lifecycle/evidence metadata on this increment's artifacts.

**Interfaces:** Consume actual verified UI labels, commits, native/package observations and approved requirements. Produce accurate current instructions and sanitized evidence; no real endpoints, references, config files, raw traces or credentials enter Git.

- [ ] **Step 1 — Write the user workflow and isolated repeat procedure.** Explain account/name/address/key, original Codex key purpose, the two key methods, explicit default, save versus Start, project routing Off/On, pausing/resuming, opening/importing and exceptional scope/recovery options. Use actual final UI labels. Include the repository's demonstrated child-launch isolation (`HOME` and `CFFIXED_USER_HOME`, with real-home lock/file guards), a disposable home/provider fixture, and return-to-normal/owned cleanup instructions. The native production app reads Foundation home, so verify it points to disposable state; do not claim a shell `HOME` override alone is enough. Provide the procedure in the operating guide; avoid a destructive reset feature or requiring renamed real files. No real-provider request or test key in shell arguments is needed.
- [ ] **Step 2 — Run final verification sequentially.** Run `npm run companion:test`, `npm run companion:build`, `npm test`, `npm run companion:package-test`, then `git diff --check`. Expect all native/Node cases passing, current signed bundle and all required package cases with zero skips. Run the native GUI suites independently. Repeat/broaden only for actual changes, new failures or unresolved concerns. Preserve failures in the evidence rather than hiding them behind an alternative command.
- [ ] **Step 3 — Record validation.** Map each AC to tests and native observations, including both key paths, System/default-scope evidence and its environmental limits, timing suggestions, draft privacy/lifetime/resume, existing-ready/import/recovery behavior, source-change rejection, close/Quit, selectable text and minimum-size layout. Distinguish actual production native metadata evidence from fake Security tests and bundled-reader creation proof from packaged-app consent identity. State that a real provider reply, billing and non-technical-user comprehension await the user's later walkthrough. Record exact built commit/product state and resource cleanup without actual secrets/paths.
- [ ] **Step 4 — Complete the final whole-branch review.** Invoke `personal-workflows:code-review`: specification review first; quality review only after specification PASS. Review all product/test/document changes against the approved pair. Resolve findings and rerun affected verification; material scope/plan changes return to their approval gates. Per-task review depends on the chosen execution method; this final sequential gate is always required.
- [ ] **Step 5 — Commit and report.** Commit documentation/evidence with `docs: explain and validate guided companion setup`; keep final review remedies in focused commits. Report working behavior, fresh command results, rebuilt `dist/Codex Project Router.app`, relevant limitations, commits and final status. State that the user can merge and begin the fresh walkthrough; do not push/merge or begin later work.

## Acceptance traceability

| Spec criteria | Owning tasks and evidence |
|---|---|
| AC-01 | Tasks 6–7 entry precedence and isolated packaged launch |
| AC-02, AC-04–AC-06 | Tasks 4–5 model plus actual native step/radio/default controls |
| AC-03, AC-10 | Tasks 1–2 helper grammar/typed scoped suggestions; Tasks 4–5 deliberate role choices |
| AC-07 | Tasks 5–7 final review/save, no automatic operation, runtime prerequisite feedback |
| AC-08–AC-09 | Task 2 requested/default scope/error policy; Task 7 actual native regression and reader |
| AC-11 | Tasks 2/5 captured scopes, stale async results and native focus/scroll tests |
| AC-12–AC-15 | Tasks 3–4 private draft/source/lifetime tests; Tasks 6–7 relaunch, pending destination and failure integration |
| AC-16 | Tasks 4–7 task-specific reuse, immutable import pairs and checkpoints |
| AC-17–AC-18 | Task 6 main-window lifecycle/recovery/everyday integration; Task 7 native observation |
| AC-19–AC-20 | Task 6 existing/new selected-context authorization and receipts; Task 7 interruption/native checks |
| AC-21 | Existing full routing/import/recovery suites retained by Tasks 1/4/6–8; package original/default/override probes |
| AC-22 | Tasks 5–7 native controls, focus, copy/concealment and scrolling |
| AC-23 | Task 7 native/package integration; Task 8 fresh complete verification |
| AC-24 | Task 8 current docs, isolated repeat procedure, validation and sequential final review/report |

## Assumptions, self-review and handoff

No material user decision remains for the approved product scope. Supporting implementation decisions are explicit above: one private draft, safe source metadata rather than raw auth fingerprints, one newly created item per existing transaction, and a final-save-only first-destination preparation using current router authority. They do not expand authentication support or permit cross-configuration writes. If a supported import is discovered to need multiple new native items in one operation, stop and report that concrete evidence rather than inventing a multi-key transaction.

Plan self-review: all 24 ACs have owners and evidence; step/interface names are consistent; each task has a test/verification/commit endpoint; the five Review Focus conditions have owning tests. The large rendering/integration tasks remain separate reviewable outcomes; their local checkbox steps do not add approval gates. Full tier is required by secret handling, private persistence, imports and asynchronous operation/recovery boundaries. Execution method remains a separate user preference at handoff, not an inferred approval.

**Execution endpoint:** Complete this guided-setup increment, verification, sequential review, rebuilt app, local commits and evidence report; then stop before push, merge, the user's fresh walkthrough or another increment.

**Current stage:** Stage 4 — implementation authorized under the separately approved saved specification and plan, using Subagent-driven execution. Branch preparation and local commits are authorized; push, merge and later increments remain unauthorized.
