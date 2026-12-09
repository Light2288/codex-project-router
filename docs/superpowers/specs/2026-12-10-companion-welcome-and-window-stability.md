# Companion welcome and window stability — specification

**Slug:** `companion-welcome-and-window-stability`

**Type:** refactor

**Status:** APPROVED

**Approval:** The user replied “approved” on 2026-12-10 after the separate Stage 2 specification presentation in this chat. The separate plan was subsequently approved by “approved, proceed with native execution” on 2026-12-10.

**Provenance:** The collaborative visual review in this chat on 2026-12-09–10; the user's Stage 1 confirmation, “scope and design confirmed”, on 2026-12-10; repository `AGENTS.md` and the personal workflow instructions supplied in this chat; `docs/ux-principles.md`; the completed `docs/superpowers/specs/2026-12-06-companion-first-redesign.md` and its separate plan; current source, tests and usage evidence referenced below. This is a new follow-up increment; the completed artifacts remain unchanged.

**Created:** 2026-12-10

**Updated:** 2026-12-10

## Approval and artifact identity

- Stage 1 scope/design is confirmed. It covers the four welcome/window changes described below, including removal of the welcome Browse entry and stable dimensions with manual resizing retained.
- This specification received separate approval on 2026-12-10. A separate implementation plan may now be written and presented; implementation is not authorized until that plan is explicitly approved.
- Exact-slug lookup in the new specification/plan directories and exact legacy paths returned `MISSING` for both kinds before creation. This document is the new canonical specification; any subsequent plan must resolve this exact slug and reference this file.
- Inspected checkout: clean `main` at `b93e9346c4e6098e2d1794d7cdc65adc4f50d7c8` before this file. No main update, branch creation, worktree, product edit or commit belongs to this stage. Keep the specification uncommitted until the separately approved implementation branch exists.
- No material product clarification remains open. The resize mechanism requires investigation before a fix is selected; the required visible behavior is specified here without asserting an unproven cause.

## Problem and desired outcome

The user understood the welcome screen's overall purpose and independently identified **Create a new setup** as the likely next action. However, the prerequisite box did not explain whether API connections could be mixed with ChatGPT subscription sign-in. The save-location explanation did not say what was stored or give a useful reason to choose another folder. **Browse projects** invited an unnecessary diversion. During that diversion, sparse content appeared centered, and returning reportedly shrank the window until welcome required scrolling.

Deliver a clearer welcome screen and predictable main-window geometry, ready for another visual review. Do not redesign the later connection guide or add authentication capabilities.

### Delivery boundary

- **Wider direction:** Improve the companion through reviews of connected tasks, followed by separately approved implementation increments. The remaining setup, everyday operation, projects and recovery walkthrough is provisional later work.
- **Selected outcome:** Welcome accurately explains eligibility and saving, retains its useful storage choice, removes the project-preview diversion, and participates in a stable, top-aligned main-window presentation.
- **Uncertainty:** Native verification will establish whether screen transitions preserve the actual window frame and reachable content. The next human review will assess whether the revised explanation is understandable; automated checks cannot establish comprehension.
- **Necessary work:** Narrow native presentation changes, reproduction and regression evidence for window geometry, affected navigation/accessibility checks, current usage/validation documentation, final review and a rebuilt local app with recorded identity.
- **Boundary rationale:** Window ownership and layout are shared across screens. Correcting this behavior together with welcome is necessary to make the entry experience independently reviewable. Other screens receive only the shared geometry correction and checks needed to preserve their existing behavior.
- **Execution endpoint:** After separate specification and plan approvals, deliver and verify this welcome/window increment, complete the required review, rebuild the local app, report the result and limitations, and stop before another increment, push or merge.

## Current behavior and evidence

| Evidence | What it establishes |
| --- | --- |
| [SetupEntryView.swift](../../../companion/Sources/CodexProjectRouter/SetupEntryView.swift) | Welcome combines eligibility and save/start consequences in one notice. Save location is a separate welcome section. Browse projects appears on welcome and resume. Entry content is scrollable, has a 620-point readable-column cap with padding, and supplies a 600×560 minimum. |
| [ControlsView.swift](../../../companion/Sources/CodexProjectRouter/ControlsView.swift) | Browse-only presentation disables assignment editing. Its outer stack supplies a minimum frame without explicit top alignment. Everyday presentation supplies a different minimum. The root swaps these presentations. |
| [RouterApp.swift](../../../companion/Sources/CodexProjectRouter/RouterApp.swift) | A single reusable AppKit window starts with an 800×820-point content rectangle, a 760×680-point window minimum, and native resizing. Its content is an NSHostingView. There is no explicit navigation-size preservation policy. |
| User report, 2026-12-09 | Browse looked sparse and centered; Back returned to a smaller welcome window requiring scrolling. No screenshot or before/after frame pair was supplied. This is observed user feedback, not an independently reproduced sequence. |
| Read-only CoreGraphics observation, 2026-12-10 | The exact retained disposable review process had an on-screen regular window with outer bounds 800×588 points. That is below the declared 680-point window minimum. The observer read geometry only; it did not inspect screen contents, navigate, resize, enable VoiceOver or establish the preceding sequence. |
| [CompanionRedesignTests.swift](../../../companion/Tests/CompanionAppTests/CompanionRedesignTests.swift), [ProjectListLayoutTests.swift](../../../companion/Tests/CompanionAppTests/ProjectListLayoutTests.swift) | Existing native visual tests use a dedicated host with its own initial dimensions. Snapshot resizing and view coverage do not prove that the production window retains its frame during navigation. |
| [README.md](../../../README.md), [companion reference](../../../companion/README.md), [account-setup.js](../../../src/account-setup.js) | The supported path starts with an existing compatible custom API provider. Setup preserves its original connection and uses API credentials. Subscription-authentication routing and mixed subscription/API project selection are unsupported. |

