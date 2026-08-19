## Context

The Fresh Start app is a Flutter (Material 3) iOS-first app. Post-onboarding the root is `HomeShell` (`lib/screens/home_shell.dart`) — an M3 `NavigationBar` with four tabs (Today / Diary / Insights / Account). The "Home" the Notion task refers to is the **Today** tab (`lib/screens/today_screen.dart`).

Crucially, the existing `Log` entry point is **not** a bottom-pinned sticky button as the Notion task assumes — it is a centered `FloatingActionButton.extended` on Today that calls `showLogSheet(context)` (`lib/screens/log_sheet.dart`). That sheet offers four mock options (Photo meal · Quick add · Activity · Weigh in), each pushing a mock screen. The `Photo meal` option pushes `PhotoMealScreen` (`lib/screens/log/photo_meal_screen.dart`): a fake viewfinder + shutter with a 1.5s "Analyzing…" overlay that then `pushReplacement`s to `MealConfirmScreen(initialItems, bitesCost: 1, sourceLabel: ...)` — the screen that, in the real Log flow, shows a "Save meal (1 Bite)" action.

Theme tokens live in `lib/theme/` (`app_colors.dart`, `app_spacing.dart`, `app_text_styles.dart`, `app_theme.dart` via `flex_color_scheme`). The joy-pink token **already exists** as `AppColors.joy = Color(0xFFFF7991)` (and `AppColors.joyContainer`), so the Notion "add the token if missing" step is already satisfied. Success/danger tokens exist as `AppColors.success` (`#2A8665`) and `AppColors.danger` (`#E5484D`); ink is `AppColors.ink` (`#0B0F14`).

`flutter_riverpod: ^3.3.1` is a dependency and some screens are `ConsumerStatefulWidget` (e.g. `MealConfirmScreen`), but the Log sheet and capture mock currently use plain `StatefulWidget`/`setState`. There is **no localization scaffolding**: no `flutter_localizations`/`intl`/`gen-l10n` in `pubspec.yaml`, no `lib/l10n/`, no `.arb` files; every existing UI string is inline English. The prior `add-pregnancy-onboarding-step` change shipped inline-EN and deferred l10n.

Locked constraints (workspace docs): Flutter + Material 3 + Riverpod 3 (Notifier API); theming via `flex_color_scheme` with the locked palette, no hardcoded colors except where a literal hex is dictated by the task; iOS-first, no Android code; no new packages without justification; no Bites/monetization impact; no `analyze-meal` change. This flow is a prototype: no AI, no persistence, no network.

## Goals / Non-Goals

**Goals:**
- Add a `Can I?` entry point on Today, joy-pink, paired with and above the existing `Log` affordance, matching its shape/elevation/typography.
- Open a Material 3 modal bottom sheet with two localized items (image / manual entry); the `Can I?` label itself stays hardcoded English.
- Reuse the existing photo-capture mock for the image path and route its confirmation to the verdict screen (not to meal-confirm/save).
- A manual-entry screen with a single text input and a Continue gated on non-whitespace content; the text stays in memory only.
- A full-screen verdict screen with a fixed-on-entry, injectable, uniform 50/50 outcome; green check "yes" / red X "no"; white close (X) and white/dark-ink Continue; both dismiss the whole flow to Home.
- Zero Bites mutation, zero persistence, zero network; widget + unit test coverage.

**Non-Goals:**
- Any real analysis (`analyze-meal` / OpenAI), Bites debit/refund, Supabase writes, local storage, HealthKit, Android code, new dependencies.
- Converting the existing `Log` FAB into a bottom-pinned sticky button, or restructuring Today's layout beyond what is needed to add the `Can I?` control.
- Refactoring the existing Log capture flow beyond the minimal parameterization needed to route image-confirm to the verdict (Decision 3).
- Reusing the meal-confirm/save screen (`MealConfirmScreen`) — it is explicitly bypassed because it carries a Bites cost and a save action.

## Decisions

### 1. Add a second FAB stacked on top of the existing `Log` FAB (CONFIRMED)

**Decision (confirmed by change owner):** Add `Can I?` as a second FAB-styled control rendered directly above the existing `Log` extended FAB, reusing the FAB's shape/elevation/typography in joy-pink, with the design-system stack gap (`AppSpacing`) between them and `SafeArea`/bottom-inset handling. Concretely: render a bottom-anchored vertical `Column` of two FAB-styled controls in Today's `floatingActionButton` slot, `Can I?` on top of `Log`. The existing Log FAB is NOT restructured into a sticky button.

