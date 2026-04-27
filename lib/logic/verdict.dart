/// Daily verdict + streak math. Pure functions only — no Flutter, no I/O.
///
/// Operates on the `(kcal, protein, carbs, fat)` shape that lives in
/// `daily_summaries` (consumed) and `goals` (target). Carbs are tracked but
/// the verdict deliberately ignores them — protein and fat dominate body
/// composition outcomes; carbs are the residual.
library;

/// Macros for a single day — works for both consumed totals and target goals.
class Macros {
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;

  const Macros({
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
  });
}

enum Verdict { perfect, close, off }

const double _kcalPerfectTolerance = 0.15;
const double _kcalCloseTolerance = 0.20;
const double _proteinTolerance = 0.20;
const double _fatTolerance = 0.15;

/// Returns the absolute fractional deviation of [actual] from [target].
/// `_dev(95, 100)` → 0.05. `_dev(120, 100)` → 0.20. Returns 0 if target is 0.
double _dev(double actual, double target) {
  if (target <= 0) return 0;
  return (actual - target).abs() / target;
}

/// Daily verdict based on how close consumed totals land to target macros.
///
/// **Tolerances**
/// - kcal:    ±15% perfect · 15–20% close · >20% off
/// - protein: ±20% pass
/// - fat:     ±15% pass
///
/// **Rules**
/// - **Perfect** — all three axes (kcal, protein, fat) within their tolerance.
/// - **Close** — exactly one axis missed, **or** kcal is in the 15–20% band.
/// - **Off** — two or more axes missed, **or** kcal is more than 20% off.
///
/// Carbs are intentionally not part of the verdict.
Verdict computeDayVerdict({
  required Macros consumed,
  required Macros target,
}) {
  final kcalDev = _dev(consumed.kcal, target.kcal);
  final proteinMissed = _dev(consumed.proteinG, target.proteinG) > _proteinTolerance;
  final fatMissed = _dev(consumed.fatsG, target.fatsG) > _fatTolerance;
  final kcalMissed = kcalDev > _kcalPerfectTolerance;

  if (kcalDev > _kcalCloseTolerance) return Verdict.off;

  final missedCount = (kcalMissed ? 1 : 0) + (proteinMissed ? 1 : 0) + (fatMissed ? 1 : 0);

  if (missedCount >= 2) return Verdict.off;
  if (missedCount == 1) return Verdict.close;
  return Verdict.perfect;
}

/// Counts the current streak of perfect days, walking the list in reverse
/// (so most-recent verdicts come first when read backwards).
///
/// **Convention** — [verdicts] is chronological: oldest at index 0, most
/// recent at the end. The walk starts from the last element.
///
/// **Rules**
/// - `Verdict.perfect` → +1 to streak.
/// - `Verdict.close`   → freeze: doesn't extend, doesn't break — skip and continue.
/// - `Verdict.off`     → reset: stop counting and return whatever was collected
///   from more-recent days.
///
/// An empty list returns 0.
int computeStreak(List<Verdict> verdicts) {
  var streak = 0;
  for (var i = verdicts.length - 1; i >= 0; i--) {
    switch (verdicts[i]) {
      case Verdict.perfect:
        streak += 1;
      case Verdict.close:
        continue;
      case Verdict.off:
        return streak;
    }
  }
  return streak;
}
