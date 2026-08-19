## ADDED Requirements

### Requirement: Full-screen verdict screen is removed
The application SHALL NOT contain or render the full-screen green/red verdict
screen. `lib/features/can_i/presentation/verdict_screen.dart`, the `VerdictScreen`
widget, and the `showVerdict` helper SHALL be deleted, with no debug flag and no
fallback route retaining them.

#### Scenario: No source reference remains
- **WHEN** the repository is searched for `VerdictScreen` or `showVerdict`
- **THEN** no file under `lib/` or `test/` references either identifier

#### Scenario: Neither entry path renders it
- **WHEN** the user completes either the image or the manual-entry path of the `Can I?` flow
- **THEN** no route with a solid `#2A8665` or `#E5484D` background is pushed

### Requirement: Both entry paths open the review screen
Both `Can I?` entry paths SHALL navigate to `CanIReviewScreen`, presented as a
full-screen route with a close affordance in the top-left of its app bar. Each
path SHALL replace its originating route so the review screen sits directly on
top of Home.

#### Scenario: Image path opens the review screen
- **WHEN** the user taps `Can I?` on Home, chooses `Add via image`, and confirms the mock plate
- **THEN** `CanIReviewScreen` is shown with the mock detected item list, an add-item row, the verdict result card, the macro summary, and both CTAs

#### Scenario: Manual path opens the review screen
- **WHEN** the user taps `Can I?`, chooses `Add via manual entry`, types `paella`, and taps Continue
- **THEN** `CanIReviewScreen` is shown with one item named `paella`

#### Scenario: Review screen sits directly on Home
- **WHEN** `CanIReviewScreen` is visible via either path
- **THEN** the route beneath it is Home — neither the capture mock nor the manual-entry screen remains in the stack

### Requirement: Block order
`CanIReviewScreen` SHALL present its blocks in exactly this top-to-bottom order:
app bar with title and close affordance, item list, add-item row, verdict result
card, macro summary, and a bottom CTA row.

#### Scenario: Vertical order on screen
- **WHEN** `CanIReviewScreen` is rendered
- **THEN** the vertical position of the item list is above the add-item row, which is above the verdict result card, which is above the macro summary, which is above the CTA row

### Requirement: Cloned item list and editing behaviour
The item list, add-item affordance, item editor, and macro summary SHALL be the
same widgets used by the Meal Confirm screen, showing per item its emoji, name,
`protein · carbs · fat`, and kcal. Items SHALL be editable and removable, and the
macro summary SHALL recompute immediately after any add, edit, or remove.

#### Scenario: Adding an item updates the summary
- **WHEN** the user adds an item of 150 kcal
- **THEN** the macro summary total increases by 150 kcal within the same frame

#### Scenario: Removing an item updates the summary
- **WHEN** the user removes an item of 200 kcal from a list totalling 480 kcal
- **THEN** the macro summary shows 280 kcal

#### Scenario: Editing an item updates the summary
- **WHEN** the user opens an item, changes its kcal, and confirms
- **THEN** the macro summary reflects the new value

#### Scenario: Log flow is unchanged
- **WHEN** the Meal Confirm screen is opened from the Log flow
- **THEN** its item rows, add-item row, editor sheet, totals block, and Save behaviour are unchanged from before this change

### Requirement: Verdict result card appearance
The verdict result card SHALL sit between the add-item row and the macro summary,
span the full width minus the screen's horizontal padding, use the design-system
card radius, use an existing neutral surface colour as its background, and carry a
1.5 px outline. The outline colour SHALL be `AppColors.success` (`#2A8665`) when
the verdict is `yes` and `AppColors.danger` (`#E5484D`) when it is `no`. The
background colour SHALL NOT vary with the verdict.

#### Scenario: Green outline on yes
- **WHEN** the injected `Random` yields `true`
- **THEN** the card's outline is `#2A8665`, its width is 1.5, and its background is the neutral surface token

#### Scenario: Red outline on no
- **WHEN** the injected `Random` yields `false`
- **THEN** the card's outline is `#E5484D`, its width is 1.5, and its background is the same neutral surface token as the `yes` case

### Requirement: Verdict card content and value ranges
The card's content SHALL be generated from the verdict plus values drawn once when
the screen is first built.

For `yes` the card SHALL state the remaining margin, and SHALL NOT offer activity
suggestions. For `no` the card SHALL state how many kilocalories the user is over
the total and SHALL offer exactly two activity suggestions, each rendered as its
own smaller card carrying the sport's icon, its name, and a duration. The two
suggestions SHALL name different sports, drawn from the mock activity pool.

Each duration SHALL be derived from the excess and that sport's burn rate, rounded
to the nearest 5 minutes and clamped to [5, 180], so a sport that burns faster
never asks for more minutes than a slower one. The drawn kcal figures SHALL fall in
these inclusive ranges: excess in [100, 1000], margin in [50, 500].

#### Scenario: Headline on no
- **WHEN** the verdict is `no`
- **THEN** the card states the excess, with a value in [100, 1000]

#### Scenario: Copy on yes
- **WHEN** the verdict is `yes`
- **THEN** the card shows the remaining-margin copy with a margin in [50, 500]

#### Scenario: A couple of activity options
- **WHEN** the verdict is `no`
- **THEN** the card renders two smaller activity cards, each with an icon, a sport name, and a duration, and the two sports differ

#### Scenario: One activity per option card
- **WHEN** an activity suggestion is rendered
- **THEN** it names exactly one sport, never a pair such as run/walk

#### Scenario: No options on a yes
- **WHEN** the verdict is `yes`
- **THEN** no activity suggestion cards are shown

