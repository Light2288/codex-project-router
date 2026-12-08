# Companion first redesign — specification

**Slug:** `companion-first-redesign`

**Type:** refactor

**Status:** APPROVED

**Approval:** The user replied “approved” in this chat on 2026-12-06 after the Stage 2 specification presentation. This authorizes implementation planning only; the separate implementation plan was subsequently approved by “accepted, implement with native execution” on 2026-12-06.

**Provenance:** User's 2026-12-06 redesign handoff in this chat, carrying forward explicit Stage 1 approval of a first redesign of the whole existing companion; `AGENTS.md`; `docs/ux-principles.md`; current companion sources, tests, usage guides and validation records listed below. This is a new specification, not a revision of an earlier increment.

**Created:** 2026-12-06

**Updated:** 2026-12-06

## 1. Problem and desired outcome

The companion's existing setup, project and operational flows need one coherent
first UX pass for people with and without technical knowledge. Current language
assumes concepts users may not understand; welcome alternatives compete for
attention; everyday controls mix routine use, implementation facts and recovery;
and presentation lacks a consistent hierarchy. The saved principles record these
observations, not completed usability acceptance for the rest of the app.

Deliver a coordinated redesign of the whole existing companion, including its
screens, forms, sheets, app-authored alerts and native-panel instructions,
navigation, feedback and visual treatment. Users should be able to understand
their present task, predict meaningful consequences, identify the next action,
and recover safely. Preserve existing functional capabilities and safety rules.
The known startup presentation defect is included explicitly.

### Approval state and artifact identity

- Stage 1 is already approved. The user explicitly confirmed a first redesign
  of the whole existing app and replied “i approve”; the current handoff carries
  that authorization forward. Do not repeat scope confirmation.
- This document was presented as the Stage 2 DRAFT and explicitly approved on
  2026-12-06. That approval authorizes a separate implementation plan only;
  approvals for earlier increments do not authorize this redesign.
- Exact-slug lookup for `companion-first-redesign` found no specification or plan
  in the new or exact legacy locations: both resolved `MISSING` before creation.
  The new canonical specification is this file. No plan existed at that lookup.
- Inspection found a clean checkout on `docs/companion-ux-guidance`, HEAD
  `f63f5c1`, following `e4ebe27` and `019a30f`. Preserve all existing work.

### Delivery boundary

**Wider direction:** A companion suitable for technical and nontechnical people,
with later release decisions about connection maintenance, real-world acceptance
and distribution still separate.

**Selected increment:** A working, internally consistent first redesign across
all existing companion flows, with regression evidence, native interaction and
visual checks, updated usage/validation documentation, independent review and a
rebuilt local app for the user's review.

**Uncertainty resolved:** Whether the connected flows can present a consistent,
readable and operable first design without weakening safeguards. Native checks
can establish layout and observed interaction; user review will still be needed
to assess nontechnical comprehension and real-provider use.

**Boundary rationale:** A coordinated pass was explicitly chosen over isolated
screen fixes to avoid conflicting navigation, language and styling across setup,
everyday operation and recovery. This broader increment includes the integration,
tests, documentation and safeguards necessary to demonstrate that outcome.

**Execution endpoint:** After separate specification and plan approvals,
implement this redesign, verify and independently review it, update usage and
validation documentation, rebuild the existing local app, report the working
result, evidence and limitations, then stop before another increment, push or
merge. Packaging strategy and release distribution remain deferred.

## 2. Current behavior and evidence

Repository observations below are from source and existing records; no fresh
app walkthrough or regression run is claimed by this specification.

