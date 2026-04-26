import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

/// Mutable draft populated by the onboarding flow.
class OnboardingController extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  void setBodyStats({double? heightCm, double? weightKg, DateTime? dob, Sex? sex}) {
    state = state.copyWith(heightCm: heightCm, weightKg: weightKg, dob: dob, sex: sex);
  }

  void setActivity(ActivityLevel a) {
    state = state.copyWith(activity: a);
  }

  void setGoal({GoalType? goal, double? targetWeightKg, DateTime? targetDate}) {
    state = state.copyWith(goal: goal, targetWeightKg: targetWeightKg, targetDate: targetDate);
  }

  Targets computeTargets() => GoalEngine.compute(
        heightCm: state.heightCm!,
        weightKg: state.weightKg!,
        dob: state.dob!,
        sex: state.sex!,
        activity: state.activity!,
        goal: state.goal!,
      );
}

final onboardingProvider =
    NotifierProvider<OnboardingController, OnboardingDraft>(OnboardingController.new);

/// Final user targets shown on Today. Defaults to mock so direct nav still works.
class TargetsController extends Notifier<Targets> {
  @override
  Targets build() => Targets.mock;

  void set(Targets t) => state = t;
}

final targetsProvider = NotifierProvider<TargetsController, Targets>(TargetsController.new);

/// Bites balance shown in the chip.
class BitesController extends Notifier<int> {
  @override
  int build() => 47;

  void set(int v) => state = v;
  void debit(int amount) => state = (state - amount).clamp(0, 1 << 30);
  void credit(int amount) => state = state + amount;
}

final bitesProvider = NotifierProvider<BitesController, int>(BitesController.new);

/// User display name.
class UserNameController extends Notifier<String> {
  @override
  String build() => 'Iskren';

  void set(String v) => state = v;
}

final userNameProvider = NotifierProvider<UserNameController, String>(UserNameController.new);