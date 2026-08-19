import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_text_styles.dart';
import '../../domain/can_i_activity.dart';
import '../../domain/verdict.dart';

/// Inline verdict card on the review screen.
///
/// The surface stays neutral whatever the verdict — only the outline and the
/// leading icon read [CanIVerdictResult.verdict], so the card never turns into
/// the full-screen colour wash it replaced. Everything shown comes from the
/// result, which is drawn once per flow entry, so nothing here moves while the
/// user edits the item list.
///
/// On a `no` the card also offers a couple of ways to work the excess off, one
/// small card per sport, instead of naming a single activity in prose.
class VerdictResultCard extends StatelessWidget {
  static const cardKey = Key('verdictResultCard');

  /// Outline width mandated by the design: thin enough to read as a hint, not
  /// as a full state change.
  static const double outlineWidth = 1.5;

  final CanIVerdictResult result;

  const VerdictResultCard({super.key, required this.result});

  Color get outlineColor =>
      result.isYes ? AppColors.success : AppColors.danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final headline = result.isYes
        ? l10n.canIVerdictYes(result.marginKcal)
        : l10n.canIVerdictNo(result.excessKcal);

    return Container(
      key: cardKey,
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: outlineColor, width: outlineWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                result.isYes ? Icons.check_circle_outline : Icons.error_outline,
                size: 22,
                color: outlineColor,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  headline,
                  // Tabular figures: the headline carries the drawn kcal, and
                  // this card sits right next to the totals block.
                  style: AppTextStyles.tabularNum(const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  )),
                ),
              ),
            ],
          ),
          if (!result.isYes) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.canIVerdictNoBurnOff,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // IntrinsicHeight so both option cards match the taller one; the
            // Row lives in an unbounded-height Column, where `stretch` alone
            // would resolve to an infinite height.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < result.suggestions.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ActivityOptionCard(
                          suggestion: result.suggestions[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One way to work off the excess: the sport's icon, its name, and how long it
/// would take. Deliberately smaller and lighter than the card it sits inside.
class ActivityOptionCard extends StatelessWidget {
  final CanIActivitySuggestion suggestion;

  const ActivityOptionCard({super.key, required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(suggestion.icon, size: 20, color: AppColors.primaryDark),
          const SizedBox(height: AppSpacing.xs),
          Text(
            suggestion.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.canIActivityDuration(suggestion.minutes),
            textAlign: TextAlign.center,
            style: AppTextStyles.tabularNum(const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDeep,
            )),
          ),
        ],
      ),
    );
  }
}
