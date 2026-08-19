# Working guidelines — Fresh Start

Rules for any agent (Claude Code, Cursor, or a human) making changes in this
repo. Read this first; `code-style.md` and `testing.md` cover the mechanics.

## What this project is

`fresh_start` is an iOS-first Flutter app (nutrition / calorie logging with a
Bites economy). Stack, as locked in Notion and visible in `pubspec.yaml`:

- Flutter + Material 3, `flex_color_scheme`, `google_fonts`, `lottie`, `fl_chart`
- Riverpod 3 (`flutter_riverpod`) for state, `go_router` for routing
- Supabase (`supabase_flutter`) for auth / data, Edge Functions for AI calls
- `flutter_dotenv` for config (`.env` is **not** committed)

## The three sources of truth

| Source | Owns |
|---|---|
| **Notion** (via the Notion MCP server) | Product, brand, design tokens, DB schema, backend contracts, the task list |
| **`openspec/`** | The agreed scope of each in-flight change (proposal, design, specs, tasks) |
| **The code** | Implementation only |

Precedence: Notion → OpenSpec → code. If a decision changes, update Notion
first, then the OpenSpec change, then the code — never the other way round.

Never copy Notion pages into the repo. Read them live each session; they move.
Root of the workspace:
[**Fresh Start App**](https://www.notion.so/Fresh-Start-App-34ebd3bd193b80138e59c07f25282485)
(`34ebd3bd193b80138e59c07f25282485`) — vision, current state, locked decisions,
and links to Brand, Design System, Database Schema, Backend, and the
Implementation tasks database. The per-page map lives in
[`AGENTS.md`](../../AGENTS.md).

## Non-negotiables

- **No new dependencies** without an explicit decision recorded in Notion and
  in the change's `proposal.md`.
- **No secrets in the repo.** `.env` is gitignored; `.env.example` documents the
  keys. Never print or commit key values.
- **Don't restructure working flows** to make a new feature fit. Parameterize
  with a default that leaves the existing path byte-for-byte unchanged (see how
  `photo_meal_screen.dart` got its optional post-capture destination).
- **No l10n scaffolding yet.** Notion locks *Spanish + English day 1*, but the
  repo has no `flutter_localizations` / `intl` / `.arb` wiring, so strings ship
  as inline English until a change explicitly adds it. Say so in the change's
  *Impact* section rather than quietly shipping English — this gap is knowingly
  open (see the `can-i-verdict-flow` proposal).
- **iOS-first.** Android config exists but is not a target; don't add
  Android-only code paths.
- **Don't run `dart format` across the repo** — most files are hand-formatted
  and it would produce a huge unrelated diff. See `code-style.md`.

## Standard loop for a piece of work

1. Read the relevant Notion pages, and the task in the **Implementation Tasks**
   database. Set it to *In progress*.
2. Turn the task into an OpenSpec change → skill
   [`notion-task-to-openspec`](../skills/notion-task-to-openspec/SKILL.md).
3. Implement it task-by-task → skill
   [`task-implementation`](../skills/task-implementation/SKILL.md).
4. `flutter analyze` and `flutter test` clean, then archive the change
   (`/opsx:archive`) and set the Notion task to *Done*.

## Repo map

```
lib/
  features/<feature>/        # feature-first: domain / application / presentation / data
  logic/                     # pure Dart engines (verdict, goals) — no Flutter, no I/O
  models/                    # shared data models
  state/                     # cross-feature Riverpod controllers (onboarding draft, app state)
  screens/                   # older screen-per-file surfaces (Today, Diary, Log, Onboarding)
  widgets/                   # shared widgets (OnboardingScaffold, EmptyState, charts)
  theme/                     # AppColors, AppSpacing, AppTextStyles, AppTheme
  mock/                      # mock data used while surfaces are unwired
openspec/                    # specs + in-flight and archived changes
supabase/                    # SQL migrations, seeds, Edge Functions
test/logic/ test/widget/     # unit and widget tests
```

New code goes in `lib/features/<feature>/`. Don't add new top-level folders
under `lib/` without a decision.

## Commands

```bash
flutter pub get
flutter analyze                  # must be clean
flutter test                     # must be green
flutter test --coverage
flutter run -d <device-id>       # flutter devices to list
open -a Simulator                # iOS simulator
```

## Definition of done

- The change's `tasks.md` boxes are checked and honest.
- `flutter analyze` clean, `flutter test` green, new behavior covered by tests.
- Only files the change's `proposal.md` claimed as impacted were touched.
- The OpenSpec change is archived and the Notion task is *Done*.
