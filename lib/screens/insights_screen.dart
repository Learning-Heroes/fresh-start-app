import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/verdict.dart';
import '../mock/mock_data.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/widgets.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

enum _Period {
  week('Week', 7),
  month('Month', 30),
  threeMo('3mo', 90),
  all('All', 9999);

  const _Period(this.label, this.days);
  final String label;
  final int days;
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  _Period _period = _Period.week;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targets = ref.watch(targetsProvider);
    final streak = ref.watch(streakProvider);

    final entries = mockPast30Days;
    final n = math.min(_period.days, entries.length);
    final slice = entries.sublist(entries.length - n);

    // Weight curve is driven by the live provider so weigh-ins appear on chart.
    final weightHistory = ref.watch(weightHistoryProvider);
    final wn = math.min(_period.days, weightHistory.length);
    final weightSlice = wn == 0
        ? const <WeightEntry>[]
        : weightHistory.sublist(weightHistory.length - wn);

    final perfect = slice.where((d) => d.verdict == Verdict.perfect).length;
    final avgKcal =
        (slice.fold<int>(0, (s, d) => s + d.kcal) / slice.length).round();
    final avgP = slice.fold<int>(0, (s, d) => s + d.proteinG) / slice.length;
    final avgC = slice.fold<int>(0, (s, d) => s + d.carbsG) / slice.length;
    final avgF = slice.fold<int>(0, (s, d) => s + d.fatG) / slice.length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          children: [
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text('Insights', style: theme.textTheme.headlineLarge),
                ),
                StreakBadge(count: streak),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _PeriodToggle(
              value: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: AppSpacing.lg),
            _VerdictSummary(
              perfect: perfect,
              total: slice.length,
              streak: streak,
              periodWord: _periodWord(_period),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ChartCard(
              title: 'Weight',
              subtitle: weightSlice.isEmpty
                  ? 'No weigh-ins yet'
                  : '${weightSlice.first.weightKg.toStringAsFixed(1)} → ${weightSlice.last.weightKg.toStringAsFixed(1)} kg',
              child: SizedBox(
                height: 160,
                child: _WeightChart(weights: weightSlice),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ChartCard(
              title: 'Daily kcal',
              subtitle: 'Avg $avgKcal · Target ${targets.dailyKcal}',
              child: SizedBox(
                height: 170,
                child: _KcalBars(slice: slice, target: targets.dailyKcal),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ChartCard(
              title: 'Macro split (avg)',
              subtitle: '$avgKcal kcal/day',
              child: _MacroDonutBlock(
                avgP: avgP,
                avgC: avgC,
                avgF: avgF,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ChartCard(
              title: 'Streak history',
              subtitle: 'Last ${math.min(slice.length, 14)} days',
              child: _StreakStrip(
                slice: slice.length <= 14
                    ? slice
                    : slice.sublist(slice.length - 14),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _ChartCard(
              title: 'Top logged meals',
              child: const _TopMealsList(),
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  static String _periodWord(_Period p) => switch (p) {
        _Period.week => 'this week',
        _Period.month => 'this month',
        _Period.threeMo => 'in 3 months',
        _Period.all => 'all-time',
      };
}

class _PeriodToggle extends StatelessWidget {
  final _Period value;
  final ValueChanged<_Period> onChanged;
  const _PeriodToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Row(
        children: [
          for (final p in _Period.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: p == value ? AppColors.paper : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    boxShadow: p == value
                        ? [
                            BoxShadow(
                              color: AppColors.ink.withValues(alpha: 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    p.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: p == value ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VerdictSummary extends StatelessWidget {
  final int perfect;
  final int total;
  final int streak;
  final String periodWord;
  const _VerdictSummary({
    required this.perfect,
    required this.total,
    required this.streak,
    required this.periodWord,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$perfect/$total ✅',
                    style: theme.textTheme.headlineLarge
                        ?.copyWith(color: AppColors.primaryDeep)),
                const SizedBox(height: 2),
                Text('perfect days $periodWord',
                    style: const TextStyle(
                        color: AppColors.primaryDeep,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('🔥 $streak',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(color: AppColors.primaryDeep)),
              const SizedBox(height: 2),
              const Text('on streak',
                  style: TextStyle(
                      color: AppColors.primaryDeep,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  const _ChartCard({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              if (subtitle != null)
                Flexible(
                  child: Text(
                    subtitle!,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w500),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _WeightChart extends StatelessWidget {
  final List<WeightEntry> weights;
  const _WeightChart({required this.weights});

  @override
  Widget build(BuildContext context) {
    if (weights.isEmpty) {
      return const Center(
        child: Text('No weigh-ins yet',
            style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
      );
    }
    final values = weights.map((e) => e.weightKg).toList();
    final minW = values.reduce(math.min);
    final maxW = values.reduce(math.max);
    final pad = math.max((maxW - minW) * 0.25, 0.4);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (weights.length - 1).toDouble().clamp(0.0, double.infinity),
        minY: minW - pad,
        maxY: maxW + pad,
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            curveSmoothness: 0.2,
            color: AppColors.primary,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            spots: [
              for (var i = 0; i < weights.length; i++)
                FlSpot(i.toDouble(), weights[i].weightKg),
            ],
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _KcalBars extends StatelessWidget {
  final List<MockDay> slice;
  final int target;
  const _KcalBars({required this.slice, required this.target});

  @override
  Widget build(BuildContext context) {
    final maxKcal = slice.map((d) => d.kcal).reduce(math.max);
    final maxY = math.max(target, maxKcal) * 1.15;
    final barWidth = slice.length <= 7
        ? 22.0
        : slice.length <= 14
            ? 12.0
            : 6.5;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY.toDouble(),
        minY: 0,
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        barTouchData: BarTouchData(enabled: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: target.toDouble(),
              color: AppColors.muted.withValues(alpha: 0.5),
              strokeWidth: 1,
              dashArray: const [4, 4],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                padding: const EdgeInsets.only(right: 4, bottom: 2),
                labelResolver: (_) => 'Target',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        barGroups: [
          for (var i = 0; i < slice.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: slice[i].kcal.toDouble(),
                  color: _verdictColor(slice[i].verdict),
                  width: barWidth,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MacroDonutBlock extends StatelessWidget {
  final double avgP;
  final double avgC;
  final double avgF;
  const _MacroDonutBlock({
    required this.avgP,
    required this.avgC,
    required this.avgF,
  });

  @override
  Widget build(BuildContext context) {
    final pCal = avgP * 4;
    final cCal = avgC * 4;
    final fCal = avgF * 9;
    final total = pCal + cCal + fCal;
    int pct(double v) => total <= 0 ? 0 : (v / total * 100).round();

    return SizedBox(
      height: 150,
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 36,
                sectionsSpace: 2,
                startDegreeOffset: -90,
                pieTouchData: PieTouchData(enabled: false),
                sections: [
                  PieChartSectionData(
                    value: pCal,
                    color: AppColors.primary,
                    title: '${pct(pCal)}%',
                    radius: 26,
                    titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.paper),
                  ),
                  PieChartSectionData(
                    value: cCal,
                    color: AppColors.mint,
                    title: '${pct(cCal)}%',
                    radius: 26,
                    titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink),
                  ),
                  PieChartSectionData(
                    value: fCal,
                    color: AppColors.warning,
                    title: '${pct(fCal)}%',
                    radius: 26,
                    titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.paper),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MacroLegendRow(
                    color: AppColors.primary,
                    label: 'Protein',
                    value: '${avgP.round()}g'),
                const SizedBox(height: AppSpacing.sm),
                _MacroLegendRow(
                    color: AppColors.mint,
                    label: 'Carbs',
                    value: '${avgC.round()}g'),
                const SizedBox(height: AppSpacing.sm),
                _MacroLegendRow(
                    color: AppColors.warning,
                    label: 'Fats',
                    value: '${avgF.round()}g'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroLegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _MacroLegendRow(
      {required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink)),
      ],
    );
  }
}

class _StreakStrip extends StatelessWidget {
  final List<MockDay> slice;
  const _StreakStrip({required this.slice});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final d in slice)
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _verdictColor(d.verdict).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _verdictColor(d.verdict),
                width: 1.2,
              ),
            ),
            child: Text(
              _verdictGlyph(d.verdict),
              style: const TextStyle(fontSize: 11),
            ),
          ),
      ],
    );
  }
}

class _TopMealsList extends StatelessWidget {
  const _TopMealsList();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < mockTopMeals.length; i++) ...[
          _TopMealRow(meal: mockTopMeals[i]),
          if (i < mockTopMeals.length - 1)
            const Divider(
              height: AppSpacing.md,
              thickness: 0.8,
              color: AppColors.cloud,
            ),
        ],
      ],
    );
  }
}

class _TopMealRow extends StatelessWidget {
  final MockTopMeal meal;
  const _TopMealRow({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: Text(meal.emoji, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${meal.count} times · ${meal.kcal} kcal',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

Color _verdictColor(Verdict v) => switch (v) {
      Verdict.perfect => AppColors.primary,
      Verdict.close => AppColors.warning,
      Verdict.off => AppColors.danger,
    };

String _verdictGlyph(Verdict v) => switch (v) {
      Verdict.perfect => '✓',
      Verdict.close => '~',
      Verdict.off => '×',
    };
