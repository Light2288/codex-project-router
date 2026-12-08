# Companion UX guidance — specification

**Slug:** `companion-ux-guidance`

**Type:** chore

**Status:** APPROVED

**Created:** 2026-11-30

**Updated:** 2026-11-30

**Implementation evidence:** COMPLETE. Repository guidance is in `AGENTS.md` and `docs/ux-principles.md`. Approved artifacts were committed as `019a30f`; the two deliverables as `e4ebe27`. Manual content/discovery review, all ten local file/fragment references, five official Apple source destinations, staged/working/full-increment whitespace and the four-file scope check passed. Final specification review PASS followed by quality review PASS, findings NONE, on reviewed HEAD `e4ebe276978438104445234c3946feb2667cf35a`. Exact review identities and limits are retained in the plan. No app build, application suite, live key/routing or new-chat comprehension claim is made by this documentation increment.

**Provenance:** The user's screen-by-screen companion walkthrough and the UX principles agreed in this chat on 2026-11-30, including the later terminology, welcome-action and colour refinements. The assistant proposed a documentation-only scope: root project instructions, one supporting document, and a record of the remaining release direction. The user's “the scope is ok” confirmed that scope and design and authorized the DRAFT only. After this saved DRAFT was separately presented, the user's following “approved” explicitly approved this specification and authorized implementation planning only. Earlier guided-setup approvals remain limited to their existing artifacts.

**Artifact resolution:** At creation, exact-slug lookup found no new or legacy specification or implementation plan. This is the canonical new specification. After separate specification approval, lookup resolved this specification as NEW_ONLY and the plan as MISSING; the new canonical plan is `docs/superpowers/plans/2026-11-30-companion-ux-guidance.md`, with the same slug and an explicit reference to this specification.

## 1. Problem and current behavior

The companion's core setup and routing capabilities exist, but the user's walkthrough shows that people can still struggle to understand its language, choices and navigation. The welcome screen presents four actions together and describes internal concepts before explaining the user's purpose. The proposed replacement phrase “AI account” also failed because it assumes a shared meaning that users may not have.

The agreed UX standard and review observations currently live in conversation history. There is no repository-root `AGENTS.md` or `docs/ux-principles.md`. Future chats therefore lack a concise, durable project source for these expectations. Existing increment specifications describe their own approved boundaries and must not be rewritten to introduce a new project-wide mandate.

Relevant existing evidence includes `companion/Sources/CodexProjectRouter/ControlsView.swift` (welcome wording and actions), `companion/Sources/CodexProjectRouter/SetupNavigation.swift` (entry presentation), `companion/README.md` and `docs/operating-guide.md` (supported behavior and limits), and `docs/superpowers/specs/2026-11-25-companion-guided-account-setup.md` with its validation record (completed increment and deferred capabilities).

## 2. Delivery boundary and desired outcome

**Wider direction:** Make the companion understandable, useful and polished for technical and nontechnical users, then resolve essential maintenance needs, validate the complete user journey, and prepare distribution.

**Selected increment:** Add concise repository-level UX instructions and one supporting document containing the full principles, Apple references, a practical review checklist, current observations, and the provisional remaining release direction.

**Demonstrable outcome:** A future chat working in this repository can find the UX requirements, identify which companion improvements are observations rather than approved work, and resume a paced review without reconstructing this conversation.

**Uncertainty resolved:** Whether the agreed standard and current review context are explicit and discoverable outside this chat. No material design decision remains unresolved for this documentation increment. It does not establish user comprehension or choose a final screen design.

**Boundary rationale:** The instruction entry point and supporting document together provide durable guidance. They are independently reviewable without changing the app or prematurely designing later increments.

**Execution endpoint:** After separate specification and plan approvals, create the two guidance files, verify their content and links, complete the required review, commit locally on the approved implementation branch, report the result and limits, and stop before app changes, further specification work, push or merge.

## 3. Selected approach and deliverables

Use a short root `AGENTS.md` plus `docs/ux-principles.md`. Chat-only guidance is insufficient for future sessions; placing the entire review history in root instructions would make routine guidance unnecessarily long. The user confirmed the two-file approach.

### Root `AGENTS.md`

- State that companion work serves people with and without technical knowledge.
- Require reading `docs/ux-principles.md` before evaluating, specifying, changing or reviewing companion UX/UI, including functional work that affects user flows.
- Summarize the core expectations: clear concepts and language; coherent tasks; an obvious next action; visible, useful feedback; accessible native macOS presentation; deliberate colour; and review through realistic use.
- Preserve applicable personal instructions, separate approval stages, existing approved artifacts and delivery boundaries. UX guidance does not authorize implementation or bypass safeguards.
- Explain the repository scope of this guidance. Existing chats should be explicitly asked to read newly added guidance; the document must not promise automatic propagation into unrelated chats or other projects.

