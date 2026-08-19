## Context

FSA-7 shipped the `Can I?` prototype on `main`: a joy-pink FAB on Today → a
bottom sheet (image mock / manual entry) → a full-screen verdict screen
(`showVerdict` invalidates `verdictControllerProvider`, then pushes a
`fullscreenDialog` route whose whole background is success-green or danger-red).
Nothing is persisted.

The surface being cloned is `lib/screens/log/meal_confirm_screen.dart` — a
`ConsumerStatefulWidget` holding `List<MealItem>` in `State`, with four private
widgets: `_ItemRow` (emoji tile, name, `P · C · F`, kcal in tabular numerals),
`_TotalsRow` (mint-wash totals block), `_ItemEditorSheet` (modal editor), plus
`_blankItem()` / `mockDetectedMealItems()`. Its layout puts the item list and
`Add item` in a scrolling `ListView` and pins `_TotalsRow` + the primary CTA in
`bottomNavigationBar` inside a `SafeArea`. `Save` builds one `MockMeal`, calls
`ref.read(todayMealsProvider.notifier).add(meal)`, debits Bites, and pops.

Constraints: Flutter + Material 3 + Riverpod 3; iOS-first; no third-party
packages; locked palette (no new colours); no Supabase / OpenAI / Bites; the
repo is mid-migration, so Notion's aspirational `lib/core` + `lib/shared` layout
does not exist and must not be retrofitted here.

## Goals / Non-Goals

**Goals:**

- Replace the full-screen verdict with a review surface that shows what was
  detected, its macros, and the verdict as an inline card.
- Reuse the Meal Confirm list / add-item / totals presentation verbatim so the
  two surfaces cannot drift apart.
- Keep the verdict and its numbers frozen for the lifetime of the screen.
- Ship ES + EN for every new string.

**Non-Goals:**

- Any real verdict logic, `analyze-meal` call, Bites debit, or persistence.
- Migrating the app's existing inline English strings to ARB.
- Restructuring the repo toward the `lib/core` + `lib/shared` layout, or moving
  `meal_confirm_screen.dart` out of `lib/screens/log/`.
- Changing the Home FABs, the bottom sheet's options, or the manual-entry input.

## Decisions

### 1. Extract the Meal Confirm widgets into `lib/features/meals/` — **CONFIRMED**

`MealItem`, the item row, the editor sheet, the add-item button, and the totals
block move to `lib/features/meals/domain/meal_item.dart` and
`lib/features/meals/presentation/widgets/`, and both screens import them. The
move is mechanical (they are private to one file today), and the task asks for
the extraction to live "in the meals feature".

*Alternative — duplicate them inside `can_i`*: rejected because the two lists
would silently drift, and the task only permits duplication if extraction turns
out to be invasive. *Alternative — put them in `lib/widgets/`*: rejected because
they are meal-domain widgets, not app chrome, and `features/` already exists.

Accepted debt: `meal_confirm_screen.dart` stays in `lib/screens/log/` while its
widgets live under `lib/features/meals/`. This is a deliberate half-step of the
in-flight migration, not the end state. The Log flow's behaviour must be
byte-identical — the existing Log tests are the guard.

### 2. Card scrolls, summary and CTAs are pinned — **CONFIRMED**

Body (`ListView`): item list → `Add item` → verdict result card. Footer
(`bottomNavigationBar` + `SafeArea`): macro summary → CTA row. This preserves
AC 3's top-to-bottom order, mirrors Meal Confirm's existing split, keeps the
totals visible while editing, and guarantees the CTAs are never scrolled out of
reach or clipped by the home indicator.

*Alternative — everything in the scroll view*: rejected; the CTAs could sit
off-screen on small devices, and `safe_area_bottom` would be hard to satisfy.

### 3. Widen the existing notifier rather than add a second provider — **CONFIRMED**

