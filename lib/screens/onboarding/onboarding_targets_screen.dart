import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/widgets.dart';
import '../home_shell.dart';

class OnboardingTargetsScreen extends ConsumerWidget {
  const OnboardingTargetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final targets = ref.read(onboardingProvider.notifier).computeTargets();
    final hasPregnancyStep = ref.watch(pregnancyStepApplicableProvider);

    return OnboardingScaffold(
      step: hasPregnancyStep ? 6 : 5,
      totalSteps: hasPregnancyStep ? 6 : 5,
      ctaLabel: "Let's go",
      onCta: () {
        ref.read(targetsProvider.notifier).set(targets);
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeShell()),
          (_) => false,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your daily targets.', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text("Based on your stats and goal. We'll fine-tune as you log.",
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: Column(
              children: [
                Text('${targets.dailyKcal}',
                    style: AppTextStyles.tabularNum(
                      theme.textTheme.displayLarge!.copyWith(
                          color: AppColors.primary, fontSize: 72, height: 1.0),
                    )),
                const Text('kcal / day',
                    style: TextStyle(color: AppColors.muted, fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _MacroTile(label: 'Protein', value: targets.proteinG, color: AppColors.primary),
          const SizedBox(height: AppSpacing.md),
          _MacroTile(label: 'Carbs', value: targets.carbsG, color: AppColors.mint),
          const SizedBox(height: AppSpacing.md),
          _MacroTile(label: 'Fats', value: targets.fatsG, color: AppColors.warning),
        ],
      ),
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _MacroTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Container(width: 8, height: 32, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: AppSpacing.lg),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const Spacer(),
          Text('${value}g',
              style: AppTextStyles.tabularNum(const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink))),
        ],
      ),
    );
  }
}