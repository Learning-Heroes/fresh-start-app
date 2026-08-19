import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../theme/app_text_styles.dart';
import '../../domain/meal_item.dart';

/// One row of a confirmable meal: emoji tile, name, macro line, kcal, and an
/// optional remove affordance. Tapping the row opens the item editor.
class MealItemRow extends StatelessWidget {
  final MealItem item;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  const MealItemRow(
      {super.key, required this.item, required this.onTap, this.onRemove});

  @override
  Widget build(BuildContext context) {
    final displayName = item.name.trim().isEmpty ? 'New item' : item.name;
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
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Text(item.emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(
                      '${item.proteinG}P · ${item.carbsG}C · ${item.fatG}F',
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Text('${item.kcal} kcal',
                  style: AppTextStyles.tabularNum(const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.ink))),
              if (onRemove != null) ...[
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  icon: const Icon(Icons.close,
                      size: 18, color: AppColors.muted),
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                ),
              ] else
                const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }
}