#### Scenario: Durations track the burn rate
- **WHEN** two suggestions are drawn for the same excess
- **THEN** the sport with the higher burn rate shows a duration no longer than the other's, and every duration is a multiple of 5 within [5, 180]

#### Scenario: Ranges hold across many draws
- **WHEN** 1000 results are drawn
- **THEN** every excess and margin value lies inside its declared inclusive range, and every suggested sport comes from the mock pool

### Requirement: Verdict is drawn once and stays frozen
The verdict SHALL be decided on entry by a uniform 50/50 `Random.nextBool()` read
from an overridable provider, and neither the verdict nor the drawn integers SHALL
change while the screen is visible — including after adding, editing, or removing
items, and across rebuilds from rotation, keyboard visibility, or theme change.

#### Scenario: Uniform distribution
- **WHEN** 1000 verdicts are drawn with an unseeded `Random`
- **THEN** the yes/no split is within ±5% of 50/50

#### Scenario: Item edits do not redraw
- **WHEN** the user adds, edits, and removes items
- **THEN** the card's outline colour, headline, suggested sports, and durations are all identical to before

#### Scenario: Rebuilds do not redraw
- **WHEN** the screen is rebuilt by a rotation, a theme change, and a keyboard open/close
- **THEN** the verdict, the kcal figure, and both suggestions are unchanged

#### Scenario: Each entry draws afresh
- **WHEN** the user discards and re-enters the flow
- **THEN** a new verdict is drawn independently of the previous one

### Requirement: Save and Discard CTAs
Two CTAs SHALL be pinned at the bottom of the screen above the safe-area inset:
`Save` as the primary filled button, without any Bites cost suffix, and `Discard`
as the secondary outlined button. They SHALL be laid out side by side, and SHALL
stack vertically with `Save` on top when the labels cannot fit at the largest
supported text scale. `Save` SHALL be visually primary in both layouts.

#### Scenario: Side-by-side at default text scale
- **WHEN** the screen is rendered at a text scale of 1.0
- **THEN** `Save` and `Discard` occupy a single row, with `Save` styled as the filled button

#### Scenario: No overflow at large text scale
- **WHEN** the screen is rendered at a text scale of 1.8
- **THEN** no overflow is reported, and the CTAs either share one row or stack with `Save` above `Discard`

#### Scenario: Above the safe-area inset
- **WHEN** the screen is rendered on a device with a bottom home indicator
- **THEN** the CTA row is laid out above the inset and nothing is clipped

### Requirement: Save adds the meal to the in-memory daily totals
`Save` SHALL add the current item list's totals to the in-memory daily totals that
feed Home's daily glance, then dismiss the entire flow back to Home. It SHALL make
no Supabase or OpenAI call and SHALL NOT change the Bites balance. Repeated taps
SHALL add the totals exactly once.

#### Scenario: Totals increase and the user lands on Home
- **WHEN** the daily total is T and the user taps `Save` on a list totalling M
- **THEN** the user is on Home, the daily total is T + M, and no route from the flow remains in the stack

#### Scenario: Double tap adds once
- **WHEN** the user taps `Save` twice in rapid succession
- **THEN** the daily total increases by exactly one meal's worth

#### Scenario: Save is disabled with nothing to save
- **WHEN** no item has both a non-empty name and kcal greater than zero
- **THEN** `Save` is disabled

#### Scenario: Bites unchanged by Save
- **WHEN** the user taps `Save`
- **THEN** the Bites balance is identical to its value before the flow was opened

### Requirement: Discard, close, and back leave no trace
`Discard`, the top-left close affordance, and the system back gesture SHALL each
dismiss the entire flow back to Home with no state change and no confirmation
dialog: daily totals, Bites balance, and the item list state SHALL be identical to
their values before the flow was opened.

#### Scenario: Discard changes nothing
- **WHEN** the user taps `Discard`
- **THEN** the user is on Home, and the daily totals and Bites balance are unchanged

#### Scenario: Close behaves as Discard
- **WHEN** the user taps the top-left close affordance
- **THEN** the outcome is identical to tapping `Discard`

#### Scenario: System back behaves as Discard
- **WHEN** the user performs the system back gesture
- **THEN** the user is on Home and no totals changed

### Requirement: No network calls anywhere in the flow
No part of the `Can I?` flow, including `Save`, SHALL invoke a Supabase or OpenAI
client method, and nothing SHALL be persisted to a database or to local storage.

#### Scenario: No client method is invoked
- **WHEN** the flow is exercised end to end through both `Save` and `Discard`
- **THEN** no Supabase or OpenAI client method is called

### Requirement: The app is in English at all times
Every user-facing string in the app SHALL be English, on every device, regardless
of the device language. New strings — the screen title, the card copy, and both
CTA labels — SHALL be defined in `lib/l10n/app_en.arb` using placeholder syntax
rather than string concatenation, and English SHALL be the only locale the app
supports or resolves to. The hardcoded English `Can I?` label on Home SHALL remain
unchanged.

#### Scenario: English strings render
- **WHEN** the review screen is shown
- **THEN** the screen title, card copy, and CTA labels render in English

#### Scenario: A Spanish device still gets English
- **WHEN** the device locale is `es`
- **THEN** every string on the review screen is still English

#### Scenario: Only one locale ships
- **WHEN** `lib/l10n` is inspected
- **THEN** it contains exactly one ARB file, `app_en.arb`

### Requirement: Numbers use tabular numerals
Numbers rendered in the verdict result card and in the macro summary SHALL use the
design system's tabular-numeral text style so digits do not shift as values
change.

#### Scenario: Tabular figures applied
- **WHEN** the card and the macro summary render their numbers
- **THEN** each number's text style carries the tabular-figures font feature
