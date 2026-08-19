## ADDED Requirements

### Requirement: Can I? entry point on Home paired with Log

Home SHALL render a secondary `Can I?` entry point visually paired with the existing `Log` action and positioned directly above it, with a consistent gap matching the design system's stack spacing. The `Can I?` control MUST use the same shape, elevation, and typography as the `Log` control. Both controls MUST remain reachable while Home content scrolls and MUST respect the bottom safe-area inset (no clipping on devices with a home indicator).

> Implementation note: in the current repo the `Log` action is an extended FAB on Today (`showLogSheet`), not a bottom-pinned button as the Notion task assumes. The `Can I?` control is sited relative to that actual `Log` affordance — see design.md Decision 1.

#### Scenario: Both entry points are visible and stacked
- **WHEN** Home is opened
- **THEN** both the `Can I?` control (joy-pink, on top) and the `Log` control (green, below) are visible and stacked
- **AND** the `Can I?` control sits above the `Log` control with the design-system stack gap

#### Scenario: Entry points respect the bottom safe area
- **WHEN** Home is rendered on a device with a home indicator
- **THEN** both controls sit above the safe-area inset and are not clipped

### Requirement: Can I? control styling and hardcoded label

The `Can I?` control SHALL use the joy-pink color token `#FF7991` (`AppColors.joy`) as its background with white text. Its label MUST always read exactly `Can I?` in English in both the ES and EN locales; no localization key SHALL be added for this label.

#### Scenario: Joy-pink styling
- **WHEN** the `Can I?` control is rendered
- **THEN** its background is `#FF7991` and its text is white
- **AND** its shape, elevation, and typography match the `Log` control

#### Scenario: Label stays English in EN locale
- **WHEN** the app locale is English
- **THEN** the control label reads exactly `Can I?`

#### Scenario: Label stays English in ES locale
- **WHEN** the app locale is Spanish
- **THEN** the control label still reads exactly `Can I?` (not localized)

### Requirement: Can I? opens a Material 3 bottom sheet with two entry points

Tapping `Can I?` SHALL open a Material 3 `showModalBottomSheet` with a drag handle, rounded top corners, a soft slide-up animation, and a scrim. The sheet MUST contain exactly two list items, rendered in English for this change: `Add via image` and `Add via manual entry`. (Spanish labels `Añadir mediante imagen` / `Añadir mediante entrada manual` are deferred with the rest of localization — see the English-only requirement below.) Dismissing the sheet via the scrim MUST NOT navigate anywhere and MUST leave Home unchanged.

#### Scenario: Sheet appears with two items
- **WHEN** the user taps `Can I?`
- **THEN** a modal bottom sheet slides up with a drag handle and rounded top corners
- **AND** it shows exactly two items: `Add via image` and `Add via manual entry`

#### Scenario: Tapping the scrim dismisses without navigating
- **WHEN** the bottom sheet is open and the user taps outside it (on the scrim)
- **THEN** the sheet dismisses
- **AND** no navigation occurs and Home is unchanged

### Requirement: Image entry reuses the Log capture mock and routes to the verdict

Selecting `Add via image` SHALL reuse the existing Log photo-capture mock (the same fake viewfinder, shutter, asset, and transitions). When the mocked capture is confirmed, the flow MUST proceed to the verdict screen. The flow MUST NOT route to the existing meal-confirm/save screen, MUST NOT debit Bites, and MUST NOT invoke any network client.

#### Scenario: Image flow resolves to a "yes" verdict
- **WHEN** the user selects `Add via image`, the mocked capture appears, and the user confirms it, with the injected `Random` returning `true`
- **THEN** the verdict screen is shown with background `#2A8665`, a centered white check icon, and header "Yes, you can"

#### Scenario: Image flow resolves to a "no" verdict
- **WHEN** the user selects `Add via image`, the mocked capture appears, and the user confirms it, with the injected `Random` returning `false`
- **THEN** the verdict screen is shown with background `#E5484D`, a centered white X icon, and header "No, you can't"

### Requirement: Manual entry screen with a guarded Continue

Selecting `Add via manual entry` SHALL push a screen containing a single text input (label "What are you about to eat?" — English for this change; "¿Qué vas a comer?" deferred with localization), a close affordance (X / back), and a `Continue` button. The `Continue` button MUST be enabled only when the input contains at least one non-whitespace character. Submitting the form MUST proceed to the verdict screen. The typed dish name MUST be passed in memory only and MUST NOT be stored anywhere.

#### Scenario: Continue is disabled until non-whitespace input exists
- **WHEN** the manual entry screen is shown with an empty input
- **THEN** `Continue` is disabled
- **WHEN** the user types a single space
- **THEN** `Continue` remains disabled
- **WHEN** the user types `a`
- **THEN** `Continue` becomes enabled

#### Scenario: Submitting manual entry proceeds to the verdict
- **WHEN** the user types `paella` and taps `Continue`
- **THEN** the verdict screen is shown with a randomized outcome
- **AND** the typed text is not written to any store

### Requirement: Full-screen randomized 50/50 verdict screen

The verdict screen SHALL be full-screen, covering Home, its app bar, and both entry-point controls. On entry it MUST pick its outcome once using a uniform 50/50 probability via `Random.nextBool()` (or equivalent); the chosen value MUST NOT change while the screen is visible. The `Random` MUST be injectable (via Riverpod) so it is overridable in tests.

