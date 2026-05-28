import 'package:flutter/foundation.dart';

enum Sex { male, female, other }
enum ActivityLevel { sedentary, light, moderate, active, veryActive }
enum GoalType { lose, maintain, gain }

extension ActivityLevelX on ActivityLevel {
  String get label => switch (this) {
        ActivityLevel.sedentary => 'Sedentary',
        ActivityLevel.light => 'Lightly active',
        ActivityLevel.moderate => 'Moderately active',
        ActivityLevel.active => 'Active',
        ActivityLevel.veryActive => 'Very active',
      };

  String get description => switch (this) {
        ActivityLevel.sedentary => 'Desk job, little to no exercise',
        ActivityLevel.light => 'Light exercise 1–3 days/week',
        ActivityLevel.moderate => 'Moderate exercise 3–5 days/week',
        ActivityLevel.active => 'Hard exercise 6–7 days/week',
        ActivityLevel.veryActive => 'Athlete or physical job + training',
      };

  String get emoji => switch (this) {
        ActivityLevel.sedentary => '🪑',
        ActivityLevel.light => '🚶',
        ActivityLevel.moderate => '🏃',
        ActivityLevel.active => '🏋️',
        ActivityLevel.veryActive => '🔥',
      };

  double get factor => switch (this) {
        ActivityLevel.sedentary => 1.2,
        ActivityLevel.light => 1.375,
        ActivityLevel.moderate => 1.55,
        ActivityLevel.active => 1.725,
        ActivityLevel.veryActive => 1.9,
      };
}

extension GoalTypeX on GoalType {
  String get label => switch (this) {
        GoalType.lose => 'Lose weight',
        GoalType.maintain => 'Maintain',
        GoalType.gain => 'Gain muscle',
      };

  String get emoji => switch (this) {
        GoalType.lose => '📉',
        GoalType.maintain => '⚖️',
        GoalType.gain => '💪',
      };
}

@immutable
class OnboardingDraft {
  final double? heightCm;
  final double? weightKg;
  final DateTime? dob;
  final Sex? sex;
  final ActivityLevel? activity;
  final GoalType? goal;
  final double? targetWeightKg;
  final DateTime? targetDate;
  final bool? isPregnant;
  final DateTime? dueDate;

  const OnboardingDraft({
    this.heightCm, this.weightKg, this.dob, this.sex,
    this.activity, this.goal, this.targetWeightKg, this.targetDate,
    this.isPregnant, this.dueDate,
  });

  // `clearIsPregnant` / `clearDueDate` exist because the `?? this.x` copyWith
  // pattern can't distinguish "not passed" from "explicitly set to null", and
  // we need to clear these fields when the user changes sex away from Female.
  OnboardingDraft copyWith({
    double? heightCm, double? weightKg, DateTime? dob, Sex? sex,
    ActivityLevel? activity, GoalType? goal,
    double? targetWeightKg, DateTime? targetDate,
    bool? isPregnant, DateTime? dueDate,
    bool clearIsPregnant = false, bool clearDueDate = false,
  }) =>
      OnboardingDraft(
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        dob: dob ?? this.dob,
        sex: sex ?? this.sex,
        activity: activity ?? this.activity,
        goal: goal ?? this.goal,
        targetWeightKg: targetWeightKg ?? this.targetWeightKg,
        targetDate: targetDate ?? this.targetDate,
        isPregnant: clearIsPregnant ? null : (isPregnant ?? this.isPregnant),
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      );
}

enum Trimester { t1, t2, t3 }

/// Trimester from an estimated due date. weeksPregnant = 40 − (daysUntilDue/7),
/// clamped to [0, 40]. T1: <14w, T2: 14–<28w, T3: ≥28w. `now` is injectable
/// so tests can pin time.
Trimester trimesterFromDueDate(DateTime dueDate, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final daysUntilDue = dueDate.difference(today).inDays;
  final weeksPregnant = (40.0 - daysUntilDue / 7.0).clamp(0.0, 40.0);
  if (weeksPregnant < 14) return Trimester.t1;
  if (weeksPregnant < 28) return Trimester.t2;
  return Trimester.t3;
}

@immutable
class Targets {
  final int dailyKcal;
  final int proteinG;
  final int carbsG;
  final int fatsG;

  const Targets({
    required this.dailyKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
  });

  static const Targets mock = Targets(dailyKcal: 2300, proteinG: 175, carbsG: 220, fatsG: 75);
}

class GoalEngine {
  /// Mifflin-St Jeor BMR × activity factor + goal adjustment.
  /// When `isPregnant` is true and `dueDate` is provided, applies a
  /// trimester-derived kcal (+0 / +340 / +450) and protein (+0 / +25 / +25)
  /// adjustment before the macro back-calculation.
  static Targets compute({
    required double heightCm,
    required double weightKg,
    required DateTime dob,
    required Sex sex,
    required ActivityLevel activity,
    required GoalType goal,
    bool isPregnant = false,
    DateTime? dueDate,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final age = (today.difference(dob).inDays / 365.25).floor();

    final bmr = switch (sex) {
      Sex.male => 10 * weightKg + 6.25 * heightCm - 5 * age + 5,
      Sex.female => 10 * weightKg + 6.25 * heightCm - 5 * age - 161,
      Sex.other => 10 * weightKg + 6.25 * heightCm - 5 * age - 78,
    };

    final tdee = bmr * activity.factor;

    final adjust = switch (goal) {
      GoalType.lose => -500,
      GoalType.maintain => 0,
      GoalType.gain => 300,
    };

    var dailyKcal = (tdee + adjust).round();

    final proteinPerKg = switch (goal) {
      GoalType.lose => 2.0,
      GoalType.maintain => 1.8,
      GoalType.gain => 2.2,
    };

    var proteinG = (weightKg * proteinPerKg).round();

    if (isPregnant && dueDate != null) {
      final t = trimesterFromDueDate(dueDate, now: today);
      final kcalDelta = switch (t) {
        Trimester.t1 => 0,
        Trimester.t2 => 340,
        Trimester.t3 => 450,
      };
      final proteinDelta = switch (t) {
        Trimester.t1 => 0,
        Trimester.t2 => 25,
        Trimester.t3 => 25,
      };
      dailyKcal += kcalDelta;
      proteinG += proteinDelta;
    }

    final fatsG = (weightKg * 0.8).round();
    final carbsG = ((dailyKcal - proteinG * 4 - fatsG * 9) / 4).round().clamp(0, 9999);

    return Targets(dailyKcal: dailyKcal, proteinG: proteinG, carbsG: carbsG, fatsG: fatsG);
  }
}