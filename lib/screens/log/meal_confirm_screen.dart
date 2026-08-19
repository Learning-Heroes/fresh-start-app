import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/meals/domain/meal_item.dart';
import '../../features/meals/presentation/widgets/meal_add_item_button.dart';
import '../../features/meals/presentation/widgets/meal_item_editor_sheet.dart';
import '../../features/meals/presentation/widgets/meal_item_row.dart';
import '../../features/meals/presentation/widgets/meal_totals_row.dart';
import '../../mock/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class MealConfirmScreen extends ConsumerStatefulWidget {
  final List<MealItem> initialItems;
  final int bitesCost;
  final String sourceLabel;

  const MealConfirmScreen({
    super.key,
    required this.initialItems,
    this.bitesCost = 0,
    this.sourceLabel = 'Manual entry',
  });

  @override
  ConsumerState<MealConfirmScreen> createState() => _MealConfirmScreenState();
}

class _MealConfirmScreenState extends ConsumerState<MealConfirmScreen> {
  late List<MealItem> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.initialItems.isEmpty
        ? [blankMealItem()]
        : List<MealItem>.from(widget.initialItems);
  }

  int get _totalKcal => _items.fold(0, (s, i) => s + i.kcal);
  int get _totalP => _items.fold(0, (s, i) => s + i.proteinG);
  int get _totalC => _items.fold(0, (s, i) => s + i.carbsG);
  int get _totalF => _items.fold(0, (s, i) => s + i.fatG);

  Future<void> _editItem(int index) async {
    final result = await showMealItemEditor(context, _items[index]);
    if (!mounted || result == null) return;
    setState(() => _items[index] = result);
  }

  Future<void> _removeItem(int index) async {
    setState(() => _items.removeAt(index));
  }

  Future<void> _addItem() async {
    final result = await showMealItemEditor(context, blankMealItem());
    if (!mounted || result == null) return;
    setState(() => _items.add(result));
  }

  bool get _canSave =>
      _items.isNotEmpty && _items.any((i) => i.kcal > 0 && i.name.trim().isNotEmpty);

  void _save() {
    final cost = widget.bitesCost;
    final bites = ref.read(bitesProvider);
    if (cost > bites) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough Bites to save this meal')),
      );
      return;
    }

    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final primary = _items.first;
    final mealName = _items.length == 1
        ? primary.name
        : '${primary.name} & ${_items.length - 1} more';

    final meal = MockMeal(
      name: mealName,
      emoji: primary.emoji,
      time: time,
      kcal: _totalKcal,
      proteinG: _totalP,
      carbsG: _totalC,
      fatG: _totalF,
    );

    ref.read(todayMealsProvider.notifier).add(meal);
    if (cost > 0) ref.read(bitesProvider.notifier).debit(cost);

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          cost > 0
              ? 'Meal saved · −$cost Bite'
              : 'Meal saved',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Confirm meal'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, 140),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.mintWash,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome,
                    size: 16, color: AppColors.primaryDeep),
                const SizedBox(width: AppSpacing.xs),
                Text(widget.sourceLabel,
                    style: const TextStyle(
                        color: AppColors.primaryDeep,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Items', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _items.length; i++) ...[
            MealItemRow(
              item: _items[i],
              onTap: () => _editItem(i),
              onRemove: _items.length > 1 ? () => _removeItem(i) : null,
            ),
            if (i < _items.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          MealAddItemButton(onPressed: _addItem),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md,
              AppSpacing.xl, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MealTotalsRow(
                  kcal: _totalKcal,
                  protein: _totalP,
                  carbs: _totalC,
                  fat: _totalF),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _canSave ? _save : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: AppColors.paper,
                  disabledBackgroundColor: AppColors.mist,
                  disabledForegroundColor: AppColors.muted,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                child: Text(widget.bitesCost > 0
                    ? 'Save meal (${widget.bitesCost} Bite)'
                    : 'Save meal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