| Surface or boundary | Current evidence and significance |
| --- | --- |
| Entry and setup navigation | `SetupNavigation.swift` initially presents welcome, then asynchronously inspects saved state. A missing remembered selection becomes attention, and `ControlsView.swift` renders attention through the everyday view. Draft, setup-receipt and recovery precedence already exist. |
| Welcome and everyday controls | `ControlsView.swift` offers create/custom-location/open/browse together. Everyday use combines routing, projects and Advanced disclosures. Activation, restart and response checks are largely under Advanced. |
| Setup guide | `AccountSetupFlow.swift` and `AccountSetupView.swift` handle original-key confirmation, details, outgoing key, explicit default and review; addition, completion, import and default selection reuse the guide. Steps and wording can change while their semantic obligations remain. |
| Saved keys | `SavedKeyPickerView.swift` offers scoped metadata search, explicit role-specific selection, supported-location/filter options, visible omission/failure feedback and concealed pasted-key entry through setup. |
| Projects | `ProjectListPresentation.swift` and `ProjectListView.swift` retain search, policy/activity organization, collapsed problem previews, details and editor placement. `ProjectAssignmentView.swift` distinguishes inheritance from explicit selection and saved from running state. |
| Application lifecycle | `RouterApp.swift`, `QuitAlert.swift` and `QuitGuidance.swift` maintain one controls window, menu-bar access, Dock presence while controls are shown, guarded close/Quit and navigation to the current blocker. |
| Authority and persistence | `CompanionCore/RouterController.swift`, `AccountSetupController.swift`, `ProcessBackend.swift`, stores and wire/assignment types own eligibility, fresh checks, exact context, operation tracking, Keychain creation, process ownership and recovery. Views do not grant authority. |
| Baseline verification | `CompanionAppTests` includes navigation, rendered guide actions/integration, project layout/assignment, selectable text and Quit tests. `CompanionCoreTests` covers controller, process, persistence and Keychain boundaries; Node/package tests cover routing and relocation. Existing passing records apply to their earlier sources and scopes. |

Read alongside [the full UX standard](../../ux-principles.md),
[companion reference](../../../companion/README.md),
[operating guide](../../operating-guide.md), and validation for
[guided setup](../../validation/companion-guided-account-setup.md),
[project organization](../../validation/project-list-organization.md),
[assignment editing](../../validation/companion-project-assignment-editing.md),
[operational controls](../../validation/companion-operational-controls.md),
[routing On/Off](../../validation/companion-routing-on-off.md),
[Quit](../../validation/companion-quit-alert.md) and
[text selection](../../validation/companion-selectable-text.md).

The completed [UX guidance specification](2026-11-30-companion-ux-guidance.md)
governs documentation only. The completed
[guided-setup specification](2026-11-25-companion-guided-account-setup.md) and other
earlier artifacts remain historical requirements/evidence for preserved
capabilities. This redesign supersedes their presentation restrictions only
where the newly approved redesign explicitly changes presentation; it does not
retroactively rewrite their acceptance or functional safeguards.

## 3. Approach and delegated design decisions

| Approach | Tradeoff and disposition |
| --- | --- |
| Improve individual screens separately | Smaller local edits, but leaves inconsistent language, emphasis and navigation across connected tasks. Not the approved delivery boundary. |
| Coordinated native redesign of existing capabilities | More integrated verification, but produces a coherent app for review while retaining established controllers and contracts. This is the approved scope and approach. |
| Broader product/distribution rebuild | Could add maintenance and installation capabilities, but expands behavior and release decisions beyond this increment. Deferred. |

Use the existing SwiftUI/AppKit stack and declared macOS 14 minimum. Consult the
applicable Apple writing, onboarding, macOS, colour and accessibility guidance
linked in `docs/ux-principles.md`; use APIs compatible with the supported target.
Do not introduce a third-party UI library or a generic workflow framework.

The following information architecture and vocabulary are the author's design
choices under the user's delegation, not claims of separately approved mockups:

- Use one native main window with clearly named destinations for **Overview**,
  **Projects** and **Setup** once a usable setup exists. Use a standard Mac
  navigation treatment, with a compact adaptation when space requires it.
- Overview answers “What is Codex using, and what should I do next?” It presents
  the current operational state and the relevant start/connect/route or
  restore/check/stop task. Projects focuses on choosing which saved connection
  each project uses. Setup groups existing addition/import/default and file
  selection tasks; technical runtime and diagnostic facts live under Advanced.
- First use and an active setup guide have a focused task presentation. Read-only
  project exploration stays reachable, with a clear return path. Recovery gets a
  clearly identified task surface reached from Overview or blocked Quit, using
  the same main window; it is not another application or an independent workflow.
- Use **connection** for a recognizable saved name plus service API address and
  API-key reference, explained with a concrete example when introduced. Use
  **original Codex connection** for the pre-router destination and its saved key.
  Use **default connection** and **project assignment** consistently. This is
  presentation vocabulary; persisted `accounts` fields/IDs remain unchanged.
- Distinguish a provider login, a ChatGPT subscription and an API connection.
  Do not use “AI account” as replacement wording. Keychain's native Service and
  Account metadata labels retain their meaning and receive a short explanation.

