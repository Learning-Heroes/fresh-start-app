import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../mock/mock_data.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/widgets.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  static const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  static const _days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final targets = ref.watch(targetsProvider);
    final bites = ref.watch(bitesProvider);
    final name = ref.watch(userNameProvider);

    final consumedKcal = mockTodayMeals.fold<int>(0, (s, m) => s + m.kcal);
    final protein = mockTodayMeals.fold<int>(0, (s, m) => s + m.proteinG);
    final carbs = mockTodayMeals.fold<int>(0, (s, m) => s + m.carbsG);
    final fat = mockTodayMeals.fold<int>(0, (s, m) => s + m.fatG);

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
                              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceMuted)),
                          const SizedBox(height: 2),
                          Text(dateStr, style: theme.textTheme.headlineMedium),
                        ],
                      ),
                    ),
                    BitesChip(count: bites, onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bites store coming soon')),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Center(child: KcalRing(consumed: consumedKcal, target: targets.dailyKcal)),
                const SizedBox(height: AppSpacing.xxl),
                MacroBar(label: 'Protein', value: protein, target: targets.proteinG, color: AppColors.primary),
                const SizedBox(height: AppSpacing.lg),
                MacroBar(label: 'Carbs', value: carbs, target: targets.carbsG, color: AppColors.highlight),
                const SizedBox(height: AppSpacing.lg),
                MacroBar(label: 'Fats', value: fat, target: targets.fatsG, color: AppColors.accent),
                const SizedBox(height: AppSpacing.xxl),
                Text("Today's meals", style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                ...mockTodayMeals.map((m) => Padding(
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
                                      style: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 12)),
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.paper,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: AppColors.paper,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
            ),
            builder: (_) => const _LogSheet(),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Log', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _LogSheet extends StatelessWidget {
  const _LogSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.mist, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: AppSpacing.xl),
          _LogOption(emoji: '📸', label: 'Snap meal', sub: 'AI analyzes your photo · 1 Bite'),
          const SizedBox(height: AppSpacing.md),
          _LogOption(emoji: '✍️', label: 'Manual entry', sub: 'Type meal details · Free'),
          const SizedBox(height: AppSpacing.md),
          _LogOption(emoji: '🏃', label: 'Log activity', sub: 'Record a workout · Free'),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _LogOption extends StatelessWidget {
  final String emoji;
  final String label;
  final String sub;
  const _LogOption({required this.emoji, required this.label, required this.sub});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$label coming next turn')),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.mist,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(sub, style: const TextStyle(color: AppColors.onSurfaceMuted, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceMuted),
          ],
        ),
      ),
    );
  }
}