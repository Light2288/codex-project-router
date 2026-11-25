# Companion guided account setup — specification

**Slug:** `companion-guided-account-setup`

**Type:** feature

**Status:** APPROVED

**Created:** 2026-11-25

**Updated:** 2026-11-25

**Implementation evidence:** COMPLETE. Product committed through `214afce`; Task 7 integration verification committed as `1139d6e`; usage/isolation/evidence documentation committed as `2f8fe91`. Final ordered native/build/Node/package/whitespace checks pass, with one privilege-dependent native ownership-fixture skip and zero package skips. The sole sequential whole-branch specification then quality review passes; quality findings NONE. See [validation](../../validation/companion-guided-account-setup.md) for exact reviewed identity, prior package-sufficiency history and retained limits. Ready for the user’s merge and fresh walkthrough; no push, merge or later increment performed. Approval status and requirements remain unchanged.

**Provenance:** The user's first-use walkthrough and requested usability improvements in this chat; repository inspection and the completed read-only diagnoses of provider suggestions and Keychain search; native clarification answers confirming the delivery endpoint, resumable non-secret progress, automatic private save location, one first account, consistency across account tasks, and main-window first setup; scope/design explicitly confirmed by “i confirm this scope and design”. That message authorized the DRAFT only. The saved DRAFT was then separately presented, and the user's following “approved” explicitly approved this specification. That approval authorized implementation planning only. The separately presented saved plan was subsequently approved by “plan approve, use recommended implementation approach with separate helpers”, authorizing Stage 4 with Subagent-driven execution.

**Artifact resolution:** Before creation, both specification and plan were MISSING for this exact slug, with no legacy candidate or conflict. This is the new canonical specification. The separately approved plan now uses this exact basename in `docs/superpowers/plans/`; the original specification-stage boundary was preserved.

## 1. Problem

The companion can already create and import account settings, use saved API keys, create Keychain entries, choose a default account, and route projects. Its setup presents several different decisions together, uses terms such as “incoming credential”, and hides required key selection under Advanced. Users cannot reliably tell which key they are choosing, what a button changed, or whether an action succeeded.

The user's walkthrough exposed concrete failures as well as wording problems: a compatible provider gets no key suggestion, the default broad Keychain search fails because its native list includes an unsupported system location, and errors can appear below the visible area. Merely changing labels would leave an unreliable first-use experience.

## 2. Delivery boundary and desired outcome

**Wider direction:** A companion that both technical and non-technical users can set up, understand, and use to assign provider accounts to projects.

**Selected increment:** Deliver a guided first setup, reuse its clearer steps in subsequent account tasks and imports, fix the related suggestion/search problems, and make the necessary everyday-window adjustments. A user with a supported existing custom API provider can launch the companion, identify Codex's existing key, set up one account using a saved or pasted key, explicitly confirm the default, save, and reach the everyday window ready to start.

The guide ends at **ready to start**, not at a first routed reply. Saving does not launch the router, change Codex's connection, restart Codex, or turn project routing On. The existing explicit integration and response-confirmation actions remain available afterward.

**Uncertainty resolved:** Automated and native checks establish whether the new guide is complete and usable, whether both key methods work, and whether unfinished progress resumes safely. The user's later fresh walkthrough will assess ease of understanding; synthetic success alone does not prove this for non-technical users.

**Boundary rationale:** First setup, key selection, incomplete progress, imports, and later account addition share state and safety rules. Delivering them together avoids replacing the initial confusing screen with a guide that returns to the same confusing controls for the next account. This increment does not redesign the full project list or expand routing capabilities.

**Necessary safeguards:** Preserve the existing configuration, credential, recovery, import, and routing guarantees; keep secrets out of drafts; provide current documentation, an isolated repeatable first-use test, native usability evidence, regression tests, a rebuilt signed app, and final specification/quality review.

**Execution endpoint:** After separate specification and plan approvals, implement only this increment, complete verification and review, rebuild the app, commit locally under the approved Git workflow, report the working result and its limits, and stop for the user's merge and new walkthrough. Do not push, merge, or begin another increment.

## 3. Current behavior and evidence

