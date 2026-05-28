## 1. Pre-flight verification

- [x] 1.1 Confirm the open questions in `design.md` with the change owner (Sex enum scope, repo layout, l10n scaffolding status, content-owner sign-off plan for ES copy). _Confirmed via `/opsx:apply` Q&A: leave Sex enum as-is, target actual repo layout, hardcoded EN strings (no l10n scaffolding this change)._
- [x] 1.2 Inspect `pubspec.yaml`, `l10n.yaml` (if present), and `lib/l10n/` to determine whether localization scaffolding already exists; record the answer in the PR description. _Result: no l10n scaffolding exists. Per user direction, EN-only inline strings; ES + l10n wiring deferred to a follow-up change._
- [x] 1.3 Read `lib/state/app_state.dart`, `lib/models/models.dart`, `lib/screens/onboarding/onboarding_body_stats_screen.dart`, and `lib/screens/account/account_screen.dart` to confirm actual editing points before changing code.

## 2. Supabase migration

- [x] 2.1 Create `supabase/migrations/20260528120000_add_pregnancy_to_profiles.sql` with `alter table profiles add column is_pregnant boolean not null default false, add column due_date date null;`.
- [ ] 2.2 Run `supabase db reset` locally and confirm the migration applies cleanly against the existing schema (no errors, RLS policies unchanged). _Environmental — not run in this session; user to verify against local + staging before merge._
- [x] 2.3 Verify owner-only RLS still applies to the two new columns by reading the existing policies on `profiles` (no policy change should be required). _Confirmed: `profiles_owner_write` is `for all using auth.uid() = user_id` (row-scoped, covers every column)._

## 3. Data model & state

- [x] 3.1 Extend `OnboardingDraft` in `lib/models/models.dart` with `final bool? isPregnant;` and `final DateTime? dueDate;`, including `copyWith` support (`clearIsPregnant` / `clearDueDate` flags added so reset can clear to null).
- [x] 3.2 Add `OnboardingController.setPregnancy({bool? isPregnant, DateTime? dueDate})` to `lib/state/app_state.dart`.
- [x] 3.3 Update `OnboardingController.setBodyStats(...)` so that whenever `sex` is being changed away from `Sex.female`, it also resets `isPregnant` to `null` and `dueDate` to `null` in the same `copyWith` call. (Spec: "Changing sex away from Female resets pregnancy state".)
- [x] 3.4 Add a derived selector (`pregnancyStepApplicableProvider`) that returns true only when `draft.sex == Sex.female`. Used by Activity / Goal / Targets screens to recompute step/total and by Settings → Profile visibility.

## 4. Pregnancy step UI

- [x] 4.1 Add `lib/screens/onboarding/onboarding_pregnancy_screen.dart` rendering: title "Are you pregnant?", yes/no segmented control, conditional date picker (only when Yes), disclaimer, and Continue button.
- [x] 4.2 Disable Continue when (a) no yes/no answer is selected, OR (b) Yes is selected but no due date is picked, OR (c) the picked date is outside `[today, today + 280 days]`.
- [x] 4.3 Make the date picker reject dates outside `[today, today + 280 days]` at the widget level via `firstDate`/`lastDate`.
- [x] 4.4 Wire the screen into the onboarding navigation so it renders between body-stats and Activity only when the in-screen sex is Female. Tapping Continue writes through `setPregnancy(...)` and triggers the Supabase save before navigating onward.
- [x] 4.5 Extract the yes/no + date picker into a shared `PregnancyControls` widget in `lib/widgets/pregnancy_controls.dart`, reused from Settings → Profile.

## 5. Macro/calorie calculator

- [x] 5.1 Add a public helper in `lib/models/models.dart`: `enum Trimester { t1, t2, t3 }` and `Trimester trimesterFromDueDate(DateTime dueDate, {DateTime? now})` implementing `weeksPregnant = (40.0 - daysUntilDue / 7.0).clamp(0.0, 40.0)` with classification T1 `<14`, T2 `14 ≤ w < 28`, T3 `w ≥ 28`. (Made public to allow direct unit testing.)
- [x] 5.2 Add `bool isPregnant`, `DateTime? dueDate`, and `DateTime? now` parameters to `GoalEngine.compute(...)`; when `isPregnant=true` and `dueDate != null`, add `{T1:0, T2:340, T3:450}` to `dailyKcal` and `{T1:0, T2:25, T3:25}` to `proteinG` *before* the carbs back-calculation.
- [x] 5.3 Update call sites: `OnboardingController.computeTargets()` now passes `isPregnant` + `dueDate` from the draft. `update_goal_flow.dart` hydrates pregnancy from `profileProvider` before pushing the preview screen.

## 6. Supabase persistence & profile read path

