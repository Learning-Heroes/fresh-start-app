import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/models/models.dart';

void main() {
  // Fixed reference "today" so the tests don't drift with the calendar.
  final today = DateTime(2026, 5, 28);

  group('trimesterFromDueDate', () {
    test('280 days out → 0w pregnant → T1', () {
      final due = today.add(const Duration(days: 280));
      expect(trimesterFromDueDate(due, now: today), Trimester.t1);
    });

    test('196 days out → ≈12w pregnant → T1', () {
      final due = today.add(const Duration(days: 196));
      expect(trimesterFromDueDate(due, now: today), Trimester.t1);
    });

    test('exactly 14w pregnant (182 days out → ≈26w to go is wrong; we expect 14w) → T2', () {
      // weeksPregnant = 40 − (daysUntilDue/7). For 14w pregnant we need
      // daysUntilDue = (40 − 14) × 7 = 182.
      final due = today.add(const Duration(days: 182));
      expect(trimesterFromDueDate(due, now: today), Trimester.t2);
    });

    test('just below T2 (13w 6d pregnant) → T1', () {
      // 13w 6d pregnant = 26w 1d to go = 183 days out.
      final due = today.add(const Duration(days: 183));
      expect(trimesterFromDueDate(due, now: today), Trimester.t1);
    });

    test('27w pregnant → T2', () {
      // 13w to go → 91 days out → 27w pregnant
      final due = today.add(const Duration(days: 91));
      expect(trimesterFromDueDate(due, now: today), Trimester.t2);
    });

    test('exactly 28w pregnant → T3', () {
      // 12w to go → 84 days out → 28w pregnant
      final due = today.add(const Duration(days: 84));
      expect(trimesterFromDueDate(due, now: today), Trimester.t3);
    });

    test('38w pregnant → T3', () {
      final due = today.add(const Duration(days: 14));
      expect(trimesterFromDueDate(due, now: today), Trimester.t3);
    });

    test('due today → 40w pregnant → T3 (upper clamp)', () {
      expect(trimesterFromDueDate(today, now: today), Trimester.t3);
    });
  });
}
