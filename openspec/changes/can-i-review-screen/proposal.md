Source: https://www.notion.so/Frontend-Rework-Can-I-verdict-into-a-Confirm-View-clone-with-result-card-and-Save-Discard-CTAs-ad7b26ab9f9c41a7983bff70d3de8262 (FSA-8 · `[Frontend] — Rework "Can I?" verdict into a Confirm-View clone with result card and Save/Discard CTAs`)

## Why

The full-screen green/red verdict shipped by FSA-7 is too thin: it answers yes/no
without showing *what* was detected or *why*, so a tester learns nothing from it
and cannot act on it. This change turns the verdict step into a review surface
that reuses the mental model of the existing Meal Confirm screen — an editable
item list with kcal/macros and totals — and demotes the verdict from a
full-screen colour wash to an inline card. It stays a mock: the point is to test
whether the review-then-decide shape feels better than the binary flash before
any `analyze-meal` work is committed.

## What Changes

- **BREAKING (in-app):** `lib/features/can_i/presentation/verdict_screen.dart`
  and its `showVerdict` helper are **deleted**. No route renders the solid
  `#2A8665` / `#E5484D` screen any more; there is no flag or fallback route.
- Both `Can I?` entry paths (image mock and manual entry) now push a new
  full-screen `CanIReviewScreen` with a top-left close affordance.
- `CanIReviewScreen` renders, in this order: app bar with title + close · item
  list (same rows as Meal Confirm: emoji, name, `P · C · F`, kcal) · `Add item`
  row · **new** verdict result card · macro summary block · `Save` / `Discard`
  CTA row. Items can be edited and removed; the macro summary recomputes
  immediately on any add/edit/remove.
- The verdict result card sits between the add-item row and the macro summary,
  full width minus the screen's horizontal padding, design-system radius, a
  **neutral grey surface background that does not change with the verdict**, and
  a **1.5 px outline** coloured `AppColors.success` (`#2A8665`) for `yes` or
  `AppColors.danger` (`#E5484D`) for `no`.
- Card content is generated from the verdict plus values drawn **once** on entry.
  `yes` → *"You'd still have {margin} kcal of margin left."*, no suggestions.
  `no` → *"You're {excess} kcal over your total."* plus **two smaller activity
  cards** (icon + sport + duration, e.g. `🏊 Swimming · 50 min`,
  `⛷ Skiing · 65 min`) offering ways to work the excess off. The two sports are
  distinct, drawn from a mock pool of ten, and each duration is derived from the
  excess and that sport's burn rate — rounded to 5 minutes, clamped to
  [5, 180] — so the faster sport never asks for more time. Inclusive kcal ranges:
  `excess` ∈ [100, 1000], `margin` ∈ [50, 500].
- `verdictControllerProvider` is widened from `Notifier<Verdict>` to a
  `Notifier<CanIVerdictResult>` holding the verdict plus the three integers, all
  drawn once in `build()` from the injected `randomProvider`. Neither the verdict
  nor the numbers change while the screen is visible — across item edits and
  across rebuilds (rotation, keyboard, theme change).
- `Save` is mock-only: it folds the current item list into one `MockMeal`, adds
  it to `todayMealsProvider` (which Home's daily glance already folds its totals
  from), and pops the whole flow back to Home. Guarded against double-tap so
  totals increase exactly once. `Discard`, the close X, and the system back
  gesture all pop to Home with no state change and no confirmation dialog.
- The item row, add-item row, editor sheet, and totals block are **extracted**
  from `lib/screens/log/meal_confirm_screen.dart` into shared widgets consumed by
  both screens — a pure move, no behaviour change to the Log flow.
- **Localization scaffolding is added** (`flutter_localizations` + `intl`,
  `l10n.yaml`, `generate: true`, `lib/l10n/app_en.arb`) so this feature's strings
  live in ARB rather than inline. **English is the only locale that ships**, and
  `MaterialApp.locale` pins it, so a Spanish or French device still renders
  English. Only this feature's strings are migrated; existing inline English
  elsewhere is left alone.

No `analyze-meal` / OpenAI call, no Bites debit or balance change, no Supabase
write, no local persistence, no real verdict logic based on targets, no
HealthKit, no Android-specific code, no third-party packages, no new colours,
and no change to the Home sticky buttons, the bottom sheet, or the manual-entry
screen.

## Capabilities

### New Capabilities

- `can-i-review-screen`: The `Can I?` review surface — its block order, cloned
  item list and editing behaviour, the verdict result card (neutral background,
  verdict-coloured outline, once-drawn copy), the macro summary, the
  `Save` / `Discard` / close semantics, and the no-persistence / no-Bites /
  no-network guarantees.

### Modified Capabilities

<!-- None in openspec/specs/. The requirements this change supersedes (the
     full-screen verdict screen) live in the not-yet-archived change
     openspec/changes/can-i-verdict-flow/specs/can-i-verdict-flow/spec.md, so
     there is no promoted spec to write a delta against. See Impact. -->

