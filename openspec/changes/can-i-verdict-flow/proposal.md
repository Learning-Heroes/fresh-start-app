Source: https://www.notion.so/10d6525fcbcc414c862a33307f954868 (FSA-7 · `[Frontend] — Add "Can I?" sticky button on Home with 50/50 verdict flow`)

## Why

We want to validate whether a binary "can I eat this?" verdict pattern (full-screen green = yes / red = no) feels satisfying to the 3Fs TestFlight audience *before* investing in a real `analyze-meal`-backed integration. This change ships a lightweight, no-cost prototype of that experience layered on top of the existing Home flow. It is a UX exploration only: no real AI call, no Bites consumption, no persistence.

## What Changes

- Add a secondary `Can I?` entry point on Home, rendered in joy-pink (`#FF7991`) and visually paired with the existing green `Log` action, using the same shape / elevation / typography.
- The `Can I?` label is hardcoded English in both ES and EN locales (intentional product decision — single-question UX). No localization key is added for it.
- Tapping `Can I?` opens a Material 3 `showModalBottomSheet` (drag handle, rounded top, scrim, slide-up) with exactly two list items: `Add via image` and `Add via manual entry`.
- `Add via image` reuses the existing Log photo-capture mock (same fake viewfinder/shutter/asset, same transitions) and, on confirm, routes to the verdict screen — **not** to the existing meal-confirm/save screen.
- `Add via manual entry` pushes a screen with a single text input ("What are you about to eat?"), a close affordance, and a Continue button that is enabled only when the input has ≥ 1 non-whitespace character. The typed text is held in memory only and never stored.
- Add a full-screen **verdict screen** that, on entry, picks a uniform 50/50 outcome via `Random.nextBool()` (fixed for the screen's lifetime): `yes` → success-green `#2A8665` background, centered white check, header "Yes, you can"; `no` → danger-red `#E5484D` background, centered white X, header "No, you can't". A top-left white close (X) and a bottom white-background / dark-ink (`#0B0F14`) `Continue` button both dismiss the entire flow back to Home.
- **English-only for this change (CONFIRMED):** all flow strings ship as inline English. The repo has no l10n scaffolding today, so Spanish localization and `gen-l10n`/`.arb` wiring are intentionally deferred to a follow-up. The `Can I?` label is hardcoded English regardless.
- Add a new `lib/features/can_i/` feature folder (button, bottom sheet, manual-entry screen, verdict screen, verdict controller, verdict domain type), plus an injectable `Random` so the outcome is overridable in tests.

No `analyze-meal` / OpenAI call, no Bites debit or balance change, no Supabase write, no local persistence, no HealthKit, no Android-specific code, no new dependencies.

## Capabilities

### New Capabilities

- `can-i-verdict-flow`: The `Can I?` Home entry point, its bottom sheet (image / manual entry), the manual-entry screen, and the full-screen randomized 50/50 verdict screen — including the no-persistence / no-Bites / no-network guarantees and the dismiss-to-Home navigation behavior.

### Modified Capabilities

<!-- None: no existing spec in openspec/specs/ covers Home, Log, or meal capture, so there is no requirement-level spec to modify. -->

## Impact

- **Flutter client** — new `lib/features/can_i/` folder; an edit to the Home surface that today renders the `Log` entry point (`lib/screens/today_screen.dart`, which exposes Log as an extended FAB via `showLogSheet` in `lib/screens/log_sheet.dart` — see design.md for how `Can I?` is sited relative to it); reuse/parameterization of the existing photo-capture mock (`lib/screens/log/photo_meal_screen.dart`).
- **Theme** — the joy-pink token already exists as `AppColors.joy` (`lib/theme/app_colors.dart`); no token addition needed (the Notion "add it if missing" step is already satisfied).
- **Localization** — English-only for this change (confirmed). The repo has **no** l10n scaffolding (no `flutter_localizations`/`intl`/`gen-l10n`, no `lib/l10n/`, no `.arb` files; all existing UI strings are inline English), and Spanish is intentionally deferred to a follow-up. This means the Notion ES+EN acceptance criterion is knowingly not met by this change.
- **Tests** — new widget tests for the button, sheet, manual entry, and verdict; unit test for the 50/50 distribution and the injectable `Random` override.
- **Locked decisions respected** — Flutter + Material 3 + Riverpod 3, iOS-first, no Bites/monetization impact, no `analyze-meal` change, no new packages.
- **No impact on** — Bites balance/economics, `analyze-meal` Edge Function, Supabase tables/storage, RevenueCat.

## Dependencies

- **Blocked by**: The existing Log photo-capture mock must be present and reusable. _Verified in repo_: `lib/screens/log/photo_meal_screen.dart` (fake viewfinder + shutter + 1.5s analyzing overlay) exists, but it hardcodes a `pushReplacement` to `MealConfirmScreen`. Reusing it for the verdict path requires a small parameterization of its post-capture destination (see design.md) — it cannot be reused literally verbatim without that change.
- **Resolved (decision, not infra):** Localization scaffolding for ES + EN does not exist in the repo. Decision: ship English-only inline strings now and defer ES + `gen-l10n`/`.arb` wiring to a follow-up change (mirrors the prior `add-pregnancy-onboarding-step` choice).
- **Blockers**: None known. No backend or infra dependencies (Notion Dependencies section: "Blockers: None").
- **Follow-up (not blocking this change):** A separate change must wire localization and add Spanish copy (content-owner sign-off) to satisfy the workspace "ES + EN day 1" rule.

## References

- Notion task (source): https://www.notion.so/10d6525fcbcc414c862a33307f954868
- How this workspace works: https://www.notion.so/36bbd3bd193b81768eb8d0810a39ba76
- Frontend conventions: https://www.notion.so/36bbd3bd193b8140af67c920b525343e
- Architecture overview: https://www.notion.so/36bbd3bd193b8175bdc2e429acd3529d
- Design System: https://www.notion.so/aa4a43e9c008464c9bc8ca0c23b817d9
- Brand Book: https://www.notion.so/c4b36996b9e14f86a75107a8fc7070ab
