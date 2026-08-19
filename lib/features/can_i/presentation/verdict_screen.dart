import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../application/verdict_controller.dart';
import '../domain/verdict.dart';

/// Routes to a fresh [VerdictScreen]: re-draws the 50/50 outcome (so every
/// entry is an independent coin flip), then pushes the full-screen verdict.
/// Pass [replace] to replace the current route (used by the image flow, which
/// replaces the capture mock).
void showVerdict(BuildContext context, {bool replace = false}) {
  ProviderScope.containerOf(context, listen: false)
      .invalidate(verdictControllerProvider);
  final route = MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => const VerdictScreen(),
  );
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}

/// Full-screen 50/50 verdict. The outcome is drawn once (by [showVerdict])
/// before this screen mounts and stays fixed for its lifetime. Closing or
/// continuing dismisses the entire flow back to Home; nothing is persisted and
/// no network call is made.
class VerdictScreen extends ConsumerWidget {
  const VerdictScreen({super.key});

  /// Tear down the verdict route plus any manual-entry / sheet route still in
  /// the stack, landing the user back on Home with no residual overlay.
  void _dismissToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verdict = ref.watch(verdictControllerProvider);
    final isYes = verdict == Verdict.yes;

    final background = isYes ? AppColors.success : AppColors.danger;
    final iconData = isYes ? Icons.check_rounded : Icons.close_rounded;
    final header = isYes ? 'Yes, you can' : "No, you can't";

    return PopScope(
      // System back is treated as Close: dismiss the whole flow to Home.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _dismissToHome(context);
      },
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => _dismissToHome(context),
                ),
              ),
              Center(
                // Scale down rather than overflow when the available height is
                // briefly tight (route transition, very short devices).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(iconData, color: Colors.white, size: 140),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        header,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _dismissToHome(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.ink,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