`domain/verdict.dart` gains `class CanIVerdictResult { Verdict verdict; int
excessKcal; int minutes; int marginKcal; }` and `VerdictController` becomes
`Notifier<CanIVerdictResult>`, drawing the verdict **and** all three integers
once in `build()` from the injected `randomProvider`. `enum Verdict { yes, no }`
survives unchanged.

Stability (AC 12) then falls out of Riverpod: a non-auto-dispose
`NotifierProvider` keeps its state until invalidated, so rebuilds from rotation,
keyboard, theme change, or item edits cannot redraw it. A `showCanIReview`
helper invalidates the provider exactly once, before pushing the route — the
same pattern `showVerdict` used.

*Alternative — draw the numbers in the widget's `initState`*: rejected; it puts
randomness in presentation and is not overridable from tests. *Alternative — a
second provider for the numbers*: rejected; two provider lifetimes to keep in
sync for one atomic draw.

Ranges are drawn with `nextInt(max - min + 1) + min` so the declared bounds are
inclusive: `excess` [100, 1000], `minutes` [10, 90], `margin` [50, 500].

### 4. Both entry paths use `pushReplacement` — **CONFIRMED**

AC 11 requires the system back gesture to behave exactly like `Discard` (land on
Home, no side effects). The image path already replaces the capture mock, so its
stack is `[Home, Review]`. The manual path currently pushes, which would leave
`[Home, ManualEntry, Review]` and send back to the manual-entry screen. Making
the manual path replace as well makes back land on Home naturally, with no
`PopScope` interception.

`Discard` and the close X still call `Navigator.popUntil((r) => r.isFirst)`
explicitly, so any future route left underneath is torn down too.

*Alternative — keep the push and intercept with `PopScope`*: rejected; fighting
the navigator to reproduce what a replacement gives for free.

### 5. Card colours come from existing tokens — **CONFIRMED**

Background `AppColors.mist` (the neutral surface already used by `_ItemRow`),
outline `Border.all(width: 1.5)` in `AppColors.success` / `AppColors.danger`,
radius `AppSpacing.radiusLg`. No new colour enters the palette, and the
background is verdict-independent by construction — only the border and the
optional leading icon read the verdict.

### 6. ARB scaffolding, English only — **CONFIRMED (owner override)**

Add `flutter_localizations` (SDK) + `intl`, `generate: true`, an `l10n.yaml`, and
a single `lib/l10n/app_en.arb`. `MaterialApp` gets `localizationsDelegates`,
`locale: const Locale('en')`, and `supportedLocales: const [Locale('en')]`.

Pinning `locale` — rather than merely listing one supported locale — is what
makes the guarantee absolute: Flutter never consults the device language, so a
Spanish or French phone renders English too. A test fakes a Spanish device
locale and asserts every string is still English, and a second test asserts
`lib/l10n` holds exactly one ARB file, so a stray second locale cannot quietly
reintroduce drift.

*Rejected — ES + EN with ES as fallback*: this is what Notion's Frontend
conventions and the task's AC 13 actually require, and it is what this change
originally implemented. The change owner overrode it: the whole app must be
English at all times. Recorded in the proposal's Dependencies as a knowing
contradiction of a locked decision; **Notion needs updating**.

*Rejected — rip out l10n and go back to inline strings*: the scaffolding is the
cheap part and it keeps new copy out of widget code, which is where the repo was
heading anyway. Keeping it means adding Spanish later is one file, not a
migration.

Only this feature's strings are added; the rest of the app keeps its inline
English. The `Can I?` FAB label stays hardcoded English by explicit instruction.
Card copy uses ARB placeholders (`{excess}`, `{minutes}`, `{margin}`) with no
concatenation.

### 8. A rejection offers a couple of activity cards — **CONFIRMED**

The `no` card is a headline plus two smaller cards, one per sport: icon, name,
duration. It replaces the single prose sentence, which first offered "run/walk"
(two activities in one breath) and then just "run" (no choice at all). Two
options give the user something to pick between without the card becoming a list;
`CanIVerdictResult.suggestionCount` names the number in one place.

