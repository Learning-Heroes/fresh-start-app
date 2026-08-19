import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_text_styles.dart';

/// Summary block for a confirmable meal: total kcal over the macro split.
/// Numbers use tabular figures so they don't jitter as items are edited.
class MealTotalsRow extends StatelessWidget {
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;
  final String label;

  const MealTotalsRow({
    super.key,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.label = 'Total',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.mintWash,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$kcal kcal',
                    style: AppTextStyles.tabularNum(const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        color: AppColors.primaryDeep))),
                Text('${protein}P · ${carbs}C · ${fat}F',
                    style: AppTextStyles.tabularNum(const TextStyle(
                        color: AppColors.primaryDeep,
                        fontSize: 12,
                        fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          Text(label,
              style: const TextStyle(
                  color: AppColors.primaryDeep,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