Exact copy, field grouping, step count, icons, spacing, navigation mechanics,
component boundaries and colour values remain implementation design decisions.
They must satisfy the observable requirements below. No per-screen, per-label,
colour or mockup approval is required; materially different scope or product
behavior returns through the existing approval workflow.

## 4. Navigation, language and visual system

- Give each task a clear heading, short purpose and one emphasized usual next
  action. Use secondary actions for meaningful alternatives and label destructive
  or state-changing actions by their result. Avoid equal emphasis for unrelated
  choices. Keep closely related fields together rather than adding empty steps.
- Teach unfamiliar concepts at the point of use with examples such as a named
  Work connection for work projects and a default for other project chats.
  Explain API-address/key prerequisites before requesting them. Do not imply that
  setup creates a provider account or supports subscription-only routing.
- Maintain visible orientation, current step/task, Back/Cancel/finish behavior
  and a clear route back to everyday use. Merely switching destinations must not
  publish form choices, discard progress, stop a router or confirm a response.
  Leaving a guide uses its existing explicit progress resolution and secret
  lifetime rules. Background polling must not steal focus or reset navigation.
- Establish consistent native typography, spacing, content widths, grouping,
  toolbar/footer placement and control emphasis across all covered surfaces.
  Use the existing icon as restrained identity, without redesigning artwork.
- Explore navy/teal/cyan for limited identity and emphasis. Prefer semantic system
  surfaces/text and respect applicable accent preferences. Avoid bright cyan
  small text on white; validate actual contrast in light, dark and increased
  contrast. Pair status colour with words or symbols, and respect reduced-motion
  and transparency preferences where affected.
- Preserve keyboard operation, visible focus, meaningful accessible names and
  reading order. Announce actionable asynchronous results without repeatedly
  interrupting the user. Ensure resize/scroll behavior exposes all content and
  actions; long names, paths and feedback must wrap or have accessible expansion.
- Preserve selectable informational text and native Copy in windows, forms,
  sheets, app-authored alerts and panel accessories. Button labels keep native
  actions. Keys remain concealed and excluded from informational summaries.
- Give pending, success, failure, unavailable and empty states deliberate layouts.
  Explain what happened, what remains uncertain and the next safe action near
  the relevant task. Safe technical details may be disclosed separately; required
  corrective work must not be hidden under Advanced or represented only by colour.

## 5. Required flows

### 5.1 Checking saved state and entering the app

Before the first saved-state inspection finishes, show a neutral checking state
such as “Checking saved setup…”, with progress and no actionable fresh-setup or
ready-state claim. Do not briefly render welcome or an unrelated everyday screen.
Do not impose an artificial delay. A failed or unavailable inspection must leave
checking for actionable feedback; it must not spin forever or invent readiness.
Routine refresh should update the current task without full-screen checking
flashes. Reject late results after cancellation, navigation or changed context.

| Established evidence | Required destination and meaning |
| --- | --- |
| No recognized setup, draft or recovery obligation | Welcome: explain the concrete purpose, emphasize creating a setup, explain when to open an existing one and offer optional project browsing. |
| Ready recognized setup, no higher-priority blocker | Overview directly, without welcome or unnecessary setup steps. |
| Incomplete or legacy setup | Relevant completion/import task after the established checks; no false ready state or automatic migration. |
| First unfinished setup | Resume/discard choices explaining what was retained and that pasted keys need entry again. |
| Ready setup plus later unfinished task | Keep the ready setup usable; show a clear way to resume the later task without replacing the setup or changing its default/assignments. |
| Remembered file genuinely missing | A dedicated, clearly titled missing-setup state, identifying the remembered location locally and explaining that the file cannot be found. Offer check again/open another setup and explicitly create new only where existing guards permit. Do not imply the original connection was restored. |
| Invalid, unreadable or unsafe evidence, uncertain operation, recovery obligation or instance/private-state failure | Specific attention/recovery guidance takes precedence. Distinguish these from an absent file; preserve evidence and eligibility. |

Do not scan renamed backups, silently forget the remembered selection, recreate
its file or infer recovery from disappearance. Required runtime selection is
visible when Node 24 is missing, even if its normal location is Advanced.

### 5.2 Create/open a setup and choose keys

- Creation uses the current automatically allocated private destination by
  default. Put custom storage alongside the relevant save-location choice with
  a situation-based explanation, rather than a competing welcome primary action.
  Preserve the existing absent-file, owner/private-directory, outside-Git/app
  restrictions and native Save panel. Previewing/selecting a destination creates
  no runnable configuration or key. Opening an existing setup uses a native Open
  panel, respects locked context/draft conflicts and starts nothing.