**Rationale:** The Notion AC says "sticky CTA … above the existing Log button." The repo has no sticky Log button — Log is a centered extended FAB. The owner confirmed the intent is satisfied by an extra FAB stacked above the Log FAB, keeping the change small and avoiding a Log-UX restructure.

**Alternatives considered:**
- Convert both into genuinely bottom-pinned sticky buttons inside Today's body (literal AC wording). Rejected by the owner — restructures the existing Log UX for a prototype.

### 2. New `lib/features/can_i/` feature folder

**Decision:** Create a self-contained feature folder per the Notion key-files hint and the Frontend-conventions "one folder per feature" rule:
- `presentation/can_i_button.dart` — the joy-pink control
- `presentation/can_i_bottom_sheet.dart` — `showCanISheet(context)` + sheet body
- `presentation/manual_entry_screen.dart`
- `presentation/verdict_screen.dart`
- `application/verdict_controller.dart` — Riverpod Notifier exposing the chosen `Verdict`
- `application/random_provider.dart` — a `Provider<Random>` overridable in tests
- `domain/verdict.dart` — sealed/`enum`-style `Verdict { yes, no }`

**Rationale:** Matches the Notion layout and the conventions doc. Note the rest of the repo currently lives under `lib/screens/...`, not `lib/features/...` — this introduces the conventions-doc layout for new code rather than retrofitting existing code (consistent with not doing a repo-wide refactor here). **Flagged as a minor inconsistency to confirm** (alternative: place under `lib/screens/can_i/` to match the dominant existing layout).

### 3. Parameterize the capture mock's post-confirm destination instead of duplicating it (CONFIRMED)

**Decision (confirmed by change owner):** Reuse `PhotoMealScreen` for the image path by adding an optional post-capture callback / destination parameter (e.g. `onConfirmed` or an `onCaptured` builder), defaulting to today's behavior (`pushReplacement` to `MealConfirmScreen`). The `Can I?` image path passes a destination that `pushReplacement`s to `VerdictScreen` instead. The fake viewfinder, shutter, analyzing overlay, and any plate asset are reused unchanged.

**Rationale:** The Notion task says "reuse the exact same fake capture mock … do not duplicate the asset," but `PhotoMealScreen` today *hardcodes* its destination to `MealConfirmScreen` (which carries `bitesCost: 1` and a Save action — both forbidden here). A literal verbatim reuse is therefore impossible without this seam. A single optional parameter is the smallest change that satisfies "reuse, don't duplicate" while keeping the existing Log flow byte-for-byte unchanged via the default.

**Alternatives considered:**
- Copy `PhotoMealScreen` into the feature folder. Rejected — duplicates the asset/widget, directly against the Notion instruction.
- Have the image option route to `MealConfirmScreen` and intercept its confirm. Rejected — `MealConfirmScreen` is a Bites-debiting save surface; reusing it risks the exact "accidentally consume Bites / call analyze-meal" failure the task warns about.

### 4. Verdict outcome: fixed-on-entry, via an injectable `Random` behind Riverpod

**Decision:** `verdict_controller.dart` is a Riverpod `Notifier<Verdict>` whose `build()` reads `randomProvider` and returns `random.nextBool() ? Verdict.yes : Verdict.no` exactly once. `VerdictScreen` reads the provider; because the value is computed in `build()` and not recomputed, it is stable for the screen's lifetime. Tests override `randomProvider` with a seeded `Random` (or a fake returning a fixed bool).

**Rationale:** Satisfies "uniform 50/50, decided on entry, doesn't change while visible, overridable in tests" and the Riverpod-3 convention. Keeping `Random` in a provider (not constructed inline in the widget) is what makes `image_flow_to_yes` / `image_flow_to_no` deterministic.

**Alternatives considered:** Holding the outcome in widget `State` seeded in `initState`. Works, but injecting `Random` via Riverpod is the convention-aligned and more testable choice.

### 5. Dismiss the whole flow with `popUntil((r) => r.isFirst)` and an app-bar-less close

**Decision:** `VerdictScreen` is pushed as a `fullscreenDialog: true` route. Both the top-left white close (X) and the white/dark-ink `Continue` button call `Navigator.of(context).popUntil((r) => r.isFirst)`, which tears down the verdict route, the manual-entry route, and any sheet route below it, landing on Home. A `PopScope`/`WillPopScope` maps the system back gesture to the same Close behavior.

