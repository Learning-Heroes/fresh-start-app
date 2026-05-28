import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/widgets.dart';
import 'onboarding_goal_screen.dart';

class OnboardingActivityScreen extends ConsumerStatefulWidget {
  const OnboardingActivityScreen({super.key});
  @override
  ConsumerState<OnboardingActivityScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingActivityScreen> {
  ActivityLevel? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPregnancyStep = ref.watch(pregnancyStepApplicableProvider);
    return OnboardingScaffold(
      step: hasPregnancyStep ? 4 : 3,
      totalSteps: hasPregnancyStep ? 6 : 5,
      ctaLabel: 'Continue',
      onCta: selected == null
          ? null
          : () {
              ref.read(onboardingProvider.notifier).setActivity(selected!);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OnboardingGoalScreen()),
              );
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How active are you?', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text('Pick the level that best matches your typical week.',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.xl),
          ...ActivityLevel.values.map((a) {
            final isSelected = selected == a;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                onTap: () => setState(() => selected = a),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryContainer : AppColors.mist,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(a.emoji, style: const TextStyle(fontSize: 32)),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.label,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink)),
                            const SizedBox(height: 2),
                            Text(a.description,
                                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle, color: AppColors.primary, size: 24),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}