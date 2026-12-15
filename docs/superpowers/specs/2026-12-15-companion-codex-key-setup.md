# Companion Codex key setup — specification

**Slug:** `companion-codex-key-setup`

**Type:** refactor

**Status:** APPROVED

**Implementation status:** Completed locally on 2026-12-15, with the explicitly
user-deferred Tab/Space checks recorded below. The latest build, review identities,
evidence and limits are in [validation](../../validation/companion-codex-key-setup.md).
Earlier artifact-discovery and drafting checkpoints in this document are historical.

**Approval state:** Scope/design confirmed by the user's “scope and design confirmed” on 2026-12-15, following the separate seven-improvement proposal and bounded design presentation. The user separately approved this specification with “approved” on 2026-12-15 after its Stage 2 presentation. Implementation planning is authorized; separate plan approval remains pending.

**Provenance:** The collaborative visual review on 2026-12-15: eight observations about Step 1, three follow-up observations about lookup failures and Advanced search, the consolidated improvement list, the request to implement and subsequent scope/design confirmation. Repository `AGENTS.md`, the personal workflow instructions supplied in this chat, `docs/ux-principles.md`, `companion/README.md`, `docs/operating-guide.md`, and current implementation evidence below govern this increment.

**Created:** 2026-12-15

**Updated:** 2026-12-15

## Approval, artifact identity and definition-stage evidence (historical)

Exact Slug lookup returned `MISSING` independently for the specification and
plan, including the exact legacy paths. This new specification is canonical at
its current path. No implementation plan is created at this stage. The eventual
plan must use this exact basename in `docs/superpowers/plans/` and reference this
specification explicitly.

The inspected checkout is clean at `6a2f505` on
`refactor/companion-welcome-and-window-stability` before this document. Its
preceding approved local increments are dependencies to preserve, not scope to
redo. Their artifacts and validation stay historical. No branch/main update,
commit, product edit or retained-app interaction belongs to this drafting stage.
Retain the personal Git workflow for the later implementation stage; do not infer
a new Git override from the preceding follow-up's historical approval.

The native interactive-input capability was checked in the supplied tool catalog.
No material product question remains after the explicit scope/design confirmation;
the detailed presentation rules below make the confirmed design reviewable.
These choices require specification approval before planning, and do not create
an implementation authorization.

## Problem

Welcome is now clear to the user. They independently chose **Create a new setup**
and expected a step-by-step guide. On **Step 1 of 5: Codex connection**, they could
not determine why the existing key was needed, whether they were searching for or
changing it, or whether it selected the default for projects without assignments.
The sign-in disclaimer did not resolve that confusion.

The automatic and manual paths compete without a clear relationship. Two
successive headings have the same style. The manual search exposes Keychain
identifiers without explaining how to obtain them; expanding search options
places the fields after the action that applies them. Pausing, missing-key
guidance and the existing Codex prerequisite are insufficiently explained.

Both attempted searches failed in the disposable screen-review fixture. Those
outcomes provide evidence about that fixture and the displayed messages, rather
than successful key selection or a defect in the user's real provider setup.

## Current behavior and verified causes

- `AccountSetupView.codexKeyStep` asks for the incoming key, offers automatic
  suggestion/confirmation, always shows the manual picker and appends missing-key
  guidance. The screen and picker each contribute a headline.
- `AccountSetupController.suggestedIncomingCredential()` returns `unrecognized`
  when there is no parsed incoming hint. `src/account-setup.js` recognises a
  restricted, supported `/usr/bin/security find-generic-password` helper format;
  it does not execute the configured helper. The current synthetic fixture uses
  `/synthetic/must-not-run`, so automatic recognition fails as expected.
- With an empty location, manual search first resolves the default Keychain.
  macOS defines the reported `-25307` as `errSecNoDefaultKeychain`, meaning a
  default Keychain could not be found. No owned test Keychain was provisioned in
  the retained welcome-only fixture. This does not establish whether the normal
  user's default Keychain exists or is accessible.
- `SavedKeyPickerView` places its search action before Advanced search options.
  Service and Account are optional exact-match item attributes. An empty location
  means one supported default user Keychain, not all Keychains. Edits invalidate
  results and require another explicit search.
