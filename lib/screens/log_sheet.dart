import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'log/activity_screen.dart';
import 'log/photo_meal_screen.dart';
import 'log/quick_add_screen.dart';
import 'log/weigh_in_sheet.dart';

/// Quick-log bottom sheet shown from the centered FAB in HomeShell.
/// Four options: Photo meal · Quick add · Activity · Weigh in. Each pops the
/// sheet and pushes its corresponding mock screen.
void showLogSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (_) => const _LogSheet(),
  );
}

class _LogSheet extends StatelessWidget {
  const _LogSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _LogOption(
              emoji: '📸',
              label: 'Photo meal',
              sub: 'AI analyzes your photo · 1 Bite',
              onSelected: (ctx) => Navigator.of(ctx).push(
                MaterialPageRoute(builder: (_) => const PhotoMealScreen()),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _LogOption(
              emoji: '✍️',
              label: 'Quick add',
              sub: 'Type meal details · Free',
              onSelected: (ctx) => Navigator.of(ctx).push(
                MaterialPageRoute(builder: (_) => const QuickAddScreen()),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _LogOption(
              emoji: '🏃',
              label: 'Activity',
              sub: 'Record a workout · Free',
              onSelected: (ctx) => Navigator.of(ctx).push(
                MaterialPageRoute(builder: (_) => const ActivityScreen()),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _LogOption(
              emoji: '⚖️',
              label: 'Weigh in',
              sub: "Log today's weight · Free",
              onSelected: showWeighInSheet,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _LogOption extends StatelessWidget {
  final String emoji;
  final String label;
  final String sub;
  final void Function(BuildContext outer) onSelected;
  const _LogOption({
    required this.emoji,
    required this.label,
    required this.sub,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mist,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: () {
          // Capture the parent navigator before popping; the sheet's own
          // BuildContext stops being mounted after pop, so we route via the
          // navigator's context for the next sheet/screen.
          final navigator = Navigator.of(context);
          final outer = navigator.context;
          navigator.pop();
          onSelected(outer);
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(sub,
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 13)),
                  ],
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
