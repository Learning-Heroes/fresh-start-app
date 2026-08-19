---
name: graphify-fresh-start
description: Repo conventions for the Graphify knowledge graph of this Flutter project — when to build it, which queries answer which question, and how to keep it fresh. Use alongside the global `graphify` skill (which holds the full command reference) whenever you need to know where a symbol is used, how two things connect, or what a change will hit.
metadata:
  author: fresh-start
  version: "1.1"
  upstream: https://github.com/safishamsi/graphify
---

# Graphify in this repo

[Graphify](https://github.com/safishamsi/graphify) parses the project into a
local, queryable knowledge graph — tree-sitter AST plus a call-graph pass for
code, LLM-extracted concepts for docs. Everything runs on this machine:
NetworkX + tree-sitter, no vector store, no server. Apache-2.0.

For us it means: find every dependent of a provider, engine, or theme token in
one query instead of grepping and reading five screens.

**The full command reference is the upstream skill, installed at user scope:
`~/.claude/skills/graphify/SKILL.md` (plus `references/`), triggered by
`/graphify`.** This file is only the repo-specific convention layer — read both.

Installed here via `pipx install graphifyy` (CLI `graphify`, MCP entry point
`graphify-mcp`). If the command isn't found, `~/.local/bin` is missing from
PATH for that shell.

## Two levels of graph — know which one you have

| Level | How | Cost | What you get |
|---|---|---|---|
| **Structural (AST)** | `graphify extract . --code-only` | free, no key | defines / inherits / references / imports edges. `explain` and `god-nodes` work; `affected` and `path` are often dry on Dart. |
| **Semantic** | type `/graphify .` in Claude Code (the agent does the LLM pass — no API key) or `graphify extract . --mode deep --backend <b>` with a key | tokens | adds INFERRED cross-file edges — this is what makes `affected`, `path`, and named communities actually answer questions. |

Check which one you're querying: `GRAPH_REPORT.md` shows the split, e.g.
`Extraction: 100% EXTRACTED · 0% INFERRED` means structural only.

## Build & refresh

```bash
graphify extract . --code-only   # structural baseline, no API key
graphify update .                # re-extract changed code files (no LLM) — the daily driver
graphify cluster-only . --no-label   # regenerate graph.html + GRAPH_REPORT.md without LLM naming
graphify label .                 # name the communities (needs an LLM backend)
graphify watch .                 # rebuild as you edit
```

SQL support for `supabase/migrations/*.sql` comes from the extra:
`pipx install "graphifyy[sql]" --force` (already installed here — it adds ~40
nodes of schema).

Output lands in `graphify-out/` (gitignored):

| File | What it is |
|---|---|
| `graph.json` | the graph every query runs against |
| `graph.html` | interactive visualization — click, search, filter |
| `GRAPH_REPORT.md` | summary, extraction split, freshness commit, community hubs |
| `GRAPH_TREE.html` | collapsible tree view (`graphify tree`) |

## Queries that pay off here

```bash
graphify query "which screens read verdictControllerProvider"
graphify affected "AppColors"          # reverse traversal — blast radius of a token change
graphify affected "computeDayVerdict" --depth 3
graphify path "OnboardingController" "GoalEngine"
graphify explain "VerdictController"
graphify god-nodes --top 10            # the hubs to touch carefully
graphify tree                          # then open graphify-out/GRAPH_TREE.html
```

Map question → command: *where is X used* → `affected`; *how do these relate* →
`path`; *what is this* → `explain`; *anything fuzzier* → `query`; *what is
load-bearing* → `god-nodes`.

## When to use it

- **Before editing**, query for the symbol you're about to change and its
  dependents — cheaper and more complete than opening files at random. This is
  step 4 of the `task-implementation` skill.
- **While writing a proposal**, use `affected` and `path` to fill the *Impact*
  section with real call sites instead of guesses.
- **After finishing a change**, run `graphify update .` so the next session
  queries a current graph.
- Optional: `graphify hook install` adds post-commit / post-checkout hooks that
  keep the graph fresh automatically. Only if the user asks — it writes to
  `.git/hooks`.

## Limits — read before trusting an answer

- **On a structural-only graph, `affected` and `path` frequently return
  nothing.** Dart wiring is indirect (widget → provider → controller) and those
  hops are INFERRED edges, which the AST pass does not mint. A dry result is not
  evidence that nothing depends on the symbol. Verified on this repo: `affected
  "AppColors"` → *no affected nodes*, while `AppColors` is used in most widgets.
- Query by the exact node label. Class and provider names resolve
  (`OnboardingController`, `verdictControllerProvider`); bare filenames often
  don't (`affected "app_colors.dart"` → *no unique node match*).
- `query` is a BFS over the whole corpus, so a Flutter question can pull in
  `supabase/functions/analyze-meal/*` nodes. Narrow with `--context call` or
  `--budget`, and read the `src=` on each node before believing it's relevant.
- **The graph is a map, not the territory.** It tells you where to look; confirm
  the behavior in the file before asserting it.
- It is only as fresh as its build commit (`GRAPH_REPORT.md` records it). If a
  result contradicts the code: `graphify update .` and re-ask.
- Never commit `graphify-out/`, and keep secrets out of the graph — `.env` is
  gitignored, so extraction skips it.
