---
name: notion-task-to-openspec
description: Turn a task from the Notion "Implementation Tasks" database into a complete OpenSpec change (proposal, design, specs, tasks) grounded in the repo. Use when the user points at a Notion task, an FSA-N id, or a Notion URL and wants it specced before any code is written.
metadata:
  author: fresh-start
  version: "1.0"
---

# Notion task → OpenSpec specs

Notion says *what* the product wants. OpenSpec says *what we agreed to build in
this repo, right now*. This skill is the bridge. Output is
`openspec/changes/<change-id>/` — no application code.

## 1. Pull the task from Notion

Via the Notion MCP server:

1. `notion-search` / `notion-fetch` the task in **Implementation Tasks** (they
   look like `FSA-7 · [Frontend] — …`). If the user gave no task, take the
   highest-priority item with Status ≠ Done, sorted Priority then Phase.
2. Capture verbatim: title, id, URL, status, priority, phase, area, acceptance
   criteria, dependencies/blockers, and any linked page.
3. Fetch every referenced page — typically the hub ("Fresh Start App"), Brand,
   Design System, Database & Model Schema, Backend, Flutter Project.
4. Set the task to **In progress**.

Never paste Notion content into the repo wholesale. Cite page URLs and restate
only the decisions this change depends on.

## 2. Ground it in the repo

Before writing a word of spec, verify each assumption against the code — use the
Graphify graph (`.claude/skills/graphify-fresh-start/SKILL.md`) to find call sites and
dependents fast, then open the files that matter:

- Do the design tokens the task names already exist in `lib/theme/app_colors.dart`?
- Which file actually renders the surface being changed, and what does it push to?
- Is there existing state / an engine to reuse (`lib/logic/`, `lib/state/`)?
- Does an existing spec in `openspec/specs/` cover this capability?
- Are the task's stated dependencies real, already satisfied, or missing?

Every claim in the spec must be checkable. Write "*Verified in repo*: `path`"
next to the ones you checked.

## 3. Generate the change

Prefer the existing tooling — `/opsx:propose` (skill `openspec-propose`) — and
use this skill's checklist to fill and review it. Change id is kebab-case and
describes the capability (`can-i-verdict-flow`), not the ticket number.

```
openspec/changes/<change-id>/
  proposal.md
  design.md
  specs/<capability>/spec.md
  tasks.md
```

**proposal.md** — mirror the shape of
`openspec/changes/can-i-verdict-flow/proposal.md`:

- `Source:` line with the Notion URL and task title on line 1.
- **Why** — the product bet, and explicitly what is *not* being validated yet.
- **What Changes** — behavior-level bullets, exact copy strings, exact token
  values, exact thresholds. End with a paragraph of explicit *nots* ("no
  Supabase write, no new dependencies, …").
- **Capabilities** — New vs Modified; say so plainly when there is no existing
  spec to modify.
- **Impact** — per area (Flutter client / Theme / Localization / Tests /
  Backend), naming real files.
- **Dependencies** — blocked-by, resolved decisions, blockers, follow-ups.
- **References** — every Notion URL used.

**design.md** — the decisions with alternatives: where a new element is sited,
whether to parameterize vs restructure, what gets injected for testability. Mark
each **CONFIRMED** or **OPEN**.

**spec.md** — requirement-level, testable statements about observable behavior.
One capability per folder.

**tasks.md** — numbered sections in dependency order (pre-flight verification →
domain → application → presentation → tests), unchecked `- [ ]` boxes, each task
small enough to finish and verify in one pass, naming the file it creates or
edits.

## 4. Resolve the gaps, then hand off

- Anything the task assumes but the repo lacks (l10n scaffolding, an engine, a
  token) becomes an explicit decision in `design.md`: satisfy it here, or defer
  it with a named follow-up. Don't leave it implicit.
- Ask the user only about decisions that change the shape of the work (product
  behavior, scope splits). Make routine judgment calls yourself and record them.
- Contradiction between Notion and the repo: Notion wins on product intent, the
  repo wins on facts. Flag it in **Impact** rather than quietly picking one.

Finish by summarising: change id, what it covers, the open decisions, and that
implementation happens next via the `task-implementation` skill.
