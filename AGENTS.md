# Project instructions

**Created:** 2026-11-30

**Updated:** 2026-12-08

## Companion UX/UI

The companion serves people with and without technical knowledge. Before
evaluating, specifying, planning, changing or reviewing its UX/UI, **read and
apply [Companion UX principles](docs/ux-principles.md)**. This also applies to
functional work that changes a user flow, including setup, everyday operation,
maintenance, errors and recovery.

- Explain concepts in familiar language; keep text as short as clarity allows.
- Give each screen one coherent task and an obvious next action. Explain
  unfamiliar choices and meaningful consequences when they become relevant.
- Keep feedback visible, useful and accurate about what has actually happened.
- Use consistent native macOS controls, polished typography, spacing and
  grouping, accessible interactions, and purposeful colour inspired by the icon.
- Judge usability through realistic tasks; automated success alone does not
  establish that people understand the app.
- VoiceOver listening checks are manual and require an explicit request and an
  available listener. Never run or require them automatically for tests, builds,
  commits, pushes or releases. Keep AX probes that require VoiceOver in a separate,
  explicitly opted-in manual profile. Unattended keyboard/accessibility regression
  checks may remain in the normal suites.

The supporting document contains the full standard, review checklist, current
observations and provisional release direction. Its proposals and roadmap items
are not implementation approvals. Follow applicable user/personal approval and
Git workflows, preserve existing approved artifacts and safeguards, and stop at
the approved increment's endpoint.

## Guidance scope

These instructions apply to work in this repository. They do not automatically
reach unrelated chats or other projects. Explicitly ask already-open chats to
read this file and the supporting document when adopting this guidance.
