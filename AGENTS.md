# Fresh Start — agent context

Entry point for every coding agent in this repo (Claude Code, Cursor, or a human
reading over one's shoulder). It is deliberately short: the detail lives in
`.claude/rules/` and `.claude/skills/`, linked below.

`CLAUDE.md` is a symlink to this file, so Claude Code and Cursor read the same
instructions — edit **AGENTS.md** only.

## Sources of truth

**Notion is the source of truth for the product.** Always read the relevant page
via the Notion MCP server before making decisions. Do not cache or duplicate that
content into the repo — read it live, it moves.

**Hub → [Fresh Start App](https://www.notion.so/Fresh-Start-App-34ebd3bd193b80138e59c07f25282485)**
(`34ebd3bd193b80138e59c07f25282485`). Everything below hangs off it; if a link
here has gone stale, re-read the hub and trust it over this table.

| What you need | Notion page |
|---|---|
| Vision, current state, **locked decisions** (stack, audience, Bites economics, brand palette) | [Fresh Start App](https://app.notion.com/p/34ebd3bd193b80138e59c07f25282485) — the hub itself |
| Task list & status | [Implementation tasks](https://app.notion.com/p/c9e594e3cb824c5a964e53f26c7f89b0) (database) |
| Flutter stack & conventions | [Flutter Project](https://app.notion.com/p/4c8cb1f22ea9408088cea5d2754f1286) |
| Brand & voice | [Brand](https://app.notion.com/p/b87aea70daa14d11a9ae3ea029e284cc) · [Brand Book](https://app.notion.com/p/c4b36996b9e14f86a75107a8fc7070ab) (logo placement rules) |
| Design tokens & components | [Design System](https://app.notion.com/p/aa4a43e9c008464c9bc8ca0c23b817d9) |
| Supabase schema & RLS | [Database Schema](https://app.notion.com/p/350bd3bd193b807e922ef6c78f8cfa0b) |
| Edge Functions, IAP, Bites economics | [Backend](https://app.notion.com/p/7fbd268a7f4c4f2ca6f08135d5396e05) |
| Where the project actually stands | [Project state audit — 2026-05-10](https://app.notion.com/p/35cbd3bd193b81fc98a7c056490124f7) |
| How this workspace expects agents to behave | [How this workspace works](https://app.notion.com/p/36bbd3bd193b81768eb8d0810a39ba76) · [How to create an Engineering Task](https://app.notion.com/p/36bbd3bd193b81e889dbf9406781040d) |
| Deeper technical docs | [Technical Documentation](https://app.notion.com/p/52179f24340645359a9c5eee43d3fd9a) (database) |

Locked decisions worth knowing before you read any task: Flutter + Material 3 +
Riverpod 3 · Supabase · OpenAI `gpt-4o-mini` for photo analysis · RevenueCat →
Apple IAP · **iOS first** · **Spanish + English day 1** · manual activity
tracking in v1, HealthKit in v2.

`openspec/` is the source of truth for the scope of an in-flight change. The
code is implementation only. Precedence: **Notion → OpenSpec → code.** If a
decision changes, update Notion first — never the code first.

## Rules — read before writing code

| Rule | What it covers |
|---|---|
| [`.claude/rules/guidelines.md`](.claude/rules/guidelines.md) | How work flows here: sources of truth, non-negotiables, repo map, commands, definition of done |
| [`.claude/rules/code-style.md`](.claude/rules/code-style.md) | Dart/Flutter conventions: layering, Riverpod 3 patterns, theme tokens, naming, comments, lints, and why not to run `dart format` |
| [`.claude/rules/testing.md`](.claude/rules/testing.md) | `test/logic` vs `test/widget`, `ProviderContainer` + overrides, hand-written fakes, determinism, coverage expectations |

@.claude/rules/guidelines.md
@.claude/rules/code-style.md
@.claude/rules/testing.md

## Skills

| Skill | Use it when |
|---|---|
| [`notion-task-to-openspec`](.claude/skills/notion-task-to-openspec/SKILL.md) | A Notion task needs to become an OpenSpec change (proposal, design, specs, tasks) before any code is written |
| [`task-implementation`](.claude/skills/task-implementation/SKILL.md) | An agreed change needs to be implemented end to end, tests included, then archived and marked Done |
| [`graphify-fresh-start`](.claude/skills/graphify-fresh-start/SKILL.md) | You need to know where something is used, how two things connect, or what a change will hit — query the graph instead of reading files at random. Pairs with the global upstream `graphify` skill (`/graphify`), which holds the full command reference |
| `openspec-propose` / `openspec-apply-change` / `openspec-archive-change` / `openspec-explore` | The underlying OpenSpec tooling (`/opsx:*` commands) these skills build on |

## Workflow

1. Read the relevant Notion page(s) above.
2. Pick the next task from "Implementation Tasks" (Status ≠ Done, sorted by
   Priority then Phase). Set it to **In progress** in Notion.
3. Spec it: run the `notion-task-to-openspec` skill → a change under
   `openspec/changes/<change-id>/`.
4. Build it: run the `task-implementation` skill, working `tasks.md` in order.
   Use `graphify` to find call sites and dependents before editing.
5. `flutter analyze` clean, `flutter test` green.
6. Archive the change (`/opsx:archive`) and set the Notion task to **Done**.
7. If a decision changes (stack, tokens, schema), update the Notion page first.

## Knowledge graph

[Graphify](https://github.com/safishamsi/graphify) builds a local, queryable
graph of this codebase so agents can answer structural questions without reading
whole files. Installed and built — `graphify-out/graph.json` currently holds
**1040 nodes / 1577 edges / 69 communities** across Dart, the `analyze-meal`
Edge Function (TS), Swift, and `supabase/migrations/*.sql`.

```bash
graphify update .                 # refresh after code changes — no LLM, no cost
graphify god-nodes --top 10       # the architectural hubs (onboardingProvider, profiles, bitesProvider …)
graphify explain "OnboardingController"
graphify query "which screens read verdictControllerProvider"
open graphify-out/graph.html      # the interactive visualization
```

Setup on a new machine: `pipx install "graphifyy[sql]"` then `graphify install`
(the PyPI package is `graphifyy`, the CLI is `graphify`; the `[sql]` extra is
what indexes the Supabase migrations). The MCP server is declared in
[`.mcp.json`](.mcp.json) and `.cursor/mcp.json`.

The current graph is **structural only** (`--code-only`: 100% EXTRACTED, 0%
INFERRED), which means `god-nodes` and `explain` are useful but `affected` and
`path` are frequently dry on Dart's provider indirection. To get the semantic
layer, type `/graphify .` in Claude Code — the agent runs the LLM pass itself, no
API key needed. Read the limits in
[`.claude/skills/graphify-fresh-start/SKILL.md`](.claude/skills/graphify-fresh-start/SKILL.md)
before trusting any query result. `graphify-out/` is gitignored.

## How the files are wired

One copy of every document, shared by both tools via symlinks:

```
AGENTS.md                        # this file — the real one
CLAUDE.md            -> AGENTS.md
.claude/rules/                   # real files: guidelines, code-style, testing
.claude/skills/<name>/SKILL.md   # real files
.cursor/rules        -> ../.claude/rules
.cursor/skills/<name> -> ../../.claude/skills/<name>
```

Edit the file under `.claude/` (or this one). Never edit through the `.cursor`
path expecting a separate copy — there isn't one, and never replace a symlink
with a copy. Tool-specific config stays unshared: `.claude/settings.local.json`,
`.cursor/mcp.json`, `.mcp.json`, and the two `commands/` folders, whose file
names differ per tool.

Cursor auto-attaches `.cursor/rules/*.mdc`; ours are plain `.md` referenced from
this file, which Cursor reads natively. Claude Code loads them through the `@`
imports above.