Repository inspection at design confirmation found clean `main` at `68d4b93` with selectable-text changes merged. The relevant boundaries are:

- `ControlsView.swift` combines everyday routing, account/configuration actions, and Advanced controls. Missing configuration still shows project rows and technical setup guidance.
- `AccountSetupView.swift` uses one large form for account details, outgoing key entry, default selection, incoming-key confirmation, and metadata lookup. Choosing a key method expands a shared Advanced section; a destination picker can apply a selection to different roles.
- `AccountSetupController.swift` and `SetupTransactionStore.swift` already coordinate previews, safe saves, native key creation, receipts, and uncertain outcomes.
- `KeychainStore.swift` can browse metadata without reading key values, rejects unsupported locations, and creates reader-compatible generic-password entries.
- `src/account-setup.js` previews and writes account configuration, preserves original direct settings, and recognizes a narrow fixed Keychain helper invocation.
- Schema-2 router configuration requires complete account records. It is not an appropriate storage format for partly filled forms.

Two diagnosed causes are included in this increment:

1. `incomingHint(auth)` accepts only `command` and `args`. Legitimate timing fields `timeout_ms` and `refresh_interval_ms` prevent suggestions for the user's otherwise recognized helper. The UI reports the result far from the action.
2. The native `SecKeychainCopySearchList` can contain a system-owned Keychain. Opening that location fails the existing user-ownership check and fails the entire broad search. The command-line user-domain list is not equivalent to this native list. The new default scope must avoid requesting unsupported system locations rather than silently publish a partial search.

No operational key values were needed for these diagnoses. The user's private addresses, key references, and project details are not specification fixtures.

## 4. Approaches and selected design

| Approach | Tradeoff | Disposition |
|---|---|---|
| Relabel and rearrange the existing long form | Smallest visual change, but leaves several unrelated key roles and required work in one crowded screen | Does not meet the agreed need for guidance |
| Guided first setup with shared steps for later account tasks | More state/navigation work, but gives each decision a clear purpose and keeps later tasks consistent | Selected in the confirmed design |
| Broad redesign of projects, accounts, operations, and distribution | Could address more product issues, but expands beyond the walkthrough and delays a testable setup outcome | Deferred |

First setup occupies the existing main controls window. After successful saving, that window becomes the everyday view. Later account tasks use focused popups with the same step components and wording. This does not introduce multiple independent controls windows or another onboarding application.

The semantic sequence, safety rules, and explicit choices below are requirements. Precise spacing, icons, progress-indicator style, internal type names, and shared-component boundaries remain builder choices. Copy examples express the intended meaning; equally clear wording is acceptable. Do not turn these choices into a new generic workflow framework.

## 5. Entry, resume, and navigation

### Determine what the user needs

Before offering fresh setup, inspect known selected/default configuration and existing operational evidence using current privacy rules. Preserve discovery of a recognized existing normal-path configuration; do not scan renamed backups or arbitrarily import files.

| Observed condition | Presentation |
|---|---|
| No recognized configuration, draft, or recovery obligation | Welcome with create/open choices |
| Valid unfinished draft in the same context | Offer to resume it, start over, or open another setup |
| Ready existing account configuration | Everyday window; no compulsory first-use guide |
| Selected legacy configuration or incomplete account setup | Relevant guided import/completion steps, with existing choices retained |
| Missing, unsafe, conflicting, or unreadable previously selected configuration | Explain the issue and offer safe inspection/selection; do not silently treat it as a fresh install |
| Pending recovery, uncertain mutation, or unresolved creation receipt | Surface that obligation first; preserve recovery/reconciliation access |

The guide must not hide Restore direct, operation-outcome checks, or required Quit guidance. Read-only project browsing remains reachable while setup is unfinished, clearly marked as unavailable for account routing until setup is ready. Returning to setup preserves in-memory progress. This access does not restore the old cluttered first-use presentation.

### Navigation rules

