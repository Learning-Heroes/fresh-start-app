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
                          color: AppColors.muted, fontWeight: FontWeight.w600)),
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
                    disabledForegroundColor: AppColors.muted,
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

/// Donut ring that fills clockwise from 12 o'clock. Inner content (number,
/// label, subtotal) and ring thickness scale proportionally with [size],
/// anchored so the default 220px ring renders identically to before.
///
/// `consumed` is animated: when it changes (e.g. after a meal save), both the
/// pie sweep and the centre numbers tween from the previous value to the new
/// one over 600ms (per the design system "ring fill on meal save" guideline).
class KcalRing extends StatelessWidget {
  final int consumed;
  final int target;
  final double size;

  const KcalRing({super.key, required this.consumed, required this.target, this.size = 220});

  @override
  Widget build(BuildContext context) {
    final scale = size / 220;
    final ringThickness = 22 * scale;
    final numberSize = 48 * scale;
    final labelSize = (14 * scale).clamp(11.0, 20.0);
    final subSize = (12 * scale).clamp(11.0, 16.0);
    final innerSpacing = (AppSpacing.sm * scale).clamp(2.0, AppSpacing.sm);

    return TweenAnimationBuilder<double>(
      // begin: null → animates from the previous end value (the last `consumed`)
      // to the new one, giving a smooth sweep on meal-save.
      tween: Tween<double>(end: consumed.toDouble()),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, animatedConsumed, _) {
        final consumedNow = animatedConsumed;
        final consumedInt = consumedNow.round();
        final remaining = (target - consumedInt).clamp(0, target);
        final consumedClamped = consumedNow.clamp(0.0, target.toDouble());
        final remainingClamped = (target - consumedClamped).clamp(0.0, target.toDouble());
        final pct = target == 0 ? 0.0 : (consumedNow / target).clamp(0.0, 1.0);

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(PieChartData(
                startDegreeOffset: -90,
                sectionsSpace: 0,
                centerSpaceRadius: size / 2 - ringThickness,
                sections: [
                  PieChartSectionData(
                    value: consumedClamped == 0 ? 0.0001 : consumedClamped,
                    color: pct >= 1.0 ? AppColors.warning : AppColors.primary,
                    radius: ringThickness,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: remainingClamped == 0 ? 0.0001 : remainingClamped,
                    color: AppColors.mist,
                    radius: ringThickness,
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
                      Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: numberSize),
                    ),
                  ),
                  Text('kcal left', style: TextStyle(color: AppColors.muted, fontSize: labelSize)),
                  SizedBox(height: innerSpacing),
                  Text('$consumedInt / $target',
                      style: AppTextStyles.tabularNum(TextStyle(
                          color: AppColors.muted, fontSize: subSize, fontWeight: FontWeight.w600))),
                ],
              ),
            ],
          ),
        );
      },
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
                    color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w500))),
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
      color: AppColors.joyContainer,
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

/// Pill badge showing the current daily streak: 🔥 + count, with the flame
/// subtly pulsing on a 2s loop. Tap opens a mock streak history sheet.
class StreakBadge extends StatefulWidget {
  final int count;
  final VoidCallback? onTap;
  const StreakBadge({super.key, required this.count, this.onTap});

  @override
  State<StreakBadge> createState() => _StreakBadgeState();
}

class _StreakBadgeState extends State<StreakBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.12)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _streakContainer,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        onTap: widget.onTap ?? () => showStreakHistorySheet(context, widget.count),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scale,
                child: const Text('🔥', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 6),
              Text('${widget.count}',
                  style: AppTextStyles.tabularNum(const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.ink))),
            ],
          ),
        ),
      ),
    );
  }

  // Warm amber tint — pairs with 🔥 without competing with the pink Bites chip.
  static const Color _streakContainer = Color(0xFFFFEFB0);
}

/// Mock streak history modal — last 7 days with on/off markers.
void showStreakHistorySheet(BuildContext context, int count) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (_) => _StreakHistorySheet(count: count),
  );
}

class _StreakHistorySheet extends StatelessWidget {
  final int count;
  const _StreakHistorySheet({required this.count});

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onCount = count.clamp(0, 7);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 28)),
              const SizedBox(width: AppSpacing.sm),
              Text('$count day streak', style: theme.textTheme.headlineMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text('Keep it going — log a meal today.',
              style: TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final isOn = i < onCount;
              return Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isOn ? const Color(0xFFFFEFB0) : AppColors.mist,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    ),
                    child: Text(isOn ? '🔥' : '·',
                        style: TextStyle(
                            fontSize: isOn ? 16 : 18,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(_dayLabels[i],
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ],
              );
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}