- Searching returns metadata, not key values, and cannot confirm a choice by
  itself. `KeychainStore` validates supported existing user-owned file-backed
  locations; unsupported and failed requested scopes must not silently fall back.
- `SetupNavigation.saveAndFinishLater()` saves a non-secret, context-bound draft,
  leaves the guide and offers resume. Pasted values are cleared; this is not a
  runnable partial configuration. Codex settings and routing are unchanged.
- New setup previews require an existing compatible custom API-provider
  configuration. Missing or unsupported configuration can prevent this step from
  opening. Structural inspection does not prove key existence or provider access.
- The saved-key picker also appears in later account-key steps. Its common
  presentation changes necessarily reach those uses; their surrounding flows
  remain outside this redesign.

The incoming key authorises requests Codex sends to Project Router. The default
outgoing connection for identified projects without assignments is selected
later. Proven chats outside projects retain the original Codex connection under
the existing policy. This increment must not conflate or change these roles.

## Desired outcome and delivery boundary

Deliver a first setup step whose task, choices, search feedback and pause behavior
are understandable, with a usable manual alternative and successful synthetic
automatic/manual selection available for the next human review.

- **Wider direction:** Continue the companion's screen-by-screen usability review
  through separately approved increments.
- **Selected increment:** This Codex-key step, the shared picker presentation it
  uses, and minimal prerequisite guidance where entering this step is blocked.
- **Uncertainty:** Native checks can establish operation, scope, layout and
  safeguards. Whether the revised explanation supports independent understanding
  remains for the user's next review; previous coaching is not usability success.
- **Necessary work:** Presentation and feedback changes, a native existing-file
  chooser, directly affected entry guidance, owned synthetic fixtures, relevant
  compatibility/regression checks, usage/validation documentation, independent
  review and a rebuilt signed local app.
- **Deferred:** First-time Codex authentication setup, additional authentication
  methods, redesign of later screens, and the four previously recorded Minor
  findings. No live-provider request or VoiceOver listening is included.
- **Boundary rationale:** Text alone leaves the manual path dependent on knowing
  a file path and does not repair the field/action relationship. The native
  chooser and shared-picker refinements are necessary to make the selected step
  independently usable; duplicating a separate picker for this screen is not.
- **Execution endpoint:** Deliver and verify this improved step, complete the
  required review and local rebuild, report evidence and limitations, reopen the
  step with disposable synthetic state for human review, then stop before another
  increment, push or merge.

## Approaches and confirmed design

The confirmed proposal combines wording/layout corrections with a native
Keychain-file chooser. A wording-only pass would still require an unfamiliar
path. Extending the companion to configure Codex authentication would add a new
capability beyond this screen's outcome and remains deferred.

Keep the current five-step guide and existing credential/reference model. Do not
reorder the later steps or change which key each step records.

### Purpose and introductory copy

Use **Identify Codex's current API key** as the step heading and align its short
progress label with that task. Keep the overarching guide context understandable.
Replace the current explanation and detached sign-in disclaimer with:

> Project Router needs to recognise the requests Codex sends it. Find and confirm
> the saved API key that Codex is already configured to use.
>
> This records the key for Project Router and leaves Codex's settings unchanged.
> You will choose your project connections and their default in the next steps.

The explanation must not describe this choice as the default for unassigned
projects, creating a key, changing Codex's key, or verifying a working provider.
The lookup actions below should make finding and confirming visibly separate.

### Automatic lookup and confirmation

The ordinary action is **Find Codex's key automatically**. It runs only after
explicit activation. Keep visible progress and adjacent results/errors.

A result shows its saved Service, Account and Keychain location without revealing
the secret. Use an explicit **Confirm this is Codex's key** action. Only that
confirmation, or explicit manual selection, records a confirmed reference. Show
the confirmed reference and status clearly; finding a candidate alone does not
enable progression past the existing incoming-key validation.

When automatic recognition is unsupported, explain that the app could not
identify the saved key from Codex's configuration and offer the manual choice.
Do not imply that Codex is broken, no key exists or the provider was contacted.
Keep this distinct from a recognised reference with no matching saved item.

### Manual alternative and shared hierarchy