- Show the current step's name and progress, Back where applicable, a primary action, and **Save and finish later** once progress can be saved. Opening/importing existing settings shows only the relevant steps.
- Back preserves current non-secret entries. Changes invalidate dependent confirmations: changing the original-key choice clears its confirmation; replacing/removing an account or selected key clears affected review/default confirmation.
- Next validates the current step and explains missing information beside the field. It does not create keys, write runnable account configuration, start the router, or activate Codex.
- Closing with unsaved progress offers to save non-secret progress, discard it, or keep working. After a successful final save, close simply leaves the completed task. Existing mutation-in-progress dismissal/Quit restrictions take precedence.
- Starting over discards only the chosen draft after an explicit choice. It does not delete configured accounts, existing Keychain items, recovery evidence, or original settings.

## 6. First-use flow

### Step 1 — Welcome

Use a heading such as **Set up project accounts** and explain: “Choose which API account each Codex project uses.” Offer **Create a new setup** and **Open an existing setup…**. The latter opens an actual file chooser. Avoid “private account configuration” as the main user-facing concept.

Explain that this flow supports an existing custom API provider. If compatible settings cannot be established, state the reason and what the user can do; do not present ChatGPT subscription sign-in as an API account. Recovery and browsing remain reachable.

Creating a setup uses an automatically managed private location by default. A secondary **Choose a different save location…** option is available before final review. Ordinary users do not need to create a folder or name `config.json`.

### Step 2 — The key Codex already uses

Explain before asking for a selection, for example:

> Codex already sends an API key when it connects. The companion needs to know which saved key this is so it can accept those requests. You will choose the key for your project account separately. You can use the same key for both.

Describe the two roles without claiming a matching key proves application identity. Identifying this key does not change Codex's authentication settings or choose which provider account pays for routed project requests.

Offer **Find the saved key Codex uses** with progress/result immediately beside it. A recognized suggestion displays identifying metadata with understandable labels and its Keychain location. A suggestion is never an accepted selection until the user deliberately confirms **Use this key for Codex's connection** or an equivalent clearly worded action.

Offer **Choose a different saved key** for manual selection. Reuse the metadata browser described below, with this destination fixed by the step. If a helper cannot be recognized, say so and show the manual route. No silent assumption that an outgoing account key is the incoming key is permitted.

If no matching saved key exists, explain that Codex's current custom-provider authentication must be established or corrected before this connection can be completed. Preserve supported explicit manual-reference/provisioning capabilities as clearly explained exceptional paths where the current backend permits them; they cannot rewrite desktop authentication, overwrite items, or bypass fixed-reader compatibility. The ordinary path identifies an existing key. An unfinished choice is saved through **Save and finish later**, not “Leave incoming unset”.

Metadata selection does not read the secret, prove permission to use it, or prove provider acceptance. State this briefly at review; do not bury the user in backend terminology.

### Step 3 — Name and address of the first account

Start a new account with empty fields and persistent visible labels:

- **Account name** — “A name you will recognize when choosing an account for a project.” An example may be a placeholder, never a saved/pre-filled value.
- **API address** — “The API address supplied by your provider, including any ending such as /v1.” A placeholder/example is distinguishable from entered data.

Briefly explain that an account here means a provider API address and API key, with a name for the user's convenience. It does not create an account with the provider.

Retain complete HTTPS-prefix validation, account-name rules, stable identifiers, and existing credential limits. Errors explain the needed correction without exposing secrets. Starting from an import shows preserved values instead of blanking or replacing them.

This step collects name/address only. The primary action takes the user to the separate API-key step.

### Step 4 — API key for this account

Display the account name and address as context and label the task **Choose the API key for [account]**. Use radio choices, with the relevant controls directly beneath the selected choice:

1. **Use a saved key** — show the saved-key browser and the selected entry's identifying metadata.
2. **Paste an API key** — show a concealed key field directly below this option and explain that the key will be saved in macOS Keychain when the user completes setup.

Both methods lead to a complete outgoing key reference, but they do not expose the same irrelevant fields. The saved-key method needs item selection, optional search filters, and optional other supported location. The pasted-key method needs the concealed field; item-search controls are absent. Its storage location is chosen automatically from a supported user Keychain, with an optional explained location choice in Advanced. Service/account identifiers for new items are generated safely, rather than required from ordinary users.

