import 'package:flutter/foundation.dart';

/// Allowed values for `activity_types.default_intensity`. Kept as an enum so
/// the activity log UI can switch on it without re-parsing the string.
enum ActivityIntensity {
  low,
  medium,
  high;

  static ActivityIntensity fromString(String? value) {
    switch (value) {
      case 'low':
        return ActivityIntensity.low;
      case 'high':
        return ActivityIntensity.high;
      case 'medium':
      default:
        return ActivityIntensity.medium;
    }
  }
}

/// A row from the `activity_types` lookup table.
@immutable
class ActivityType {
  final String code;
  final String labelEn;
  final String labelEs;
  final String emoji;
  final ActivityIntensity defaultIntensity;
  final int sortOrder;
  final bool active;

  const ActivityType({
    required this.code,
    required this.labelEn,
    required this.labelEs,
    required this.emoji,
    required this.defaultIntensity,
    required this.sortOrder,
    required this.active,
  });

  factory ActivityType.fromJson(Map<String, dynamic> json) => ActivityType(
        code: json['code'] as String,
        labelEn: json['label_en'] as String,
        labelEs: json['label_es'] as String,
        emoji: json['emoji'] as String,
        defaultIntensity:
            ActivityIntensity.fromString(json['default_intensity'] as String?),
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
        active: (json['active'] as bool?) ?? true,
      );

  factory ActivityType.fromMap(Map<String, dynamic> map) =>
      ActivityType.fromJson(map);

  String label(String languageCode) =>
      languageCode == 'es' ? labelEs : labelEn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ActivityType && other.code == code);

  @override
  int get hashCode => code.hashCode;
}