## Impact

- **Flutter client** — new `lib/features/can_i/presentation/can_i_review_screen.dart`,
  `presentation/widgets/verdict_result_card.dart` (which also holds
  `ActivityOptionCard`), and `domain/can_i_activity.dart` (the mock sport pool
  and burn rates); deleted
  `presentation/verdict_screen.dart`; widened `domain/verdict.dart`
  (`CanIVerdictResult`) and `application/verdict_controller.dart`; repointed
  navigation in `presentation/can_i_bottom_sheet.dart` (its `onConfirmed`
  callback) and `presentation/manual_entry_screen.dart`.
- **Meal Confirm (Log flow)** — `lib/screens/log/meal_confirm_screen.dart` gives
  up its private `MealItem`, `_ItemRow`, `_TotalsRow`, and `_ItemEditorSheet` to
  a shared location and imports them back. Behaviour must be identical; the Log
  flow's own tests are the guard.
- **State** — `todayMealsProvider` / `MockMeal` in `lib/state/app_state.dart` and
  `lib/mock/mock_data.dart` are the mock `Save` target. No new provider is added
  there. `bitesProvider` is not touched.
- **Theme** — no new tokens. Card uses an existing neutral surface
  (`AppColors.mist` / `colorScheme.surfaceContainerHighest`), outline uses
  `AppColors.success` / `AppColors.danger`, numbers use
  `AppTextStyles.tabularNum`.
- **Localization** — first l10n wiring in the repo: `pubspec.yaml`
  (`flutter_localizations`, `intl`, `generate: true`), `l10n.yaml`,
  `lib/l10n/app_en.arb`, and `MaterialApp` in `lib/main.dart` gains
  `localizationsDelegates`, `locale: Locale('en')`, and
  `supportedLocales: [Locale('en')]`. The hardcoded English `Can I?` label on
  Home stays hardcoded per the task. Generated sources are gitignored.
- **OpenSpec** — supersedes part of the unarchived `can-i-verdict-flow` change.
  That change should be archived before or alongside this one so the promoted
  spec in `openspec/specs/` reflects the review screen, not the deleted
  full-screen verdict.
- **Tests** — `test/widget/can_i_flow_test.dart` and
  `test/logic/can_i_verdict_test.dart` are rewritten: the verdict-screen
  assertions are replaced by review-screen ones, plus the new card/CTA/locale/
  stability cases. Log-flow tests must keep passing unchanged.
- **No impact on** — Bites economics, `analyze-meal`, Supabase schema or
  Storage, RevenueCat, onboarding, Diary, Insights.

## Dependencies

- **Blocked by**: nothing. FSA-7 is shipped (`lib/features/can_i/` exists on
  `main`), and the Meal Confirm mock plus the mock daily-totals providers are
  present — *verified in repo*: `lib/screens/log/meal_confirm_screen.dart`,
  `todayMealsProvider` in `lib/state/app_state.dart`, and `TodayScreen` folding
  kcal/macros from it.
- **Resolved (decision, overridden by the change owner):** the repo had no l10n
  scaffolding, and Notion's Frontend conventions plus this task's AC 13 require
  `app_es.arb` + `app_en.arb` with ES as fallback, blocking single-language PRs.
  The change owner has since ruled that **the whole app must be English at all
  times**. This change therefore adds the ARB scaffolding (so strings are no
  longer inline) but ships English only and pins `MaterialApp.locale` to `en`.
  **This knowingly contradicts the Notion locked decision "Spanish + English day
  1" and AC 13** — Notion must be updated to match, and Spanish becomes a
  separate future change (the ARB structure is what makes that cheap).
- **Resolved (decision):** `remove_all_items` → `Save` is **disabled** when no
  item has both a name and kcal > 0, matching Meal Confirm's existing `_canSave`.
- **Resolved (decision):** the shared Meal Confirm widgets are **extracted**, not
  duplicated. They are private to one file today and the move is mechanical; if
  it turns out to touch behaviour, fall back to duplication and record the debt.
- **Blockers**: none.

## References

- Notion task (source): https://www.notion.so/Frontend-Rework-Can-I-verdict-into-a-Confirm-View-clone-with-result-card-and-Save-Discard-CTAs-ad7b26ab9f9c41a7983bff70d3de8262
- Previous task FSA-7: https://app.notion.com/p/10d6525fcbcc414c862a33307f954868
- Frontend conventions: https://app.notion.com/p/36bbd3bd193b8140af67c920b525343e
- Design System: https://app.notion.com/p/aa4a43e9c008464c9bc8ca0c23b817d9
- Brand Book: https://app.notion.com/p/c4b36996b9e14f86a75107a8fc7070ab
- Architecture overview: https://app.notion.com/p/36bbd3bd193b8175bdc2e429acd3529d
- Workspace guide: https://app.notion.com/p/36bbd3bd193b81768eb8d0810a39ba76
