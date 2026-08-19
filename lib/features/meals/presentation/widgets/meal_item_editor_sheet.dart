import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../domain/meal_item.dart';

/// Opens the item editor for [item] and resolves to the edited copy, or null if
/// the sheet was dismissed. Callers replace their list entry with the result.
Future<MealItem?> showMealItemEditor(BuildContext context, MealItem item) {
  return showModalBottomSheet<MealItem?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (_) => MealItemEditorSheet(item: item),
  );
}

/// Modal editor for one [MealItem]: emoji, name, kcal, and the macro split.
class MealItemEditorSheet extends StatefulWidget {
  final MealItem item;
  const MealItemEditorSheet({super.key, required this.item});

  @override
  State<MealItemEditorSheet> createState() => _MealItemEditorSheetState();
}

class _MealItemEditorSheetState extends State<MealItemEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _emoji;
  late final TextEditingController _kcal;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _name = TextEditingController(text: i.name);
    _emoji = TextEditingController(text: i.emoji);
    _kcal = TextEditingController(text: i.kcal == 0 ? '' : '${i.kcal}');
    _protein =
        TextEditingController(text: i.proteinG == 0 ? '' : '${i.proteinG}');
    _carbs = TextEditingController(text: i.carbsG == 0 ? '' : '${i.carbsG}');
    _fat = TextEditingController(text: i.fatG == 0 ? '' : '${i.fatG}');
  }

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    _kcal.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    super.dispose();
  }

  int _toInt(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  void _save() {
    final emoji = _emoji.text.trim().isEmpty ? '🍽️' : _emoji.text.trim();
    Navigator.of(context).pop(
      MealItem(
        name: _name.text.trim(),
        emoji: emoji,
        kcal: _toInt(_kcal),
        proteinG: _toInt(_protein),
        carbsG: _toInt(_carbs),
        fatG: _toInt(_fat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.md, AppSpacing.xl, inset + AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              SizedBox(
                width: 64,
                child: TextField(
                  controller: _emoji,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22),
                  decoration: const InputDecoration(hintText: '🍽️'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(hintText: 'Item name'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _kcal,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
                hintText: 'kcal', suffixText: 'kcal'),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _protein,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                      hintText: 'Protein', suffixText: 'g'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _carbs,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                      hintText: 'Carbs', suffixText: 'g'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: _fat,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                      hintText: 'Fats', suffixText: 'g'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.paper,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            child: const Text('Done',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}
