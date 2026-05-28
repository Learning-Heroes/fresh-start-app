import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fresh_start/features/profile/profile_providers.dart';
import 'package:fresh_start/models/models.dart';
import 'package:fresh_start/screens/onboarding/onboarding_pregnancy_screen.dart';
import 'package:fresh_start/state/app_state.dart';

class _FakeProfileController extends ProfileController {
  bool? lastWroteIsPregnant;
  DateTime? lastWroteDueDate;
  bool shouldThrow = false;

  @override
  Future<Profile> build() async => const Profile(sex: Sex.female);

  @override
  Future<void> updatePregnancy({required bool isPregnant, DateTime? dueDate, Sex? sex}) async {
    if (shouldThrow) {
      throw StateError('Simulated Supabase failure');
    }
    lastWroteIsPregnant = isPregnant;
    lastWroteDueDate = dueDate;
    state = AsyncData(
      (state.value ?? const Profile()).copyWith(
        isPregnant: isPregnant,
        dueDate: isPregnant ? dueDate : null,
        clearDueDate: !isPregnant || dueDate == null,
      ),
    );
  }
}

Widget _wrap(Widget child, {required _FakeProfileController fake}) {
  return ProviderScope(
    overrides: [
      profileProvider.overrideWith(() => fake),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('Continue is disabled until a Yes/No is picked', (tester) async {
    final fake = _FakeProfileController();
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    final continueBtn = find.widgetWithText(FilledButton, 'Continue');
    expect(continueBtn, findsOneWidget);
    expect(tester.widget<FilledButton>(continueBtn).onPressed, isNull);
  });

  testWidgets('Continue is enabled after selecting No', (tester) async {
    final fake = _FakeProfileController();
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    await tester.tap(find.text('No'));
    await tester.pump();

    final continueBtn = find.widgetWithText(FilledButton, 'Continue');
    expect(tester.widget<FilledButton>(continueBtn).onPressed, isNotNull);
  });

  testWidgets('Selecting Yes reveals due-date picker prompt and keeps Continue disabled', (tester) async {
    final fake = _FakeProfileController();
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    await tester.tap(find.text('Yes'));
    await tester.pump();

    expect(find.text('Pick your estimated due date'), findsOneWidget);
    final continueBtn = find.widgetWithText(FilledButton, 'Continue');
    expect(tester.widget<FilledButton>(continueBtn).onPressed, isNull);
  });

  testWidgets('Disclaimer is always visible on the step', (tester) async {
    final fake = _FakeProfileController();
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    expect(
      find.text('Targets are estimates, consult your healthcare provider.'),
      findsOneWidget,
    );
  });

  testWidgets('Selecting No persists isPregnant=false on Continue', (tester) async {
    final fake = _FakeProfileController();
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    await tester.tap(find.text('No'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    // Let async write complete and navigation push run.
    await tester.pumpAndSettle();

    expect(fake.lastWroteIsPregnant, false);
    expect(fake.lastWroteDueDate, isNull);
  });

  testWidgets('Supabase write failure surfaces a toast and keeps the user on the step',
      (tester) async {
    final fake = _FakeProfileController()..shouldThrow = true;
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    await tester.tap(find.text('No'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Toast appears.
    expect(find.byType(SnackBar), findsOneWidget);
    // We are still on the Pregnancy step (its title is still on screen).
    expect(find.text('Are you pregnant?'), findsOneWidget);
  });

  testWidgets('Yes/No labels and step title render English copy', (tester) async {
    final fake = _FakeProfileController();
    await tester.pumpWidget(_wrap(const OnboardingPregnancyScreen(), fake: fake));
    await tester.pump();

    expect(find.text('Are you pregnant?'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
  });

  group('pregnancyStepApplicableProvider routing inputs', () {
    test('returns true after sex=Female, false again after switching to Male', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(onboardingProvider.notifier).setBodyStats(sex: Sex.female);
      expect(container.read(pregnancyStepApplicableProvider), true);
      container.read(onboardingProvider.notifier).setBodyStats(sex: Sex.male);
      expect(container.read(pregnancyStepApplicableProvider), false);
    });
  });
}
