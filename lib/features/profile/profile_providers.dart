import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/providers/auth_providers.dart';
import '../../models/models.dart';

/// Minimal projection of the `profiles` row the app reads after onboarding.
/// Today this exposes only the fields needed by the pregnancy flow; expand
/// it as other features start to need the persisted profile.
@immutable
class Profile {
  final Sex? sex;
  final bool isPregnant;
  final DateTime? dueDate;

  const Profile({this.sex, this.isPregnant = false, this.dueDate});

  Profile copyWith({Sex? sex, bool? isPregnant, DateTime? dueDate, bool clearDueDate = false}) =>
      Profile(
        sex: sex ?? this.sex,
        isPregnant: isPregnant ?? this.isPregnant,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      );
}

Sex? _parseSex(String? raw) {
  switch (raw) {
    case 'male':
      return Sex.male;
    case 'female':
      return Sex.female;
    case 'other':
      return Sex.other;
    default:
      return null;
  }
}

String _sexToDb(Sex s) => switch (s) {
      Sex.male => 'male',
      Sex.female => 'female',
      Sex.other => 'other',
    };

DateTime? _parseDate(dynamic raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw;
  return DateTime.tryParse(raw.toString());
}

/// Reads the signed-in user's profile row, exposing the pregnancy-relevant
/// fields to the rest of the app. Returns a default Profile (isPregnant=false)
/// if no row exists yet — onboarding will create it.
class ProfileController extends AsyncNotifier<Profile> {
  @override
  Future<Profile> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const Profile();
    final row = await ref
        .watch(supabaseClientProvider)
        .from('profiles')
        .select('sex, is_pregnant, due_date')
        .eq('user_id', user.id)
        .maybeSingle();
    if (row == null) return const Profile();
    return Profile(
      sex: _parseSex(row['sex'] as String?),
      isPregnant: (row['is_pregnant'] as bool?) ?? false,
      dueDate: _parseDate(row['due_date']),
    );
  }

  /// Upsert the pregnancy fields (and optionally sex, in case the row hasn't
  /// been created yet) onto the user's profiles row. Throws on Supabase
  /// failure so callers can surface a toast and decide whether to advance.
  /// When there is no signed-in user (dev skip path in debug builds),
  /// updates local state only and returns without hitting the network —
  /// AuthGate prevents this case in production.
  Future<void> updatePregnancy({
    required bool isPregnant,
    DateTime? dueDate,
    Sex? sex,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = AsyncData(
        (state.value ?? const Profile()).copyWith(
          sex: sex,
          isPregnant: isPregnant,
          dueDate: isPregnant ? dueDate : null,
          clearDueDate: !isPregnant || dueDate == null,
        ),
      );
      return;
    }
    final dueIso = (isPregnant && dueDate != null)
        ? '${dueDate.year.toString().padLeft(4, '0')}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}'
        : null;
    final payload = <String, dynamic>{
      'user_id': user.id,
      'is_pregnant': isPregnant,
      'due_date': dueIso,
    };
    if (sex != null) payload['sex'] = _sexToDb(sex);
    await ref.read(supabaseClientProvider).from('profiles').upsert(payload);
    // Optimistic local update so listeners see the change before the next
    // read from Supabase round-trips.
    state = AsyncData(
      (state.value ?? const Profile()).copyWith(
        sex: sex,
        isPregnant: isPregnant,
        dueDate: dueIso == null ? null : dueDate,
        clearDueDate: dueIso == null,
      ),
    );
  }
}

final profileProvider = AsyncNotifierProvider<ProfileController, Profile>(ProfileController.new);
