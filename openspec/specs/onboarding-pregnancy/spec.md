# onboarding-pregnancy Specification

## Purpose
TBD - created via sync from `add-pregnancy-onboarding-step`. Update Purpose section.
## Requirements
### Requirement: Pregnancy step renders only when sex is Female

The onboarding flow SHALL insert a dedicated Pregnancy step immediately after the step that captures sex, but only when the captured sex is `Female`. For any other value (`Male`, `Other`, or unset) the flow MUST skip the Pregnancy step entirely so the total step count is unchanged for users for whom it does not apply.

#### Scenario: Female user sees the Pregnancy step
- **WHEN** the user completes the sex-selection step with value `Female`
- **THEN** the next step shown is the Pregnancy step

#### Scenario: Male user does not see the Pregnancy step
- **WHEN** the user completes the sex-selection step with value `Male`
- **THEN** the Pregnancy step is skipped and the next existing onboarding step is shown
- **AND** total onboarding step count is unchanged versus the pre-change baseline

#### Scenario: Other / unspecified sex does not see the Pregnancy step
- **WHEN** the user completes the sex-selection step with value `Other` (or leaves sex unset)
- **THEN** the Pregnancy step is skipped and the next existing onboarding step is shown

### Requirement: Pregnancy step asks a single yes/no question, localized

The Pregnancy step SHALL present a single yes/no control labelled "Are you pregnant?" (English) / "¿Estás embarazada?" (Spanish — exact wording TBD by content owner). All visible strings on the step MUST be sourced from `app_en.arb` and `app_es.arb`.

#### Scenario: English locale shows English copy
- **WHEN** the device locale is English and the Pregnancy step is rendered
- **THEN** the question reads "Are you pregnant?" and the yes/no controls use English labels sourced from `app_en.arb`

#### Scenario: Spanish locale shows Spanish copy
- **WHEN** the device locale is Spanish and the Pregnancy step is rendered
- **THEN** the question and yes/no controls render the Spanish strings sourced from `app_es.arb`

### Requirement: Selecting "No" persists is_pregnant=false and continues

When the user answers "No" on the Pregnancy step, the system SHALL persist `is_pregnant=false` and `due_date=null` on the user's profile and continue to the next existing onboarding step without prompting for a due date.

#### Scenario: User answers No
- **WHEN** the user taps "No" on the Pregnancy step and continues
- **THEN** the user profile persists `is_pregnant=false` and `due_date=null`
- **AND** the flow advances to the next existing onboarding step
- **AND** no macro/calorie adjustment for pregnancy is applied

### Requirement: Selecting "Yes" requires an estimated due date within today … today + 280 days

When the user answers "Yes", the step SHALL reveal an estimated-due-date picker. The Continue button MUST remain disabled until a date in the inclusive range `[today, today + 280 days]` is selected. Past dates and dates more than 280 days in the future MUST be unselectable (or rejected with a validation hint if entered).

#### Scenario: User answers Yes and picks a valid due date
- **WHEN** the user taps "Yes" and picks a due date 120 days from today
- **THEN** the Continue button becomes enabled
- **AND** continuing persists `is_pregnant=true` and `due_date=today+120d`

#### Scenario: User answers Yes but has not picked a date
- **WHEN** the user taps "Yes" and has not selected a date
- **THEN** the Continue button remains disabled

#### Scenario: Past due date is disabled
- **WHEN** the user opens the date picker
- **THEN** any date earlier than today is disabled and cannot be selected

#### Scenario: Due date more than 280 days in the future is disabled
- **WHEN** the user opens the date picker
- **THEN** any date later than `today + 280 days` is disabled and cannot be selected
- **AND** if the user somehow enters such a date, a validation hint is shown and Continue stays disabled

### Requirement: Changing sex away from Female resets pregnancy state

When the user navigates back to the sex-selection step and changes the value to anything other than `Female`, the system SHALL reset `is_pregnant` to `false`, clear `due_date` to `null`, and remove the Pregnancy step from the active onboarding step list.

#### Scenario: User toggles Female → Male after answering Yes
- **WHEN** the user has previously answered Pregnancy=Yes with a due date and then changes sex to `Male`
- **THEN** `is_pregnant` becomes `false`
- **AND** `due_date` becomes `null`
- **AND** the Pregnancy step is removed from the active step stack

### Requirement: Pregnancy fields persist on the profiles table via Supabase

The user profile SHALL persist `is_pregnant` (boolean, not null, default `false`) and `due_date` (date, nullable) on the `profiles` table. The values MUST be readable through the existing user-profile Riverpod state so any feature can consume them. Row-Level Security policies on `profiles` MUST remain owner-only and unchanged.

#### Scenario: Persistence after onboarding completes
- **WHEN** the user finishes onboarding having answered Pregnancy=Yes with a due date
- **THEN** the `profiles` row for that user has `is_pregnant=true` and `due_date` equal to the picked date
- **AND** RLS on `profiles` continues to allow only the owning user to read/write that row

