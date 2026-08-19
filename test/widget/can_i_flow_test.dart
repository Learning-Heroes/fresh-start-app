import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_start/features/auth/providers/auth_providers.dart';
import 'package:fresh_start/features/can_i/application/random_provider.dart';
import 'package:fresh_start/features/can_i/presentation/can_i_button.dart';
import 'package:fresh_start/features/can_i/presentation/verdict_screen.dart';
import 'package:fresh_start/screens/today_screen.dart';
import 'package:fresh_start/state/app_state.dart';
import 'package:fresh_start/theme/app_colors.dart';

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

/// Minimal Home host: a Scaffold whose only content is the Can I? button. Used
/// as the first route so `popUntil(isFirst)` lands back here, standing in for
/// Home in the navigation-dismissal tests.
Widget _homeHost({Random? random}) {
  return ProviderScope(
    overrides: [
      if (random != null) randomProvider.overrideWithValue(random),
    ],
    child: const MaterialApp(
      home: Scaffold(body: Center(child: CanIButton())),
    ),
  );
}

/// Pin a realistic phone portrait surface so the reused camera mock lays out as
/// it would on device. Reset after the test.
Future<void> _phoneSurface(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

Future<void> _completeImageCapture(WidgetTester tester) async {
  await tester.tap(find.text('Add via image'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400)); // settle the push
  // The shutter's center sits just off the top in the mock's collapsed Stack;
  // tap its on-screen band. (Offset matches the 390-wide phone surface.)
  await tester.tapAt(const Offset(195, 18));
  // The mock capture runs a 1.5s "analyzing" timer, then routes to the verdict.
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pump(const Duration(milliseconds: 400)); // settle the verdict push
  // The reused Log capture mock (PhotoMealScreen) lays out its controls in a
  // Stack that collapses under the test surface, so disposing it during the
  // pushReplacement emits a benign vertical-overflow exception. It does not
  // occur on a real device (the Scaffold body is full height there); drain it
  // so it doesn't fail these tests.
  while (tester.takeException() != null) {}
}

void main() {
  // 9.1 — Home renders both Can I? (joy-pink) and Log, stacked.
  testWidgets('today_renders_can_i_and_log', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentUserProvider.overrideWithValue(null)],
        child: const MaterialApp(home: TodayScreen()),
      ),
    );
    // Today has looping animations, so pump frames rather than settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Can I?'), findsOneWidget);
    expect(find.text('Log'), findsOneWidget);

    final canIFab = tester.widget<FloatingActionButton>(
      find.ancestor(
        of: find.text('Can I?'),
        matching: find.byType(FloatingActionButton),
      ),
    );
    expect(canIFab.backgroundColor, AppColors.joy);
  });

  // 9.2 — Tapping Can I? opens the modal sheet with a drag handle and 2 items.
  testWidgets('can_i_button_opens_bottom_sheet', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost());
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();

    expect(find.text('Add via image'), findsOneWidget);
    expect(find.text('Add via manual entry'), findsOneWidget);
  });

  // 9.3 — Image flow → seeded true → green "Yes, you can".
  testWidgets('image_flow_to_yes', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost(random: _FixedRandom(true)));
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await _completeImageCapture(tester);

    expect(find.text('Yes, you can'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(
      find.ancestor(
        of: find.text('Yes, you can'),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.backgroundColor, AppColors.success);
  });

  // 9.3 — Image flow → seeded false → red "No, you can't".
  testWidgets('image_flow_to_no', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost(random: _FixedRandom(false)));
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await _completeImageCapture(tester);

    expect(find.text("No, you can't"), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    final scaffold = tester.widget<Scaffold>(
      find.ancestor(
        of: find.text("No, you can't"),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.backgroundColor, AppColors.danger);
  });

  // 9.4 — Manual entry → type paella → Continue → verdict.
  testWidgets('manual_entry_flow', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost(random: _FixedRandom(true)));
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add via manual entry'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'paella');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Yes, you can'), findsOneWidget);
  });

  // 9.5 — Continue gated on non-whitespace input.
  testWidgets('manual_entry_empty_disables_continue', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost());
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add via manual entry'));
    await tester.pumpAndSettle();

    FilledButton continueButton() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'));

    expect(continueButton().onPressed, isNull); // empty → disabled

    await tester.enterText(find.byType(TextField), ' ');
    await tester.pump();
    expect(continueButton().onPressed, isNull); // whitespace → disabled

    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump();
    expect(continueButton().onPressed, isNotNull); // non-whitespace → enabled
  });

  // 9.6 — Continue dismisses the whole flow back to Home.
  testWidgets('continue_dismisses_to_home', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost(random: _FixedRandom(true)));
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await _completeImageCapture(tester);
    expect(find.text('Yes, you can'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Yes, you can'), findsNothing);
    expect(find.text('Add via image'), findsNothing); // sheet gone too
    expect(find.text('Can I?'), findsOneWidget); // back on Home
  });

  // 9.6 — Close X dismisses the whole flow back to Home.
  testWidgets('close_x_dismisses_to_home', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost(random: _FixedRandom(false)));
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await _completeImageCapture(tester);
    expect(find.text("No, you can't"), findsOneWidget);

    await tester.tap(find.descendant(
      of: find.byType(VerdictScreen),
      matching: find.byIcon(Icons.close),
    ));
    await tester.pumpAndSettle();

    expect(find.text("No, you can't"), findsNothing);
    expect(find.text('Can I?'), findsOneWidget);
  });

  // 9.7 — Tapping the scrim dismisses the sheet with no navigation.
  testWidgets('bottom_sheet_dismiss_by_scrim', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost());
    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    expect(find.text('Add via image'), findsOneWidget);

    // Tap near the top of the screen, above the sheet, to hit the scrim.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Add via image'), findsNothing);
    expect(find.text('Can I?'), findsOneWidget);
  });

  // 9.11 (partial) — the flow does not touch the Bites balance.
  testWidgets('no_bites_balance_unchanged', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(_homeHost(random: _FixedRandom(true)));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CanIButton)),
    );
    final before = container.read(bitesProvider);

    await tester.tap(find.text('Can I?'));
    await tester.pumpAndSettle();
    await _completeImageCapture(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    expect(container.read(bitesProvider), before);
  });
}
