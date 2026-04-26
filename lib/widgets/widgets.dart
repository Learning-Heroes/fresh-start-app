import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Shared scaffold for onboarding steps: progress, back arrow, content, primary CTA.
class OnboardingScaffold extends StatelessWidget {
  final int step;
  final int totalSteps;
  final Widget child;
  final String ctaLabel;
  final VoidCallback? onCta;

  const OnboardingScaffold({
    super.key,
    required this.step,
    required this.totalSteps,
    required this.child,
    required this.ctaLabel,
    required this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.ink),
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                      child: LinearProgressIndicator(
                        value: step / totalSteps,
                        minHeight: 6,
                        backgroundColor: AppColors.mist,
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text('$step / $totalSteps',
                      style: const TextStyle(
                          color: AppColors.onSurfaceMuted, fontWeight: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(child: SingleChildScrollView(child: child)),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onCta,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.paper,
                    disabledBackgroundColor: AppColors.mist,
                    disabledForegroundColor: AppColors.onSurfaceMuted,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: Text(ctaLabel),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Donut ring that fills clockwise from 12 o'clock.
class KcalRing extends StatelessWidget {
  final int consumed;
  final int target;
  final double size;

  const KcalRing({super.key, required this.consumed, required this.target, this.size = 220});

  @override
  Widget build(BuildContext context) {
    final remaining = (target - consumed).clamp(0, target);
    final consumedClamped = consumed.clamp(0, target).toDouble();
    final remainingClamped = remaining.toDouble();
    final pct = target == 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(PieChartData(
            startDegreeOffset: -90,
            sectionsSpace: 0,
            centerSpaceRadius: size / 2 - 22,
            sections: [
              PieChartSectionData(
                value: consumedClamped == 0 ? 0.0001 : consumedClamped,
                color: pct >= 1.0 ? AppColors.warning : AppColors.primary,
                radius: 22,
                showTitle: false,
              ),
              PieChartSectionData(
                value: remainingClamped == 0 ? 0.0001 : remainingClamped,
                color: AppColors.mist,
                radius: 22,
                showTitle: false,
              ),
            ],
          )),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$remaining',
                style: AppTextStyles.tabularNum(
                  Theme.of(context).textTheme.displayLarge!,
                ),
              ),
              const Text('kcal left', style: TextStyle(color: AppColors.onSurfaceMuted, fontSize: 14)),
              const SizedBox(height: AppSpacing.sm),
              Text('$consumed / $target',
                  style: AppTextStyles.tabularNum(const TextStyle(
                      color: AppColors.onSurfaceMuted, fontSize: 12, fontWeight: FontWeight.w600))),
            ],
          ),
        ],
      ),
    );
  }
}

class MacroBar extends StatelessWidget {
  final String label;
  final int value;
  final int target;
  final Color color;

  const MacroBar({
    super.key,
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = target == 0 ? 0.0 : (value / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text('${value}g / ${target}g',
                style: AppTextStyles.tabularNum(const TextStyle(
                    color: AppColors.onSurfaceMuted, fontSize: 12, fontWeight: FontWeight.w500))),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: AppColors.mist,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class BitesChip extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;
  const BitesChip({super.key, required this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.highlightContainer,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🍪', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text('$count Bites',
                  style: AppTextStyles.tabularNum(const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.ink))),
            ],
          ),
        ),
      ),
    );
  }
}