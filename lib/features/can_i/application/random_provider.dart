import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Source of randomness for the "Can I?" verdict.
///
/// Exposed as a provider so tests can override it with a seeded [Random] (or a
/// fake) and make the 50/50 outcome deterministic.
final randomProvider = Provider<Random>((ref) => Random());
