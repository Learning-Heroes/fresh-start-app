# Testing

`flutter test` must be green and `flutter analyze` clean before any task counts
as done. Tests are part of the change, not a follow-up.

## Layout

```
test/logic/   # pure unit tests — engines, controllers, math. Fast, no widgets.
test/widget/  # widget tests — one file per flow (can_i_flow_test, pregnancy_step_test)
```

Name files `<subject>_test.dart`. One `group()` per unit under test; test names
state the behavior, not the method: `'yields Verdict.no when the injected
Random returns false'`.

## Unit tests

Drive Riverpod through a container, and always tear it down:

```dart
final container = ProviderContainer(
  overrides: [randomProvider.overrideWithValue(_FixedRandom(true))],
);
addTearDown(container.dispose);

expect(container.read(verdictControllerProvider), Verdict.yes);
```

- **Hand-written fakes, no mocking framework.** There is no `mockito` /
  `mocktail` dependency and adding one needs a decision. Implement the real
  interface in a private test class (`class _FixedRandom implements Random`) and
  stub only what the test touches.
- Pure engines (`lib/logic/*`) are tested directly — construct inputs, assert
  outputs, cover each boundary of every documented tolerance (at, just inside,
  just outside).

## Widget tests

- Wrap the subject in `ProviderScope(overrides: [...])` and pump with the app
  theme when the assertion depends on tokens.
- Assert on user-visible things: `find.text('Can I?')`, `find.byIcon`,
  `find.byType`, plus `matchesGoldenFile` only if a golden already exists.
- `await tester.pumpAndSettle()` after taps that animate; never `Future.delayed`
  or real timers.
- Assert navigation by what is on screen afterwards, not by router internals.

## Determinism

- No network, no Supabase, no filesystem, no `.env` reads in tests. Override the
  provider that would reach out.
- No wall-clock dependence: pass dates in explicitly (`dob`, `dueDate`,
  `targetDate`) rather than calling `DateTime.now()` inside the code under test.
- Randomness comes from `randomProvider` so a test can pin it.

## Coverage expectations

Each requirement in the change's `openspec/changes/<id>/specs/**/spec.md` needs
at least one test that would fail if the requirement were removed. Cover:

- every enabled/disabled rule on a CTA (empty, whitespace-only, valid),
- every branch of a verdict / eligibility rule,
- the "nothing is persisted / no network call" guarantees, where a change claims
  them,
- state resets (changing sex clears pregnancy answers, etc.).

```bash
flutter test                        # all
flutter test test/logic             # fast loop while iterating
flutter test --coverage             # coverage/lcov.info
```
