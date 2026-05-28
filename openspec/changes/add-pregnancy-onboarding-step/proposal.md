Source: https://www.notion.so/3927889f320244c2a77a24a0089f81af (FSA-1 · `[Frontend] — Add pregnancy step to onboarding when gender is Female`)

## Why

Fresh Start's onboarding currently captures sex and computes a baseline macro/calorie target, but it ignores pregnancy. Pregnancy materially shifts recommended caloric intake and macro distribution (≈+340 kcal/day in T2, ≈+450 kcal/day in T3, +25 g/day protein in T2–T3 per common nutrition guidelines), so v1 needs to capture pregnancy state to keep the headline target honest for affected users. The step must remain invisible to everyone else so the flow length is unchanged for users for whom it does not apply.

## What Changes

- Add a conditional **Pregnancy** step to the onboarding flow, rendered only when the selected sex is `Female`. For any other value (`Male`, `Other`) the step is skipped entirely.
- The step asks "Are you pregnant?" (yes/no, localized ES + EN). On `Yes`, an estimated-due-date picker appears with a hard range of `today … today + 280 days`; selecting a date is required before continuing. On `No`, the user proceeds with `is_pregnant=false`, `due_date=null` persisted.
- Persist `is_pregnant` (boolean, not null, default false) and `due_date` (date, nullable) on the `profiles` table; expose them in the user-profile Riverpod state.
- Extend the macro/calorie calculator (`GoalEngine`) to read `is_pregnant` + `due_date`, derive the current trimester from the due date (T1 `<14w`, T2 `14–27w`, T3 `≥28w`, computed as `weeksPregnant = 40 − ((dueDate − today) / 7 days)`, clamped to `[0, 40]`), and apply: T1 +0 kcal, T2 +340 kcal, T3 +450 kcal/day; protein +25 g/day across T2 and T3.
- Show a non-blocking medical disclaimer ("Targets are estimates, consult your healthcare provider") on the Pregnancy step and in Settings → Profile when `is_pregnant=true`.
- Allow the same data to be reviewed and edited later from Settings → Profile, with the same conditional rule (visible only when sex is `Female`).
- Reset `is_pregnant` to false and `due_date` to null whenever the user navigates back and changes sex away from `Female`, and remove the Pregnancy step from the active step list.
- Add all new user-facing strings to both `app_en.arb` and `app_es.arb`.
- Add a Supabase migration adding the two columns to `profiles`. RLS unchanged (owner-only).

No new Edge Function, no Bites/monetization impact, no HealthKit integration.

## Capabilities

### New Capabilities

- `onboarding-pregnancy`: Conditional pregnancy capture during onboarding and Settings → Profile (yes/no + estimated due date), persistence on `profiles`, and the trimester-derived macro/calorie adjustment in the goal calculator.

### Modified Capabilities

<!-- None: no existing specs in openspec/specs/ to modify. -->

## Impact

- **Flutter client** — onboarding flow controller, new Pregnancy step screen, body-stats / sex selection routing, Settings → Profile editing surface, Riverpod profile state, `GoalEngine` macro calculator, and `OnboardingDraft` model.
- **Localization** — new strings in `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb` (the l10n scaffolding itself may need to be introduced if not yet wired, per Frontend conventions).
- **Supabase schema** — new migration adding `is_pregnant boolean not null default false` and `due_date date null` to `profiles`; RLS policies unchanged.
- **Profile repository / sync** — read/write must include the two new fields.
- **Locked decisions respected** — Flutter + Material 3 + Riverpod 3, Supabase backend, iOS-first, no HealthKit, ES + EN from day 1.
- **No impact on** — Bites economics, `analyze-meal` Edge Function, RevenueCat, storage bucket policies.

## Dependencies

- **Blocked by**: Supabase migration adding `is_pregnant` / `due_date` to `profiles` must be deployed before the client release that reads them. Bundled in this change as part of `tasks.md`.
- **Blocked by**: Localization (ES + EN) copy reviewed by content owner before merge.
- **Blockers**: None known.

## References

- Notion task (source): https://www.notion.so/3927889f320244c2a77a24a0089f81af
- Architecture overview: https://www.notion.so/36bbd3bd193b8175bdc2e429acd3529d
- Frontend conventions: https://www.notion.so/36bbd3bd193b8140af67c920b525343e
- Backend conventions: https://www.notion.so/36bbd3bd193b819aac7deef8512fae14
- Conversion guide: https://www.notion.so/36bbd3bd193b8166a64dfdff065642d9