Offer **Choose the saved key yourself…** as a secondary, initially collapsed
alternative. Opening it reveals the manual picker inline, with one clear heading
and a brief explanation that the chosen item must match the key configured in
Codex. It is not an alternative project-connection choice. An automatic failure
must leave this alternative obvious and keyboard reachable.

Opening the alternative or Advanced search must not start a Keychain query.
Remove the consecutive equivalent headings. The shared picker must retain an
appropriate title and account-specific confirmation language when used later for
an outgoing connection; do not apply Codex-specific labels to those roles.

Manual results expose metadata only. For the Codex role, make explicit selection
equivalent to confirming the matching saved item, rather than implying that the
app changes Codex authentication or has proved the two secret values match.

### Search options, action and results

Use this reading and interaction order: current search location and optional
options, **Search saved keys**, then progress/results/feedback. Expanded fields
must precede the action that applies them. Avoid competing search actions with
different implied scopes. Changing fields invalidates prior results, indicates
that a new search is needed and does not steal typing focus or auto-search.

Explain Advanced search as optional narrowing of the saved-item list:

| Field | Meaning and default |
| --- | --- |
| Keychain Service filter (optional) | Exact Service attribute of a saved item; leave blank to include any Service in the selected Keychain |
| Keychain Account filter (optional) | Exact Account attribute of a saved item; leave blank to include any Account in that Keychain |
| Keychain location | A supported existing user-owned Keychain file; no explicit location retains the default-user-Keychain behavior |

Include short, explicitly illustrative values such as `example-codex` and
`api-key`; these are item identifiers, not provider/API addresses, Project Router
connection names or necessarily sign-in email addresses. Tell users to use the
saved item's details if they know them, or leave filters blank. Do not imply
substring search or require guessed identifiers for an ordinary search.

Provide **Choose Keychain…** using a native existing-file chooser. Selecting a
file fills the location and invalidates old results; searching remains explicit.
Keep direct path entry available inside Advanced search. Cancellation preserves
the previous path, results and confirmed reference. Choosing a location does not
create a Keychain, change the default/search list, or grant access to a secret.

Retain authoritative supported-path/ownership validation. An arbitrary file does
not become a supported Keychain merely because the file chooser accepted it.
Show the actual attempted scope and explain unsupported paths. Do not search a
broader/default scope silently after failure or confuse failed search with an
empty successful result. Long paths must wrap or remain inspectable without
horizontal clipping of the surrounding form.

### Feedback and recovery

Keep the message next to the action/result it describes and distinguish:

- Unsupported automatic recognition: offer the manual alternative without
  claiming an authentication failure or absence of a key.
- A recognised saved-key identity with no match: explain that no matching item
  was found in that location; retain manual search and conditional prerequisite
  guidance.
- `errSecNoDefaultKeychain`: explain **No default Keychain was found** and offer
  **Choose Keychain…**. Do not present this as a locked or denied Keychain.
- Authentication/interaction denial: describe access that could not be obtained
  and provide appropriate retry/access guidance. An explicit user cancellation
  should be presented as cancellation, not a broken configuration.
- Unsupported/invalid location: identify that the selected location cannot be
  used and let the user choose another supported file or correct the path.
- Successful zero matches: state that no matching items were found in the actual
  scope and allow adjusting the optional filters or location.
- Other native errors: explain that the search could not finish without inventing
  a cause. Retain the native status in secondary, selectable technical details.

Preserve omission counts, duplicate/ambiguous-item handling, one-scope search,
stale-result/context guards and distinct errors. No automatic retries, helper
execution, unrequested Keychain browsing or new provider checks are introduced.

### Prerequisites and pausing

Keep an existing supported Codex API-provider setup as the prerequisite. Provide
concise **Codex not set up yet?** guidance explaining that the user must configure
Codex with a supported API service/key first and can then return. The companion
does not perform that authentication setup or use subscription sign-in instead.
Do not assert that the key exists or works merely because configuration parses.

If absent or unsupported provider configuration prevents opening the step, give
minimal entry guidance with a clear way to recheck after the user configures
Codex. Preserve genuine file-access, malformed-state and recovery errors; do not
relabel every preview failure as a missing API key. When a precise cause is not
available, phrase prerequisite advice conditionally rather than inventing one.
No new provider-editing or authentication workflow is added.

