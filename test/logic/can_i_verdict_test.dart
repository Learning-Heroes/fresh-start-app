import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/features/can_i/application/random_provider.dart';
import 'package:fresh_start/features/can_i/application/verdict_controller.dart';
import 'package:fresh_start/features/can_i/domain/can_i_activity.dart';
import 'package:fresh_start/features/can_i/domain/verdict.dart';

/// A [Random] whose `nextBool()` always returns a fixed value — lets tests pin
/// the verdict outcome deterministically. `nextInt` stays real (seeded) so the
/// drawn card numbers are still valid values in their ranges.
class _FixedBoolRandom implements Random {
  final bool value;
  final Random _delegate;
  _FixedBoolRandom(this.value, {int seed = 1}) : _delegate = Random(seed);

  @override
  bool nextBool() => value;

  @override
  double nextDouble() => _delegate.nextDouble();

  @override
  int nextInt(int max) => _delegate.nextInt(max);
}

/// Reads a fresh draw from [container], invalidating first so `build()` reruns.
CanIVerdictResult _redraw(ProviderContainer container) {
  container.invalidate(verdictControllerProvider);
  return container.read(verdictControllerProvider);
}

void main() {
  group('VerdictController', () {
    test('yields Verdict.yes when the injected Random returns true', () {
      final container = ProviderContainer(
        overrides: [
          randomProvider.overrideWithValue(_FixedBoolRandom(true)),
        ],
      );
      addTearDown(container.dispose);

      final result = container.read(verdictControllerProvider);
      expect(result.verdict, Verdict.yes);
      expect(result.isYes, isTrue);
    });

    test('yields Verdict.no when the injected Random returns false', () {
      final container = ProviderContainer(
        overrides: [
          randomProvider.overrideWithValue(_FixedBoolRandom(false)),
        ],
      );
      addTearDown(container.dispose);

      final result = container.read(verdictControllerProvider);
      expect(result.verdict, Verdict.no);
      expect(result.isYes, isFalse);
    });

    test('draws once — repeated reads return the identical result', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final first = container.read(verdictControllerProvider);
      final second = container.read(verdictControllerProvider);

      expect(second, same(first));
    });

    test('invalidating the provider draws again', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final first = container.read(verdictControllerProvider);
      final second = _redraw(container);

      expect(second, isNot(same(first)));
    });

    test('is a uniform 50/50 over 1000 unseeded draws (within 5%)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var yes = 0;
      for (var i = 0; i < 1000; i++) {
        if (_redraw(container).verdict == Verdict.yes) yes++;
      }

      expect(yes, greaterThan(450));
      expect(yes, lessThan(550));
    });

    test('every drawn number stays inside its inclusive range', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      for (var i = 0; i < 1000; i++) {
        final r = _redraw(container);
        expect(r.excessKcal, inInclusiveRange(100, 1000));
        expect(r.marginKcal, inInclusiveRange(50, 500));
      }
    });

    test('reaches the bounds of each range across many draws', () {
      // Guards the off-by-one: `nextInt(max - min + 1) + min` must be able to
      // produce both ends. A narrower span would never hit the maximum.
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var excessMin = 99999, excessMax = 0;
      for (var i = 0; i < 5000; i++) {
        final e = _redraw(container).excessKcal;
        if (e < excessMin) excessMin = e;
        if (e > excessMax) excessMax = e;
      }

      expect(excessMin, 100);
      expect(excessMax, 1000);
    });

    test('offers a couple of distinct activity suggestions', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      for (var i = 0; i < 500; i++) {
        final r = _redraw(container);
        expect(r.suggestions, hasLength(CanIVerdictResult.suggestionCount));
        // Never the same sport twice on one card.
        expect(r.suggestions.map((s) => s.name).toSet(),
            hasLength(CanIVerdictResult.suggestionCount));
        for (final s in r.suggestions) {
          expect(mockCanIActivities.map((a) => a.name), contains(s.name));
          expect(s.minutes, inInclusiveRange(5, 180));
          expect(s.minutes % 5, 0); // rounded to a readable estimate
        }
      }
    });

    test('duration scales with how hard the activity burns', () {
      // A higher burn rate must never need more minutes for the same excess.
      final container = ProviderContainer();
      addTearDown(container.dispose);

      for (var i = 0; i < 500; i++) {
        final s = _redraw(container).suggestions;
        final harder = s.reduce((a, b) =>
            a.activity.kcalPerMinute >= b.activity.kcalPerMinute ? a : b);
        final easier = s.reduce((a, b) =>
            a.activity.kcalPerMinute <= b.activity.kcalPerMinute ? a : b);
        expect(harder.minutes, lessThanOrEqualTo(easier.minutes));
      }
    });

    test('the whole pool can be drawn from', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final seen = <String>{};
      for (var i = 0; i < 2000; i++) {
        seen.addAll(_redraw(container).suggestions.map((s) => s.name));
      }

      expect(seen, hasLength(mockCanIActivities.length));
    });
  });
}
