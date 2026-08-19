import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/features/can_i/application/random_provider.dart';
import 'package:fresh_start/features/can_i/application/verdict_controller.dart';
import 'package:fresh_start/features/can_i/domain/verdict.dart';

/// A [Random] whose `nextBool()` always returns a fixed value — lets tests pin
/// the verdict outcome deterministically.
class _FixedRandom implements Random {
  final bool value;
  _FixedRandom(this.value);

  @override
  bool nextBool() => value;

  @override
  double nextDouble() => value ? 1.0 : 0.0;

  @override
  int nextInt(int max) => 0;
}

void main() {
  group('VerdictController', () {
    test('yields Verdict.yes when the injected Random returns true', () {
      final container = ProviderContainer(
        overrides: [randomProvider.overrideWithValue(_FixedRandom(true))],
      );
      addTearDown(container.dispose);

      expect(container.read(verdictControllerProvider), Verdict.yes);
    });

    test('yields Verdict.no when the injected Random returns false', () {
      final container = ProviderContainer(
        overrides: [randomProvider.overrideWithValue(_FixedRandom(false))],
      );
      addTearDown(container.dispose);

      expect(container.read(verdictControllerProvider), Verdict.no);
    });

    test('outcome stays fixed for repeated reads without invalidation', () {
      final container = ProviderContainer(
        overrides: [randomProvider.overrideWithValue(_FixedRandom(true))],
      );
      addTearDown(container.dispose);

      final first = container.read(verdictControllerProvider);
      final second = container.read(verdictControllerProvider);
      expect(first, second);
    });

    // verdict_distribution: with a real (non-seeded) Random, ~50/50.
    test('outcome distribution is within +-5% of 50/50 over 1000 draws', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var yes = 0;
      var no = 0;
      for (var i = 0; i < 1000; i++) {
        final v = container.read(verdictControllerProvider);
        if (v == Verdict.yes) {
          yes++;
        } else {
          no++;
        }
        // Each entry to the verdict screen re-draws; mirror that here.
        container.invalidate(verdictControllerProvider);
      }

      expect(yes + no, 1000);
      expect(yes, greaterThanOrEqualTo(450));
      expect(yes, lessThanOrEqualTo(550));
      expect(no, greaterThanOrEqualTo(450));
      expect(no, lessThanOrEqualTo(550));
    });
  });
}