Where useful, offer a clearly labeled way to select the already confirmed Codex key as this account's saved key. It remains an explicit outgoing selection, not automatic reuse. The original-key confirmation and account-key choice stay independent.

Do not show a shared “Use selected item for” destination dropdown, “No outgoing credential selected”, or “Advanced — credential selection” around required work. A selection summary says **No API key chosen yet** or identifies the saved key without displaying its value.

### Step 5 — Default account

Explain:

> The default account is used for project chats that do not have another account assigned. When project routing is Off, all project chats use the default account. Chats outside projects keep the original Codex connection.

For first setup, explicitly confirm the one account with a control such as **Use [name] as the default account**. Do not silently select it. With multiple imported accounts, require a clear deliberate selection unless a ready account configuration already has a valid default that is being preserved.

There is no ordinary **No default — leave setup incomplete** option. A default-picker placeholder, if needed, is first and clearly reads **Select a default account…**; it cannot be accepted as a value. Pausing belongs to **Save and finish later**.

### Step 6 — Review and save

Review the account name/address, selected key metadata or “New key to be saved in Keychain”, confirmed Codex key, default, and save location. Make editing earlier steps possible without losing unrelated progress. Imports add preserved-assignment and unresolved-item information.

Use clear effects and limits, for example:

> Saving keeps these settings on this Mac. It does not start the router or change Codex's connection. Key access and a working provider reply will be checked when you use the connection.

Use **Save setup** for first setup and a task-specific save/import action for later tasks. If a pasted key will be created, make that effect visible before this final action. Only this explicit final save may initiate native key creation and runnable configuration persistence, after fresh safety checks.

On success, remove the completed draft and show the everyday window with a visible **Setup saved — ready to start** message and **Start router** where permitted. If a runtime prerequisite is missing, state it honestly and link to its existing setup action; “ready” must not imply an unavailable Start. The completed account settings remain saved. Explain that Start begins with project routing Off, and retain the separate action to connect Codex, manual restart instructions, and response confirmation when required. The user decides when to do them; this increment's guided flow stops here.

## 7. Saved-key browser and lookup corrections

### Understandable metadata selection

Use a label such as **Saved API keys** rather than “Matching item”. List compatible saved generic-password entries using **Service**, **Account**, and **Keychain** labels with short explanations of their use as Keychain item identifiers. They are not the companion account name or provider API address. Do not reveal stored key values.

The initial browser searches the macOS default user Keychain if supported by the existing file-backed reader. Show the actual scope next to **Find saved keys**, such as **Searching: login Keychain**. Empty filters search this location and return items or a clear empty result. They must not fail merely because the native global search list includes a system-owned Keychain.

**Advanced search options** may expose service/account filters and selection of another explicitly supported user-owned file-backed Keychain. Do not ask for these filters before an ordinary search. Unsupported locations, locked/denied access, malformed references, duplicate exact matches, and omitted unselectable items have distinct understandable outcomes and corrective guidance. Native error codes can be placed in selectable technical details.

This default-scope decision intentionally replaces the prior broad-search presentation policy. It does not silently skip failures inside a requested scope. A failed selected-location query publishes no successful partial result; unsupported locations remain rejected. Browsing may continue the previously approved, counted omission of unrelated items whose metadata cannot form a usable reference. Contradictory or secret-bearing metadata remains a hard failure. Do not relax exact-reference uniqueness or reader compatibility.

If the default user Keychain is unsupported, show that limitation and allow explicit choice of another supported location; do not quietly substitute another Keychain. Any broader multi-location option must show its scope and preserve whole-query failure/ambiguity rules. Implementing a new broad-search mode is not required.

### Reliable provider suggestions

Recognize the supported fixed `/usr/bin/security find-generic-password` command/argument shape when its auth settings also contain valid supported `timeout_ms` or `refresh_interval_ms` timing fields. These fields do not identify the item. Continue rejecting unknown identity-affecting settings, duplicate/ambiguous flags, unsupported commands, and malformed values. Do not execute any auth helper or read any key value to make a suggestion.

