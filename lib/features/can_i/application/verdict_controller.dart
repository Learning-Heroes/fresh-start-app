import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/verdict.dart';
import 'random_provider.dart';

/// Picks a uniform 50/50 [Verdict] once when built, using the injectable
/// [randomProvider]. The value stays fixed for the lifetime of the controller;
/// the verdict screen invalidates the provider on entry so each visit gets a
/// fresh coin flip.
class VerdictController extends Notifier<Verdict> {
  @override
  Verdict build() {
    final random = ref.read(randomProvider);
    return random.nextBool() ? Verdict.yes : Verdict.no;
  }
}

final verdictControllerProvider =
    NotifierProvider<VerdictController, Verdict>(VerdictController.new);
