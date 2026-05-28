import 'package:flutter/foundation.dart';

/// A row from the `meal_types` lookup table. Identity is the `code` —
/// label/emoji/order can change without invalidating references elsewhere.
@immutable
class MealType {
  final String code;
  final String labelEn;
  final String labelEs;
  final String emoji;
  final int sortOrder;
  final bool active;

  const MealType({
    required this.code,
    required this.labelEn,
    required this.labelEs,
    required this.emoji,
    required this.sortOrder,
    required this.active,
  });

  /// Build from a Supabase row map.
  factory MealType.fromJson(Map<String, dynamic> json) => MealType(
        code: json['code'] as String,
        labelEn: json['label_en'] as String,
        labelEs: json['label_es'] as String,
        emoji: json['emoji'] as String,
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
        active: (json['active'] as bool?) ?? true,
      );

  /// Build from the bundled fallback JSON map. Same shape as Supabase rows
  /// today — kept as a separate constructor so we can diverge later (e.g. if
  /// the offline file gains a schema_version field).
  factory MealType.fromMap(Map<String, dynamic> map) => MealType.fromJson(map);

  String label(String languageCode) =>
      languageCode == 'es' ? labelEs : labelEn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is MealType && other.code == code);

  @override
  int get hashCode => code.hashCode;
}
