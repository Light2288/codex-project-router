# Companion Codex key details — specification

**Slug:** `companion-codex-key-details`

**Type:** refactor

**Status:** APPROVED

**Created:** 2026-12-30

**Updated:** 2026-12-30

**Approval state:** The user replied “confirmed” to the separately presented Stage 1 proposal: explanation first, metadata in a card matching manual saved-key results, both Step 1 detail disclosures, confirmation action outside optional details. The separately presented DRAFT specification then received the user’s explicit “approved”. The separately presented implementation plan also received the user’s explicit “approved”. Native implementation, verification/review and isolated reopening are authorized. Definition-stage statements below remain historical checkpoints.

**Provenance:** User-supplied screenshots of expanded **Key details** and the manual **Choose the saved key yourself…** result, the confirmed scope/design proposal, [project guidance](../../../AGENTS.md), [UX principles](../../ux-principles.md), and the view evidence below. The existing approved [footer-hint specification](2026-12-15-companion-codex-key-footer-hint.md) and its uncommitted work remain intact.

## Artifact identity and current evidence

Exact shared-Slug discovery independently found specification `MISSING` and plan `MISSING`, including their exact legacy locations. This specification is canonical at this path. A later plan must use the same basename in `docs/superpowers/plans/` and explicitly reference this specification. Client date/timezone was checked as 2026-12-30, Europe/Rome; prior artifact dates remain unchanged.

Current checkout: `fix/companion-codex-key-footer-hint`, HEAD `c53627babe72ef861e243fd000e56ef819a25538`. Existing unstaged changes are the footer edit in AccountSetupView and its untracked specification, plan and validation document. This stage adds only this draft; it does not update main, branch, index, product code, app state or earlier artifacts. The native interactive-input capability is present in the tool catalog; no material product clarification remains after the confirmed visual reference and proposal.

## Problem and current behavior

The user dislikes the hierarchy shown in the first screenshot: small Service/Account/Keychain metadata appears before a larger paragraph explaining those terms. They requested the structure already used by manual saved-key results in the second screenshot.

[AccountSetupView](../../../companion/Sources/CodexProjectRouter/AccountSetupView.swift) has this ordering in both **Key details** for an automatic suggestion and **Confirmed key details** for a retained confirmed choice. Its automatic confirmation button is outside the disclosure. [SavedKeyPickerView](../../../companion/Sources/CodexProjectRouter/SavedKeyPickerView.swift) already puts the secondary explanation before a rounded result card. Its metadata is rendered by the shared SavedKeyDetails view, which also serves later screens.

## Desired outcome and selected design

The wider direction remains the screen-by-screen companion review. This increment provides one visible outcome: Step 1's optional key details follow the same hierarchy and card styling as its manual results.

Inside both **Key details** and **Confirmed key details**:

1. Show the existing Service/Account explanation first, using the same callout typography, secondary foreground, selectable text and vertical spacing as the manual results.
2. Follow it with one full-width, leading-aligned rounded card containing Service, Account and Keychain metadata, matching the manual result card's inset, background, corner treatment and metadata typography.
3. Retain complete, selectable values and natural multiline wrapping for long paths.

Use the existing shared explanation verbatim:

> Service is the label saved by the app or service. Account identifies the entry within it; it is not necessarily your sign-in account or email.

The visual reference currently uses 10-point card padding and outer vertical spacing, an 8-point rounded corner, the native quaternary background, callout secondary explanation text and caption metadata. Match that established treatment using the current native SwiftUI/AppKit stack; no new dependency or styling framework.

Keep **Confirm this is Codex's key** / **Confirmed** outside the automatic disclosure. Required confirmation must remain available when optional metadata is collapsed. Preserve the current confirmation feedback placement, disclosure labels/default state, identifiers, selection rules and Next prerequisites.

The selected approach follows the user's concrete reference. Merely resizing the existing paragraph would retain the rejected ordering and lack of grouping. Copying the entire manual interactive card into the disclosure would hide the required confirmation action when collapsed. The confirmed design reuses the visual hierarchy while preserving visible action placement.