An explicit Keychain path in a recognized helper is honored only if supported; a hint without a path must state the actual search scope. Scoped metadata evidence is not a claim to have reproduced the helper's complete search behavior. Results remain suggestions requiring deliberate user confirmation. Missing, ambiguous, unsupported, or unrecognized suggestions show a visible outcome and manual fallback; the action must never appear to do nothing.

### Feedback placement

Progress, success, empty results, and errors appear beside the action or field that caused them. New blocking feedback is brought into view and receives appropriate keyboard/accessibility focus or announcement. Do not leave the only error below the visible content. An overall save error also appears beside the fixed save controls or is brought visibly into view. Repeated async operations cannot overwrite the outcome of a later selection or another step.

## 8. Finishing later and private storage

**Save and finish later** persists unfinished non-secret form progress across launches: task kind, current step, names, addresses, saved-key references, deliberate choices, and source/context identity. Tell users that pasted keys must be entered again. This is a draft, not a runnable partial router configuration.

Draft storage must be separate from router schema-2 configuration, operational recovery journals, and key-creation receipts. Use private owner-only, versioned, validated, atomic storage with existing containment/ownership protections and no secrets or secret-derived hashes. Exact filenames/encoding are builder choices. Invalid or unsafe drafts show a recoverable problem instead of being overwritten automatically.

A draft binds to its selected configuration/destination, task, Codex home/provider, and relevant source revisions. On resume and before final save, refresh source evidence. Changed, stale, imported, missing, or conflicting sources require fresh review of affected choices; a draft cannot silently overwrite them or import old confirmation into another context. Do not copy stale configuration snapshots over newer project assignments.

A complete existing setup remains usable while a later add-account draft exists. Draft saving does not change its accounts, default, mappings, selected active setup, activation state, or router mode. Draft-only writes are separate from guarded operational/configuration mutations and cannot be used to evade their coordination or recovery checks. Recovery obligations take precedence over offering resume.

**Secret lifetime:** During the same open guide, Back/Next may retain a pasted key in native memory so the review step can save it. Do not copy it to the clipboard or serialize it. Switching from paste to a saved key, saving a draft, discarding/closing the guide, completing save, or entering an uncertain/recovery outcome clears form-held secret state. Final save attempts consume/clear the supplied secret even on failure; retry guidance requires re-entry where safe. Uncertainty must go through reconciliation, not another creation attempt. Secure erasure of every framework copy is not promised.

**Automatic configuration location:** For new setups, choose a fresh owner-only per-setup directory under the companion's private application storage, isolated from other setups' activation/checkpoint evidence. Do not reuse a directory containing an old `activation.json` merely because `config.json` was renamed. Preserve known existing normal-path setups and journal selections. Custom locations retain current ownership, canonical containment, collision and privacy checks; do not chmod unrelated directories to make them acceptable. Final review shows the destination; successful save updates selection through the existing guarded mechanism.

## 9. Later account tasks and existing configurations

- **Add account:** A focused popup collects empty name/address fields, then its key, then review/save. It preserves the existing original Codex key, default, and assignments and does not ask for them again when already valid. If setup is incomplete, show the necessary missing steps. Adding an account never silently makes it the default.
- **Choose default account:** Explain the routing effect, preserve project overrides, and require an explicit choice. Reuse the default/review portions without asking for unrelated name/key input.
- **Open a ready configuration:** Validate and select through existing controls. Do not force fresh setup, reset the original key/default, or turn opening into automatic migration.
- **Import older configuration:** Guide only the necessary missing choices and review. Preserve all imported accounts and complete endpoint/key-reference pairs, stable mapping semantics, aliases, unresolved explicit targets, unused targets, optional-property absence/value, and operational context. One account in fresh setup is not an import limit. Populate preserved fields, and retain existing restrictions on changing imported pairs. Naming collisions remain explicit in preview. Preserve exact private checkpoints before in-place migration.
- **Already incomplete configuration:** Guide completion using valid existing choices. “Finish later” stores additional progress without writing more incomplete account records. Existing recoverability is retained.

