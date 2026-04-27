import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logic/verdict.dart';
import '../../mock/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/empty_state.dart';

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const _weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
const _fullWeekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Diary tab — two sub-tabs: Calendar (month grid with verdict markers) and
/// Saved (favorite meals for one-tap re-log).
class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.paper,
          foregroundColor: AppColors.ink,
          elevation: 0,
          title: const Text('Diary'),
          bottom: const TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.ink,
            unselectedLabelColor: AppColors.muted,
            labelStyle: TextStyle(fontWeight: FontWeight.w700),
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: 'Calendar'),
              Tab(text: 'Saved'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _CalendarTab(),
            _SavedMealsTab(),
          ],
        ),
      ),
    );
  }
}

class _CalendarTab extends StatefulWidget {
  const _CalendarTab();

  @override
  State<_CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<_CalendarTab> {
  // Page indexing: pages run 0..[_initialPage], where _initialPage = current
  // month. Going to a smaller index = older month. Future months are not
  // reachable (itemCount caps at _initialPage + 1).
  static const _initialPage = 600; // ~50 years of history is plenty
  late final PageController _pageController =
      PageController(initialPage: _initialPage);
  late final DateTime _today;
  late final DateTime _currentMonthStart;
  late final Map<DateTime, MockDay> _byDate;
  int _displayedPage = _initialPage;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = _dateOnly(now);
    _currentMonthStart = DateTime(now.year, now.month, 1);
    _byDate = {
      for (final d in mockPast30Days) _dateOnly(d.date): d,
    };
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime _monthForPage(int page) {
    final monthsBack = _initialPage - page;
    return DateTime(_currentMonthStart.year,
        _currentMonthStart.month - monthsBack, 1);
  }

  bool get _canGoForward => _displayedPage < _initialPage;

  void _goPrev() => _pageController.previousPage(
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  void _goNext() => _pageController.nextPage(
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  void _onDayTap(MockDay day) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DayDetailScreen(day: day)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedMonth = _monthForPage(_displayedPage);
    return Column(
      children: [
        const SizedBox(height: AppSpacing.md),
        _MonthHeader(
          month: displayedMonth,
          canGoForward: _canGoForward,
          onPrev: _goPrev,
          onNext: _canGoForward ? _goNext : null,
        ),
        const SizedBox(height: AppSpacing.md),
        const _DayOfWeekRow(),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _initialPage + 1,
            onPageChanged: (i) => setState(() => _displayedPage = i),
            itemBuilder: (_, page) {
              return _MonthGrid(
                month: _monthForPage(page),
                today: _today,
                data: _byDate,
                onDayTap: _onDayTap,
              );
            },
          ),
        ),
        const _Legend(),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

// ─── Saved tab ────────────────────────────────────────────────────────────

class _SavedMealsTab extends ConsumerWidget {
  const _SavedMealsTab();

  static String _nowHHmm() {
    final now = DateTime.now();
    String pad(int v) => v.toString().padLeft(2, '0');
    return '${pad(now.hour)}:${pad(now.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mockSavedMeals.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: EmptyState(
          emoji: '⭐',
          title: 'No saved meals yet',
          subtitle:
              'Star a meal from your diary to keep it here for one-tap re-log.',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      itemCount: mockSavedMeals.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (ctx, i) {
        final m = mockSavedMeals[i];
        return _SavedMealRow(
          meal: m,
          onTap: () {
            final logged = MockMeal(
              name: m.name,
              emoji: m.emoji,
              time: _nowHHmm(),
              kcal: m.kcal,
              proteinG: m.proteinG,
              carbsG: m.carbsG,
              fatG: m.fatG,
            );
            ref.read(todayMealsProvider.notifier).add(logged);
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text('Logged ${m.name}')),
            );
          },
        );
      },
    );
  }
}

class _SavedMealRow extends StatelessWidget {
  final MockMeal meal;
  final VoidCallback onTap;
  const _SavedMealRow({required this.meal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mist,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Text(meal.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meal.name,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      '${meal.kcal} kcal · ${meal.proteinG}P · ${meal.carbsG}C · ${meal.fatG}F',
                      style: AppTextStyles.tabularNum(const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: const Text(
                  'Log',
                  style: TextStyle(
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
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

class _MonthHeader extends StatelessWidget {
  final DateTime month;
  final bool canGoForward;
  final VoidCallback onPrev;
  final VoidCallback? onNext;
  const _MonthHeader({
    required this.month,
    required this.canGoForward,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left, color: AppColors.muted),
          ),
          Expanded(
            child: Center(
              child: Text(
                '${_monthNames[month.month - 1]} ${month.year}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: Icon(
              Icons.chevron_right,
              color: canGoForward ? AppColors.muted : AppColors.mist,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayOfWeekRow extends StatelessWidget {
  const _DayOfWeekRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: _weekdayLabels
            .map(
              (d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime today;
  final Map<DateTime, MockDay> data;
  final void Function(MockDay) onDayTap;
  const _MonthGrid({
    required this.month,
    required this.today,
    required this.data,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // Mon=1 → 0 leading
    final cells = <Widget>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(month.year, month.month, d);
      final isToday = date == today;
      final isFuture = date.isAfter(today);
      final mockDay = data[date];
      cells.add(_DayCell(
        date: date,
        isToday: isToday,
        isFuture: isFuture,
        day: mockDay,
        onTap: mockDay != null ? () => onDayTap(mockDay) : null,
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: GridView.count(
        crossAxisCount: 7,
        childAspectRatio: 1,
        physics: const NeverScrollableScrollPhysics(),
        children: cells,
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool isFuture;
  final MockDay? day;
  final VoidCallback? onTap;

  const _DayCell({
    required this.date,
    required this.isToday,
    required this.isFuture,
    required this.day,
    required this.onTap,
  });

  Color? _markerColor() {
    if (day == null) return null;
    return switch (day!.verdict) {
      Verdict.perfect => AppColors.primary,
      Verdict.close => AppColors.warning,
      Verdict.off => AppColors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textColor = isFuture
        ? AppColors.mist
        : isToday
            ? AppColors.paper
            : AppColors.ink;
    final cellBg = isToday ? AppColors.primary : Colors.transparent;
    final marker = _markerColor();

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(color: cellBg, shape: BoxShape.circle),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                SizedBox(
                  width: 6,
                  height: 6,
                  child: marker == null
                      ? null
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: isToday ? AppColors.paper : marker,
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.lg,
      children: const [
        _LegendItem(color: AppColors.primary, label: 'Perfect'),
        _LegendItem(color: AppColors.warning, label: 'Close'),
        _LegendItem(color: AppColors.danger, label: 'Off'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─── Day detail ───────────────────────────────────────────────────────────

class DayDetailScreen extends StatelessWidget {
  final MockDay day;
  const DayDetailScreen({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateLabel =
        '${_fullWeekdays[day.date.weekday - 1]}, ${_monthNames[day.date.month - 1]} ${day.date.day}';

    return Scaffold(
      appBar: AppBar(title: const Text('Day')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          children: [
            Text(dateLabel, style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.md),
            _VerdictBadge(verdict: day.verdict),
            const SizedBox(height: AppSpacing.xl),
            _TotalsRow(day: day),
            if (day.note != null) ...[
              const SizedBox(height: AppSpacing.xl),
              const _SectionTitle('Note'),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.mist,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Text(day.note!,
                    style: const TextStyle(fontSize: 15, height: 1.5)),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            const _SectionTitle('Meals'),
            if (day.meals.isEmpty)
              const EmptyState(
                emoji: '🍽️',
                title: 'No meals logged',
                subtitle: 'This day has no meal entries.',
              )
            else
              for (final meal in day.meals) _MealRow(meal: meal),
            if (day.activities.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              const _SectionTitle('Activities'),
              for (final a in day.activities) _ActivityRow(activity: a),
            ],
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _VerdictBadge extends StatelessWidget {
  final Verdict verdict;
  const _VerdictBadge({required this.verdict});

  @override
  Widget build(BuildContext context) {
    final (fg, bg, label, icon) = switch (verdict) {
      Verdict.perfect => (
          AppColors.primaryDeep,
          AppColors.primaryContainer,
          'Perfect day',
          Icons.check_circle_outline,
        ),
      Verdict.close => (
          AppColors.ink,
          AppColors.mist,
          'Close',
          Icons.error_outline,
        ),
      Verdict.off => (
          AppColors.paper,
          AppColors.danger,
          'Off track',
          Icons.close_rounded,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
                color: fg, fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  final MockDay day;
  const _TotalsRow({required this.day});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _TotalCell(label: 'kcal', value: '${day.kcal}'),
          _TotalCell(label: 'P', value: '${day.proteinG}g'),
          _TotalCell(label: 'C', value: '${day.carbsG}g'),
          _TotalCell(label: 'F', value: '${day.fatG}g'),
        ],
      ),
    );
  }
}

class _TotalCell extends StatelessWidget {
  final String label;
  final String value;
  const _TotalCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.tabularNum(const TextStyle(
              fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink)),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
              color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  const _SectionTitle(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(label, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class _MealRow extends StatelessWidget {
  final MockMeal meal;
  const _MealRow({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.mist,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Row(
          children: [
            Text(meal.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(meal.time,
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Text('${meal.kcal}',
                style: AppTextStyles.tabularNum(const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15))),
            const SizedBox(width: 4),
            const Text('kcal',
                style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final MockActivity activity;
  const _ActivityRow({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.mist,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Row(
          children: [
            Text(activity.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('${activity.durationMin} min',
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            Text('-${activity.kcalBurned}',
                style: AppTextStyles.tabularNum(const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.warning))),
            const SizedBox(width: 4),
            const Text('kcal',
                style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