- [x] 6.1 Add a Supabase upsert at the Pregnancy step's `Continue` (`profileProvider.notifier.updatePregnancy(isPregnant, dueDate, sex: Sex.female)`). The Targets screen at the end of onboarding is unchanged — pre-existing gap (the rest of the profile isn't persisted there yet); a follow-up change should add the full profile sync.
- [x] 6.2 Add `lib/features/profile/profile_providers.dart` containing the `Profile` model + `profileProvider` (AsyncNotifierProvider) reading `sex`, `is_pregnant`, `due_date` from the `profiles` row.
- [x] 6.3 Handle write failure on the Pregnancy step per spec: catch errors, surface a `SnackBar`, retain local state, do not advance the navigation; user can retry by tapping Continue again.

## 7. Settings → Profile editing

- [x] 7.1 In Settings → Profile, render `PregnancyControls` (in a new `lib/screens/account/profile_screen.dart`) when the persisted sex is `Sex.female`; the existing `_Placeholder` Profile tile is replaced.
- [x] 7.2 Changes persist immediately to `profiles` via `profileProvider.notifier.updatePregnancy(...)`.
- [x] 7.3 The `PregnancyDisclaimer` widget renders inside the section whenever `profile.isPregnant=true`.
- [x] 7.4 Settings persist mirrors the in-memory `OnboardingDraft` so `update_goal_flow` recomputes correctly without a reload.

## 8. Localization (EN-only this change per user direction)

- [ ] 8.1 ~~Scaffold flutter_localizations + gen-l10n~~ — _Deferred per user direction. No l10n wiring done in this change. Follow-up task needed before merging if the "ES + EN day 1" rule is to be respected._
- [x] 8.2 String keys not added; all user-facing strings are inline English in: `OnboardingPregnancyScreen`, `PregnancyControls` ("Yes", "No", "Estimated due date", "Pick your estimated due date", validity hint), `PregnancyDisclaimer.text`, `ProfileScreen` (section title, helper copy).
- [x] 8.3 English copy is verbatim from the Notion task ("Are you pregnant?", "Targets are estimates, consult your healthcare provider").
- [ ] 8.4 ~~ES copy + content-owner sign-off~~ — _Deferred; ES copy is not in scope for this change._

## 9. Tests

- [x] 9.1 Unit-test `trimesterFromDueDate` for boundaries: 280d (T1, 0w), 196d (T1, 12w), 182d (T2, 14w), 183d (T1, 13w 6d), 91d (T2, 27w), 84d (T3, 28w), 14d (T3, 38w), 0d (T3, 40w). `test/logic/trimester_test.dart`.
- [x] 9.2 Unit-test `GoalEngine.compute(..., isPregnant: true, dueDate: ...)` for the three trimester adjustments (+0, +340, +450 kcal; +0, +25, +25 g protein), that `isPregnant=false` yields baseline, and that `dueDate=null` yields baseline. `test/logic/goal_engine_pregnancy_test.dart`.
- [x] 9.3 Widget-test the Pregnancy step: Yes → date picker prompt appears; Continue disabled with no answer / no date; No → persists `isPregnant=false`; Supabase failure surfaces SnackBar and stays on the step. `test/widget/pregnancy_step_test.dart`.
- [x] 9.4 Unit-test of `pregnancyStepApplicableProvider` covers the routing input: true when Female, false when Male / Other / unset. Gender-change reset also covered in `test/logic/onboarding_controller_test.dart`.
- [x] 9.5 EN copy rendering checked via the widget test (`Are you pregnant?`, `Yes`, `No`, disclaimer). ES omitted per §8 scoping.

## 10. Manual QA verification (mirrors Notion QA Notes)

- [ ] 10.1 Fresh onboarding, sex=Female → confirm Pregnancy step appears, both Yes (with valid due date) and No flows complete and persist correctly to `profiles`.
- [ ] 10.2 Fresh onboarding, sex=Male / Other → confirm Pregnancy step never appears and total step count matches the pre-change baseline.
- [ ] 10.3 Onboarding back-navigation: change sex from Female → Male after answering Yes; confirm `is_pregnant` and `due_date` reset and the step is removed.
- [ ] 10.4 Settings → Profile: toggle `is_pregnant` after onboarding; confirm macros update on next app foreground; confirm disclaimer appears when on, hides when off.
- [ ] 10.5 Verify ES and EN copy in every state on iPhone SE width; verify no layout regression on the body-stats screen.
- [ ] 10.6 Force a Supabase write failure (e.g. by killing network) on the Pregnancy step and confirm: toast surfaces, local state retained, flow does not advance, retry succeeds on next foreground.
- [ ] 10.7 Spot-check macro miscalculation around trimester boundaries (Risk: Notion QA risk areas).

## 11. Pre-merge checks

- [x] 11.1 `openspec validate add-pregnancy-onboarding-step --strict` passes.
- [x] 11.2 `flutter analyze` (`No issues found!`) and `flutter test` (50/50 passing) pass on a clean checkout.
- [ ] 11.3 Supabase migration verified against staging before the client release ships (per Migration Plan in `design.md`).
- [ ] 11.4 Content-owner has signed off on the final ES + EN copy.
- [ ] 11.5 Update Notion task `FSA-1` to `Done` and link the merged PR.
