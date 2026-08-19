## 1. Pre-flight verification

- [x] 1.1 Re-read `lib/screens/log/meal_confirm_screen.dart` and confirm the exact shape of `MealItem`, `_ItemRow`, `_TotalsRow`, `_ItemEditorSheet`, `_blankItem()`, `mockDetectedMealItems()`, and `_canSave` before moving anything.
- [x] 1.2 Re-read `lib/features/can_i/presentation/can_i_bottom_sheet.dart` and `manual_entry_screen.dart` to confirm both call sites of `showVerdict` and how the image path passes `onConfirmed` to `PhotoMealScreen`.
- [x] 1.3 Confirm `todayMealsProvider` / `MockMeal` are what Home folds its kcal and macro totals from (`lib/state/app_state.dart`, `lib/screens/today_screen.dart`), and that `AppColors.mist`, `AppColors.success`, `AppColors.danger`, `AppSpacing.radiusLg`, and `AppTextStyles.tabularNum` all exist.
- [x] 1.4 Record the current `flutter test` count as the green baseline before touching code.

## 2. Extract the shared meal widgets (behaviour-neutral)

- [x] 2.1 Create `lib/features/meals/domain/meal_item.dart` with the `MealItem` class and a `blankMealItem()` factory, moved verbatim from `meal_confirm_screen.dart`.
- [x] 2.2 Create `lib/features/meals/presentation/widgets/meal_item_row.dart` with `MealItemRow` (was `_ItemRow`), unchanged apart from visibility and name.
- [x] 2.3 Create `lib/features/meals/presentation/widgets/meal_item_editor_sheet.dart` exposing the editor sheet plus a `showMealItemEditor(context, item)` helper that wraps the existing `showModalBottomSheet` configuration.
- [x] 2.4 Create `lib/features/meals/presentation/widgets/meal_add_item_button.dart` with the `Add item` outlined button, and `meal_totals_row.dart` with `MealTotalsRow` (was `_TotalsRow`).
- [x] 2.5 Rewrite `meal_confirm_screen.dart` to import all five from `lib/features/meals/`, deleting its private copies and keeping `mockDetectedMealItems()` importable by the capture flow.
- [x] 2.6 Run `flutter analyze` and `flutter test` — the Log flow must be exactly as green as the 1.4 baseline, with no test edited.

## 3. Verdict domain and controller

- [x] 3.1 Extend `lib/features/can_i/domain/verdict.dart` with `CanIVerdictResult` (verdict + `excessKcal` + `minutes` + `marginKcal`), keeping `enum Verdict { yes, no }`.
- [x] 3.2 Change `VerdictController` to `Notifier<CanIVerdictResult>`, drawing the verdict and all three integers once in `build()` from `randomProvider` using `nextInt(max - min + 1) + min` so [100, 1000] / [10, 90] / [50, 500] are inclusive.
- [x] 3.3 Add unit tests in `test/logic/can_i_verdict_test.dart`: seeded `Random` → `yes` and → `no`; 1000 unseeded draws within ±5% of 50/50; 1000 draws with every value inside its inclusive range.

## 4. Localization scaffolding

- [x] 4.1 Add `flutter_localizations` (SDK) and `intl` to `pubspec.yaml`, set `generate: true` under `flutter:`, and add `l10n.yaml` with `app_en.arb` as the template and `AppLocalizations` as the output class.
- [x] 4.2 Create `lib/l10n/app_en.arb` with keys for the screen title, both CTA labels, the two card headlines, the burn-off lead-in, and the activity duration, using `{excess}` / `{margin}` / `{minutes}` placeholders — no concatenation. English only.
- [x] 4.3 Wire `localizationsDelegates`, `locale: Locale('en')`, and `supportedLocales: [Locale('en')]` into the `MaterialApp` in `lib/main.dart` so the device language can never change a string.
- [x] 4.4 Run `flutter pub get` and `flutter analyze` — generation must succeed and the app must still build with no other string touched.

## 5. Verdict result card

- [x] 5.1 Create `lib/features/can_i/presentation/widgets/verdict_result_card.dart`: neutral `AppColors.mist` background, `AppSpacing.radiusLg`, `Border.all(width: 1.5)` coloured `AppColors.success` for `yes` / `AppColors.danger` for `no`, full width minus the screen's horizontal padding.
- [x] 5.2 Render the localized headline from `CanIVerdictResult`, with numbers in `AppTextStyles.tabularNum` and a leading icon that reads the verdict. The background must not branch on the verdict.
- [x] 5.3 Add `lib/features/can_i/domain/can_i_activity.dart` — the mock sport pool with burn rates, plus the suggestion value type — and draw two distinct sports per verdict in the controller, deriving each duration from the excess.
- [x] 5.4 On a `no`, render the burn-off lead-in and two `ActivityOptionCard`s (icon, sport, duration) inside an `IntrinsicHeight` row so both match height; render none on a `yes`.