The pool is ten sports with rough kcal-per-minute rates in
`domain/can_i_activity.dart`, drawn **without replacement** so a card never
offers the same sport twice.

Durations are **derived, not drawn**: `excess / kcalPerMinute`, rounded to the
nearest 5 and clamped to [5, 180]. The old spec drew minutes at random in
[10, 90], which could show swimming needing longer than walking for the same
plate — incoherent the moment a user reads both cards together. Deriving costs
nothing and makes the two options comparable, which is the point of showing two.
Rounding to 5 keeps them reading as estimates; the clamp stops a 100 kcal excess
suggesting a 9-minute session or a 1000 kcal one suggesting four hours.

Sport names live in the mock pool as plain English strings, like
`mockDetectedMealItems()`. Only the duration format (`{minutes} min`) is an ARB
key, so the pool stays data rather than copy.

### 7. `Save` semantics — **CONFIRMED**

Fold the item list into one `MockMeal` (name = single item's name, or
`"<first> & N more"`, exactly as Meal Confirm does), `add` it to
`todayMealsProvider`, then `popUntil(isFirst)`. `Save` is disabled unless some
item has a non-empty name and `kcal > 0` — reusing Meal Confirm's `_canSave`
rule, which also settles the `remove_all_items` case. A `_saving` latch makes a
double tap add exactly once. No Bites call, no snackbar cost suffix.

## Risks / Trade-offs

- **Extraction changes the Log flow by accident** → the move is copy-paste with
  visibility widening only (`_ItemRow` → `MealItemRow`); no logic edited. Run the
  full `flutter test` plus a manual Log-flow pass before finishing.
- **`intl` version conflicts with the Flutter SDK pin** → add it via
  `flutter pub add intl:any` so the SDK's constraint wins; `flutter pub get` must
  stay clean.
- **Generated l10n breaks the build for anyone who skips codegen** → `generate:
  true` runs on `flutter pub get` / build; the generated files are not committed,
  and `flutter analyze` in CI catches a missing generation.
- **Verdict redrawn on rebuild** (the top risk flagged in QA notes) → covered by
  a test that pumps rotation, theme change, and item edits and asserts the card's
  numbers are unchanged, not just the colour.
- **Two CTAs overflow at large text scale** → lay the row out with
  `LayoutBuilder`, falling back to a stacked `Column` with `Save` on top;
  asserted at `textScaleFactor` 1.8.
- **Deleting `verdict_screen.dart` orphans its tests** → the verdict-screen cases
  in `test/widget/can_i_flow_test.dart` are rewritten in the same commit, and a
  test asserts no source file references `VerdictScreen`.
- **`popUntil(isFirst)` assumes Home is the first route** → true today
  (`AuthGate` → `HomeShell`), and already relied on by the shipped flow.

## Migration Plan

In-app only, no data migration. Order: extract shared widgets (behaviour-neutral,
tests stay green) → widen the verdict domain + controller → add l10n scaffolding
→ build the card and the review screen → repoint both entry points → delete
`verdict_screen.dart` and rewrite its tests. Rollback is `git revert` of the
change; nothing outside the app is touched.

## Found During Implementation (out of scope)

The FSA-7 bottom sheet (`can_i_bottom_sheet.dart`) overflows its `Column` by
~223 px on a 320-wide surface at a 2.4x text scale, which makes its two options
unreachable at large accessibility text sizes. This change does not touch it —
the task lists the bottom sheet as explicitly out of scope — so it is recorded
here and should become a follow-up task in Notion. It is why the stacked-CTA
test mounts `CanIReviewScreen` directly instead of driving the flow.

This change's own footer had the same class of bug (the totals block plus
stacked CTAs overflowing at ~2.4x); that one *is* fixed here, by making the
pinned footer scroll.

## Open Questions

None. The three decisions the task left open (l10n now vs deferred, extract vs
duplicate, `Save` disabled vs no-op on an empty list) are resolved above and
recorded in the proposal's Dependencies section.
