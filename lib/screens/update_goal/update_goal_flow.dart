import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/profile_providers.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/widgets.dart';

const _routeName = 'update-goal-step';

/// Push the first screen of the update-goal mini-flow.
void enterUpdateGoalFlow(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute(
      settings: const RouteSettings(name: _routeName),
      builder: (_) => const UpdateGoalGoalScreen(),
    ),
  );
}

/// Pop all screens belonging to the update-goal flow, returning to whatever
/// pushed `enterUpdateGoalFlow` (typically Account).
void _exitFlow(BuildContext context) {
  Navigator.of(context).popUntil((r) => r.settings.name != _routeName);
}

void _pushNext(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(
    settings: const RouteSettings(name: _routeName),
    builder: (_) => page,
  ));
}

// ─── Step 1 — Goal selection ─────────────────────────────────────────────

class UpdateGoalGoalScreen extends ConsumerStatefulWidget {
  const UpdateGoalGoalScreen({super.key});

  @override
  ConsumerState<UpdateGoalGoalScreen> createState() => _UpdateGoalGoalState();
}

class _UpdateGoalGoalState extends ConsumerState<UpdateGoalGoalScreen> {
  GoalType? goal;
  final targetWeightCtrl = TextEditingController();
  DateTime? targetDate;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(onboardingProvider);
    goal = draft.goal;
    if (draft.targetWeightKg != null) {
      targetWeightCtrl.text = draft.targetWeightKg!.toStringAsFixed(1);
    }
    targetDate = draft.targetDate;
  }

  @override
  void dispose() {
    targetWeightCtrl.dispose();
    super.dispose();
  }

  bool get _valid =>
      goal != null &&
      double.tryParse(targetWeightCtrl.text) != null &&
      targetDate != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OnboardingScaffold(
      step: 1,
      totalSteps: 3,
      ctaLabel: 'Continue',
      onCta: _valid
          ? () {
              ref.read(onboardingProvider.notifier).setGoal(
                    goal: goal,
                    targetWeightKg: double.parse(targetWeightCtrl.text),
                    targetDate: targetDate,
                  );
              _pushNext(context, const _UpdateGoalBodyScreen());
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Update your goal", style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text("Pick what you're focused on now.",
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted)),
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
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primaryContainer
                            : AppColors.mist,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(g.emoji,
                              style: const TextStyle(fontSize: 28)),
                          const SizedBox(height: 6),
                          Text(g.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink)),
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
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
            ],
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
                initialDate: targetDate ??
                    DateTime(now.year, now.month + 3, now.day),
                firstDate: now,
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) setState(() => targetDate = picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 18),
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
                        color: targetDate == null
                            ? AppColors.muted
                            : AppColors.ink,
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

// ─── Step 2 — Body refresh (weight + activity) ───────────────────────────

class _UpdateGoalBodyScreen extends ConsumerStatefulWidget {
  const _UpdateGoalBodyScreen();

  @override
  ConsumerState<_UpdateGoalBodyScreen> createState() => _UpdateGoalBodyState();
}

class _UpdateGoalBodyState extends ConsumerState<_UpdateGoalBodyScreen> {
  final weightCtrl = TextEditingController();
  ActivityLevel? activity;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(onboardingProvider);
    final history = ref.read(weightHistoryProvider);
    final seedWeight = history.isNotEmpty
        ? history.last.weightKg
        : (draft.weightKg ?? 0);
    if (seedWeight > 0) {
      weightCtrl.text = seedWeight.toStringAsFixed(1);
    }
    activity = draft.activity;
  }

  @override
  void dispose() {
    weightCtrl.dispose();
    super.dispose();
  }

  bool get _valid =>
      double.tryParse(weightCtrl.text) != null && activity != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OnboardingScaffold(
      step: 2,
      totalSteps: 3,
      ctaLabel: 'Continue',
      onCta: _valid
          ? () {
              final draft = ref.read(onboardingProvider);
              ref.read(onboardingProvider.notifier).setBodyStats(
                    heightCm: draft.heightCm ?? 175,
                    weightKg: double.parse(weightCtrl.text),
                    dob: draft.dob ?? DateTime(1995, 1, 1),
                    sex: draft.sex ?? Sex.other,
                  );
              ref.read(onboardingProvider.notifier).setActivity(activity!);
              // Re-hydrate pregnancy state from the persisted profile so the
              // recomputed targets pick up the trimester adjustment even when
              // the in-memory draft was reset between sessions.
              final profile = ref.read(profileProvider).value;
              if (profile != null) {
                ref.read(onboardingProvider.notifier).setPregnancy(
                      isPregnant: profile.isPregnant,
                      dueDate: profile.dueDate,
                    );
              }
              _pushNext(context, const _UpdateGoalPreviewScreen());
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Refresh your body stats",
              style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text("Quick check — keeps your targets honest.",
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            controller: weightCtrl,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
            ],
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Current weight',
              suffixText: 'kg',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Activity level',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.sm),
          ...ActivityLevel.values.map((a) {
            final selected = activity == a;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                onTap: () => setState(() => activity = a),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryContainer
                        : AppColors.mist,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(a.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.label,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink)),
                            const SizedBox(height: 2),
                            Text(a.description,
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 12)),
                          ],
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check_circle,
                            color: AppColors.primary, size: 20),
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

// ─── Step 3 — Preview new targets ────────────────────────────────────────

class _UpdateGoalPreviewScreen extends ConsumerWidget {
  const _UpdateGoalPreviewScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final newTargets = ref.read(onboardingProvider.notifier).computeTargets();
    final currentTargets = ref.watch(targetsProvider);

    return OnboardingScaffold(
      step: 3,
      totalSteps: 3,
      ctaLabel: 'Save targets',
      onCta: () {
        ref.read(targetsProvider.notifier).set(newTargets);
        final messenger = ScaffoldMessenger.of(context);
        _exitFlow(context);
        messenger.showSnackBar(
          const SnackBar(content: Text('Targets updated')),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your new targets', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text("Computed from your goal, body stats, and activity.",
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: Column(
              children: [
                Text(
                  '${newTargets.dailyKcal}',
                  style: AppTextStyles.tabularNum(
                    theme.textTheme.displayLarge!.copyWith(
                      color: AppColors.primary,
                      fontSize: 72,
                      height: 1.0,
                    ),
                  ),
                ),
                Text(
                  'kcal / day  · was ${currentTargets.dailyKcal}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _MacroDelta(
            label: 'Protein',
            value: newTargets.proteinG,
            previous: currentTargets.proteinG,
            color: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          _MacroDelta(
            label: 'Carbs',
            value: newTargets.carbsG,
            previous: currentTargets.carbsG,
            color: AppColors.mint,
          ),
          const SizedBox(height: AppSpacing.md),
          _MacroDelta(
            label: 'Fats',
            value: newTargets.fatsG,
            previous: currentTargets.fatsG,
            color: AppColors.warning,
          ),
        ],
      ),
    );
  }
}

class _MacroDelta extends StatelessWidget {
  final String label;
  final int value;
  final int previous;
  final Color color;
  const _MacroDelta({
    required this.label,
    required this.value,
    required this.previous,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final delta = value - previous;
    final deltaText = delta == 0
        ? 'no change'
        : '${delta > 0 ? '+' : ''}$delta g vs $previous';
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 32,
            decoration:
                BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: AppSpacing.lg),
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${value}g',
                  style: AppTextStyles.tabularNum(const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink))),
              Text(deltaText,
                  style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