No task edits/deletes existing accounts or overwrites/deletes existing Keychain items. Existing exceptional manual-reference and reconciliation controls remain reachable with explanations, outside the common flow.

## 10. Everyday window and compatibility safeguards

After setup, lead with project routing and router status/actions, default account, and the existing project list. Account actions are clearly reachable. Initial create/import choices do not remain as primary everyday buttons under **Existing global provider account**. Opening/switching configuration and low-level operational facts belong in Advanced; necessary recovery guidance never does.

Clearly distinguish **Start/Stop router** from **Project routing On/Off**. Explain that Off makes project chats use the default account and still needs a running router while Codex connects through it. Preserve truthful “not running”, “unavailable”, and “unconfirmed” states. Merely listing projects or saving assignments does not prove requests are routed. Preserve existing project grouping, search, hide/reveal, assignment editing, and selectable text.

The following existing guarantees remain requirements, even where old terminology is replaced:

- The original Codex incoming verifier, each outgoing account's complete endpoint/key pair, and original direct destination remain separate. Matching authentication does not prove app identity. Restore direct requires no secret retrieval.
- Account/default/configuration saves and native item creation require fresh same-context Direct settings, no owned child, independently empty selected port, no conflicting context/recovery/lock, and no unresolved/uncertain mutation. Routing Off is insufficient. Drafts do not weaken these checks.
- Retain compare-before-replace, private checkpoints, context binding, mutation coordination, unrelated-setting preservation, and durable evidence. Do not promise atomicity against external editors.
- Native key creation and configuration persistence are separate operations. Retain created-item receipts and explicit reconciliation for created-but-unlinked/interrupted outcomes; no blind retry, automatic deletion, or clearing evidence to resume setup.
- Start is explicit and starts in Off. Provider activation, manual Codex restart, and user confirmation of a real reply remain separate. Launch, selection, search, draft resume, Next, and Save do not imply these actions.
- Retain Restore direct → required manual restart → direct-reply confirmation → guarded Stop/Quit, together with the existing settled-recovery/idle-direct exceptions. Do not restart apps, adopt listeners, signal external processes, or invent a new shutdown shortcut.
- On uses explicit project overrides, otherwise the default; Off suspends overrides for project traffic. Current managed-ready projectless chats, model lists, and eligible automatic titles continue using the original connection in both modes. Preserve opt-ins, identity precedence, request-local mode/pair capture, streaming, cancellation, and failures. No alternate-account retries, fallback, or redirects.
- Existing live **Save and apply** for project assignments stays separate from stopped-router account saves. No general configuration hot reload is added.
- Startup, health, status, activation, recovery, suggestions, and metadata browsing retrieve no key values or execute desktop auth helpers. Actual routed requests keep the existing bounded credential-read behavior. New key creation uses the current native API and compatible access policy, without broad grants or explicit unlock bypasses.
- Preserve concealed key entry and selectable ordinary text throughout the new screens, popups, feedback, and Advanced details. Never expose secrets in logs, command arguments, JSON/drafts, child messages, committed evidence, or diagnostics.

## 11. Acceptance criteria

