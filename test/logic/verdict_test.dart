import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/logic/verdict.dart';

const _target = Macros(
  kcal: 2000,
  proteinG: 150,
  carbsG: 200,
  fatsG: 70,
);

void main() {
  group('computeDayVerdict', () {
    test('all axes on target → perfect', () {
      final consumed = _target;
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.perfect,
      );
    });

    test('all axes within tolerance → perfect', () {
      // kcal -10%, protein -15%, fat +10% — all inside their bands
      final consumed = Macros(kcal: 1800, proteinG: 127.5, carbsG: 200, fatsG: 77);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.perfect,
      );
    });

    test('kcal exactly at 15% boundary → perfect (not strictly greater)', () {
      // 2300 = +15% of 2000
      final consumed = Macros(kcal: 2300, proteinG: 150, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.perfect,
      );
    });

    test('protein missed only → close', () {
      // protein -25% (off), kcal & fat fine
      final consumed = Macros(kcal: 2000, proteinG: 110, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.close,
      );
    });

    test('fat missed only → close', () {
      // fat +30% (off), kcal & protein fine
      final consumed = Macros(kcal: 2000, proteinG: 150, carbsG: 200, fatsG: 91);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.close,
      );
    });

    test('kcal between 15–20% off → close (regardless of others)', () {
      // kcal +17%, protein & fat on target
      final consumed = Macros(kcal: 2340, proteinG: 150, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.close,
      );
    });

    test('kcal in close band but counts as a miss → still close (one miss)', () {
      // kcal +18% (counts as a miss since >15%), protein & fat fine
      // → 1 missed → close
      final consumed = Macros(kcal: 2360, proteinG: 150, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.close,
      );
    });

    test('two misses (protein + fat) → off', () {
      final consumed = Macros(kcal: 2000, proteinG: 100, carbsG: 200, fatsG: 90);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.off,
      );
    });

    test('three misses → off', () {
      // kcal +18% (miss), protein -30%, fat +30%
      final consumed = Macros(kcal: 2360, proteinG: 105, carbsG: 200, fatsG: 91);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.off,
      );
    });

    test('kcal more than 20% off → off (short-circuits even if others fine)', () {
      // kcal +25%, protein & fat both on target
      final consumed = Macros(kcal: 2500, proteinG: 150, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.off,
      );
    });

    test('kcal -25% (under) → off', () {
      final consumed = Macros(kcal: 1500, proteinG: 150, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.off,
      );
    });

    test('carbs are ignored', () {
      // carbs wildly off, everything else perfect → still perfect
      final consumed = Macros(kcal: 2000, proteinG: 150, carbsG: 1, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: _target),
        Verdict.perfect,
      );
    });

    test('zero target is safe (no division by zero, treated as on-target)', () {
      const zeroTarget = Macros(kcal: 0, proteinG: 0, carbsG: 0, fatsG: 0);
      final consumed = Macros(kcal: 2000, proteinG: 150, carbsG: 200, fatsG: 70);
      expect(
        computeDayVerdict(consumed: consumed, target: zeroTarget),
        Verdict.perfect,
      );
    });
  });

  group('computeStreak', () {
    test('empty list → 0', () {
      expect(computeStreak([]), 0);
    });

    test('single perfect → 1', () {
      expect(computeStreak([Verdict.perfect]), 1);
    });

    test('single close → 0 (freeze, no perfects)', () {
      expect(computeStreak([Verdict.close]), 0);
    });

    test('single off → 0', () {
      expect(computeStreak([Verdict.off]), 0);
    });

    test('all perfect → counts every day', () {
      expect(
        computeStreak([Verdict.perfect, Verdict.perfect, Verdict.perfect]),
        3,
      );
    });

    test('close in the middle freezes — does not break the streak', () {
      // chronological: P, C, P → walking back: P (1), C (skip), P (2)
      expect(
        computeStreak([Verdict.perfect, Verdict.close, Verdict.perfect]),
        2,
      );
    });

    test('close at the most recent end freezes — earlier perfects still count', () {
      // chronological: P, P, C → walking back: C (skip), P (1), P (2)
      expect(
        computeStreak([Verdict.perfect, Verdict.perfect, Verdict.close]),
        2,
      );
    });

    test('off resets — only days more-recent than the off count', () {
      // chronological: P, P, O, P → walking back: P (1), O (stop) → 1
      expect(
        computeStreak([
          Verdict.perfect,
          Verdict.perfect,
          Verdict.off,
          Verdict.perfect,
        ]),
        1,
      );
    });

    test('off at the most recent end → 0', () {
      expect(
        computeStreak([Verdict.perfect, Verdict.perfect, Verdict.off]),
        0,
      );
    });

    test('mixed close + perfect after an off → counts perfects, skips closes, stops at off', () {
      // chronological: O, C, P, C, P → walking back:
      //   P(1), C(skip), P(2), C(skip), O(stop) → 2
      expect(
        computeStreak([
          Verdict.off,
          Verdict.close,
          Verdict.perfect,
          Verdict.close,
          Verdict.perfect,
        ]),
        2,
      );
    });

    test('only closes → 0 (no perfects to extend)', () {
      expect(
        computeStreak([Verdict.close, Verdict.close, Verdict.close]),
        0,
      );
    });
  });
}