### Supporting `docs/ux-principles.md`

Include the requirements in sections 4–6 below. Link from it to relevant existing project evidence and Apple's Human Interface Guidelines for writing, onboarding, colour, accessibility and macOS design. Keep the document readable and actionable; do not duplicate technical operating procedures or personal workflow instructions.

## 4. Required UX principles

1. **Design for nontechnical use.** Ordinary tasks should not require understanding the router's internals, file formats or implementation details.
2. **Prefer clarity before brevity.** Use familiar, concrete language and keep it as short as clarity allows. Introduce unavoidable technical concepts when needed and use terms consistently. A simpler-sounding label is insufficient if its meaning remains unfamiliar.
3. **Explain concepts through accurate examples.** Do not assume “account” means the same thing to the user and the implementation. Distinguish saved service/key details from provider signup or ChatGPT subscription sign-in where relevant. This increment records the vocabulary problem without choosing a final replacement term.
4. **Give each screen one coherent task.** Group related actions and information. Avoid unrelated choices and unnecessary steps that separate closely related fields.
5. **Make the next action obvious.** Emphasize the ordinary next step and explain alternatives by the user's situation. The app should handle routine technical decisions using appropriate defaults where possible.
6. **Reveal complexity when relevant.** Keep less common options available without requiring everyone to encounter them. Required work must not be hidden under “Advanced.”
7. **Explain meaningful purposes and consequences.** Users should understand unfamiliar choices and actions that save, change Codex's connection, start or stop routing, or remove something. Avoid redundant explanatory text on every obvious navigation control.
8. **Keep users oriented.** Make the current task, progress and next outcome understandable. Provide appropriate Back, Cancel, continuation and exit behavior. During an interactive walkthrough, remain on the current screen until the user asks to advance.
9. **Make feedback visible and actionable.** Show errors near the relevant field or action where practical; state what happened and what to do next. Distinguish saved choices, verified access, running state and a successful response.
10. **Use a polished, consistent native Mac presentation.** Follow Apple's applicable macOS guidance for typography, spacing, grouping, proportions, emphasis and control behavior. Work with the existing SwiftUI/AppKit tools; no third-party UI library is selected for this phase.
11. **Use colour purposefully.** A restrained palette inspired by the existing navy/cyan icon may support identity, emphasis and orientation. Preserve readable contrast, light/dark appearances and applicable system accent preferences. Pair status colour with text or symbols. The icon's exact bright cyan is not automatically suitable for small text or controls on white. No fixed palette or exact colour values are approved here.
12. **Preserve accessibility.** Include keyboard use, visible focus, legibility, resizing, selectable informational text and compatibility with assistive technologies in evaluation. Minimal appearance must not remove necessary context or controls.
13. **Validate realistic use.** Evaluate whether people can understand the purpose, choose an action, predict its consequence, complete the task and recover without assistance. Automated test success alone does not demonstrate usability. Apply the standard to setup, everyday operation, maintenance, errors and recovery.

## 5. Review checklist and current observations

Provide a compact checklist covering: screen purpose; unfamiliar concepts; obvious next action; understandable alternatives; necessary fields/defaults; related actions only; meaningful consequences; location/progress/navigation; visible errors and recovery; accessibility; visual consistency and colour; and the observed result of a realistic task.

Record the following as known observations or proposals, with no implementation approval implied:

- **Welcome wording:** Both the current description and the later “AI account” rephrasing were confusing. Explain user purpose before internal concepts; final copy remains undecided.
- **Welcome actions:** Create, open existing setup, choose save location and browse projects currently appear together. The ordinary starting action needs emphasis. Opening a saved setup needs a situation-based explanation; storage choices should appear when relevant; browsing remains optional exploration. Final placement/navigation requires its own design and must preserve necessary access.
- **Startup presentation:** The default welcome presentation can appear before saved-state inspection completes. A missing remembered configuration leads to attention/home presentation. Record the diagnosed behavior and proposed clearer loading/attention experience as pending work, not a completed fix.
- **Visual presentation:** Improve typography, grouping, spacing, proportions, emphasis and consistent native controls; explore restrained icon-inspired colour. Exact styling remains undecided.
- **Review coverage:** The current walkthrough has returned to welcome. The rest of the user journey still needs review; absence of a recorded issue is not evidence that a screen is satisfactory.