| ID | Verifiable outcome |
|---|---|
| **AC-01** | A clean isolated first launch shows create/open welcome choices in the main controls window; an existing ready setup goes directly to the everyday view without reset or forced onboarding. |
| **AC-02** | Fresh setup follows original Codex key → empty name/address → account key → explicit default → review/save, with named progress, Back, and no operational mutation from intermediate navigation. |
| **AC-03** | The original-key step explains its purpose and distinction from the account key; suggested/manual choices need deliberate confirmation and do not modify Codex authentication. Same-key and different-key choices are supported. |
| **AC-04** | New account fields have persistent plain labels/help and start empty; existing validation rejects invalid names/URLs while preserving complete API prefixes. Imported values are retained. |
| **AC-05** | Radio choices show only the relevant saved-key or paste-key controls directly underneath. The pasted-key field stays visible; required selection is outside Advanced and has no shared destination dropdown. |
| **AC-06** | First default is explicitly confirmed after key selection. Multi-account selection has a clear non-value placeholder; no ordinary “no default” option exists. Later account addition preserves the default and overrides. |
| **AC-07** | Review describes save effects, key creation where applicable, unverified access/replies, and destination. Successful save reaches everyday controls without starting/activating/restarting anything; runtime prerequisites are reported honestly. |
| **AC-08** | Empty-filter browsing succeeds or returns an honest empty result in a supported default user Keychain even when the native global list contains System Keychain. The actual query scope is visible. |
| **AC-09** | Advanced location/filter choices retain supported-reader checks, exact-match ambiguity detection, counted unselectable-row omissions, and whole-query failure for a failed requested scope; denial/unsupported/empty outcomes are distinguishable. |
| **AC-10** | The supported provider helper yields a suggestion with valid timing fields present. Unknown or ambiguous command shapes have clear manual fallback. Suggestions neither execute helpers nor read secrets or auto-confirm a key. |
| **AC-11** | Search/suggestion/save progress and outcomes are visible near the action, including at short window heights and after scrolling. Blocking feedback is brought into view and accessible; stale async results cannot change another task/choice. |
| **AC-12** | Save and finish later survives relaunch with non-secret fields/choices and correct task/context intact, creates no Keychain item or runnable partial config, leaves existing ready settings usable, and clearly requires pasted-key re-entry. |
| **AC-13** | Back/Next preserves same-session secret only in memory; method change, finish-later, discard/close, consumed save attempt, success, and uncertain outcomes clear it as specified. No secret/secret-derived hash enters draft or other prohibited channels. |
| **AC-14** | Stale/changed/malformed/unsafe drafts and configuration changes require review or show a safe error without overwriting source, recovery, assignments, or created-item evidence. Starting over removes only the draft. |
| **AC-15** | Automatic new storage is private and isolated from old activation evidence; custom locations preserve containment/privacy checks. Existing recognized setups remain discoverable, while renamed backups are not automatically loaded. |
| **AC-16** | Add-account/default/import/completion tasks reuse relevant guided steps in focused popups, preserve existing choices, and avoid unnecessary questions. Imports retain all pairs/mappings/aliases/optional-property semantics and checkpoints, including multiple accounts and unresolved targets. |
| **AC-17** | First-use/resume views keep read-only projects, recovery, operation reconciliation, and Quit guidance reachable; operational obligations outrank onboarding. Invalid selected state is not silently replaced with new setup. |
| **AC-18** | Everyday controls distinguish router Start/Stop from project routing On/Off, expose account actions, move config switching to Advanced, and retain existing project organization/assignments and truthful routing confirmation. |
| **AC-19** | Fresh save guards reject owned/external listeners, pending recovery/mutation, unsafe activation evidence, and concurrent edits before key creation/configuration save. Draft progress cannot bypass them. |
| **AC-20** | Keychain-success/config-save-failure and interruption/relaunch preserve prior configuration plus receipt and reconcile without duplicate creation, item deletion, secret persistence, or false success. |
| **AC-21** | Synthetic routing regressions preserve distinct incoming/default/override/original roles, projectless/shared routing, mode capture, auth rejection, missing-target failure, cancellation and no fallback/retry/redirect behavior. Direct recovery remains usable without key access. |
| **AC-22** | Native keyboard navigation, accessible labels/focus, scrolling, popup behavior, and ordinary-text selection work across welcome, both key methods, default, review, errors, resume, imports and everyday controls. Secret fields retain their protections. |
| **AC-23** | Fresh appropriate Node/native checks, signed build, and package checks pass; isolated native checks demonstrate both key methods, timing-field suggestions, default-scope lookup, draft resume, ready-existing setup, and scoped import/recovery cases without altering the user's live settings. |
| **AC-24** | Updated usage documentation, an isolated first-use test procedure, and sanitized validation evidence describe exact steps/results/limits. Final sequential specification then quality review is complete; rebuilt app and local commits are reported, and execution stops before push, merge or a new increment. |

## 12. Edge cases and verification boundaries

Exercise missing/unsupported custom-provider settings; normal ChatGPT sign-in without a compatible API provider; a recognized helper with/without an explicit supported location; no saved keys; multiple similar saved keys; unsupported default Keychain; denied access; invalid pasted keys; a single account reused for incoming/outgoing; distinct incoming/outgoing keys; imported multiple accounts; preserved unresolved mappings; and already-ready setups.

