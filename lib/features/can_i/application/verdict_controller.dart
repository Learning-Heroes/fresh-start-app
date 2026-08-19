import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/can_i_activity.dart';
import '../domain/verdict.dart';
import 'random_provider.dart';

/// Draws a uniform 50/50 [Verdict], the mock kcal figures, and the activity
/// suggestions once when built, using the injectable [randomProvider].
///
/// The value stays fixed for the lifetime of the controller, which is what
/// keeps the result card frozen while the user adds, edits, or removes items,
/// and across rebuilds from rotation, keyboard, or theme changes. Entering the
/// flow invalidates the provider so each visit is an independent draw.
class VerdictController extends Notifier<CanIVerdictResult> {
  @override
  CanIVerdictResult build() {
    final random = ref.read(randomProvider);
    final excessKcal = _inclusive(random, 100, 1000);
    return CanIVerdictResult(
      verdict: random.nextBool() ? Verdict.yes : Verdict.no,
      excessKcal: excessKcal,
      marginKcal: _inclusive(random, 50, 500),
      suggestions: _drawSuggestions(random, excessKcal),
    );
  }

  /// Picks [CanIVerdictResult.suggestionCount] distinct activities and works out
  /// how long each would take to burn [excessKcal].
  static List<CanIActivitySuggestion> _drawSuggestions(
      Random random, int excessKcal) {
    final pool = List<CanIActivity>.of(mockCanIActivities);
    final picked = <CanIActivitySuggestion>[];

    for (var i = 0; i < CanIVerdictResult.suggestionCount; i++) {
      // Draw without replacement so the card never offers the same sport twice.
      final activity = pool.removeAt(random.nextInt(pool.length));
      picked.add(CanIActivitySuggestion(
        activity: activity,
        minutes: _minutesToBurn(excessKcal, activity),
      ));
    }
    return picked;
  }

  /// Duration rounded to the nearest 5 minutes — the figure is a ballpark, and
  /// "35 min" reads as an estimate where "34 min" reads as a measurement.
  /// Clamped so a tiny excess still suggests a real session and a huge one
  /// doesn't suggest an afternoon.
  static int _minutesToBurn(int excessKcal, CanIActivity activity) {
    final raw = excessKcal / activity.kcalPerMinute;
    final rounded = (raw / 5).round() * 5;
    return rounded.clamp(5, 180);
  }

  /// Uniform integer in `[min, max]` — `nextInt` is exclusive at the top, so
  /// the span has to be widened by one to make the declared range inclusive.
  static int _inclusive(Random random, int min, int max) =>
      min + random.nextInt(max - min + 1);
}

final verdictControllerProvider =
    NotifierProvider<VerdictController, CanIVerdictResult>(
        VerdictController.new);