- Explain the original Codex key's role: it verifies the requests Codex already
  sends to the router. Suggestion and manual saved-key search remain available;
  the user explicitly confirms that key. Suggestion success never selects it.
- Explain separately that a named project's connection uses an address and key
  for outgoing requests. Choosing the original key must not silently choose an
  outgoing key; explicit reuse remains available. Keep meaningful key-role
  confirmation even if fields/steps are regrouped.
- Request a recognizable unique name and complete HTTPS API prefix with useful
  examples and field-level validation. Preserve existing normalization and
  supported-provider limits. Do not silently invent a provider address/name.
- Present saved-key and pasted-key methods as understandable alternatives. Show
  the concealed paste field immediately when selected, explain when macOS saves
  it, and retain the supported-Keychain location default plus exceptional path.
- Saved-key search still queries one supported user Keychain, shows the actual
  completed scope, requires explicit role-specific selection and distinguishes
  searching, results, omissions, empty, denial, unsupported and ambiguity.
  Optional filters/path remain available without dominating the ordinary task.
  Existing-key setup retrieves metadata only; do not execute the auth helper.
- Explain default behavior and require an explicit default choice when currently
  required, even if there is only one candidate. Suitable defaults for layout or
  storage must not remove this consent or original-key confirmation.
- Final review shows names, complete addresses, original/outgoing key roles and
  safe identifying metadata, default, destination and import-preservation facts.
  Allow corrections without losing unrelated choices. Exclude key values.
- Save reports its actual outcome. Successful saving makes the setup ready to
  start; it does not start/activate the router, restart Codex, turn routing On or
  establish key/provider acceptance. Make the subsequent explicit Start action
  easy to find. Keep the save/ready message distinct from a working response.

### 5.3 Unfinished work, later additions, imports and default changes

Keep a single task/context-bound non-secret draft separate from runnable setup.
Explain finish-later, resume, discard and close consequences, including cleared
pasted values. Back/Next preserve permitted in-session choices. Method changes,
leaving the guide, pausing, discarding and save consumption retain existing
secret-clearing behavior. An error after clearing must say the key needs entry
again when relevant.

Close or leaving unfinished work resolves through finish later/discard/keep
working, with explicit discard confirmation where already required. Do not
replace another draft silently. Failed draft publication leaves recoverable
feedback, not apparent success. Configuration saved with failed draft cleanup
must be distinguished from configuration not saved; never invite duplicate key
creation. Recovery and live mutation obligations take priority over draft prompts.

Existing addition, import/completion and default-selection tasks use the same
vocabulary and form/feedback style, with task-specific headings and actions.
Adding preserves the existing default and assignments; default selection stays a
separate explicit task. Imports preserve every complete endpoint/key-reference
pair, unused target, exact mapping key/alias, optional-property absence and
original-direct recovery/checkpoint. Do not offer unsupported edits or deletion.
Read-only review remains possible during routing; explain the required safe
Direct/stopped conditions when saving is unavailable, with a route to recovery.

### 5.4 Projects and assignment editing

Projects presents search, organized readable rows, the saved default and an
obvious assignment action. Retain all existing project reachability and policy:
attention, custom selection, inherited default and collapsed projects with no
unarchived chats. Exact section labels may improve, but explain that chat activity
here means archive state, not a currently running request. Unknown chat metadata
stays unknown, not inactive. Legacy/no-setup browsing remains accurate and read-only
where writes are ineligible, without inventing named connections.

Preserve search over names, IDs, aliases and applicable saved names, collapsed
matches, matching/total counts, clear-search restoration and warnings about
filtered-out actionable problems. Keep problem previews visible in collapsed
groups, unique counts and no duplicate rows. Preserve query/details through
refresh, stable editor placement until dismissal and the existing no-rebase rule.
Keep IDs/aliases and chat-state reasons in selectable details, with problems
visible before disclosure. Separate empty catalog, no matches and unavailable
discovery; keep shared routing/default/uncertainty notices visible in each case.

The focused assignment editor names the project and distinguishes **Use default**
from explicitly choosing the connection that happens to be the current default.
Never repair a missing target merely by opening it. Show saved and running
assignments separately, whether overrides are suspended while Off, and when the
running result is unconfirmed. Explain Save versus Save and apply. Preserve exact
one-project identity, fresh preflight, eligibility and pending tracking after
editor dismissal; Refresh observes an uncertain operation without retrying it.

