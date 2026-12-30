# Companion Codex key step follow-up — specification

**Slug:** `companion-codex-key-step-followup`

**Type:** refactor

**Status:** APPROVED

**Created:** 2026-12-15

**Updated:** 2026-12-15

**Approval state:** The user confirmed the five-part scope/design proposal with
“scope/design confirmed”, then separately approved the presented DRAFT
specification with “approved”, then separately approved the presented plan with
“approved”, all on 2026-12-15. The approved pair authorizes this bounded native
implementation. Definition-stage observations below are historical checkpoints,
not the current approval state.

**Implementation status:** Completed locally with ordered verification and both
sequential final reviews passed. The rebuilt signed isolated app is open on
unconfirmed Step 1 for human review; see [validation](../../validation/companion-codex-key-step-followup.md).
No push or merge occurred. Earlier physical Tab/Space deferral remains explicit.

**Provenance:** The continuing Step 1 human review in this chat, the user's
“before proceeding, fix this first step with the evidences gathered”, the ensuing
five-part proposal and explicit confirmation; supplied personal workflow
instructions; repository AGENTS.md and docs/ux-principles.md; the completed
`docs/superpowers/specs/2026-12-15-companion-codex-key-setup.md`, its separate plan,
and `docs/validation/companion-codex-key-setup.md`. This is a new follow-up
increment; the completed artifacts and their approvals remain intact.

## Artifact identity and definition-stage boundary

Exact Slug lookup returned `MISSING` independently for specifications and plans,
including their exact legacy paths. Neither proposed destination existed. This
new specification is canonical at
`docs/superpowers/specs/2026-12-15-companion-codex-key-step-followup.md`.
Any eventual plan must be separately approved, use this exact basename under
`docs/superpowers/plans/`, and explicitly reference this specification.

The inspected checkout is clean at `60383de` on
`refactor/companion-codex-key-setup` before this artifact is added. That commit
and the earlier local increments are dependencies to preserve. This stage does
not update main, create a branch, commit, change product code, interact with the
retained app or alter its fixture. No plan is created in this stage.

The native interactive-input tool was found in the supplied tool catalog.
No material product decision remains unresolved after the confirmed proposal;
no further clarification question is needed before drafting. This bounded
follow-up uses the short-design path with a local consistency review.

## Problem and evidence

The revised first step now explains its purpose, and the user chose automatic
lookup. Further review exposed uncertainty about the manual location, the
meaning of saved-item identifiers, confirmation feedback and Next readiness.

| Evidence | What it establishes |
| --- | --- |
| The user could not tell whether Choose Keychain was required before Search saved keys. They found the default-location caption easy to miss. | The presentation does not clearly communicate the existing default search target. |
| The user reported an automatic suggestion, then explicitly confirmed it. | The user completed this synthetic selection path; it does not establish real-provider access. |
| The user asked what Service and Account mean and whether their detail block should be hidden. | The identifiers lack an adequate explanation and automatic results expose unnecessary detail prominently. |
| The user reported that confirmation replaced text above the action and was easy to miss. | The success feedback lacks a clear relationship to the action. |
| The user independently chose the owned test Keychain, left Service/Account filters blank, searched and reported the resulting metadata. All three identifying fields matched the earlier suggestion. | Manual and automatic lookup identified the same synthetic saved item. The blank filters did not broaden the chosen file scope. |
| Source inspection shows Next has no Step 1 disabled condition, while flow validation requires a valid confirmed reference. An existing flow regression covers rejection before confirmation. | The button is clickable initially but cannot advance an unconfirmed flow. No fresh native test of that initial button state was performed during this follow-up discovery. |
| The previous validation record documents selected-location reset after collapsing/reopening the manual alternative. | A previously verified presentation-state defect belongs in the location-clarity fix. It was not freshly reproduced in this drafting stage. |

Earlier fixture preparation included operator assistance. Keep that distinction
in validation; the complete task is not established as an independent first-use
success. No private credential, provider endpoint or real Keychain reference is
needed in committed notes. Exact disposable identifiers remain outside this spec.

## Current behavior

- `AccountSetupView.codexKeyStep` places shared automatic lookup feedback before
  suggestion details and Confirm. After confirmation it repeats saved-item
  details in a second confirmed section, and the confirmation action stays
  available. Manual confirmation also updates the automatic feedback area.
- `SavedKeyPickerView` presents the search target as secondary caption text,
  followed by Choose Keychain, Advanced search options and Search saved keys.
  An empty path resolves one supported default user Keychain only when searched.
  Selecting a file alone does not search or grant access.
- `SavedKeyDetails` displays raw Service, Account and Keychain labels together.
  The picker is shared with later outgoing-connection key choices.
- The manual picker owns its location in view-local state. The recorded
  collapse/reopen behavior loses the selected location.
- `AccountSetupFlow.next()` validates before advancing. Step 1 requires a
  confirmed, structurally valid incoming reference. Neither a candidate nor a
  completed search is confirmation. Save also retains independent validation.

