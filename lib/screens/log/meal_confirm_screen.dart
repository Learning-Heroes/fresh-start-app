import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../mock/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Single editable component of a confirmable meal — what AI detected, or
/// what the user typed manually. Aggregated to a [MockMeal] on save.
class MealItem {
  String name;
  String emoji;
  int kcal;
  int proteinG;
  int carbsG;
  int fatG;

  MealItem({
    required this.name,
    required this.emoji,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });
}

/// Mock items shown after the camera "Analyzing…" overlay.
List<MealItem> mockDetectedMealItems() => [
      MealItem(
          name: 'Grilled chicken breast',
          emoji: '🍗',
          kcal: 220,
          proteinG: 38,
          carbsG: 0,
          fatG: 8),
      MealItem(
          name: 'Brown rice',
          emoji: '🍚',
          kcal: 200,
          proteinG: 4,
          carbsG: 42,
          fatG: 2),
      MealItem(
          name: 'Steamed broccoli',
          emoji: '🥦',
          kcal: 60,
          proteinG: 4,
          carbsG: 12,
          fatG: 1),
    ];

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
        ? [_blankItem()]
        : List<MealItem>.from(widget.initialItems);
  }

  MealItem _blankItem() => MealItem(
      name: '', emoji: '🍽️', kcal: 0, proteinG: 0, carbsG: 0, fatG: 0);

  int get _totalKcal => _items.fold(0, (s, i) => s + i.kcal);
  int get _totalP => _items.fold(0, (s, i) => s + i.proteinG);
  int get _totalC => _items.fold(0, (s, i) => s + i.carbsG);
  int get _totalF => _items.fold(0, (s, i) => s + i.fatG);

  Future<void> _editItem(int index) async {
    final result = await showModalBottomSheet<MealItem?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (_) => _ItemEditorSheet(item: _items[index]),
    );
    if (!mounted || result == null) return;
    setState(() => _items[index] = result);
  }

  Future<void> _removeItem(int index) async {
    setState(() => _items.removeAt(index));
  }

  Future<void> _addItem() async {
    final result = await showModalBottomSheet<MealItem?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (_) => _ItemEditorSheet(item: _blankItem()),
    );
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
            _ItemRow(
              item: _items[i],
              onTap: () => _editItem(i),
              onRemove: _items.length > 1 ? () => _removeItem(i) : null,
            ),
            if (i < _items.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _addItem,
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
          ),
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
              _TotalsRow(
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

class _ItemRow extends StatelessWidget {
  final MealItem item;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  const _ItemRow({required this.item, required this.onTap, this.onRemove});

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

class _TotalsRow extends StatelessWidget {
  final int kcal;
  final int protein;
  final int carbs;
  final int fat;
  const _TotalsRow(
      {required this.kcal,
      required this.protein,
      required this.carbs,
      required this.fat});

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
          const Text('Total',
              style: TextStyle(
                  color: AppColors.primaryDeep,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ItemEditorSheet extends StatefulWidget {
  final MealItem item;
  const _ItemEditorSheet({required this.item});

  @override
  State<_ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<_ItemEditorSheet> {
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
