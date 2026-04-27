import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

/// Shows the weigh-in modal. Single-screen sheet — number entry + Save.
/// On save, appends (or replaces) today's entry in [weightHistoryProvider]
/// so the Insights chart updates.
void showWeighInSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.paper,
    isScrollControlled: true, // lift sheet above keyboard
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
    ),
    builder: (_) => const _WeighInSheet(),
  );
}

class _WeighInSheet extends ConsumerStatefulWidget {
  const _WeighInSheet();

  @override
  ConsumerState<_WeighInSheet> createState() => _WeighInSheetState();
}

class _WeighInSheetState extends ConsumerState<_WeighInSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final history = ref.read(weightHistoryProvider);
    _controller = TextEditingController(
      text: history.isEmpty ? '' : history.last.weightKg.toStringAsFixed(1),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isValid {
    final v = double.tryParse(_controller.text.replaceAll(',', '.'));
    return v != null && v > 20 && v < 400;
  }

  void _save() {
    final v = double.tryParse(_controller.text.replaceAll(',', '.'));
    if (v == null) return;
    ref.read(weightHistoryProvider.notifier).log(DateTime.now(), v);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Logged ${v.toStringAsFixed(1)} kg')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final latest = ref.watch(weightHistoryProvider).isEmpty
        ? null
        : ref.watch(weightHistoryProvider).last;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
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
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  const Text('⚖️', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text("Today's weight",
                        style: theme.textTheme.headlineMedium),
                  ),
                ],
              ),
              if (latest != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Last logged: ${latest.weightKg.toStringAsFixed(1)} kg · ${_relativeDate(latest.date)}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              TextField(
                controller: _controller,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: const InputDecoration(
                  hintText: 'Weight',
                  suffixText: 'kg',
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) {
                  if (_isValid) _save();
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isValid ? _save : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.paper,
                    disabledBackgroundColor: AppColors.mist,
                    disabledForegroundColor: AppColors.muted,
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Save'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  static String _relativeDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entry = DateTime(d.year, d.month, d.day);
    final diff = today.difference(entry).inDays;
    if (diff == 0) return 'today';
    if (diff == 1) return 'yesterday';
    return '$diff days ago';
  }
}
