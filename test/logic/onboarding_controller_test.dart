import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/models/models.dart';
import 'package:fresh_start/state/app_state.dart';

void main() {
  group('OnboardingController.setBodyStats', () {
    test('changing sex from Female to Male clears pregnancy state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(onboardingProvider.notifier);
      notifier.setBodyStats(
        heightCm: 170,
        weightKg: 65,
        dob: DateTime(1995, 1, 1),
        sex: Sex.female,
      );
      notifier.setPregnancy(
        isPregnant: true,
        dueDate: DateTime(2026, 9, 1),
      );
      expect(container.read(onboardingProvider).isPregnant, true);
      expect(container.read(onboardingProvider).dueDate, isNotNull);

      notifier.setBodyStats(sex: Sex.male);

      final state = container.read(onboardingProvider);
      expect(state.sex, Sex.male);
      expect(state.isPregnant, isNull);
      expect(state.dueDate, isNull);
    });

    test('changing sex to Other also clears pregnancy state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(onboardingProvider.notifier);
      notifier.setBodyStats(sex: Sex.female);
      notifier.setPregnancy(isPregnant: true, dueDate: DateTime(2026, 9, 1));
      notifier.setBodyStats(sex: Sex.other);
      final state = container.read(onboardingProvider);
      expect(state.isPregnant, isNull);
      expect(state.dueDate, isNull);
    });

    test('keeping sex on Female preserves pregnancy state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(onboardingProvider.notifier);
      notifier.setBodyStats(sex: Sex.female);
      notifier.setPregnancy(isPregnant: true, dueDate: DateTime(2026, 9, 1));
      notifier.setBodyStats(heightCm: 170, sex: Sex.female);
      final state = container.read(onboardingProvider);
      expect(state.isPregnant, true);
      expect(state.dueDate, DateTime(2026, 9, 1));
    });
  });

  group('OnboardingController.setPregnancy', () {
    test('selecting No also clears any previously picked due date', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(onboardingProvider.notifier);
      notifier.setBodyStats(sex: Sex.female);
      notifier.setPregnancy(isPregnant: true, dueDate: DateTime(2026, 9, 1));
      notifier.setPregnancy(isPregnant: false);
      final state = container.read(onboardingProvider);
      expect(state.isPregnant, false);
      expect(state.dueDate, isNull);
    });
  });

  group('pregnancyStepApplicableProvider', () {
    test('true only when sex is Female', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(pregnancyStepApplicableProvider), false);
      container.read(onboardingProvider.notifier).setBodyStats(sex: Sex.male);
      expect(container.read(pregnancyStepApplicableProvider), false);
      container.read(onboardingProvider.notifier).setBodyStats(sex: Sex.female);
      expect(container.read(pregnancyStepApplicableProvider), true);
      container.read(onboardingProvider.notifier).setBodyStats(sex: Sex.other);
      expect(container.read(pregnancyStepApplicableProvider), false);
    });
  });
}
