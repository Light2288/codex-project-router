# Companion feedback text selection — specification

**Slug:** `companion-feedback-text-selection`

**Type:** bug

**Status:** APPROVED

**Created:** 2026-12-30

**Updated:** 2026-12-30

**Approval state:** Stage 1 scope/design was separately presented and the user replied “confirm scope and design”. The separately presented DRAFT specification then received the user's explicit “approved”. The separately presented implementation plan then received the user’s explicit “plan approved”. Implementation under that saved plan is now authorized, preserving the unstaged/uncommitted handoff. Definition-stage statements below remain historical checkpoints.

**Provenance:** The user's observation that text sometimes becomes selected/highlighted after clicking a button; native observation of the selected “Key confirmed for Codex's connection.” message; the subsequent request to fix automatic selection while keeping messages selectable and accessible; the separately confirmed shared-component scope/design; supplied personal AGENTS.md workflow instructions; [project instructions](../../../AGENTS.md); [UX principles](../../ux-principles.md); and the source/test evidence below.

## Artifact identity and current checkpoint

Exact Slug discovery independently found specification `MISSING` and plan `MISSING`, including the exact legacy paths `specs/companion-feedback-text-selection.md` and `plans/companion-feedback-text-selection.md`. This is the canonical new specification. A later plan must reuse this specification's basename in `docs/superpowers/plans/` and explicitly reference it. Client date/timezone was checked as 2026-12-30, Europe/Rome. No existing artifact was renamed or revised.

Current branch: `fix/companion-codex-key-details`; HEAD: `c53627babe72ef861e243fd000e56ef819a25538`. Existing unstaged product/test work and untracked artifacts for the approved [footer adjustment](2026-12-15-companion-codex-key-footer-hint.md) and [key-details presentation](2026-12-30-companion-codex-key-details.md) remain preserved. This stage adds this draft only; it does not update main, create an implementation branch, stage/commit work or change app/fixture state.

The user explicitly accepted the rest of Step 1 before requesting this fix. That acceptance is a human review observation, not a claim of independent task completion or live-provider success. Step 2 has not been authorized for review or implementation. The native interactive-input capability is in the tool catalog; the confirmed design leaves no material clarification question before drafting.

## Problem and current behavior

After certain actions, newly displayed feedback is fully selected as though the user had selected it for copying. This competes with the message's status presentation and creates an unexpected interaction.

The behavior is verified in the running isolated fixture: the confirmation sentence was selected in both the native accessibility state and screenshot. It is separate from the user's earlier **Discard setup** action; that fixture exited normally and its provider and owned test Keychain remained intact.

[SetupFeedbackText](../../../companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift) renders a selectable, read-only native wrapping text field. On a new positive feedback revision, it schedules a guarded focus operation. After making the field first responder, it explicitly calls `selectText(nil)`, then invokes its focus callback. It also posts an accessibility announcement. The update guards reject obsolete messages/revisions and detached views.

The component is shared by automatic key lookup, manual key search and confirmation, key-location errors, final-save errors, setup Quit guidance and recovery guidance. Its consumers already bring relevant messages into view. Existing [action tests](../../../companion/Tests/CompanionAppTests/AccountSetupActionTests.swift) check native feedback focus and visibility, and [native text-selection helpers](../../../companion/Tests/CompanionAppTests/NativeTextSelection.swift) exercise deliberate selection and copying.

Removing the explicit selection call alone has not been tested and is not assumed sufficient: native focus may itself affect the field editor's selection. The required outcome concerns observable selection, focus and copying, rather than a particular source-line deletion.

## Desired outcome and confirmed design

The wider direction remains the collaborative screen-by-screen companion review. This increment delivers one bounded behavior change: new shared feedback remains noticeable, accessible and copyable without the app automatically selecting its contents.

- New feedback must appear with no nonempty text selection created by the app. This applies to mouse-triggered and keyboard-triggered feedback; no new input-method tracking policy is needed.
- Retain the current native keyboard-focus behavior, focus callbacks, accessibility identifiers/announcement behavior and consumer scrolling. Distinguish focus from selected text.
- Keep messages read-only and manually selectable. Users must be able to select all or part of a message and copy exactly that text.
- An ordinary redraw with unchanged feedback/revision must not clear the user's deliberate selection, steal focus again or repeat the announcement.
- Apply this behavior consistently through the existing shared component, including its setup, search, error, Quit and recovery consumers. Preserve their messages, actions, ordering, state and safeguards.

The confirmed approach is a focused correction to the existing native component. A Step 1-only variant would leave the same verified cause active elsewhere and introduce inconsistent behavior. Removing selection support or feedback focus would conflict with the user's explicit requirement and existing keyboard guidance. No broader focus or notification redesign is selected.

## Acceptance criteria

