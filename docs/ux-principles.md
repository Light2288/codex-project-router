# Companion UX principles and review guidance

**Created:** 2026-11-30

**Updated:** 2026-11-30

The companion should help people complete ordinary tasks without needing to
understand how the router works. This standard applies to setup, everyday use,
connection maintenance, errors and recovery, for technical and nontechnical users.

Use it when evaluating, specifying, planning, implementing or reviewing a change.
It supplements applicable user/personal instructions and preserves existing
approval stages, delivery boundaries and safeguards. Agreed principles guide
design; observations and proposed remedies below do not authorize app changes.

## UX principles

1. **Design for nontechnical use.** Ordinary tasks should not require knowledge
   of internal routing, configuration files or implementation details.
2. **Prefer clarity before brevity.** Use familiar, concrete words. Keep text as
   short as clarity allows. Introduce necessary technical terms when needed and
   use them consistently. A simpler-sounding label can still hide an unfamiliar
   concept.
3. **Explain concepts with accurate examples.** Check what a term means to the
   user. For example, a saved service/key combination, a provider login and a
   ChatGPT subscription are different things. Explain that distinction when it
   matters; do not assume “account” or “AI account” communicates it. Final UI
   vocabulary remains a design decision.
4. **Give each screen one coherent task.** Keep related actions and information
   together. Move unrelated choices elsewhere. Avoid unnecessary steps that
   separate closely related fields.
5. **Make the next action obvious.** Give the usual next step clear emphasis.
   Explain alternatives through situations users recognise. Let the app handle
   routine technical choices with appropriate defaults where possible.
6. **Reveal complexity when relevant.** Keep uncommon options available without
   requiring everyone to encounter them. Required work must never be hidden
   under “Advanced.”
7. **Explain meaningful purposes and consequences.** Help users understand
   unfamiliar choices and actions that save, change Codex's connection, start or
   stop routing, or remove something. Obvious navigation controls do not always
   need additional descriptions.
8. **Keep users oriented.** Make the current task, progress and next outcome
   understandable. Provide appropriate Back, Cancel, continuation and exit
   behavior. During an interactive walkthrough, stay on the current screen until
   the user asks to advance.
9. **Make feedback visible and actionable.** Put errors near the relevant field
   or action where practical. Explain what happened and what to do next.
   Distinguish saved choices, verified access, running state and a successful
   response.
10. **Use a polished native Mac presentation.** Follow Apple's applicable macOS
    guidance for typography, spacing, grouping, window proportions, emphasis and
    consistent controls. Use the existing SwiftUI/AppKit tools; no third-party UI
    library is selected for this phase. Apply guidance within supported macOS
    versions rather than assuming every new platform feature is required.
11. **Use colour purposefully.** A restrained palette inspired by the navy/cyan
    icon can support identity, orientation and emphasis. Maintain readable
    contrast in light, dark and increased-contrast appearances, and respect
    applicable system accent preferences. Pair status colour with text or
    symbols. The icon's bright cyan is not automatically suitable for small text
    or controls on white. No fixed palette or exact colour values are approved.
12. **Preserve accessibility.** Evaluate keyboard use, visible focus, legibility,
    resizing, selectable informational text and assistive-technology access.
    Minimal appearance must not remove necessary context or controls.
13. **Validate realistic use.** Check whether people understand a task, choose an
    action, predict its result, complete it and recover without assistance.
    Passing automated tests alone does not establish usability. Visual polish
    should support clear structure and understandable choices.

## Review checklist

For each screen or task, check:

- Can the user explain what it helps them accomplish?
- Are unfamiliar concepts introduced when needed, with useful examples?
- Is the usual next action obvious? Can users tell when to use alternatives?
- Are fields necessary, clearly labelled and supported by appropriate defaults?
- Do the actions belong to the same task, without unnecessary steps?
- Can users predict meaningful consequences before acting?
- Can they tell where they are and how to go back, cancel, pause or finish?
- Are progress, success and errors visible? Is the next recovery action clear?
- Are typography, spacing, grouping, proportions and controls consistent?
- Does colour guide attention consistently while preserving contrast and meaning?
- Can users operate the screen with a keyboard and assistive technology, resize
  it, read its content and select informational text?
- Can they complete a realistic task without coaching?

Record what was observed, what only automated checks establish, and what remains
unchecked. Keep the user's pace during walkthroughs. Do not record a screen as
satisfactory merely because no issue has been reported. Keep actual credentials,
private endpoints, Keychain references and user configuration out of review notes.

## Current observations

This is the review checkpoint from 2026-11-30. All remedies below are pending
their own scope/design and specification/plan approvals. No final replacement
wording, layout or styling is selected by this document.

### UX-01 — Welcome language assumes unfamiliar concepts

**User observation:** The current description was unclear. The proposed phrase
“Choose which AI account your Codex projects use” was also unclear because
“AI account” had not been explained.

