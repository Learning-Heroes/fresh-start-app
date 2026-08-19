import 'can_i_activity.dart';

/// Binary outcome of the (fake) "Can I?" verdict flow.
///
/// This is a prototype/UX exploration — the outcome is a coin flip, not a real
/// nutritional judgement. Nothing here is persisted.
enum Verdict { yes, no }

/// The verdict plus everything the result card shows.
///
/// All of it is drawn together, once, when the flow is entered, so the card
/// stays frozen while the user edits the item list. Only the fields matching the
/// verdict are meaningful: `no` reads [excessKcal] and [suggestions], `yes`
/// reads [marginKcal].
class CanIVerdictResult {
  final Verdict verdict;

  /// Kilocalories over the daily total. Range [100, 1000], `no` only.
  final int excessKcal;

  /// Kilocalories of margin left. Range [50, 500], `yes` only.
  final int marginKcal;

  /// Ways to work off [excessKcal] — distinct activities, each with its own
  /// duration. Always [suggestionCount] of them on a `no`.
  final List<CanIActivitySuggestion> suggestions;

  const CanIVerdictResult({
    required this.verdict,
    required this.excessKcal,
    required this.marginKcal,
    required this.suggestions,
  });

  /// How many options the card offers — a couple, so there is a choice without
  /// turning the card into a list.
  static const int suggestionCount = 2;

  bool get isYes => verdict == Verdict.yes;
}
