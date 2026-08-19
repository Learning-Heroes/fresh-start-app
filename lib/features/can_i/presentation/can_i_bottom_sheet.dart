import 'package:flutter/material.dart';

import '../../../screens/log/photo_meal_screen.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../meals/domain/meal_item.dart';
import 'can_i_review_screen.dart';
import 'manual_entry_screen.dart';

/// Opens the "Can I?" entry sheet with two options: add via image (which
/// reuses the Log photo-capture mock) or add via manual entry. Both resolve
/// into [CanIReviewScreen].
void showCanISheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (_) => const _CanISheet(),
  );
}

class _CanISheet extends StatelessWidget {
  const _CanISheet();

  // Pop the sheet first (its own context stops being mounted after pop), then
  // route via the parent navigator — mirrors the Log sheet pattern.
  void _openImage(BuildContext sheetContext) {
    final navigator = Navigator.of(sheetContext);
    final outer = navigator.context;
    navigator.pop();
    Navigator.of(outer).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoMealScreen(
          // Reuse the capture mock verbatim, but route confirmation to the
          // review screen instead of the (Bites-debiting) meal-confirm screen.
          // Same mock detection list, so the two surfaces show the same plate.
          onConfirmed: (ctx) =>
              showCanIReview(ctx, items: mockDetectedMealItems()),
        ),
      ),
    );
  }

  void _openManual(BuildContext sheetContext) {
    final navigator = Navigator.of(sheetContext);
    final outer = navigator.context;
    navigator.pop();
    Navigator.of(outer).push(
      MaterialPageRoute<void>(builder: (_) => const ManualEntryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CanIOption(
              emoji: '📸',
              label: 'Add via image',
              onSelected: _openImage,
            ),
            const SizedBox(height: AppSpacing.md),
            _CanIOption(
              emoji: '✍️',
              label: 'Add via manual entry',
              onSelected: _openManual,
            ),
          ],
        ),
      ),
    );
  }
}

class _CanIOption extends StatelessWidget {
  final String emoji;
  final String label;
  final void Function(BuildContext context) onSelected;
  const _CanIOption({
    required this.emoji,
    required this.label,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mist,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: () => onSelected(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
