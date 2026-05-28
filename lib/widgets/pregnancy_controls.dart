import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Shared yes/no + estimated-due-date control used by the onboarding
/// Pregnancy step and Settings → Profile. Stays a pure controlled widget so
/// either site can own its own validation + persistence.
///
/// Due date is constrained to `[today, today + 280 days]` (≈ 40 weeks). The
/// caller is responsible for whatever happens on the user's chosen value,
/// including persistence and "Continue" enablement; this widget only emits
/// changes via [onChanged].
class PregnancyControls extends StatefulWidget {
  final bool? initialIsPregnant;
  final DateTime? initialDueDate;
  final void Function(bool? isPregnant, DateTime? dueDate) onChanged;

  const PregnancyControls({
    super.key,
    this.initialIsPregnant,
    this.initialDueDate,
    required this.onChanged,
  });

  /// Maximum lookahead window for the due date. Matches AC #4 (≈ 40 weeks).
  static const int maxDaysAhead = 280;

  @override
  State<PregnancyControls> createState() => _PregnancyControlsState();
}

class _PregnancyControlsState extends State<PregnancyControls> {
  bool? _isPregnant;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _isPregnant = widget.initialIsPregnant;
    _dueDate = widget.initialDueDate;
  }

  void _setYesNo(bool yes) {
    setState(() {
      _isPregnant = yes;
      if (!yes) _dueDate = null;
    });
    widget.onChanged(_isPregnant, _dueDate);
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDate = today.add(const Duration(days: PregnancyControls.maxDaysAhead));
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today.add(const Duration(days: 140)),
      firstDate: today,
      lastDate: lastDate,
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
      widget.onChanged(_isPregnant, _dueDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _YesNoChip(
                label: 'No',
                selected: _isPregnant == false,
                onTap: () => _setYesNo(false),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _YesNoChip(
                label: 'Yes',
                selected: _isPregnant == true,
                onTap: () => _setYesNo(true),
              ),
            ),
          ],
        ),
        if (_isPregnant == true) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Estimated due date',
              style: theme.textTheme.titleMedium?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            onTap: _pickDueDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.mist,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_outlined, color: AppColors.muted),
                  const SizedBox(width: 12),
                  Text(
                    _dueDate == null
                        ? 'Pick your estimated due date'
                        : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                    style: TextStyle(
                      color: _dueDate == null ? AppColors.muted : AppColors.ink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Pick a date between today and 40 weeks from now.',
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

class _YesNoChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _YesNoChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer : AppColors.mist,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primaryDeep : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

/// Static disclaimer rendered on the Pregnancy step and in Settings → Profile
/// when the user is marked pregnant. Non-blocking by design — never gates
/// continuation of the flow.
class PregnancyDisclaimer extends StatelessWidget {
  const PregnancyDisclaimer({super.key});

  static const String text =
      'Targets are estimates, consult your healthcare provider.';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.muted, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