### 5.5 Start, connect Codex, routing and response checks

Overview exposes the appropriate next step, including required work formerly
buried in Advanced. Keep these facts distinct:

| Fact/action | Meaning that the design must communicate |
| --- | --- |
| Setup saved | Choices are stored; keys and provider response remain unverified. |
| Start router | Explicitly starts the owned local listener with project routing Off. It does not change Codex's provider setting or prove that Codex uses it. |
| Connect Codex / existing activation | A separate explicit, confirmed provider-wide change, affecting every chat using that provider. Explain this scope, unresolved-identity blocking, listener dependence and manual restart/response steps before consent. |
| Codex setting on disk | Original/direct, router, conflicting or unavailable evidence; it does not prove what the already-running Codex has loaded. |
| Project routing On | Identified projects use their explicit saved override or the default under existing semantics. |
| Project routing Off | Overrides are suspended, not erased; identified project chats use the running default through the listener. Off does not restore the original connection or permit stopping by itself. |
| Original connection paths | In ready schema-2 account mode, proven chats outside projects, model lists and permitted automatic titles retain the original connection in On and Off. Unresolved identity is not established projectless identity. |
| User-confirmed response | Only the user's explicit confirmation after restarting Codex and receiving a working reply; listener readiness, saving, polling or routing On cannot substitute. |

Provide purposeful progress and result feedback for Start, activation and mode
changes. Pending/uncertain/unavailable modes must not look confirmed. Expose
manual restart and routed-response confirmation when relevant, with no automatic
Codex restart, generated response claim or extra network preflight.
Present saved versus running default differences accurately. Detailed independent
facts (readiness, ownership, stop/port outcome, confirmation) stay reachable
without overwhelming the normal next action. Do not combine the facts into a
misleading universal “connected” or “working” badge.

### 5.6 Restore, stop, close, Quit and recovery

Offer a clear safe-return task: restore the bound original connection, manually
restart Codex, receive and confirm a direct reply, then stop or Quit when the
controller permits. Explain why the listener must remain running during this
sequence. Preserve the existing proven-direct start-only safe-stop exception
and the idle/no-owned-listener guarded Quit exception: do not claim a direct
response is universally mandatory to exit, or turn an idle exit into confirmation.

Window close leaves the app and owned listener running, subject to unfinished
setup/mutation close guards. Keep menu-bar access, reopen behavior and native
Dock/application presence consistent with the existing lifecycle. Make close
versus Quit understandable at the point it matters.

Blocked Quit presents a native alert with an obvious route to the current safe
next step and a cancel/keep-running action. Reveal and focus the relevant task,
including when the blocker changes during the alert. Preserve single-flight Quit,
Return/Escape behavior, cancellation without side effects and no implicit retry.

Recoverable failures explain the result and safe next action. For uncertain
setup/key creation or assignment/provider operations, distinguish a command
still running from an outcome awaiting reconciliation; do not retry automatically
or imply that cancel undid writes. Keep receipts, checkpoints, locks and recovery
context. External listeners remain unowned and cannot be stopped by the app.
Manual instructions remain available for exact original-setting recovery and
verified external-listener cleanup; reveal them when needed, with safe selectable
local details. Do not automatically delete evidence, remove locks or signal a PID
from a saved record. Unsafe evidence remains a blocker, with applicable safe Quit
exceptions preserved.

## 6. Constraints and compatibility

- Preserve routing/admission/request-capture semantics, original/default/override
  selection, no fallback/retry and existing protocol/time/buffer bounds. This is
  not a Node router, provider-support or project-membership redesign.
- Preserve schema compatibility and every existing configuration, journal,
  receipt and draft contract; retain existing supported drafts across this UI
  update. UI “connection” terminology does not rename stored account fields,
  stable IDs, paths or CLI interfaces. No migration is required by this design.
- Keep safety authority in the established core/backend boundaries. Presentation
  may be reorganized and gain bounded state needed for checking/navigation, but
  it must not weaken fresh context/revision checks, lock rules, explicit consent,
  confirmation invalidation, process ownership or operation reconciliation.
- Preserve separate save boundaries: account/default saves require safe fresh
  Direct/stopped/empty-port evidence; assignment saves may apply live only via
  the existing exact owned supported child. Off alone grants neither authority.
- Preserve Keychain add-only handling, reader ACL policy, supported scopes and
  secret lifetime. Never update/delete an existing user item, enumerate real keys
  for validation, put secrets in arguments/drafts/logs or change system defaults.
