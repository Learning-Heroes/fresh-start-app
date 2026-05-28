## Context

The Fresh Start App captures sex during onboarding (`Sex.male | Sex.female | Sex.other`) and runs Mifflin–St Jeor in `GoalEngine.compute(...)` (`lib/models/models.dart`) to produce daily kcal + macro targets that drive the rest of the app. Onboarding lives under `lib/screens/onboarding/` and is composed of five screens in a linear flow today (welcome → body stats → activity → goal → targets). Sex is captured *inside* `onboarding_body_stats_screen.dart` (combined with height / weight / dob), not as a standalone step. Draft state is held by `OnboardingController` (a Riverpod `Notifier<OnboardingDraft>` in `lib/state/app_state.dart`). The `OnboardingDraft` model lives in `lib/models/models.dart`. The Supabase `profiles` table already has `sex text check (sex in ('male','female','other'))` but does not yet have pregnancy fields. Localization (`app_en.arb` / `app_es.arb`) is required by Frontend conventions but not yet wired into the repo at the time of writing — verify before editing.

Locked constraints from the workspace docs:
- Stack: Flutter (stable) + Material 3 + Riverpod 3 (Notifier API). No new packages without justification.
- Theming via `flex_color_scheme` with the locked palette; no hardcoded colors.
- iOS-first; must pass on iPhone SE width.
- Spanish + English from day 1; new features ship both locales or block PR.
- No HealthKit in v1; no monetization / Bites impact; no `analyze-meal` change.
- Every Supabase schema change is a new migration; never edit an applied one. RLS owner-only by default; new policies live in the same migration that creates the table — for column additions, RLS policy doesn't change because policies are table-scoped.

## Goals / Non-Goals

**Goals:**
- Capture pregnancy state (boolean + estimated due date) only when sex is `Female`, with zero added steps for other users.
- Persist `is_pregnant` and `due_date` on `profiles` and expose them via the user-profile Riverpod state.
- Apply trimester-derived kcal (+0 / +340 / +450) and protein (+0 / +25 / +25) adjustments inside the existing macro calculator.
- Allow review/editing of the same fields from Settings → Profile with identical conditional visibility.
- Ship ES + EN strings for everything the user sees on the new step and in Settings.

**Non-Goals:**
- HealthKit integration (deferred to v2 per locked decision).
- Pregnancy-specific micronutrient targets (folate, iron, etc.) beyond kcal and protein.
- Postpartum or breastfeeding adjustments (not in the Notion task scope).
- New gender categories beyond what `Sex` already supports — the Notion task references "Non-binary" and "Prefer not to say" but the in-repo enum only models `male / female / other`. Adding new sex values is out of scope for this change. See "Open Questions".
- Restructuring `OnboardingDraft` / `GoalEngine` into a separate `lib/features/profile/...` package as the Notion "Key files (expected)" list suggests. The repo doesn't follow that layout today, and re-laying it out is a refactor that should be its own change.

## Decisions

### 1. Step graph stays declarative; selector function chooses the next step

**Decision:** Model the active onboarding step list as a derived computation over the current `OnboardingDraft`. A pure `nextStep(currentAnswers)` selector (or equivalently, a derived `List<OnboardingStep>` provider) decides whether the Pregnancy step is in the list. When the user navigates back and changes sex, the selector recomputes and the step is removed automatically.

**Rationale:** Mirrors the suggested approach in the Notion task. Keeps the step graph as data rather than imperative logic, which avoids the "stale Pregnancy step in stack" risk called out in the Notion QA risk areas. Riverpod's reactive recomputation also gives us the gender-change reset for free at the routing level.

**Alternatives considered:**
- Hard-code routing inside `onboarding_body_stats_screen.dart`'s "Continue" handler. Rejected — couples two concerns and makes reset-on-back hard.
- Add a flag to `OnboardingDraft` like `showPregnancyStep`. Rejected — derivable state should not be stored.

### 2. The Pregnancy step is a new screen, not a section of the body-stats screen

**Decision:** Add `lib/screens/onboarding/onboarding_pregnancy_screen.dart` as its own screen and corresponding route. State is updated through a new `OnboardingController.setPregnancy({bool? isPregnant, DateTime? dueDate})` method.