Distinguish user-observed issues, repository-verified behavior, proposed remedies and work that remains untested. Link to supporting source or existing evidence where available. Never copy operational keys, private endpoints, Keychain references or user configuration into these documents.

## 6. Remaining release direction

Record only the following provisional direction, without detailed later specifications or implementation tasks:

1. Review and improve the complete companion UX, including the startup issue, using the agreed standard and focused delivery increments.
2. Decide and deliver essential connection maintenance before release. Editing/removing saved connections and maintaining selected keys remain functional gaps to scope; do not claim these are already implemented or approve a particular solution here.
3. Complete the end-to-end human walkthrough: setup, project assignment, actual routing, later changes, safe shutdown/recovery and return use. The completed guided-setup increment ends at ready to start. A synthetic visual preview does not prove live credentials or successful routing; follow the existing isolated test procedure and its Keychain boundaries when planning tests.
4. Scope packaging and installation for intended users. The current app requires an installed Node 24 runtime and is locally ad-hoc signed, without notarized distribution. Record these as packaging decisions, without committing here to a particular installer, bundled runtime or signing solution.

Keep ChatGPT subscription-only routing outside the currently agreed release direction. Do not silently add automatic startup, automatic Codex restart, broader provider support, other platforms or other deferred features. A discovered functional problem may require a separately approved fix; it must not be concealed by a cosmetic change or treated as already authorized by this roadmap.

## 7. Acceptance criteria

| ID | Verifiable requirement |
| --- | --- |
| **AC-01** | Root `AGENTS.md` exists, contains concise companion UX guidance, and explicitly requires reading the supporting document for relevant evaluation/design/change/review work. Its relative link resolves. |
| **AC-02** | `docs/ux-principles.md` contains all principles in section 4, including clarity before brevity, concept definitions, coherent tasks, native macOS guidance, accessibility and purposeful icon-inspired colour. It does not require a third-party UI library or prescribe an unapproved palette. |
| **AC-03** | The supporting document provides the practical review checklist and all current observations in section 5. It marks suggested remedies as pending and does not present proposed welcome wording or layout as approved final design. |
| **AC-04** | The remaining-release section preserves section 6's direction, identifies connection-maintenance gaps and current installation prerequisites, and keeps later scope provisional. It makes no claim that all functionality or live user validation is complete. |
| **AC-05** | The documents reference Apple's relevant official guidance and appropriate existing repository evidence. Relative local links resolve; online references identify the intended official topics. |
| **AC-06** | Guidance preserves inherited approval/Git rules and existing approved artifacts; it makes no promise of automatic cross-chat propagation outside the repository. No personal managed block is copied or changed. |
| **AC-07** | The implementation changes only the two deliverables and lifecycle/evidence updates to this increment's specification/approved plan. It changes no app behavior, dependencies, artwork, runtime/user settings, older approved artifacts or unrelated documentation. |
| **AC-08** | Content and link checks, whitespace verification and the required scoped review complete. The result is committed locally after the approved branch workflow; push, merge, app redesign and later increments have not begun. Verification claims describe checks actually run. |

## 8. Edge cases and constraints

- If either proposed deliverable appears before implementation, inspect and preserve its applicable content rather than overwriting it. Resolve any material scope or instruction conflict before proceeding.
- New guidance does not retroactively invalidate the completed guided-setup specification, plan or verification record. Future changes use the normal separate approval stages.
- If review finds a bug or additional usability issue, record it without implementing it in this increment. Do not expand a documentation change into a screen redesign.
- Keep this specification and its later plan uncommitted until the approved implementation branch exists. Preserve the current `feat/companion-guided-account-setup` checkout and its commits under the user's safe Git workflow; no worktree, push or merge is authorized.
- Verification is proportional to documentation-only changes. Native builds, Keychain operations, real-provider requests and the full application suites are not necessary to establish these document requirements.

## 9. Out of scope and approval handoff

No application copy/layout changes, startup fix, functional connection-management implementation, test-fixture changes, packaging work, dependency installation, user-setting reset or broader release implementation belongs to this increment.

**Current stage:** Stage 4 complete — the documentation increment is delivered, verified and reviewed on `docs/companion-ux-guidance`, stacked on preserved guided-setup predecessor `d5d54841f4bc400d93414d8a2bad3dba2960cea3`. Separate specification and plan approvals remain recorded. Requirements are unchanged; lifecycle/evidence closeout is committed locally. No app changes, later increment, push or feature merge were performed.