Keep **Save and finish later** and explain its consequence beside the footer
action: progress is saved as an unfinished setup and can be resumed. Any pasted
API-key value is cleared and must be entered again. Keep that secret-clearing
explanation relevant and concise when applicable in the shared guide footer.

Remove the current trailing sentence that combines correcting authentication
with saving progress. Separate prerequisite/lookup guidance from pause guidance.
Keep the existing Close choices, save guards, draft/context validation, final
save behavior and error handling. A draft is not reported as a completed setup,
and no pause/search/selection action starts routing or changes Codex settings.

## Acceptance criteria

- **AC-01:** The step identifies Codex's configured key using the approved
  purpose/copy and distinguishes it from later project/default choices. The
  misleading detached sign-in disclaimer is replaced, and no live/key-presence
  verification is implied.
- **AC-02:** Automatic lookup, candidate display and explicit confirmation remain
  distinct. Unsupported recognition and recognised-but-absent items produce
  different actionable outcomes. A suggestion alone cannot satisfy incoming-key
  validation; no configured helper is executed.
- **AC-03:** The secondary manual alternative is expandable, clearly explained
  and reachable after automatic failure. It has no duplicate adjacent headings,
  performs no query merely by opening, and confirms only an explicitly selected
  item for its intended role.
- **AC-04:** Optional field meanings, defaults, exact matching and synthetic
  examples are visible where relevant. Expanded fields precede the single search
  action; changes invalidate results without auto-search or typing-focus theft.
  Results and feedback show the attempted scope after that action.
- **AC-05:** A native existing-file chooser and optional direct path entry feed
  the same location. Cancellation preserves state. Selecting a file does not
  query keys or mutate the Keychain/default/search list; existing validation
  rejects unsupported locations without fallback.
- **AC-06:** No-default-Keychain (`-25307`), denied access, cancellation,
  unsupported location, successful zero matches, ambiguity and other native
  failure remain distinguishable, with appropriate actions and secondary
  technical status. Empty-success wording cannot conceal a failed query.
- **AC-07:** The Codex prerequisite has an understandable explanation and a way
  to pause/return. Missing/unsupported configuration before entry has actionable
  conditional or evidence-specific guidance and recheck; unrelated access and
  recovery failures are not falsely diagnosed or bypassed.
- **AC-08:** Footer guidance explains draft/resume and applicable pasted-key
  clearing next to **Save and finish later**. Pause/resume and Close retain their
  existing behavior; no runnable partial configuration, provider change or Start
  occurs. The mixed trailing prerequisite/pause sentence is removed.
- **AC-09:** The current guide's supported small/default sizes, scrolling and
  stable window behavior are retained. Native inspection covers automatic
  success/failure, expanded manual/options, long paths and footer feedback across
  light/dark and increased-contrast appearances. Key controls, results and footer
  remain readable and reachable, with native keyboard access, focus behavior and
  selectable information; no VoiceOver listening is required or claimed.
- **AC-10:** All shared-picker uses retain correct role labels and confirmation
  semantics. Existing saved-key/pasted-key paths, import, additions, default
  selection, draft restore and guarded lifecycle/recovery receive appropriate
  compatibility checks without redesigning those screens.
- **AC-11:** No new secret display, retrieval for metadata browsing, helper
  execution, credential mutation, broad search, provider/authentication change,
  routing change or weakened ownership/context/save guard is introduced. Existing
  add-only credential creation remains confined to its existing final-save path.
- **AC-12:** Owned disposable fixtures establish successful automatic and manual
  selection plus relevant failure/cancellation/recheck behavior. The prior dummy
  fixture outcomes are identified as such. Normal credentials/default Keychain
  remain intact; recorded evidence distinguishes stubs, native owned-Keychain
  observations, packaged-app behavior and still-pending human/live-provider checks.
- **AC-13:** Directly affected usage docs and a new validation record describe
  the final flow, verification, limitations, independent specification/quality
  review disposition and exact source/signed-build identity. The rebuilt app is
  presented on this step in owned synthetic state, then execution stops at the
  approved endpoint without push, merge or a later increment.