## Acceptance criteria

| ID | Verifiable outcome |
| --- | --- |
| AC-01 | Both expanded Step 1 detail disclosures show the unchanged secondary explanation before their metadata card, with no trailing duplicate explanation. |
| AC-02 | Each disclosure's Service/Account/Keychain values use a rounded inset card matching the existing manual result treatment, with consistent typography/alignment/spacing, full values and wrapping rather than truncation. The manual results and later screens retain their current presentation. |
| AC-03 | Collapsing either detail section does not hide a required confirmation action, clear/change the selected key or trigger a search. Automatic confirmation/Confirmed state, single current confirmation feedback and Next's existing prerequisite behavior remain intact. The approved footer adjustment is preserved. |
| AC-04 | Explanation and metadata remain readable/selectable in light, dark and increased-contrast appearances at normal and minimum supported guide sizes. Long paths and large metadata do not overlap controls or prevent scrolling to them. Existing meaningful behavioral checks and native visual evidence are reused; no tests merely mirroring view structure or spacing are required for this reversible cosmetic change. |
| AC-05 | Record verification and sequential final review results/limits, rebuild the matching signed app and safely reopen isolated Step 1 for human review. Preserve earlier work/drafts and real settings, credentials and unrelated processes. Leave this increment and the existing footer work unstaged and uncommitted, with no push/merge or advance to Step 2. |

## Edge cases and safeguards

- Check automatic details before and after confirmation and the retained confirmed-choice disclosure used after resume or hidden manual results. Keep confirmation visible under its existing ownership rules.
- Long paths, spaces and non-ASCII names must wrap within the card. Keep text selection and appearance adaptation; metadata remains identifying information, not secret values.
- Disclosure expansion/collapse is presentation only: no new metadata lookup, secret access, provider request or saved configuration change.
- Follow the documented [disposable review procedure](../../operating-guide.md#repeat-first-use-with-disposable-state). Revalidate current build and owned fixture/process identities. Preserve the active review through guarded Quit/Finish later as needed; do not force-terminate it or relaunch with the real home. HOME alone does not isolate Keychain.
- Use only public synthetic Keychain/provider state. Do not activate routing, alter real provider settings or run live-provider checks. Previously deferred physical Tab/Space checks remain deferred; VoiceOver listening remains unrequested and must not be enabled or required.

## Scope, uncertainty and endpoint

The scope is the presentation of the two Step 1 detail disclosures plus necessary verification, review, evidence and isolated reopening. No material design uncertainty remains; the human check will determine whether the matched hierarchy reads as intended. The manual result card is the reference, not a separate redesign target. Keep the shared SavedKeyDetails presentation elsewhere unchanged.

Later screens, broader wording changes, authentication/search policy, persistence, routing and any further UX increment remain deferred. Prior approval artifacts and authorization remain valid. Creating this draft does not approve it, authorize its plan or implement it; the user's scope confirmation does not establish visual acceptance of the preceding footer adjustment.

**Execution endpoint:** After separate specification and plan approvals, implement and verify this bounded presentation change, complete the required reviews, rebuild and reopen the correct isolated Step 1, report evidence and limitations, and stop with all work unstaged/uncommitted for the user's visual check and Git actions. Do not start Step 2 or another increment.

## Implementation checkpoint

2026-12-30: Implemented and verified under the separately approved plan on `fix/companion-codex-key-details`, preserving the earlier footer edit. Both optional details sections now match the manual explanation/card treatment. The sequential final gate passed without findings; ordered checks and isolated native inspection passed, with first-attempt native dialog failures retained in the [validation record](../../validation/companion-codex-key-details.md). The correct disposable Step 1 instance remains open, unconfirmed, for human visual acceptance. No staging, commit, push, merge, Step 2 or further increment was performed. Earlier definition-stage paragraphs above are historical checkpoints.