The current review uses a copied, signed app with a disposable home, synthetic provider, real-configuration/checkout access denial and outbound-network denial. Its empty catalog does not represent the user's actual projects. It is a welcome-only fixture: no disposable Keychain has been provisioned, and a home override alone does not isolate Keychain.

## Approaches and selected design

The discussion considered finishing the entire walkthrough first, changing each screen immediately, and improving one coherent task at a time. The user confirmed the last approach for this welcome/window increment. It gives a working result to evaluate while avoiding repeated speculative changes to later screens.

Within welcome, moving storage into the guide would reduce initial choices but make the alternative less discoverable and interrupt setup. The user preferred the existing placement. Making Browse quieter would preserve a preview but retain the diversion; the confirmed choice removes its welcome entry. Projects elsewhere remains available.

Use the existing SwiftUI/AppKit presentation and controller boundaries. A new framework or general window-management abstraction is unnecessary. The implementation mechanism for geometry remains the implementer's responsibility after reproduction and causal investigation.

### Welcome language and hierarchy

Preserve the app identity, purpose, connection definition and work/personal example unless minor local wording adjustments are necessary for consistency. Keep **Create a new setup** as the single prominent/default action, **Open an existing setup…** as the returning-user alternative, and the save-location section in its current relative position.

Replace the overloaded prerequisite notice with wording that communicates all of the following. Approved specification wording:

> **Before you begin**
>
> Codex must already work with a supported API service, using its API address and an API key. This app can choose between API connections, such as a personal API connection and a work API connection. It cannot use ChatGPT subscription sign-in as a connection or mix it with API connections across projects.

Place the save/start reassurance next to the primary creation action, as separate supporting text:

> Creating and saving a setup does not start the router or change Codex's connection. You choose when to do that later.

This explains the existing supported path; it must not claim that every service providing an API key is compatible. Detailed compatibility remains in the existing usage guidance. No new eligibility detector, provider selector or prerequisite-configuration wizard is introduced.

For **Save location**, use the explanation accepted during review:

> Your Project Router configuration will be saved in a private folder on this Mac. Most people can use this location. Choose another private folder if you keep separate router setups or organise configuration files elsewhere.

Add a short clarification in that section:

> The configuration stores your named connections, references to their keys, and project assignments. API keys themselves stay in macOS Keychain.

Retain **Choose a different save location…** and the existing guarded native destination-selection behavior. Do not suggest shared/cloud storage or storage inside Git or the application bundle.

Remove **Browse projects** from welcome only. Retain the resume-screen browsing route, browse-only restrictions and ready app's Projects destination. Update stale welcome-specific descriptions and manual-probe expectations to match that precise boundary.

### Main-window behavior

“Fixed dimensions” means stable during navigation, with the user still able to resize the window manually. It does not mean disabling resizing or forcing every screen back to a prescribed frame.

- Preserve the current intended initial content size of 800×820 points and window minimum of 760×680 points on a display that accommodates them. Respect macOS visible-screen limits when it does not.
- Navigation and asynchronous presentation changes within the main window must not shrink, enlarge or recenter it merely because the destination has different intrinsic content. Preserve a manually chosen valid frame for subsequent transitions and refreshes.
- Apply this invariant to entry/checking/resume, browse-only, guide and everyday destinations, including Back and window close/reopen within the same process. Native sheets and file panels retain their independent sizing.
- Top-align sparse main-window task content. In particular, the browse-only heading, Back action, search and empty-state content must occupy a coherent block near the top with consistent padding, rather than floating vertically in spare space. Retain welcome's readable column and existing horizontal presentation.
- Keep long content scrollable and all actions reachable at supported smaller sizes. Scrollability at a smaller user-chosen size is acceptable; unexpected shrinking on navigation is the defect.
- Reproduce the reported transition using the production window or an equivalent fixture that preserves its actual hosting/sizing configuration. Establish the causal path before selecting the fix. Removing the welcome Browse button alone does not resolve the geometry defect; exercise an equivalent retained browse route after removal.

## Acceptance criteria

