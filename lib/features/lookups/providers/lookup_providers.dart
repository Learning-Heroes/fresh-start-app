import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/lookup_repository.dart';
import '../models/activity_type.dart';
import '../models/meal_type.dart';

/// Cold-start network budget. Anything slower than this falls back to the
/// bundled snapshot so the UI is never gated on a slow lookup fetch.
const _fetchTimeout = Duration(seconds: 3);

/// Path of the offline snapshot bundled with the app. Used when the network
/// call fails or times out.
const _fallbackAsset = 'assets/seed/lookup_fallback.json';

final lookupRepositoryProvider = Provider<LookupRepository>(
  (ref) => LookupRepository(ref.watch(supabaseClientProvider)),
);

/// Cached parse of the bundled fallback JSON. The asset is a few hundred bytes
/// — but we still avoid re-parsing on every retry.
Map<String, dynamic>? _cachedFallback;
Future<Map<String, dynamic>> _loadFallback() async {
  final cached = _cachedFallback;
  if (cached != null) return cached;
  final raw = await rootBundle.loadString(_fallbackAsset);
  final parsed = jsonDecode(raw) as Map<String, dynamic>;
  _cachedFallback = parsed;
  return parsed;
}

class MealTypesNotifier extends AsyncNotifier<List<MealType>> {
  @override
  Future<List<MealType>> build() => _load();

  Future<List<MealType>> _load() async {
    try {
      final repo = ref.read(lookupRepositoryProvider);
      return await repo.fetchMealTypes().timeout(_fetchTimeout);
    } catch (_) {
      final fallback = await _loadFallback();
      final rows = (fallback['meal_types'] as List).cast<Map<String, dynamic>>();
      return rows.map(MealType.fromMap).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_load);
  }
}

final mealTypesProvider =
    AsyncNotifierProvider<MealTypesNotifier, List<MealType>>(
  MealTypesNotifier.new,
);

class ActivityTypesNotifier extends AsyncNotifier<List<ActivityType>> {
  @override
  Future<List<ActivityType>> build() => _load();

  Future<List<ActivityType>> _load() async {
    try {
      final repo = ref.read(lookupRepositoryProvider);
      return await repo.fetchActivityTypes().timeout(_fetchTimeout);
    } catch (_) {
      final fallback = await _loadFallback();
      final rows =
          (fallback['activity_types'] as List).cast<Map<String, dynamic>>();
      return rows.map(ActivityType.fromMap).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_load);
  }
}

final activityTypesProvider =
    AsyncNotifierProvider<ActivityTypesNotifier, List<ActivityType>>(
  ActivityTypesNotifier.new,
);