**Rationale:** Matches the Notion AC ("the next step is a **Pregnancy** step") and the repo's existing one-concept-per-screen onboarding convention.

**Alternatives considered:** Bundling pregnancy into the existing body-stats screen — rejected because it would conflate sex selection and pregnancy answer on a single screen, defeating the "step is skipped for non-Female users" requirement.

### 3. Reset-on-gender-change is implemented at the controller, not the UI

**Decision:** `OnboardingController.setBodyStats(...)` checks: if `sex` is being changed *away from* `Sex.female`, it also sets `isPregnant=false` and `dueDate=null` in the same `state = state.copyWith(...)` call. The selector in Decision 1 then naturally drops the Pregnancy step from the active list.

**Rationale:** Single-write atomicity keeps state consistent. Trying to do this from a `ref.listen` in the screen risks races where the user advances before the listener fires.

### 4. Trimester derivation lives next to the calculator

**Decision:** Add a private helper `_trimesterFromDueDate(DateTime dueDate, {DateTime? now})` inside `lib/models/models.dart` next to `GoalEngine`. Formula: `weeksPregnant = (40.0 - (dueDate.difference(now).inDays / 7.0)).clamp(0.0, 40.0)`. Classify: T1 `<14`, T2 `14 ≤ w < 28`, T3 `w ≥ 28`. Apply `kcalDelta = {T1: 0, T2: 340, T3: 450}` and `proteinDelta = {T1: 0, T2: 25, T3: 25}` on top of the existing baseline before clamping.

**Rationale:** Keeps the existing single-source-of-truth for macros and avoids a parallel "pregnancy-aware calculator". Unit-testable in isolation since `now` is injectable.

**Alternatives considered:** Introducing a new `MacroCalculator` class in a `lib/features/nutrition/` folder per the Notion "Key files (expected)" list. Rejected — the repo doesn't have that folder today; restructuring should be a separate change.

### 5. Supabase migration adds two columns; RLS unchanged

**Decision:** New file `supabase/migrations/<timestamp>_add_pregnancy_to_profiles.sql` containing:
```sql
alter table profiles
  add column is_pregnant boolean not null default false,
  add column due_date date null;
```
No new RLS policy is needed because policies on `profiles` are row-scoped and existing owner-only policies already cover all columns.

**Rationale:** Smallest possible schema change. `default false` keeps existing rows valid without a backfill. `due_date date null` is correct because it's only set when `is_pregnant=true`.

**Constraint cross-check:** The migration is atomic (single `ALTER`), follows the existing naming convention in `supabase/migrations/`, and runs cleanly against the schema established by `20260501000000_init_profiles_goals.sql`. Verify with `supabase db reset` locally before merge per Backend conventions.

### 6. Localization strings are added even if the l10n scaffold is missing

**Decision:** If `lib/l10n/app_en.arb` / `app_es.arb` and the gen-l10n setup do not yet exist in the repo, wiring them is part of this change's `tasks.md`. Strings needed:
- `pregnancyStepTitle` — "Are you pregnant?" / "¿Estás embarazada?"
- `pregnancyAnswerYes` / `pregnancyAnswerNo`
- `pregnancyDueDateLabel` — "Estimated due date" / "Fecha estimada de parto"
- `pregnancyDueDateInvalid` — "Pick a date between today and 40 weeks from now" / Spanish equivalent
- `pregnancyDisclaimer` — "Targets are estimates, consult your healthcare provider" + ES equivalent
- `settingsProfilePregnancySection` — Settings section header in ES + EN

**Rationale:** Frontend conventions block merges that ship one locale only. Final ES copy must be reviewed by the content owner before merge (Notion Dependencies).

### 7. Riverpod profile state exposes the new fields

**Decision:** Extend `OnboardingDraft` with `bool? isPregnant` and `DateTime? dueDate`, plus equivalent additions on whatever Profile model is used post-onboarding (today, `OnboardingDraft` is the only model and `targetsProvider` only holds computed targets — the long-lived profile object is not in the repo yet; this change must add the read path that surfaces the persisted values from Supabase to the rest of the app).