## Desired outcome and delivery boundary

The wider direction remains a screen-by-screen visual and usability review of
the companion. This increment makes Step 1 communicate where it searches, what
was found, whether the user confirmed it, and whether they can continue.

This is one coherent outcome because search location, result identification,
confirmation and Next describe the same user decision. Include the necessary
shared-picker integration, meaningful regressions, native presentation evidence,
documentation and isolated review setup. Do not redesign later screens.

Implementation can verify state transitions and presentation. Whether the
revised hierarchy is understandable remains a question for the next human
review. Synthetic checks cannot resolve provider compatibility or prove a
working routed response.

## Approaches and confirmed design

The confirmed approach refines the existing native controls and selection flow.
It keeps identifiers visible when choosing among manual results and progressively
reveals automatic-result details. Hiding all identifiers would make multiple
manual items harder to distinguish; expanding all details everywhere preserves
the clutter that prompted the review. An always-enabled Next with click-time
validation preserves correctness but does not communicate this simple readiness
requirement. The selected design adds a disabled state and an explanation while
retaining validation as the authoritative guard.

### 1. Make the search location explicit

Show **Search location: Default user Keychain**, or the explicitly chosen path,
as normal body text with a clear label. Keep long paths selectable and wrapping.
Before resolution this is the intended search target, not proof that a default
Keychain exists, is unlocked, or can be accessed. A completed query can show its
resolved path using the existing truthful scope feedback.

Use the helper text:

> Search saved keys uses this location. Choose another Keychain only if your key is stored elsewhere.

Rename the location chooser to **Choose another Keychain…**. Keep optional
filters before **Search saved keys**. Selecting a file does not search; opening
either disclosure does not search. Existing unsupported/missing/inaccessible
location outcomes remain accurate and must not trigger fallback to another file.

### 2. Reveal detail according to the selection task

For an automatic candidate, keep the useful suggestion message and actual
Keychain location visible. Put its Service, Account and related explanations
under **Key details**, collapsed by default for a new candidate. Its identifying
metadata remains available before explicit confirmation.

Manual result cards keep Service and Account visible, with the actual Keychain
scope clearly associated with the list. Give a concise explanation where those
labels first appear:

> Service is the label saved by the app or service. Account identifies the entry within it; it is not necessarily your sign-in account or email.

Do not substitute an invented friendly connection name for those saved
identifiers. Two different items must remain distinguishable before selection,
including repeated Services with different Accounts and the reverse. Advanced
filters retain their exact-match semantics and current examples. Optional
detail disclosures must not hide the search location or a required action.

### 3. Make confirmation visible and persistent

Finding a candidate and confirming it remain separate actions. After automatic
confirmation, present a checkmark paired with **Key confirmed for Codex's
connection.** immediately below the action used. The same candidate's action
becomes visibly complete and cannot be mistaken for another required click.
Manual confirmation gives equivalent feedback directly below the selected
result's action.

Render one authoritative confirmation message for the current choice, without
repeating the full candidate/details block in a separate confirmed section.
If collapsing the manual alternative hides the selected row, retain a compact
confirmation summary outside it; do not simultaneously duplicate the message
in the visible row and that summary. Returning with Back or resuming a draft
must still show any reference that existing validation considers confirmed.

The selected identity must remain inspectable, including when a later search
shows a different, unconfirmed candidate. Clearly distinguish that candidate
from the previously confirmed choice. Re-searching, editing filters, choosing a
location, cancelling a chooser or receiving an error must not silently replace
or clear a valid confirmed choice. An explicit confirmation of a different item
replaces the previous choice and its status. Preserve existing context-change
invalidation and stale-callback protections.

Use the existing native feedback/focus mechanisms so a new confirmation is
brought into view. A checkmark supplements text rather than relying on colour
alone. Confirmation records the user's choice, not secret access, authentication
testing or provider acceptance.

### 4. Reflect Step 1 readiness in Next

On Step 1, Next is disabled until the flow has a valid confirmed incoming
reference under the existing validation rules. While that requirement is unmet,
show **Confirm Codex's key to continue.** beside the footer navigation.
Finding a candidate or listing manual results does not enable Next. Explicit
confirmation enables it when the existing controller/navigation guards permit.

An already valid confirmed choice remains valid through non-mutating retries
and search-option changes. Those actions do not revoke consent, but must not
silently substitute a new candidate. Navigation still invalidates late callbacks.
If existing source/context validation invalidates confirmation, Next becomes
disabled again. The Return/default-action path must not bypass the disabled
state; flow and save validation remain in place as independent safeguards.

Limit this new prerequisite-based disabled rule to Step 1. Existing details,
connection-key, default and review validation behavior stays unchanged.

### 5. Preserve the chosen manual location during disclosure use

Collapsing and reopening **Choose the saved key yourself…** during the same open
guide must preserve the exact explicit search location, including native chooser
and direct-entry paths. An empty/default target stays empty/default. No implicit
search or confirmation occurs on reopening.