- Keep real settings, chats, endpoints and Keychain items untouched by verification.
  A synthetic HOME alone does not isolate Keychain. Use documented owned fixture
  state, explicit scope, access denial, retained process identity and cleanup.
- Before implementation, revalidate Git state and identify both saved approved
  artifacts and their separate approval messages. Only then safely update main
  and create the appropriate conventional implementation branch, preserving the
  current unmerged work. Work in this checkout; no worktree unless requested.
  Keep this specification uncommitted until then. Commit implementation locally;
  do not push or merge without a later request.

## 7. Acceptance criteria

Each criterion requires evidence in the redesign validation record. Exact text
examples above are semantic requirements, not mandatory strings unless a term
is explicitly prohibited.

| ID | Verifiable outcome |
| --- | --- |
| AC-01 | A surface/flow inventory accounts for every existing screen, guide intent/step, sheet, app-authored alert and panel accessory, including menu-bar/window entry, Advanced and recovery. The delivered app applies one navigation, language and visual system across them; no existing task becomes unreachable. |
| AC-02 | A held initial inspection renders checking before results, with no welcome/everyday flash or enabled speculative setup actions. Ready, fresh, unfinished, incomplete/import, failure and recovery fixtures resolve to the appropriate state; routine refresh and late/cancelled results do not reset the active task. |
| AC-03 | A missing remembered file produces specific missing-setup guidance and location/check/open choices; creation is available only under existing authority. Unreadable/unsafe/recovery evidence stays distinct. No file, selection or recovery evidence is silently replaced and no restoration is claimed. |
| AC-04 | Welcome explains a concrete project-routing purpose, gives creation clear emphasis, explains opening an existing setup and preserves optional browsing. Default private storage and custom destination are understandable without competing primary welcome actions. |
| AC-05 | The UI consistently explains named connections, original connection and default behavior; distinguishes API credentials from provider signup/subscription sign-in; and does not introduce “AI account” wording. The original and outgoing key roles are explicitly separate. |
| AC-06 | Creation/opening and all guide steps support understandable progress, Back/correction, cancel/leave and finish-later behavior. Destination preview/selection and Next create no runnable config/key, start no router and change no provider settings. |
| AC-07 | Original-key suggestions require explicit confirmation. Saved-key selection stays scoped and role-specific; completed scope, omitted rows, genuine empty, denial, unsupported and ambiguous results have distinguishable guidance. No existing secret is read by setup. |
| AC-08 | Saved/paste methods are clear; paste immediately exposes a concealed native field, uses the supported location default and retains exceptional location access. Secret clearing, native creation only on final Save and no duplicate item creation are verified. |
| AC-09 | Details validate near their fields; required defaults remain explicitly chosen. Final review shows full addresses, safe key identities/roles, default, destination and import effects. Saved success is visibly separate from Start, activation and response acceptance. |
| AC-10 | Non-secret draft pause/relaunch/resume/discard and close choices preserve exact task/context and existing supported drafts. Later-task progress leaves a ready setup usable. Failed publication and saved-with-cleanup-failure remain truthful, without losing progress or inviting repeated key creation. |
| AC-11 | Addition, import/completion and default changes use the common design with distinct task actions, preserve the prior default/assignments where required and retain exact imported pairs/aliases/checkpoints. Ineligible saves explain the safe next step; read-only review remains available. |
| AC-12 | Every project remains reachable through preserved organization/search, including inactive and configured-only projects. Policy grouping, unknown archive state, collapsed problem previews, counts, details, hidden-problem warnings and empty/unavailable/no-match states retain their meaning. Query/details and editor placement survive refresh appropriately. |
| AC-13 | The assignment editor distinguishes Use default from explicit selection, missing targets from inheritance, and saved from confirmed running values. Save/Save and apply preserve eligibility, Off state, exact identity and no-rebase behavior; pending work remains tracked after dismissal. |
| AC-14 | Overview shows a state-appropriate primary next step. Start, provider-wide activation consent, manual restart and routed-response check are discoverable outside optional Advanced content when required and remain separately explicit actions. Start begins Off. |
| AC-15 | On/Off, stopped, pending, uncertain and unavailable render accurately. Off visibly preserves assignments and listener dependence; original-connection exceptions and unresolved-identity behavior remain accurate. Saved/running default differences are visible. No readiness/saved label claims a real working reply. |
| AC-16 | Restoring the original connection, restart/direct-response confirmation, safe Stop and Quit form an understandable task. Existing owned-child, fresh-evidence, start-only and idle-Quit exceptions remain intact; Off never authorizes shutdown by itself. |
| AC-17 | Close/minimize/reopen/menu-bar/Dock behavior remains consistent. Blocked Quit opens and focuses the current relevant step; cancellation/Return/Escape, changing blockers, repeated Quit and pending-draft interactions preserve single-flight and no-retry behavior. |
| AC-18 | Missing runtime, unsafe/corrupt state, locks, created-but-unlinked keys, uncertain helpers/assignments, listener loss and external listeners receive visible next-step guidance. Recovery facts/evidence stay accessible, required work is not hidden in Advanced, and no unsafe retry/cleanup/adoption is introduced. |
| AC-19 | Native images of all task types and key failure states show consistent typography, grouping, emphasis and spacing. At the implemented minimum window size and a larger size, long names/paths, Unicode, multiline errors and a 200-project fixture retain readable content and reachable actions without overlap/clipping. |
| AC-20 | Actual light, dark and increased-contrast renderings support readable text, focus and status. Custom text meets at least 4.5:1 contrast for normal text and 3:1 for large text; meaningful custom control/focus boundaries meet 3:1 against adjacent colours. System semantic controls remain native. Applicable accent/reduced-motion/transparency preferences are respected and colour alone conveys no state. |
| AC-21 | Observed native keyboard/focus and assistive-technology checks cover navigation, form entry/validation, method choices, saved-key results, project search/editor, disclosures and dialog actions. Informational text can be selected/copied without triggering actions, selection survives ordinary refresh where applicable, and secrets remain concealed. |
| AC-22 | Regression checks preserve current routing/credential/configuration/ownership/recovery invariants and compatibility. Presentation tests may change expected wording/structure; they must retain meaningful behavioral assertions and add startup/missing-state regression coverage. |
| AC-23 | Native interaction/visual evidence covers realistic connected tasks as listed below, uses production views and documented isolated fixtures, and records actual observations, failures, skips and environmental limits. Automated/synthetic success is not reported as nontechnical comprehension, real-provider acceptance or billing proof. |
| AC-24 | Updated `companion/README.md` and `docs/operating-guide.md` describe the delivered navigation, concepts and safe workflows. A new `docs/validation/companion-first-redesign.md` records criterion coverage, inspected artifact identity, native observations and outstanding limits without modifying earlier historical outcomes. |
| AC-25 | The required native → local app build → Node → package verification sequence and whitespace check complete against the delivered source. Independent specification then quality review is resolved, and a rebuilt `dist/Codex Project Router.app` is ready for local review with source/build identity and prerequisites recorded. |
| AC-26 | Delivery reports the local working result, verified evidence and unobserved limits, preserves real settings/keys and cleans up only positively owned fixtures. Work stops at this increment with local commits after the approved branch workflow; no later capability, push or merge begins. |

