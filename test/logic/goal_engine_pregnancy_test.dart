import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/models/models.dart';

void main() {
  final today = DateTime(2026, 5, 28);
  final baseDob = DateTime(1995, 1, 1);

  Targets baseline() => GoalEngine.compute(
        heightCm: 165,
        weightKg: 65,
        dob: baseDob,
        sex: Sex.female,
        activity: ActivityLevel.moderate,
        goal: GoalType.maintain,
        now: today,
      );

  group('GoalEngine pregnancy adjustment', () {
    test('isPregnant=false matches baseline', () {
      final base = baseline();
      final out = GoalEngine.compute(
        heightCm: 165,
        weightKg: 65,
        dob: baseDob,
        sex: Sex.female,
        activity: ActivityLevel.moderate,
        goal: GoalType.maintain,
        isPregnant: false,
        dueDate: today.add(const Duration(days: 120)),
        now: today,
      );
      expect(out.dailyKcal, base.dailyKcal);
      expect(out.proteinG, base.proteinG);
    });

    test('T1 (280 days out) applies no adjustment', () {
      final base = baseline();
      final out = GoalEngine.compute(
        heightCm: 165,
        weightKg: 65,
        dob: baseDob,
        sex: Sex.female,
        activity: ActivityLevel.moderate,
        goal: GoalType.maintain,
        isPregnant: true,
        dueDate: today.add(const Duration(days: 280)),
        now: today,
      );
      expect(out.dailyKcal, base.dailyKcal);
      expect(out.proteinG, base.proteinG);
    });

    test('T2 (120 days out, ≈22.9w pregnant) → +340 kcal, +25 g protein', () {
      final base = baseline();
      final out = GoalEngine.compute(
        heightCm: 165,
        weightKg: 65,
        dob: baseDob,
        sex: Sex.female,
        activity: ActivityLevel.moderate,
        goal: GoalType.maintain,
        isPregnant: true,
        dueDate: today.add(const Duration(days: 120)),
        now: today,
      );
      expect(out.dailyKcal, base.dailyKcal + 340);
      expect(out.proteinG, base.proteinG + 25);
    });

    test('T3 (14 days out, ≈38w pregnant) → +450 kcal, +25 g protein', () {
      final base = baseline();
      final out = GoalEngine.compute(
        heightCm: 165,
        weightKg: 65,
        dob: baseDob,
        sex: Sex.female,
        activity: ActivityLevel.moderate,
        goal: GoalType.maintain,
        isPregnant: true,
        dueDate: today.add(const Duration(days: 14)),
        now: today,
      );
      expect(out.dailyKcal, base.dailyKcal + 450);
      expect(out.proteinG, base.proteinG + 25);
    });

    test('isPregnant=true but dueDate=null → no adjustment', () {
      final base = baseline();
      final out = GoalEngine.compute(
        heightCm: 165,
        weightKg: 65,
        dob: baseDob,
        sex: Sex.female,
        activity: ActivityLevel.moderate,
        goal: GoalType.maintain,
        isPregnant: true,
        dueDate: null,
        now: today,
      );
      expect(out.dailyKcal, base.dailyKcal);
      expect(out.proteinG, base.proteinG);
    });
  });
}