**Rationale:** Directly implements AC 9 and the QA risk "forgetting to pop all routes leaves the sheet underneath." `isFirst` is robust regardless of how many routes (sheet, manual entry) are stacked beneath. The bottom sheet is dismissed before pushing forward where possible (the existing Log sheet already pops itself before routing — `can_i_bottom_sheet` mirrors that), so in practice the verdict sits above at most the manual-entry route, but `popUntil(isFirst)` is correct either way.

### 6. Colors come from `AppColors` tokens, not raw hex literals

**Decision:** Use `AppColors.joy`, `AppColors.success`, `AppColors.danger`, and `AppColors.ink` rather than re-typing hex values, since all four already exist and map exactly to the task's `#FF7991` / `#2A8665` / `#E5484D` / `#0B0F14`. This honors the conventions-doc "never hardcoded colors" rule.

**Rationale:** The hex values in the Notion task already exist as named tokens; using them keeps the locked-palette single-source-of-truth intact.

### 7. Localization: ship English-only inline strings now (CONFIRMED)

**Decision (confirmed by change owner):** Ship all flow strings as inline English now (sheet items, manual-entry label, verdict headers, Continue). The `Can I?` label stays hardcoded English regardless. No `flutter_localizations`/`gen-l10n`/`.arb` scaffolding is wired in this change. A follow-up change is needed to add ES (and l10n scaffolding) before the "ES + EN day 1" rule is satisfied.

**Rationale:** The repo has zero l10n scaffolding and the prior `add-pregnancy-onboarding-step` change set the inline-EN precedent. The owner explicitly chose English-only for this prototype to keep scope tight. This means the Notion ES+EN acceptance criterion is intentionally deferred, not met, for this change.

## Risks / Trade-offs

- **Notion assumes a sticky Log button; repo has a Log FAB.** → Implement against the real FAB (Decision 1) and surface the layout interpretation for confirmation; do not silently restructure Today.
- **"Reuse the capture mock verbatim" is impossible as written** (it hardcodes a Bites-debiting destination). → Add one optional destination param (Decision 3); default path keeps the existing Log flow identical.
- **Accidentally consuming Bites / calling analyze-meal via the reused asset** (explicit Notion risk). → Route the image path to `VerdictScreen`, never to `MealConfirmScreen`; add the `no_network_no_op` and `no_bites_balance_unchanged` tests asserting no client is invoked and the balance is unchanged.
- **Two stacked FAB-style controls + safe-area on notched devices / iPad** (Notion risk). → Use `SafeArea`/bottom inset and `AppSpacing` gaps; add a safe-area widget test.
- **Bottom-sheet animation conflicting with the full-screen verdict push** (Notion risk). → Pop the sheet before routing forward (mirroring the existing `_LogSheet` pattern that captures the parent navigator and pops first), then push the verdict as a fullscreen dialog.
- **Localization gap** → the flow may ship EN-only if the inline-EN interim is chosen, which technically violates the Notion ES+EN AC. Explicitly flagged; user decides (Open Questions).
- **WCAG AA contrast of white Continue button on red/green** (Notion risk). → White (`#FFFFFF`) surface with `#0B0F14` ink easily passes AA on both backgrounds; verify in manual QA.

## Migration Plan

Not applicable — client-only, additive, no schema or backend change. Feature is self-contained under `lib/features/can_i/` plus a minimal edit to Today and an optional param on `PhotoMealScreen`. Rollback = revert the change; the default `PhotoMealScreen` behavior is preserved, so the existing Log flow is unaffected at all times.

## Open Questions

_All blocking questions were resolved by the change owner:_

- **Localization scope — RESOLVED:** Ship English-only inline strings now; defer ES + l10n scaffolding to a follow-up (Decision 7). The Notion ES+EN AC is intentionally deferred for this change.
- **Home layout — RESOLVED:** Add a second `Can I?` FAB stacked above the existing `Log` FAB; no Log-UX restructure (Decision 1).
- **Capture mock reuse — RESOLVED:** Parameterize `PhotoMealScreen`'s post-capture destination; default behavior unchanged (Decision 3).
- **Feature folder location (non-blocking):** Using `lib/features/can_i/` per the Notion key-files list, even though the dominant existing repo layout is `lib/screens/...`. Raise a layout-alignment task separately if the team prefers consistency with `lib/screens/`.
- **`verdict_distribution` test placement (non-blocking):** Unit-test the controller/`Random` 1000× (fast, deterministic) rather than a widget test — the intended reading of the Notion test case.
