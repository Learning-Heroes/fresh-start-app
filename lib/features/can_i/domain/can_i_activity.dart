import 'package:flutter/material.dart';

/// A sport the user could do to work off an excess, with the icon shown on its
/// suggestion card and a rough burn rate.
///
/// Mock data: the rates are ballpark figures for an average adult, good enough
/// to make the suggested durations feel sensible relative to each other
/// (swimming works off a given excess faster than hiking). Nothing here is a
/// nutritional claim, and none of it is persisted.
class CanIActivity {
  final String name;
  final IconData icon;

  /// Approximate kilocalories burned per minute.
  final double kcalPerMinute;

  const CanIActivity({
    required this.name,
    required this.icon,
    required this.kcalPerMinute,
  });
}

/// The pool suggestions are drawn from. Keep every entry a sport a phone user
/// can picture instantly, with a Material icon that actually reads at 20 px.
const List<CanIActivity> mockCanIActivities = [
  CanIActivity(name: 'Running', icon: Icons.directions_run, kcalPerMinute: 11),
  CanIActivity(name: 'Swimming', icon: Icons.pool, kcalPerMinute: 9),
  CanIActivity(name: 'Cycling', icon: Icons.directions_bike, kcalPerMinute: 8),
  CanIActivity(name: 'Rowing', icon: Icons.rowing, kcalPerMinute: 8.5),
  CanIActivity(name: 'Skiing', icon: Icons.downhill_skiing, kcalPerMinute: 7),
  CanIActivity(name: 'Tennis', icon: Icons.sports_tennis, kcalPerMinute: 7),
  CanIActivity(name: 'Football', icon: Icons.sports_soccer, kcalPerMinute: 8),
  CanIActivity(name: 'Hiking', icon: Icons.hiking, kcalPerMinute: 6),
  CanIActivity(name: 'Skating', icon: Icons.ice_skating, kcalPerMinute: 7.5),
  CanIActivity(name: 'Walking', icon: Icons.directions_walk, kcalPerMinute: 4),
];

/// One activity plus how long it would take to work off the excess.
class CanIActivitySuggestion {
  final CanIActivity activity;
  final int minutes;

  const CanIActivitySuggestion({required this.activity, required this.minutes});

  String get name => activity.name;
  IconData get icon => activity.icon;
}
