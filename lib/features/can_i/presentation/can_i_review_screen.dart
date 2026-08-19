import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../mock/mock_data.dart';
import '../../../state/app_state.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../meals/domain/meal_item.dart';
import '../../meals/presentation/widgets/meal_add_item_button.dart';
import '../../meals/presentation/widgets/meal_item_editor_sheet.dart';
import '../../meals/presentation/widgets/meal_item_row.dart';
import '../../meals/presentation/widgets/meal_totals_row.dart';
import '../application/verdict_controller.dart';
import 'widgets/verdict_result_card.dart';

/// Opens a fresh [CanIReviewScreen] for [items].
///
/// Invalidating the verdict controller here — once, before the route is pushed
/// — is what makes every entry an independent draw while keeping the result
/// frozen for the screen's whole lifetime. The route *replaces* its caller (the
/// capture mock or the manual-entry screen) so the system back gesture lands on
/// Home, which is what [CanIReviewScreen]'s discard semantics require.
void showCanIReview(BuildContext context, {required List<MealItem> items}) {
  ProviderScope.containerOf(context, listen: false)
      .invalidate(verdictControllerProvider);
  Navigator.of(context).pushReplacement(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => CanIReviewScreen(initialItems: items),
    ),
  );
}

/// Review surface of the "Can I?" flow: the Meal Confirm layout (editable item
/// list, add item, macro summary) with the verdict demoted to an inline card,
/// and Save / Discard instead of a single Continue.
///
/// Everything is in memory. Save appends one [MockMeal] to [todayMealsProvider]
/// — the mock daily totals Home reads — and nothing else; no Supabase write, no
/// Bites debit, no persistence.
class CanIReviewScreen extends ConsumerStatefulWidget {
  /// Keys for the two bottom CTAs, exposed so tests can target them without
  /// depending on the (localized) labels.
  static const saveKey = Key('canIReviewSave');
  static const discardKey = Key('canIReviewDiscard');

  final List<MealItem> initialItems;

  const CanIReviewScreen({super.key, required this.initialItems});

  @override
  ConsumerState<CanIReviewScreen> createState() => _CanIReviewScreenState();
}

class _CanIReviewScreenState extends ConsumerState<CanIReviewScreen> {
  late List<MealItem> _items;

  /// Latch so a double tap on Save adds the meal exactly once — the first tap
  /// starts a navigation, and the second could otherwise land before it ends.
  bool _saving = false;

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

  /// Same rule as Meal Confirm: something must actually be named and counted.
  /// This is also what disables Save once every item has been removed.
  bool get _canSave =>
      _items.any((i) => i.kcal > 0 && i.name.trim().isNotEmpty);

  Future<void> _editItem(int index) async {
    final result = await showMealItemEditor(context, _items[index]);
    if (!mounted || result == null) return;
    setState(() => _items[index] = result);
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  Future<void> _addItem() async {
    final result = await showMealItemEditor(context, blankMealItem());
    if (!mounted || result == null) return;
    setState(() => _items.add(result));
  }

  /// Tears down the whole flow — this screen plus anything left underneath —
  /// landing the user back on Home.
  void _dismissToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _save() {
    if (_saving || !_canSave) return;
    _saving = true;

    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final primary = _items.first;
    final mealName = _items.length == 1
        ? primary.name
        : '${primary.name} & ${_items.length - 1} more';

    ref.read(todayMealsProvider.notifier).add(
          MockMeal(
            name: mealName,
            emoji: primary.emoji,
            time: time,
            kcal: _totalKcal,
            proteinG: _totalP,
            carbsG: _totalC,
            fatG: _totalF,
          ),
        );

    _dismissToHome();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(verdictControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          // Closing is a discard: same teardown, no state write.
          onPressed: _dismissToHome,
        ),
        title: Text(l10n.canIReviewTitle),
      ),
      body: ListView(
        padding:
            const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
        children: [
          Text('Items', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < _items.length; i++) ...[
            MealItemRow(
              item: _items[i],
              onTap: () => _editItem(i),
              onRemove: () => _removeItem(i),
            ),
            if (i < _items.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          MealAddItemButton(onPressed: _addItem),
          const SizedBox(height: AppSpacing.lg),
          VerdictResultCard(result: result),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
          // Scrollable so an extreme accessibility text scale makes the footer
          // scroll rather than overflow: at ~2.4x the totals block plus the
          // stacked CTAs are taller than the room the Scaffold gives here.
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MealTotalsRow(
                  kcal: _totalKcal,
                  protein: _totalP,
                  carbs: _totalC,
                  fat: _totalF,
                ),
                const SizedBox(height: AppSpacing.md),
                _CtaRow(
                  saveLabel: l10n.canIReviewSave,
                  discardLabel: l10n.canIReviewDiscard,
                  onSave: _canSave ? _save : null,
                  onDiscard: _dismissToHome,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Save + Discard, side by side when they fit and stacked (Save on top) when
/// they don't. Measured rather than guessed, so a large text scale degrades
/// into the stacked layout instead of overflowing.
class _CtaRow extends StatelessWidget {
  final String saveLabel;
  final String discardLabel;
  final VoidCallback? onSave;
  final VoidCallback onDiscard;

  const _CtaRow({
    required this.saveLabel,
    required this.discardLabel,
    required this.onSave,
    required this.onDiscard,
  });

  static const TextStyle _labelStyle =
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  /// Horizontal room a button needs beyond its label: its own padding plus the
  /// tap-target slack Material adds around the child.
  static const double _buttonChrome = AppSpacing.xl * 2;

  double _labelWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: _labelStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return painter.width;
  }

  @override
  Widget build(BuildContext context) {
    final save = FilledButton(
      key: CanIReviewScreen.saveKey,
      onPressed: onSave,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.paper,
        disabledBackgroundColor: AppColors.mist,
        disabledForegroundColor: AppColors.muted,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        textStyle: _labelStyle,
      ),
      child: Text(saveLabel),
    );

    final discard = OutlinedButton(
      key: CanIReviewScreen.discardKey,
      onPressed: onDiscard,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.mist, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        textStyle: _labelStyle,
      ),
      child: Text(discardLabel),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = _labelWidth(context, saveLabel) +
            _labelWidth(context, discardLabel) +
            _buttonChrome * 2 +
            AppSpacing.md;

        if (needed <= constraints.maxWidth) {
          return Row(
            children: [
              Expanded(child: save),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: discard),
            ],
          );
        }

        // Stacked: Save stays on top so the primary action keeps its position.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            save,
            const SizedBox(height: AppSpacing.sm),
            discard,
          ],
        );
      },
    );
  }
}
