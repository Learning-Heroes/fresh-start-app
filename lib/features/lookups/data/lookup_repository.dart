import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/activity_type.dart';
import '../models/meal_type.dart';

/// Reads the public lookup tables. Anonymous selects are allowed via the
/// `public_read` RLS policy, so no session is required.
class LookupRepository {
  final SupabaseClient _client;
  const LookupRepository(this._client);

  Future<List<MealType>> fetchMealTypes() async {
    final rows = await _client
        .from('meal_types')
        .select()
        .eq('active', true)
        .order('sort_order');
    return (rows as List)
        .map((r) => MealType.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<ActivityType>> fetchActivityTypes() async {
    final rows = await _client
        .from('activity_types')
        .select()
        .eq('active', true)
        .order('sort_order');
    return (rows as List)
        .map((r) => ActivityType.fromJson(r as Map<String, dynamic>))
        .toList();
  }
}