- **AC-01 — Eligibility:** Welcome states that the app routes supported API connections, requires an existing working API-provider setup, and cannot select or mix ChatGPT subscription sign-in with API-key connections across projects. It does not imply broader compatibility or new authentication support.
- **AC-02 — Save versus use:** Supporting text beside the primary creation action explains that saving does not start the router or change Codex's connection. Create remains the prominent/default action, and existing guarded Open and custom-location actions remain available.
- **AC-03 — Storage clarity:** The welcome storage section stays in place and explains what the configuration contains, that key values remain in Keychain, and concrete reasons to choose another private folder. Destination validation and creation timing are unchanged.
- **AC-04 — Browse scope:** Welcome exposes no Browse projects entry. Resume browsing and ready Projects remain usable with their existing read-only/editing guards, preserved search/navigation state and no automatic setup or routing mutation.
- **AC-05 — Regression evidence:** Record the pre-fix production-window geometry through the reported or equivalent entry/browse/Back sequence, including both a normal and manually resized frame. Establish a regression that fails before the geometry correction. If the exact reported sequence cannot be reproduced, explicitly record that limit and establish the independently failing production-host geometry case before changing its behavior.
- **AC-06 — Stable frame:** On a display that accommodates the intended dimensions, the production window respects its initial size and minimum. Entry, guide, browse, everyday navigation, refresh and same-process reopen preserve the valid frame, including after a user resize. Tests measure the window rather than infer success from view snapshots.
- **AC-07 — Alignment and reachability:** Sparse entry/browse content is anchored near the top. Long content and required actions remain reachable by scrolling and keyboard at minimum and larger sizes. No shared-window correction clips setup, project or recovery content or changes sheet sizing.
- **AC-08 — Accessibility and appearance:** Affected welcome and sparse browse layouts remain readable in light, dark and both native increased-contrast appearances. Existing semantic colours, contrast safeguards, informational-text selection, native controls and keyboard focus/access remain intact. VoiceOver listening is not required or started.
- **AC-09 — Safety and lifecycle:** Presentation/navigation changes do not create a runnable configuration, access/create credentials, start/activate routing, confirm a response, change provider settings or weaken operation/recovery guards. Closing continues to leave the app running; guarded Quit and single-window ownership are preserved.
- **AC-10 — Delivery evidence:** Update directly affected usage documentation and record reproduction, test/native observations, visual evidence, review results and rebuilt app/source identity. Distinguish automated/controlled evidence from the user's observations and from unperformed live-provider checks. Present the local result and stop at this increment's endpoint.

## Edge cases and constraints

- Missing remembered setups, resumed drafts, runtime errors and recovery attention retain their existing precedence and messages except unavoidable layout integration. Do not reset real state to manufacture welcome.
- A display change or macOS screen constraint may clamp a frame; this does not authorize ordinary navigation to resize it. Cross-launch window-size persistence and a new display-management policy are not required.
- Empty and unavailable catalogs must not produce centered floating content or lose their explanation. The removed welcome entry is not permission to remove browsing functionality from other supported states.
- Longer copy, wrapped text and feedback must not hide the primary action permanently or make footer actions unreachable. Do not use truncation to conceal prerequisites or consequences.
- Tests use owned disposable state and controlled backends. Before any full saved/pasted-key review, provision the documented owned scratch Keychain and use its explicit paths. Preserve actual settings, credentials, Keychain items and unrelated processes.
- Retain macOS 14 compatibility and the existing installed Node 24/ad-hoc-signed build model. No third-party UI package is selected.
- Follow the separate specification and plan approvals. After both approvals, safely update main and create a conventional implementation branch in the existing checkout. No worktree unless explicitly requested; no push or merge.

## Out of scope

Subscription or mixed-authentication routing; new provider support or automatic provider setup; moving storage into the guide; removing resume/ready project browsing; redesigning later guide/project/operation/recovery screens; connection editing/deletion; changes to schemas, Keychain semantics, routing/lifecycle authority or save eligibility; packaging/notarization/runtime bundling; automatic startup or Codex restart; real-provider tests; VoiceOver listening; and automatic continuation into the next increment.

The two previously deferred Minor findings (disabled native radio choices and the stale README focus-validation sentence) remain separate follow-up items; this increment does not absorb them incidentally.

## Notes and verification boundary

The user's primary-action choice was independent. Prerequisite meaning and storage purpose required explanation; the screen is not recorded as independently understood in full. Other screens have not completed the collaborative review. No new human usability success, routed reply or real-provider success is claimed.

Implementation verification must cover actual production-window hosting, not solely the existing snapshot host. Extend the nearest meaningful native regressions and update the welcome assertions in the existing manual package probe without automatically running its opted-in AX/VoiceOver-dependent profile. The separate implementation plan will select commands and integration checks from current repository evidence; this document is not that plan.

The retained welcome fixture must eventually exit through its normal guarded flow, be reaped by its retained owner and undergo identity-checked cleanup. Its temporary paths/PIDs are session evidence, not product configuration or committed review data. Do not replace the local app bundle while a review instance is still using it without handling its lifecycle safely.

The completed [first redesign validation](../../validation/companion-first-redesign.md) remains historical evidence for its own build. Record new results separately and preserve its latest-versus-historical distinction. The [operating guide's disposable procedure](../../operating-guide.md#repeat-first-use-with-disposable-state) remains the basis for the next visual review.
