## 1. Pre-flight verification

- [x] 1.1 Decisions confirmed by change owner: (a) **English-only inline strings**, ES deferred to a follow-up; (b) **add a second `Can I?` FAB stacked on top of the existing `Log` FAB** (no Log-UX restructure); (c) **parameterize the capture mock's destination** (Decision 3 approved). Feature folder stays `lib/features/can_i/`.
- [x] 1.2 Re-read `lib/screens/today_screen.dart`, `lib/screens/log_sheet.dart`, and `lib/screens/log/photo_meal_screen.dart` to confirm the exact Log FAB site and the capture-mock destination before editing.
- [x] 1.3 Confirm `AppColors.joy` (`#FF7991`), `AppColors.success` (`#2A8665`), `AppColors.danger` (`#E5484D`), and `AppColors.ink` (`#0B0F14`) exist in `lib/theme/app_colors.dart` (already verified) — no token addition needed.

## 2. Domain & application (Riverpod)

- [x] 2.1 Add `lib/features/can_i/domain/verdict.dart` defining `enum Verdict { yes, no }` (or a sealed type).
- [x] 2.2 Add `lib/features/can_i/application/random_provider.dart` exposing a `Provider<Random>` (default `Random()`), overridable in tests.
- [x] 2.3 Add `lib/features/can_i/application/verdict_controller.dart` — a Riverpod `Notifier<Verdict>` whose `build()` reads `randomProvider` and returns `random.nextBool() ? Verdict.yes : Verdict.no` once (stable for the screen lifetime).

## 3. Can I? entry point on Home (Today)

- [x] 3.1 Add `lib/features/can_i/presentation/can_i_button.dart` as a FAB mirroring the Log FAB styling (shape/elevation/typography) but with `AppColors.joy` background, white text, and the hardcoded English label `Can I?`.
- [x] 3.2 Render Today's `floatingActionButton` as a bottom-anchored vertical `Column` with the new `Can I?` FAB stacked directly on top of the existing `Log` extended FAB, with an `AppSpacing` gap and `SafeArea`/bottom-inset handling so both stay reachable and unclipped (per Decision 1). Do not restructure the Log FAB. Tapping `Can I?` calls `showCanISheet(context)`.

## 4. Bottom sheet

- [x] 4.1 Add `lib/features/can_i/presentation/can_i_bottom_sheet.dart` with `showCanISheet(context)` using `showModalBottomSheet` (`showDragHandle: true`, rounded top via `AppSpacing.radiusLg`, scrim, slide-up), mirroring the parent-navigator-capture/pop pattern used by `_LogSheet`.
- [x] 4.2 Render exactly two list items in English: `Add via image` and `Add via manual entry`.
- [x] 4.3 Wire `Add via image` to the reused capture mock (§5) and `Add via manual entry` to push `ManualEntryScreen` (§6). Ensure tapping the scrim dismisses with no navigation and Home unchanged.

## 5. Image path — reuse the capture mock

- [x] 5.1 Parameterize `lib/screens/log/photo_meal_screen.dart` with an optional post-capture destination (e.g. `onConfirmed`/destination builder) that defaults to the current `pushReplacement` to `MealConfirmScreen` — leaving the existing Log flow byte-for-byte unchanged.
- [x] 5.2 From the `Add via image` option, present `PhotoMealScreen` with the destination set to `pushReplacement` into `VerdictScreen` (never `MealConfirmScreen`); reuse the same viewfinder/shutter/overlay/asset unchanged.

## 6. Manual entry screen

- [x] 6.1 Add `lib/features/can_i/presentation/manual_entry_screen.dart`: a single `TextField` (label "What are you about to eat?"), a close affordance (X / back), and a `Continue` button.
- [x] 6.2 Enable `Continue` only when the input has ≥ 1 non-whitespace character (empty → disabled; single space → disabled; `a` → enabled).
- [x] 6.3 On `Continue`, route to `VerdictScreen` via the shared `showVerdict(context)` helper (push); the typed text lives only in the screen's `TextEditingController` — no store/DB/local write.

## 7. Verdict screen

- [x] 7.1 Add `lib/features/can_i/presentation/verdict_screen.dart` as a `fullscreenDialog: true` route that reads `verdictControllerProvider` (outcome fixed on entry).
- [x] 7.2 Render `yes`: `AppColors.success` background, large centered white check icon, header "Yes, you can". Render `no`: `AppColors.danger` background, large centered white X icon, header "No, you can't".
- [x] 7.3 Add a top-left white close (X) and a bottom-pinned `Continue` button with white background + `AppColors.ink` (`#0B0F14`) text regardless of outcome.
- [x] 7.4 On both close (X) and `Continue`, call `Navigator.of(context).popUntil((r) => r.isFirst)` to dismiss the verdict + manual-entry + any sheet route, landing on Home.
- [x] 7.5 Wrap in `PopScope` so the system back gesture is treated as Close (dismiss to Home).