## 6. CanIReviewScreen

- [x] 6.1 Create `lib/features/can_i/presentation/can_i_review_screen.dart` as a `ConsumerStatefulWidget` holding `List<MealItem>` in state, taking the initial items from its caller, with an app bar carrying the localized title and a top-left close icon.
- [x] 6.2 Body `ListView`: item list of `MealItemRow` (tap to edit, close to remove) → `Add item` button → `VerdictResultCard`, in that order.
- [x] 6.3 Footer `bottomNavigationBar` inside a `SafeArea`: `MealTotalsRow` recomputed from the current list, then the CTA row.
- [x] 6.4 Lay the CTA row out with `LayoutBuilder`: `Save` (filled, primary, no Bites suffix) and `Discard` (outlined) side by side, falling back to a stacked `Column` with `Save` on top when they cannot fit.
- [x] 6.5 Implement `Save`: guard with a `_saving` latch, fold the list into one `MockMeal` (same naming rule as Meal Confirm), `ref.read(todayMealsProvider.notifier).add(...)`, then `Navigator.popUntil((r) => r.isFirst)`. Disable it unless some item has a non-empty name and `kcal > 0`.
- [x] 6.6 Implement `Discard` and the close icon as `Navigator.popUntil((r) => r.isFirst)` with no state write and no confirmation dialog.
- [x] 6.7 Add a `showCanIReview(context, {required List<MealItem> items})` helper that invalidates `verdictControllerProvider` once and then `pushReplacement`s the screen.

## 7. Repoint both entry points and delete the old screen

- [x] 7.1 In `can_i_bottom_sheet.dart`, change the image path's `onConfirmed` to call `showCanIReview` with `mockDetectedMealItems()`.
- [x] 7.2 In `manual_entry_screen.dart`, change Continue to call `showCanIReview` with a single item named from the trimmed input, replacing the manual-entry route so back lands on Home.
- [x] 7.3 Delete `lib/features/can_i/presentation/verdict_screen.dart` and remove every remaining reference to `VerdictScreen` / `showVerdict`.
- [x] 7.4 Run `flutter analyze` — it must be clean with no unused imports left behind.

## 8. Tests

- [x] 8.1 Rewrite `test/widget/can_i_flow_test.dart` happy paths: `image_flow_opens_review_screen`, `manual_flow_opens_review_screen`, and a block-order assertion comparing the vertical positions of list, add-item, card, summary, and CTA row.
- [x] 8.2 Card tests: `card_outline_green_on_yes` / `card_outline_red_on_no` (outline colour, 1.5 width, identical neutral background, expected headline), `card_offers_a_couple_of_activity_options` (two distinct sports with icons and durations), and `yes_verdict_offers_no_activity_options`.
- [x] 8.3 CTA tests: `save_updates_totals_and_returns_home`, `discard_returns_home_without_changes`, `close_x_behaves_as_discard`, `system_back_behaves_as_discard`, `double_tap_save`, and `remove_all_items` asserting `Save` is disabled.
- [x] 8.4 Stability tests: `add_item_recomputes_summary_not_verdict` and `rebuild_keeps_verdict_stable` (rotation, theme change, keyboard) asserting both the colour and the numbers are unchanged.
- [x] 8.5 Layout tests: `ctas_fit_at_max_text_scale` at 1.8 with no overflow, and `safe_area_bottom` with a bottom view padding.
- [x] 8.6 Language tests: `english_strings_render`, `spanish_device_locale_still_renders_english` (faked device locale), and `app_ships_english_only` (exactly one ARB file).
- [x] 8.7 Guarantee tests: `bites_balance_unchanged` after both Save and Discard, `no_network_calls` across the flow, and `old_verdict_screen_removed` asserting no source file references `VerdictScreen`.

## 9. Close out

- [x] 9.1 `flutter analyze` clean and `flutter test` green, with the count at or above the 1.4 baseline plus the new cases.
- [x] 9.2 Review `git status` and the diff: only the files named in the proposal's Impact section are touched.
- [ ] 9.3 Manually run the flow on the iOS simulator per the task's QA notes — both entry paths, both verdict colours, edit/add/remove with a frozen card, Save, Discard, X, back, ES ↔ EN, and the largest text size.
- [ ] 9.4 Refresh the Graphify graph (`graphify update .`), then archive the change and set Notion FSA-8 to Done.