## 8. Verification and review obligations

The implementation plan will select concrete tests and record criterion
traceability; this specification does not prescribe an implementation task list.
Preserve meaningful existing tests for core safeguards, Node routing and package
relocation. Add behavioral regressions for initial checking and missing remembered
setup, plus focused presentation/interaction coverage where design changes create
risk. Avoid tests that merely duplicate layout implementation or freeze arbitrary
copy while omitting behavior.

### Native task coverage

| Task scenario | Required observation |
| --- | --- |
| Launch with no state, ready state, delayed inspection and missing remembered file | Correct initial/final context, comprehensible alternatives, no transient wrong screen and safe errors. |
| Create/open setup using both key methods | Real rendered navigation/fields, key-role selection, native-panel instructions and final Save result; demonstrate relevant Open/Save callback behavior without inferring it from a direct method call. |
| Pause/resume/discard and later add/import/default | Progress and cleared-key explanation, task-specific headings, exact preserved state, validation recovery and post-save next action. |
| Browse/search/edit projects | Large/Unicode/long-name and collapsed/search/no-result fixtures, Use default distinction, saved/running/pending differences, focus/scroll preservation and safe save behavior. |
| Start/connect/route and restore/check/stop | Production controls over controlled local backend/upstream fixtures, distinct status and explicit consent/check actions, mode/operation failure and safe shutdown guidance. |
| Close/reopen/Quit and exceptional recovery | Real native dialogs and focus/navigation to a changing blocker; pending draft, runtime absence, external listener, unsafe state and uncertain save/cleanup cases. |