## 8. Strings (English-only this change per owner direction)

- [x] 8.1 Ship all flow strings as inline English (sheet items, manual-entry label, verdict headers, `Continue`). Do NOT wire `flutter_localizations`/`gen-l10n`/`.arb` in this change.
- [x] 8.2 Do NOT add a localization key for the `Can I?` label — keep it hardcoded English.
- [ ] 8.3 File a follow-up task to wire localization + add Spanish copy (content-owner sign-off) before the "ES + EN day 1" rule is satisfied. _(Not yet filed — surfaced to the change owner in the apply summary.)_

## 9. Tests (mirrors Notion Test Cases / TDD scenarios)

- [x] 9.1 `home_renders_two_sticky_buttons` — Home shows both `Can I?` (joy-pink, top) and `Log` (green, below), stacked and reachable.
- [x] 9.2 `can_i_button_opens_bottom_sheet` — tapping `Can I?` shows the modal sheet with a drag handle and the two items.
- [x] 9.3 `image_flow_to_yes` / `image_flow_to_no` — from the sheet, image option → mock plate → confirm → verdict; with `randomProvider` overridden to `true`, background `#2A8665` + check + "Yes, you can"; with `false`, background `#E5484D` + X + "No, you can't".
- [x] 9.4 `manual_entry_flow` — manual entry → type `paella` → Continue enabled → verdict shown.
- [x] 9.5 `manual_entry_empty_disables_continue` — empty disabled; single space disabled; `a` enabled.
- [x] 9.6 `continue_dismisses_to_home` / `close_x_dismisses_to_home` / `back_button_during_verdict` — each leaves the user on Home with no sheet or manual-entry route remaining.
- [x] 9.7 `bottom_sheet_dismiss_by_scrim` — tapping the scrim dismisses with no navigation; Home unchanged.
- [x] 9.8 `verdict_distribution` — compute the outcome 1000× with a non-seeded `Random`; yes/no counts each within ±5% of 500.
- [x] 9.9 English strings — assert the sheet items, manual-entry label, verdict header, and Continue render their English strings, and that the `Can I?` label is the hardcoded English literal. _(ES locale assertions are out of scope this change per §8.)_
- [ ] 9.10 `safe_area_bottom` — on a device with a home indicator, both controls sit above the safe-area inset (no clipping). _(Not automated: SafeArea/`floatingActionButton` insetting is in place, but a pixel-precise inset assertion is left to manual QA §10.1. The Scaffold positions the FAB column above the bottom inset by default.)_
- [x] 9.11 `no_bites_balance_unchanged` — runs the full image→verdict→dismiss flow and asserts the Bites balance is identical before and after (no debit). _Partial:_ the "no Supabase/OpenAI client invoked" guarantee is structural (the flow constructs no client and never touches `analyze-meal`); a dedicated network-spy assertion is not added, so the no-network claim is verified by construction + manual QA §10.8 rather than an automated spy.

## 10. Manual QA verification (mirrors Notion QA Notes)

- [ ] 10.1 On Home, confirm `Can I?` (pink) sits directly above `Log` (green), both reachable and safe-area-correct (incl. notched device + iPad).
- [ ] 10.2 Tap `Can I?` → sheet slides up smoothly, drag handle visible, two localized options.
- [ ] 10.3 Image path → fake plate appears (same as Log) → confirm → verdict; repeat 5–10× and confirm both green and red appear.
- [ ] 10.4 Manual path → type `pizza` → Continue → verdict.
- [ ] 10.5 On the verdict screen, verify the white Continue button on both red and green (WCAG AA contrast), large centered check (green) / X (red), and the top-left close X.
- [ ] 10.6 Continue → back to Home with no residual overlay; X → back to Home with no residual overlay.
- [ ] 10.7 Confirm all flow strings render in English and the `Can I?` label is English. _(ES verification deferred to the localization follow-up.)_
- [ ] 10.8 Confirm the Bites balance number is identical before and after the entire flow (no debit); double-check no `analyze-meal`/network call fires from the reused asset.

## 11. Pre-merge checks

- [x] 11.1 `openspec validate can-i-verdict-flow --strict` passes.
- [x] 11.2 `flutter analyze` is clean and `flutter test` passes on a clean checkout.
- [x] 11.3 Confirm the existing Log flow (Photo meal → MealConfirm → Save) is unchanged by the `PhotoMealScreen` parameterization.
- [ ] 11.4 Update Notion task `FSA-7` to the appropriate status and link the merged PR.
