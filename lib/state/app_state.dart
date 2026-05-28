import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/providers/auth_providers.dart';
import '../mock/mock_data.dart';
import '../models/models.dart';

/// Mutable draft populated by the onboarding flow.
class OnboardingController extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  void setBodyStats({double? heightCm, double? weightKg, DateTime? dob, Sex? sex}) {
    // Changing sex away from Female resets pregnancy state, so the
    // Pregnancy step can never linger in the active step list with stale
    // answers. Same `copyWith` write keeps the reset atomic with the sex
    // change.
    final clearPregnancy = sex != null && sex != Sex.female;
    state = state.copyWith(
      heightCm: heightCm,
      weightKg: weightKg,
      dob: dob,
      sex: sex,
      clearIsPregnant: clearPregnancy,
      clearDueDate: clearPregnancy,
    );
  }

  void setPregnancy({bool? isPregnant, DateTime? dueDate}) {
    // `No` is a deliberate negative answer — clear dueDate at the same time
    // so we never persist a stale date with isPregnant=false.
    if (isPregnant == false) {
      state = state.copyWith(isPregnant: false, clearDueDate: true);
      return;
    }
    state = state.copyWith(isPregnant: isPregnant, dueDate: dueDate);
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
        isPregnant: state.isPregnant ?? false,
        dueDate: state.dueDate,
      );
}

/// True when the user must answer the Pregnancy step. Drives both the routing
/// from body-stats → next step *and* the Settings → Profile visibility. Kept
/// as a derived provider so changing sex re-renders consumers automatically.
final pregnancyStepApplicableProvider = Provider<bool>((ref) {
  return ref.watch(onboardingProvider).sex == Sex.female;
});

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

/// Current streak length in days, shown by [StreakBadge].
class StreakController extends Notifier<int> {
  @override
  int build() => 7;

  void set(int v) => state = v;
}

final streakProvider = NotifierProvider<StreakController, int>(StreakController.new);

/// Display name derived from the signed-in user. Falls back to the email local
/// part (capitalized) until the onboarding flow writes a real name to profiles.
/// Empty when no session.
final userNameProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  final email = user?.email ?? '';
  final local = email.split('@').first;
  if (local.isEmpty) return '';
  return local[0].toUpperCase() + local.substring(1);
});

/// Meals logged for today. Seeded with the mock list so the Today screen has
/// content on first load; subsequent saves from Meal confirm append here.
class TodayMealsController extends Notifier<List<MockMeal>> {
  @override
  List<MockMeal> build() => List<MockMeal>.from(mockTodayMeals);

  void add(MockMeal meal) => state = [...state, meal];
}

final todayMealsProvider =
    NotifierProvider<TodayMealsController, List<MockMeal>>(TodayMealsController.new);

/// Activities logged for today. Empty by default — Activity log appends here.
class TodayActivitiesController extends Notifier<List<MockActivity>> {
  @override
  List<MockActivity> build() => const <MockActivity>[];

  void add(MockActivity activity) => state = [...state, activity];
}

final todayActivitiesProvider =
    NotifierProvider<TodayActivitiesController, List<MockActivity>>(
        TodayActivitiesController.new);

class WeightEntry {
  final DateTime date; // date-only
  final double weightKg;
  const WeightEntry({required this.date, required this.weightKg});
}

/// Weight log, sorted by date ascending. Seeded from the past-30-days mock so
/// the Insights chart is non-empty on first load. The Weigh-in sheet appends
/// (or replaces) the entry for the given day.
class WeightHistoryController extends Notifier<List<WeightEntry>> {
  @override
  List<WeightEntry> build() {
    return mockPast30Days
        .map((d) => WeightEntry(
              date: DateTime(d.date.year, d.date.month, d.date.day),
              weightKg: d.weightKg,
            ))
        .toList();
  }

  void log(DateTime date, double weightKg) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final next = state.where((e) => e.date != dateOnly).toList()
      ..add(WeightEntry(date: dateOnly, weightKg: weightKg))
      ..sort((a, b) => a.date.compareTo(b.date));
    state = next;
  }

  WeightEntry? get latest => state.isEmpty ? null : state.last;
}

final weightHistoryProvider =
    NotifierProvider<WeightHistoryController, List<WeightEntry>>(
        WeightHistoryController.new);