For these scenarios inspect actual native renderings and exercise meaningful
interactions, not only source strings or model projections. Cover the full surface
inventory; reusable visual components may share appearance checks where the record
identifies which real screens were inspected. Inspect light/dark/increased-contrast
and minimum/larger sizes across representative dense, sparse and error surfaces.
Record keyboard checks, accessible labels/order/announcements and a VoiceOver
smoke check, distinguishing programmatic accessibility assertions from observed
assistive-technology use. If the session lacks required native access or is
locked, record the blocker and remaining checks; do not mark native acceptance
passed from synthetic substitutes or change production behavior to satisfy a probe.

Use the operating guide's disposable-state procedure and existing package/native
fixtures. Real HOME and CFFIXED_USER_HOME remain unchanged in the working shell;
only fixture children receive isolated values. Deny real Codex/router state and
nonlocal network access for app probes; local synthetic servers are allowed.
For key paths use positively owned disposable Keychains, not an unfiltered query
of real items. Verify owned processes/ports and Keychain/search-list cleanup,
preserve the default Keychain and avoid altering unrelated running app windows.

Final verification retains the documented sequential commands:

```sh
npm run companion:test
npm run companion:build
npm test
npm run companion:package-test
git diff --check
```

Run additional syntax checks for changed JavaScript if any are necessary within
scope. Do not run concurrent native/GUI suites. A compiled build alone does not
prove interaction; historical passing suites do not validate the redesigned
source. The existing build uses installed Node 24 and local ad-hoc signing; a
fresh local bundle is the review artifact, not a notarized distribution.

Independent review after implementation must assess both specification coverage
and quality, including clarity/hierarchy, all UX principles, accessibility,
privacy, regression boundaries and the truth of validation claims. Repair
in-scope findings under the approved plan; report material new functional issues
through the existing approval workflow. User review is of the working first
pass; do not demand a screen-by-screen walkthrough or real-provider credentials
as a prerequisite to delivering this increment. Never call usability accepted
merely because automated/native checks passed or no user issue was reported.

## 9. Edge cases and exclusions

- For state changing during inspection, a dialog, key lookup or save, retain
  existing generation/context guards and fresh authority. Do not silently rebase
  a draft, replay a selection or confirm a response from a late result.
- If sources change, paths disappear, a child exits or readiness is lost, present
  uncertainty and current safe actions. Preserve independently readable projects
  and original recovery context where existing boundaries allow.
- If an operation succeeded partly, represent saved facts separately from cleanup
  or reconciliation failures; do not infer rollback or complete success.
- If a legacy UI restriction conflicts with this redesign's navigation/copy, this
  draft proposes the presentation change explicitly. If a discovered conflict
  concerns behavior/safeguards or needs a new capability, report it before
  expanding scope; material spec changes need renewed specification approval and
  affected-plan review, and material plan changes need renewed plan approval.

Out of scope: editing/deleting saved connections or keys; provider signup;
ChatGPT subscription-only routing; new providers/auth-helper support; new routing,
membership or request capabilities; manual project hiding/bulk assignment;
automatic startup, process adoption/supervision or Codex restart; general hot
reload; icon redesign; new platforms; installers, runtime bundling, final signing
or notarization. Billing attribution, universal streaming acceptance and general
cross-account continuation are not outcomes of a UI redesign. Later increments
remain provisional and receive their own approval stages.

## 10. Notes and handoff

The fresh independent builder check on 2026-12-06 returned “nothing important
left”: no consequential unanswered question was identified for planning.
Pre-handoff checks validated metadata, all local Markdown links and the 26
sequential acceptance IDs. These are document checks, not app verification.

No material product clarification remains unresolved after the supplied approved
scope and repository inspection. Design details expressly delegated above are
author/builder decisions. If new material questions arise, use the project's
native `request_user_input` clarification rule before revising the artifact;
when that control is unavailable, request Plan mode rather than drafting through
an unresolved decision.

**Current stage:** Stage 4 — specification and separate implementation plan
approved; Native execution authorized on 2026-12-06.

**Artifact:** `docs/superpowers/specs/2026-12-06-companion-first-redesign.md`, slug
`companion-first-redesign`.

**Approval authorizes:** Writing and presenting the separate implementation plan
for this specification. It does not authorize implementation, an implementation
branch, main updates, push or merge. The plan received separate explicit approval on 2026-12-06; execution is
authorized within its boundary.