**Rationale:** The Notion AC mandates that "Macro/calorie calculation reads `is_pregnant` + `due_date`" — that read path must exist after onboarding completes, not just during. Settings → Profile editing also requires it.

## Risks / Trade-offs

- **Risk: `Sex` enum mismatch with Notion task wording.** The Notion task references `Female / Male / Non-binary / Prefer not to say`, but the repo's `Sex` enum is `male / female / other`. → Mitigation: implement the conditional check against `Sex.female` only; treat `Sex.other` as "step skipped" (consistent with the AC "for any other value... the step is skipped"). Surface this as an open question for the user; do not silently add new enum values in this change.
- **Risk: Trimester boundary off-by-one.** The formula uses integer-day arithmetic and clamping; a user picking "today" as due date produces `weeksPregnant=40` and lands in T3 with +450. That matches the spec but is biologically nonsensical (the user has already given birth). → Mitigation: the AC's date-picker upper bound is `today + 280` days, not lower bound, so the calculator side is informational only; the UI cannot produce `weeksPregnant > ~40` legitimately. We do not add extra clamping beyond `[0, 40]`.
- **Risk: Stale `is_pregnant=true` if gender change reset fails.** Called out explicitly in the Notion QA risk areas. → Mitigation: Decision 3 puts the reset inside the same `copyWith` call as the sex change, so the only way to skip it is to bypass `setBodyStats`. Add a widget test exercising the back-then-change-sex flow.
- **Risk: Supabase write failure on the Pregnancy step blocks onboarding.** → Mitigation: per AC, keep local state and surface a toast; retry on next foreground; do not advance past the step. This matches the "do not advance onboarding if this is the only unsaved step" rule.
- **Trade-off: No migration backfill / no historical `is_pregnant` capture.** Existing users default to `false`, which is safe (no spurious kcal additions). Users who are pregnant must edit from Settings → Profile post-update, surfacing the disclaimer the first time.
- **Trade-off: Adding a Pregnancy step in Settings doubles the surface area.** Two places to render the same controls. → Mitigation: extract the yes/no + date picker into a shared widget so onboarding and Settings render the same component.

## Migration Plan

1. Land Supabase migration on **staging** first; verify schema with `supabase db reset` + a smoke read/write through the client.
2. Land the Flutter PR on a feature branch; verify it tolerates rows where `is_pregnant=false` / `due_date=null` (the default-value case for existing rows).
3. Roll the Supabase migration to **prod** before the client release ships, so the client never reads a column that does not exist.
4. Release the client.
5. Rollback: dropping the columns is destructive but safe (no other code references them) — `alter table profiles drop column is_pregnant, drop column due_date;`. Coordinate with a client rollback if the client has shipped.

## Open Questions

- The Notion task's UI copy lists gender values `Female / Male / Non-binary / Prefer not to say` but the in-repo `Sex` enum only models `male / female / other`. Should this change leave `Sex` as-is (treating `other` as "skip the step"), or is a parallel enum-expansion change expected? **Default assumption: leave `Sex` as-is; non-binary / prefer-not-to-say users are routed to the same "skip" branch as `Sex.other` until a separate change extends the enum.**
- The Notion "Key files (expected — verify before editing)" list assumes a `lib/features/onboarding/...`, `lib/features/profile/...`, `lib/features/nutrition/...` layout that does not exist in the repo today (everything lives under `lib/screens/...`, `lib/models/models.dart`, `lib/state/app_state.dart`). **Default assumption: implement in the actual repo layout; raise a separate "Refactor onboarding into feature folders" task if the Frontend conventions structure is the eventual target.**
- Is the l10n scaffolding (`flutter_localizations`, `gen-l10n`, `app_en.arb`, `app_es.arb`) already wired in `pubspec.yaml` and `l10n.yaml`? Initial inspection suggests not. If not, wiring it is in-scope for this change but is a non-trivial side task — confirm before starting.
- Final Spanish copy for all new strings (especially the medical disclaimer) needs content-owner sign-off before merge.