**Repository evidence:** The [welcome view](../companion/Sources/CodexProjectRouter/ControlsView.swift)
introduces accounts, keys, saving, Start and routing On together. The
[companion reference](../companion/README.md#native-account-setup) explains that
setup records named service addresses and key references; it does not create a
provider account or make subscription sign-in an API connection.

**Candidate direction:** Explain the user's purpose through a concrete example
before introducing internal concepts. Define necessary terms at the relevant
step. Final vocabulary and welcome copy remain undecided.

### UX-02 — Four welcome actions compete for attention

**User observation and repository evidence:** The same welcome view offers
**Create a new setup**, **Choose a different save location…**, **Open an existing
setup…** and **Browse projects**. The user could not tell which action to choose
or when each applied.

**Candidate direction:** Emphasize the ordinary starting action; explain opening
a saved setup through the user's situation; offer storage choices when relevant;
keep browsing available as optional exploration. Final placement and navigation
need their own design and must preserve necessary access.

### UX-03 — Startup briefly shows the wrong context

**User observation:** Guided setup appeared briefly before the normal home page.

**Repository-verified diagnosis:** [Setup navigation](../companion/Sources/CodexProjectRouter/SetupNavigation.swift)
starts with welcome before saved-state inspection completes. A remembered
selection whose file is missing leads to attention presentation; the welcome
view's parent displays that state through the everyday/home view. This switch
does not mean the old configuration was restored.

**Candidate direction:** Show a clear checking state before choosing the right
destination, and explain a missing remembered setup. This fix remains pending.

### UX-04 — Presentation needs a consistent visual direction

**User assessment:** The interface feels too bare, and equal emphasis makes it
difficult to identify what matters.

**Agreed direction, details undecided:** Improve native typography, spacing,
grouping, proportions, emphasis and consistent controls. Explore restrained
colour inspired by the [existing icon](../assets/branding/codex-project-router.png).
Do not select a third-party UI library for this phase. Exact styling and palette
remain subject to design and accessibility evaluation.

### UX-05 — The current walkthrough is incomplete

**Review status:** The current fresh walkthrough returned to welcome; the rest of
this journey still needs review. Earlier walkthroughs and automated/native
validation provide evidence for their own scope, not proof that every current
screen is understandable.

**Next review context:** Continue one screen at a time when the user asks. Follow
the [isolated repeat procedure](operating-guide.md#repeat-first-use-with-disposable-state)
when preparing a clean test. Its visual welcome fixture cannot automatically
complete original-key selection or prove real routing. An isolated home does not
isolate macOS Keychain; use the documented owned disposable fixture for complete
synthetic key-path testing.

## Remaining release direction

These are provisional areas for later scope decisions, not approved detailed
plans. A functional defect discovered during UX review may need its own approved
fix; changing its appearance does not resolve the underlying problem.

1. **Review and improve the complete UX.** Apply this standard to the whole
   companion, including startup, using focused, independently demonstrable
   increments selected after review.
2. **Scope essential connection maintenance.** Editing/removing saved connections
   and maintaining selected keys remain gaps to assess before release. The
   [current companion behavior](../companion/README.md#native-account-setup)
   provides addition/import and default selection; editing/deletion remains
   deferred. No maintenance solution is approved here.
3. **Complete the end-to-end human walkthrough.** Cover setup, project assignment,
   actual routing, later changes, safe shutdown/recovery and return use. The
   [completed guided-setup increment](superpowers/specs/2026-11-25-companion-guided-account-setup.md)
   ends at ready to start. Its [validation record](validation/companion-guided-account-setup.md)
   separates synthetic/native evidence from the later live user walkthrough.
   A successful visual preview does not prove real key access or a routed reply.
4. **Scope packaging and installation.** The app currently requires an installed
   Node 24 runtime and uses local ad-hoc signing, without notarized distribution.
   The [build/install description](../README.md#build-and-run) records these
   prerequisites. Decide the intended installation experience later; this guide
   does not choose an installer, bundled runtime or signing solution.

ChatGPT subscription-only routing remains outside the current release direction.
Do not silently add automatic startup, automatic Codex restart, broader provider
support, other platforms or other deferred features. Existing approved
specifications and their boundaries remain valid; this guide does not
retroactively rewrite their requirements or acceptance results.

## References

Consult the relevant Apple Human Interface Guidelines when making design choices:

- [Writing](https://developer.apple.com/design/human-interface-guidelines/writing):
  familiar vocabulary, clear language and consistent terminology.
- [Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding):
  focused learning and help near the relevant interaction.
- [Color](https://developer.apple.com/design/human-interface-guidelines/color):
  consistent meaning, appropriate emphasis, contrast and appearance adaptation.
- [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility):
  perceivable, adaptable interfaces and multiple ways to interact.
- [Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos):
  familiar Mac interactions and platform conventions.

These references guide evaluation; linking them does not establish that the
current companion has passed a usability or accessibility review.
