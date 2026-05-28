import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/widgets.dart';
import 'onboarding_targets_screen.dart';

class OnboardingGoalScreen extends ConsumerStatefulWidget {
  const OnboardingGoalScreen({super.key});
  @override
  ConsumerState<OnboardingGoalScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingGoalScreen> {
  GoalType? goal;
  final targetWeightCtrl = TextEditingController();
  DateTime? targetDate;

  bool get _valid => goal != null &&
      double.tryParse(targetWeightCtrl.text) != null &&
      targetDate != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPregnancyStep = ref.watch(pregnancyStepApplicableProvider);
    return OnboardingScaffold(
      step: hasPregnancyStep ? 5 : 4,
      totalSteps: hasPregnancyStep ? 6 : 5,
      ctaLabel: 'See my targets',
      onCta: _valid
          ? () {
              ref.read(onboardingProvider.notifier).setGoal(
                    goal: goal,
                    targetWeightKg: double.parse(targetWeightCtrl.text),
                    targetDate: targetDate,
                  );
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OnboardingTargetsScreen()),
              );
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What's your goal?", style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: GoalType.values.map((g) {
              final selected = goal == g;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    onTap: () => setState(() => goal = g),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primaryContainer : AppColors.mist,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(
                          color: selected ? AppColors.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(g.emoji, style: const TextStyle(fontSize: 28)),
                          const SizedBox(height: 6),
                          Text(g.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            controller: targetWeightCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Target weight',
              suffixText: 'kg',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: targetDate ?? DateTime(now.year, now.month + 3, now.day),
                firstDate: now,
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) setState(() => targetDate = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.flag_outlined, color: AppColors.muted),
                  const SizedBox(width: 12),
                  Text(
                    targetDate == null
                        ? 'Target date'
                        : '${targetDate!.day}/${targetDate!.month}/${targetDate!.year}',
                    style: TextStyle(
                        color: targetDate == null ? AppColors.muted : AppColors.ink,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}