| ID | Verifiable outcome |
| --- | --- |
| AC-01 | When a new feedback event takes focus, the app creates no nonempty text selection. Native evidence covers automatic lookup and confirmation, manual-search results/errors and a representative shared guidance consumer. Initial presentation without a new focus event does not acquire selection or focus merely by rendering. |
| AC-02 | Messages remain read-only, manually selectable and copyable. A user can select part or all of a displayed message and copy the exact selected text after the feedback arrives. No implementation disables selectability to satisfy AC-01. |
| AC-03 | New feedback retains its existing native keyboard focus, focus callback and accessibility identifier/content. Existing accessibility announcement and bring-into-view behavior remain intact; preserving accessibility is not inferred solely from the absence of a highlight. |
| AC-04 | An ordinary update with unchanged message/revision preserves a deliberate user selection and does not refocus/reannounce. A genuinely new feedback event may replace selection belonging to the preceding message, but does not automatically select the new text. Obsolete deferred callbacks or detached views cannot alter current focus or selection. |
| AC-05 | All existing shared-component consumers receive the correction without changing their messages, controls, confirmation ownership, Next requirements, search scope, save/Quit/recovery behavior or presentation. The approved footer and key-details work remain preserved. |
| AC-06 | Meaningful native regressions establish no automatic selection together with retained focus and deliberate selection/copying. Existing affected checks and required repository verification are completed, with failures, inherited skips and any unobserved evidence distinguished. Verification must observe actual native selection behavior rather than assert only SwiftUI/source structure. |
| AC-07 | Complete the sequential specification/quality final review, rebuild the matching signed app and safely reopen isolated Step 1 for human visual checking. Record source/build/process/fixture identity and limits. Preserve previous drafts, existing work, real settings, credentials and unrelated processes. Leave changes unstaged/uncommitted, without push, merge, Step 2 or another increment. |

## Edge cases and safeguards

- Check success and error feedback, a replacement message, a repeated event whose text is unchanged, ordinary redraws, and a deliberate user selection followed by an ordinary redraw. Do not conflate a fresh event with a view update.
- Long and wrapped messages remain fully available for manual selection/copying and retain current readable sizing/appearance. No new typography, wording, layout or colour policy is included.
- Preserve guards around deferred focus work, including message/revision equality, window attachment and existing callbacks. Do not introduce repeated focus attempts or global event interception.
- The same component serves guidance that protects Quit and recovery. Its selection correction must not weaken those flows, change recovery decisions, dismiss guards or authorize process termination.
- Respect the [documented disposable procedure](../../operating-guide.md#repeat-first-use-with-disposable-state). Positively revalidate the owned app, source/build identity, disposable HOME and Keychain/helper before native interaction. A disposable HOME alone does not isolate Keychain. Prepare manual search only against the exact owned file and distinguish operator preparation from user task success.
- Preserve the currently running review through its guarded Quit flow when reopening the rebuilt app. Never force-terminate it, remove a lock to bypass recovery, or use a normal-home relaunch as a substitute.
- No real-provider testing, routing activation, real credential access or changes to real settings/Keychain items are authorized. Synthetic checks do not prove a provider response.
- Physical Tab/Space checks remain previously deferred. Existing automated native focus/keyboard checks remain applicable. VoiceOver listening is manual, requires an explicit request/listener, and must not be enabled or required automatically. Preserve the announcement path and report listening as unobserved unless separately requested and performed.

## Scope, uncertainty and execution endpoint

The smallest coherent increment is the shared feedback selection correction plus necessary native regressions, review, evidence and isolated reopening. Correcting all existing consumers through their shared component avoids a special case while leaving each consumer's behavior unchanged.

The desired behavior is settled. The remaining technical uncertainty is how native focus affects selection after explicit automatic selection is removed; implementation verification must resolve that with the actual native text field. It does not authorize a broader focus redesign. A material design change returns through the applicable approval gate.

Later-screen review, wording/layout changes, new accessibility features, wider focus-policy changes, authentication/search policy, routing, persistence/schema changes and unrelated minor findings remain outside this increment. Existing approved artifacts and their authorization remain valid. No implementation plan is created at this stage.

**Execution endpoint:** After separate specification and plan approvals, implement the bounded shared-component correction, complete required verification and sequential review, rebuild/reopen the correct isolated Step 1, report the result and limitations, then stop for the user's visual check with all work unstaged/uncommitted. Do not begin Step 2, Git integration or a further increment.

## Implementation checkpoint

2026-12-30: Implemented under the separately approved plan on `fix/companion-feedback-text-selection`, preserving prior footer/details work and the user’s acceptance of the rest of Step1. Native feedback now initializes its editor with no selected text while retaining focus, read-only selection/copying and the existing announcement path. Focused and full checks plus isolated signed-app inspection passed. The sequential final gate passed with one deferred Minor test-only clipboard-concurrency finding, documented with evidence limits in [validation](../../validation/companion-feedback-text-selection.md). Human acceptance of this final fix remains pending. The app stays on isolated Step1 and all changes remain unstaged/uncommitted. Definition-stage paragraphs above are historical checkpoints.