- For outcome `yes`: the background MUST fill with success `#2A8665`, a large centered white check icon MUST be rendered, and the header MUST read "Yes, you can" (English for this change; "Sí, puedes" deferred with localization).
- For outcome `no`: the background MUST fill with danger `#E5484D`, a large centered white X icon MUST be rendered, and the header MUST read "No, you can't" ("No, no puedes" deferred).

The screen MUST show a top-left white close (X) affordance and a `Continue` button (English; "Continuar" deferred) pinned near the bottom with a white background and dark-ink text (`#0B0F14`) regardless of outcome.

#### Scenario: Outcome is fixed for the screen lifetime
- **WHEN** the verdict screen is entered and the outcome is decided
- **THEN** the displayed outcome does not change while the screen remains visible

#### Scenario: Yes verdict rendering
- **WHEN** the chosen outcome is `yes`
- **THEN** the background is `#2A8665`, a large centered white check icon is shown, and the header reads "Yes, you can"
- **AND** the `Continue` button has a white background with `#0B0F14` text

#### Scenario: No verdict rendering
- **WHEN** the chosen outcome is `no`
- **THEN** the background is `#E5484D`, a large centered white X icon is shown, and the header reads "No, you can't"
- **AND** the `Continue` button has a white background with `#0B0F14` text

#### Scenario: Outcome distribution is approximately 50/50
- **WHEN** the verdict outcome is computed 1000 times with a non-seeded `Random`
- **THEN** the counts of `yes` and `no` are each within ±5% of 500 (sanity check, not a hard equality)

### Requirement: Close and Continue dismiss the entire flow back to Home

Tapping either the top-left close (X) or the `Continue` button on the verdict screen SHALL dismiss the verdict screen AND any bottom sheet or manual-entry route still in the back stack, leaving the user on Home with no residual overlay. A system back gesture on the verdict screen MUST be treated as Close (dismiss to Home). No state from the flow SHALL be retained.

#### Scenario: Continue returns to Home with a clean stack
- **WHEN** the user taps `Continue` on the verdict screen
- **THEN** the user lands on Home
- **AND** no bottom sheet or manual-entry route remains in the back stack

#### Scenario: Close X returns to Home with a clean stack
- **WHEN** the user taps the top-left close (X) on the verdict screen
- **THEN** the user lands on Home
- **AND** no bottom sheet or manual-entry route remains in the back stack

#### Scenario: System back on the verdict screen dismisses to Home
- **WHEN** the user triggers the system back gesture while the verdict screen is visible
- **THEN** the flow is dismissed to Home as if Close had been tapped

### Requirement: Flow performs no persistence, no Bites mutation, and no network calls

The entire `Can I?` flow SHALL NOT consume Bites, call Supabase, call `analyze-meal` or any OpenAI endpoint, or write to local storage. The Bites balance UI on Home MUST look identical before and after the flow. The flow MUST complete end-to-end with no network connectivity.

#### Scenario: Bites balance unchanged
- **WHEN** the Bites balance is captured before the flow and again after returning to Home
- **THEN** the two values are identical

#### Scenario: No network clients are invoked
- **WHEN** the flow runs from `Can I?` through to dismissal with network disabled
- **THEN** the flow completes successfully
- **AND** no Supabase or OpenAI client is invoked at any point

### Requirement: Flow ships English strings now; ES deferred

For this change, all user-facing strings in the flow — the two sheet items, the manual-entry input label, the verdict headers, and the `Continue` button — SHALL be rendered in English as inline strings. The literal `Can I?` control label MUST also stay hardcoded English. Spanish localization and l10n scaffolding are intentionally out of scope for this change and tracked as a follow-up (the repo has no l10n scaffolding today). The flow MUST NOT introduce a localization key for the `Can I?` label.

> Decision (confirmed by change owner, see design.md Decision 7): English-only inline strings now. The Notion ES+EN acceptance criterion is intentionally deferred for this prototype change.

#### Scenario: Flow strings render in English
- **WHEN** the flow is exercised
- **THEN** the sheet items ("Add via image", "Add via manual entry"), the manual-entry label ("What are you about to eat?"), the verdict headers ("Yes, you can" / "No, you can't"), and the `Continue` button render in English

#### Scenario: Can I? label is hardcoded English
- **WHEN** the `Can I?` control is rendered in any locale
- **THEN** its label reads exactly `Can I?`
- **AND** no localization key exists for it

### Requirement: New screens follow Riverpod 3 conventions and are covered by tests

The new screens and widgets SHALL follow the Riverpod 3 (Notifier API) conventions from the Frontend conventions doc, with the verdict outcome exposed through a Riverpod provider initialized from an injectable `Random`. The new screens/widgets MUST be covered by widget tests, and the outcome selection MUST be covered by a unit test using the overridable `Random`.

#### Scenario: Verdict outcome is provided via Riverpod with overridable Random
- **WHEN** a test overrides the injected `Random` provider with a seeded value
- **THEN** the verdict controller yields the deterministic outcome for that seed

#### Scenario: Screens have widget-test coverage
- **WHEN** the test suite runs
- **THEN** widget tests exist covering the `Can I?` entry point, the bottom sheet, the manual-entry screen, and the verdict screen