#### Scenario: Riverpod state exposes the new fields
- **WHEN** any feature reads the user-profile provider after the values are persisted
- **THEN** the exposed profile object includes `isPregnant` and `dueDate` matching what was saved

### Requirement: Macro/calorie calculator applies trimester-based adjustment

The macro/calorie calculator SHALL read `is_pregnant` and `due_date` and, when `is_pregnant=true`, derive the current trimester from the due date and apply the following adjustments on top of the baseline result: T1 = +0 kcal/day, T2 = +340 kcal/day, T3 = +450 kcal/day. Protein target MUST increase by +25 g/day across T2 and T3 only. Trimester is derived as `weeksPregnant = 40 − ((dueDate − today) / 7 days)`, clamped to `[0, 40]`, classified as T1 if `<14w`, T2 if `14–27w` inclusive of 14w / exclusive of 28w, and T3 if `≥28w`.

#### Scenario: T2 user gets +340 kcal and +25 g protein
- **WHEN** `is_pregnant=true` and the due date is 120 days from today (≈ 22.9 weeks pregnant)
- **THEN** the computed daily kcal target is the baseline kcal + 340
- **AND** the computed daily protein target is the baseline protein + 25 g

#### Scenario: T1 user gets no adjustment
- **WHEN** `is_pregnant=true` and the due date is 280 days from today (0 weeks pregnant)
- **THEN** the computed daily kcal target equals the baseline kcal
- **AND** the computed daily protein target equals the baseline protein

#### Scenario: T3 user gets +450 kcal and +25 g protein
- **WHEN** `is_pregnant=true` and the due date is 14 days from today (≈ 38 weeks pregnant)
- **THEN** the computed daily kcal target is the baseline kcal + 450
- **AND** the computed daily protein target is the baseline protein + 25 g

#### Scenario: is_pregnant=false applies no adjustment
- **WHEN** `is_pregnant=false`
- **THEN** the macro/calorie targets equal the baseline values regardless of any `due_date`

#### Scenario: Trimester boundary T1 → T2
- **WHEN** the due date is exactly 14 weeks away (weeks pregnant = 26.0)
- **THEN** the user is classified as T2 and gets +340 kcal / +25 g protein

#### Scenario: Trimester boundary just below T2 stays in T1
- **WHEN** the due date corresponds to weeks pregnant = 13 weeks 6 days (i.e. 13.857w)
- **THEN** the user is classified as T1 and no kcal/protein adjustment applies

> Note: the Notion task wording ("due_date 14 weeks away → T1; 13 weeks 6 days away → T2") describes weeks-until-due, which is the inverse of weeks-pregnant. Boundaries above are stated in weeks-pregnant; weeks-until-due `>26w` means weeks-pregnant `<14w` (T1).

### Requirement: Medical disclaimer shown when pregnancy is active

A non-blocking medical disclaimer with the text "Targets are estimates, consult your healthcare provider" (localized ES + EN) SHALL be shown on the Pregnancy step and again in Settings → Profile whenever `is_pregnant=true`. The disclaimer MUST NOT block continuation of the flow.

#### Scenario: Disclaimer visible on Pregnancy step
- **WHEN** the Pregnancy step is rendered
- **THEN** the disclaimer is visible on the step

#### Scenario: Disclaimer visible in Settings when pregnant
- **WHEN** the user opens Settings → Profile and `is_pregnant=true`
- **THEN** the disclaimer is visible inside the profile section

#### Scenario: Disclaimer hidden in Settings when not pregnant
- **WHEN** the user opens Settings → Profile and `is_pregnant=false`
- **THEN** the disclaimer is not shown

### Requirement: Pregnancy can be reviewed and edited from Settings → Profile

Settings → Profile SHALL allow the user to review and edit `is_pregnant` and `due_date` after onboarding, with the same visibility rule (only visible when the saved sex is `Female`). Toggling the value MUST persist immediately to `profiles` and trigger recomputation of macro/calorie targets.

#### Scenario: Female user can edit pregnancy from Settings
- **WHEN** a user whose saved sex is `Female` opens Settings → Profile
- **THEN** controls for `is_pregnant` (and the due-date picker when on) are visible
- **AND** changes save to `profiles` and macros recompute on next app foreground

#### Scenario: Non-Female user does not see pregnancy controls in Settings
- **WHEN** a user whose saved sex is `Male` or `Other` opens Settings → Profile
- **THEN** the pregnancy controls are not rendered

### Requirement: Failed Supabase write keeps local state and surfaces an error

If the Supabase write for the pregnancy fields fails during onboarding, the system SHALL keep local state, surface a non-fatal toast to the user, and retry on next foreground. The onboarding flow MUST NOT advance past the Pregnancy step if this is the only unsaved step.

#### Scenario: Supabase write fails on the Pregnancy step
- **WHEN** the user taps Continue on the Pregnancy step and the Supabase update returns an error
- **THEN** a toast surfaces the failure
- **AND** local state retains the user's selection
- **AND** the onboarding flow does not advance past this step until the write succeeds (retry on next foreground or user action)