Exercise finish-later before/after each decision, relaunch, source/context change, missing selected file, failed draft persistence, cancelled closing, cancellation during lookup, key-method changes, final-save failure, created-but-unlinked state, pending recovery at launch, and a later account draft while existing routing remains usable. A failed draft save leaves the form open with visible error; do not pretend progress was saved or discard it.

Verification uses temporary homes/configurations, synthetic providers, disposable owned file-backed Keychains and distinguishable local routing destinations. Clean up only resources created for the test. Native metadata search must use the production native API path; shell listings or mocks alone do not establish the fixed scope behavior. Include a reproducible regression for a native search environment containing a system-owned location without changing system Keychain contents.

Use native interaction/layout evidence for readability, focus, scrolling, selectable text and key-field visibility; snapshots/static tests alone cannot establish interaction. Use native creation plus the packaged reader on disposable keys to verify compatibility. Preserve selected existing config, real keys, projects, and recovery evidence. No operational live-key reads, real provider prompts, desktop restart, billing proof, or user-setting reset is required by this increment's verification. Report synthetic/observed evidence separately from the user's subsequent fresh live walkthrough.

The isolated first-use procedure must explain how to point a test launch at disposable companion/Codex state and later return to the normal app without deleting/renaming real setup or Keychain data. It must also cover resuming drafts and opening an existing ready setup. It is a testing/documentation aid, not a destructive “reset everything” feature.

## 13. Constraints and out of scope

Keep the current macOS/SwiftUI companion, native Security API, supported fixed reader, Node runtime selection, router schema and CLI compatibility unless a necessary backward-compatible supporting change is identified in the separately approved plan. Private draft storage must not weaken runnable configuration validation. Do not add speculative abstractions or dependencies.

Deferred: full project-list redesign; account editing/deletion; provider-account signup; ChatGPT subscription routing; multi-source configuration merging; broad authentication-helper support; automatic startup/supervision/adoption; bundled Node; automatic Codex restart; general hot reload; distribution/notarization improvements; other platforms; and independent billing/cross-account continuation claims. Later capabilities remain provisional and require their own approval stages.

## 14. Governing references and notes

This specification changes setup presentation, default search scope, and recognized non-identity helper timing metadata. It supersedes conflicting presentation/discovery requirements only within that scope. It does not rewrite historical approved artifacts or validation claims. Preserve all other applicable protections from:

- [Companion account/default setup](2026-11-13-companion-account-default-setup.md)
- [Companion routing On/Off](2026-11-12-companion-routing-on-off.md)
- [Project assignment editing](2026-11-16-companion-project-assignment-editing.md)
- [Projectless chat compatibility](2026-11-18-projectless-chat-compatibility.md)
- [Project-list organization](2026-11-19-project-list-organization-and-compact-presentation.md)
- [Selectable text](2026-11-23-companion-selectable-text.md)
- [Keychain lookup validation and native-list limitation](../../validation/keychain-lookup-fix.md)

**Author's supporting design calls:** Use separate private draft storage; use one supported default user Keychain for ordinary browsing with explicit advanced location selection; isolate automatically created setups in fresh private directories; clear pasted values on method change/finish-later/close or consumed save; and keep read-only projects and recovery reachable during setup. These choices implement the confirmed behavior without claiming the user selected exact storage encodings or layouts. Those routine details remain with the builder.

**Builder completeness check:** A fresh read-only reviewer returned **“nothing important left”**. No additional user decision or scope change was required. This is a document-completeness check, not specification approval or final implementation review.

**Current stage:** Stage 4 — implementation authorized. The user's “approved” immediately after presentation of this saved specification approved the specification only. The separate saved implementation plan was then presented, and “plan approve, use recommended implementation approach with separate helpers” explicitly approved that plan and selected Subagent-driven execution. Both artifacts are saved before product changes. Approved requirements are unchanged; only lifecycle/approval metadata has been updated. No push, merge or later increment is authorized.