Location preservation is in-memory UI state, bound to its guide/role/context.
Do not add it to the persisted draft format or leak it into another connection's
key picker. Existing results may be retained only while valid for their scope
and context; hiding them must not allow an invalidated callback to restore them.

## Acceptance criteria

| ID | Verifiable outcome |
| --- | --- |
| AC-01 | The manual search location uses normal body prominence, the specified helper text and Choose another Keychain label. Default target text does not claim successful resolution/access. Explicit and resolved paths wrap and remain selectable. |
| AC-02 | Automatic success shows the candidate's location and confirmation action, with Service/Account and explanation inside a collapsed-by-default Key details disclosure. Opening it neither queries nor confirms. |
| AC-03 | Manual results show Service/Account with the specified explanation and clear scope. At least two distinct result identities can be distinguished and independently selected; the selected reference is exact. |
| AC-04 | Automatic and manual confirmation each show the persistent checkmark/text feedback directly after the action used and visibly mark that action complete. Full saved-item details are not duplicated; collapse/reopen and revisiting Step 1 retain one clear current-confirmation presentation. |
| AC-05 | Step 1 Next is disabled initially and after unconfirmed automatic/manual success, with the specified prerequisite hint. It enables for a valid confirmed reference. Disabled button/default-action invocation cannot advance; independent flow/save guards still reject missing or invalid confirmation. |
| AC-06 | New searches, changed filters/locations, cancellation and failure preserve the existing valid confirmed choice without confusing it with a new unconfirmed candidate. Explicit replacement updates the exact selected identity; stale role/context/navigation callbacks cannot change it. Existing context invalidation disables Next as appropriate. |
| AC-07 | A manually selected or entered path survives manual-disclosure collapse/reopen within the guide, including spaces/Unicode. Reopening makes no query. State stays scoped to that guide/role/context; no draft schema change is introduced. |
| AC-08 | Shared picker changes preserve outgoing-connection role/action labels, selection behavior, query scope, cancellation, error details, omission/ambiguity handling and context guards. No broader later-screen redesign or later-step Next rule is introduced. |
| AC-09 | Native evidence checks initial, suggested, details-expanded, confirmed, manual-results and reopened-location presentations, including long paths/multiple items, supported minimum/current review sizes and light/dark/increased-contrast appearances. Feedback is brought into view and remains selectable; status does not rely on colour alone. Evidence distinguishes native operation, automation and human comprehension. |
| AC-10 | Relevant functional regressions, build/package checks and the applicable sequential specification/quality review are completed or honestly qualified under explicit user deferrals. Update companion/operating documentation and follow-up validation with source/build identity and actual results. Preserve earlier artifacts, private state and fixture ownership safeguards; safely present the isolated rebuilt Step 1 for human review, then stop without push or merge. |

## Edge cases and constraints

- Zero results, no default Keychain, unsupported path, denied access and
  cancellation retain distinct existing messages. The chooser's renamed label
  must be consistent with recovery text that refers to it.
- A repeated confirmation of the same item must not create a second status or
  alter outgoing credentials/default selection. A new candidate must not inherit
  the old candidate's completed-action presentation.
- Collapsing a disclosure while a query or chooser is pending must preserve
  scope and existing late-result safety; visibility changes do not authorize a
  different query. Role/source changes still invalidate callbacks.
- Preserve accepted heading/introductory text, five-step order, pause/close/save
  semantics, final validation, recovery priority and guarded Quit. Keep macOS 14
  support and existing SwiftUI/AppKit/Security tools with no new dependency.
- Tests and review use public synthetic state and positively owned disposable
  Keychains. HOME alone does not isolate Keychain. Do not query or mutate real
  credentials, default Keychain/search-list settings or provider configuration.
- Do not interact with or stop the retained review process during specification
  or planning. Execution must freshly establish identity/liveness and use the
  guarded Quit flow before replacing a running copy; never force-terminate it
  to bypass recovery. Do not relaunch an isolated copy with a normal home.
- The user's earlier Tab/Space-check deferral remains in force. This does not
  waive testing of the new disabled/default-action behavior through available
  unattended/native mechanisms, nor establish physical keyboard success.
  VoiceOver/listening checks remain excluded unless explicitly requested.

## Out of scope

New credential methods; broadening Keychain search; changing authentication,
provider compatibility or routing; persisted manual-search preferences; live
provider testing; Start/activation; redesign of later guide screens; previously
recorded unrelated minor issues; packaging/distribution changes; push or merge.
The wider review resumes only when the user asks to advance.

## Notes and completion boundary

Implementation details for state ownership and conditional confirmation layout
remain for the separately approved plan, within the behavioral constraints above.
No new approval gate is added between ordinary implementation tasks.

**Execution endpoint:** Deliver the verified, reviewed Step 1 follow-up,
safely reopen its isolated rebuilt review instance, report observed evidence and
remaining limits, then stop before Step 2 or another increment. Human acceptance
is still pending; neither synthetic selection nor automated success supplies it.
