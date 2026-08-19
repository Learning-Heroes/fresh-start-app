import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/can_i/presentation/can_i_button.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/widgets.dart';
import 'bites_store_screen.dart';
import 'log_sheet.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  static const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  static const _days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final targets = ref.watch(targetsProvider);
    final bites = ref.watch(bitesProvider);
    final streak = ref.watch(streakProvider);
    final name = ref.watch(userNameProvider);
    final meals = ref.watch(todayMealsProvider);

    final consumedKcal = meals.fold<int>(0, (s, m) => s + m.kcal);
    final protein = meals.fold<int>(0, (s, m) => s + m.proteinG);
    final carbs = meals.fold<int>(0, (s, m) => s + m.carbsG);
    final fat = meals.fold<int>(0, (s, m) => s + m.fatG);

    final now = DateTime.now();
    final dateStr = '${_days[now.weekday - 1]} ${_months[now.month - 1]} ${now.day}';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hey, $name 👋',
                              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
                          const SizedBox(height: 2),
                          Text(dateStr, style: theme.textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    StreakBadge(count: streak),
                    const SizedBox(width: AppSpacing.sm),
                    BitesChip(
                      count: bites,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BitesStoreScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Center(child: KcalRing(consumed: consumedKcal, target: targets.dailyKcal)),
                const SizedBox(height: AppSpacing.xxl),
                MacroBar(label: 'Protein', value: protein, target: targets.proteinG, color: AppColors.primary),
                const SizedBox(height: AppSpacing.lg),
                MacroBar(label: 'Carbs', value: carbs, target: targets.carbsG, color: AppColors.mint),
                const SizedBox(height: AppSpacing.lg),
                MacroBar(label: 'Fats', value: fat, target: targets.fatsG, color: AppColors.warning),
                const SizedBox(height: AppSpacing.xxl),
                Text("Today's meals", style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                if (meals.isEmpty)
                  EmptyState(
                    emoji: '🍽️',
                    title: 'No meals yet today',
                    subtitle:
                        'Tap Log to snap a photo, type one in, or pick from your saved meals.',
                    actionLabel: 'Log a meal',
                    onAction: () => showLogSheet(context),
                  ),
                ...meals.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.mist,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.paper,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                              ),
                              child: Text(m.emoji, style: const TextStyle(fontSize: 22)),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  const SizedBox(height: 2),
                                  Text('${m.time} · ${m.proteinG}P · ${m.carbsG}C · ${m.fatG}F',
                                      style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                ],
                              ),
                            ),
                            Text('${m.kcal} kcal',
                                style: AppTextStyles.tabularNum(const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.ink))),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      // Two stacked entry points: the joy-pink "Can I?" CTA sits directly above
      // the existing Log FAB. The Scaffold keeps the stack clear of the bottom
      // safe-area inset; the Log FAB itself is left untouched.
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const CanIButton(),
          const SizedBox(height: AppSpacing.md),
          FloatingActionButton.extended(
            backgroundColor: AppColors.ink,
            foregroundColor: AppColors.paper,
            onPressed: () => showLogSheet(context),
            icon: const Icon(Icons.add),
            label:
                const Text('Log', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}