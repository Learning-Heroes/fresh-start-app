---
name: task-implementation
description: Implement a task in the Fresh Start repo end to end — read Notion + the OpenSpec change, work the tasks.md checklist in order, keep flutter analyze and flutter test clean, then archive the change and update the Notion status. Use when the user says "implement", "build", "continue the task", or names an Implementation Tasks item or an openspec change id.
metadata:
  author: fresh-start
  version: "1.0"
---

# Task implementation

Turns an agreed change into shipped code without scope drift. Assumes an
OpenSpec change already exists under `openspec/changes/<change-id>/`. If it does
not, run the `notion-task-to-openspec` skill first.

Read `.claude/rules/guidelines.md`, `code-style.md`, and `testing.md` before
writing code.

## 1. Orient (never skip)

1. Read `openspec/changes/<change-id>/proposal.md`, `design.md`,
   `specs/**/spec.md`, `tasks.md`. The proposal's **Impact** section is your
   allowed blast radius.
2. Read the Notion pages the proposal references (Notion MCP: `notion-fetch`).
   Notion outranks the code; the change outranks your instincts.
3. Set the Notion task to **In progress** (`notion-update-page`) if it isn't.
4. Get the lay of the land before editing. Query the Graphify graph
   (`.claude/skills/graphify-fresh-start/SKILL.md`) for the symbols you are about to touch
   instead of reading whole files; fall back to grep if no graph is built.
5. Re-read the exact files the tasks name — call sites move between when a
   change was proposed and when it is implemented.

## 2. Work the checklist

- Follow `tasks.md` **in order**. The sections are ordered domain → application
  → presentation → tests on purpose: types before controllers before widgets.
- One task = one coherent edit. Check the box **only** after the code exists and
  compiles.
- If a task turns out to be wrong or impossible, stop and say so. Fix
  `tasks.md`/`design.md` (and Notion if it's a product decision) before coding
  around it. Do not silently substitute a different approach.
- Additive by default: parameterize with a default that leaves existing flows
  byte-for-byte unchanged rather than restructuring them.
- Anything not in the proposal's Impact list is out of scope. Note it, don't do
  it.

## 3. Verify continuously

```bash
flutter analyze          # after each meaningful edit
flutter test             # after each section
flutter test test/logic  # fast loop
```

Both must be clean at the end. Tests ship with the code, per
`.claude/rules/testing.md`: pure logic in `test/logic/`, flows in
`test/widget/`, hand-written fakes, providers overridden for determinism.

If a change claims a guarantee ("nothing is persisted", "no network call"),
write the test that would fail if the guarantee broke.

## 4. Close out

1. All boxes in `tasks.md` checked and honest.
2. `flutter analyze` clean, `flutter test` green — paste the real output, never
   claim a pass you didn't see.
3. `git status` reviewed: only files the proposal claimed as impacted.
4. Refresh the Graphify graph so the next agent's queries are current:
   `graphify update .`.
5. Archive the change (`/opsx:archive`) and set the Notion task to **Done**.
6. Report: what shipped, what was deliberately left out, and anything that
   should become a follow-up task in Notion.

## Guardrails

- No new packages, no new top-level `lib/` folders, no l10n scaffolding, no
  secrets — see `.claude/rules/guidelines.md`.
- Never run `dart format` across the repo.
- Don't commit or push unless the user asks.