## Edge cases and verification boundaries

Cover absent/unrecognised hints, supported hints with and without an item, no
default Keychain, denied/cancelled native operations, invalid/unsupported paths,
duplicate identities, omitted unusable rows and successful empty results. Check
changed fields/context, collapsed/reopened manual options, cancelled file panels,
repeated search and long paths containing spaces/non-ASCII characters. Preserve
the current confirmed-reference/context invalidation policy.

Use deterministic fixtures for native failure statuses; never unset the user's
default Keychain or manipulate real items to produce an error. Successful native
selection uses an owned disposable file-backed Keychain with public synthetic
items, following `OwnedScratchKeychain` and `GuidedSetupIntegrationTests`. A
supported synthetic helper reference names that exact file; recognition does not
execute it. Use explicit owned locations for manual queries. Any fixture-only
default-path seam must stay in tests, with no product reset/test switch.

For retained visual review, follow the operating guide's copied signed app,
canonical disposable home, Seatbelt and exact-child/instance-lock checks. A HOME
override alone does not isolate Keychain. Preserve ownership identity, any
owned-item receipts and the supervisor needed for guarded Quit and later cleanup.
Creating an owned test Keychain can add its entry to the search list; cleanup
may remove only that owned entry while preserving concurrent unrelated entries
and the default handle. Never replace the entire search list. Keep required
synthetic state alive until the user's review is finished.

Do not force-terminate an app to bypass recovery. Preserve the currently retained
review copy during specification/planning. Later replacement uses its guarded
Quit flow and verified owned-child cleanup. No live request, provider activation,
real key selection or VoiceOver enablement/listening is authorized by these tests.

## Constraints and out of scope

Retain macOS14 support, the current native SwiftUI/AppKit stack, installed Node24
build model and existing signing convention. No third-party UI dependency,
speculative abstraction or duplicate picker implementation is selected. Keep
current five-step state order, persisted formats and credential semantics.

No first-time Codex authentication setup, broader automatic-helper recognition,
subscription routing, new key-storage backend, provider testing, routing or
activation change, later-screen redesign, automatic restart or general Keychain
management. Do not modify existing credential items or resolve real user settings
as part of a fixture. The disabled-radio draft-selection, stale README focus
sentence, test-teardown timer and weak Tab assertion Minor findings remain separate.

Preserve the preceding local work and follow the personal approval/Git workflow.
Leave this document uncommitted until the implementation branch is authorised
and created. No implementation plan, product code, push or merge belongs to
this stage.

## Notes and governing references

This is a refinement of the first-key-step, saved-key-browser and pause
presentation in the [guided account setup specification](2026-11-25-companion-guided-account-setup.md),
especially sections6–8. It preserves that work's credential/lifecycle safeguards
and does not rewrite its historical acceptance record. The completed
[welcome/window specification](2026-12-10-companion-welcome-and-window-stability.md)
and [default-folder specification](2026-12-10-companion-default-save-folder.md)
remain unchanged.

Apply [Companion UX principles](../../ux-principles.md),
[Native account setup](../../../companion/README.md#native-account-setup),
[the operating guide](../../operating-guide.md#repeat-first-use-with-disposable-state)
and the existing original/default/projectless routing policy. Source evidence
comes from `AccountSetupView.swift`, `SavedKeyPickerView.swift`,
`AccountSetupFlow.swift`, `SetupNavigation.swift`, `AccountSetupController.swift`,
`KeychainStore.swift`, `src/account-setup.js` and `src/activation.js` at the
inspected checkout. Implementation planning will resolve exact changes against
the approved specification and then-current source; this document is not a plan.

## User-directed verification exception — 2026-12-15

After reviewing the completed implementation and automated evidence, the user
explicitly said “defer those checks” in response to the choice about remaining
Tab/Space control checks. Defer only those checks; they are not a passed result.
AC-09 and the plan's keyboard-control checks retain this explicit limitation.
Existing observed native panel/default-action keyboard, field focus, selection,
Copy and geometry evidence remains valid. Keyboard navigation stays Off and
VoiceOver is neither enabled nor requested. No product scope or implementation
change is authorized by this verification exception.
