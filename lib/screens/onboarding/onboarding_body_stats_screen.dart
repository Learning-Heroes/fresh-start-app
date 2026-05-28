import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/widgets.dart';
import 'onboarding_activity_screen.dart';
import 'onboarding_pregnancy_screen.dart';

class OnboardingBodyStatsScreen extends ConsumerStatefulWidget {
  const OnboardingBodyStatsScreen({super.key});
  @override
  ConsumerState<OnboardingBodyStatsScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingBodyStatsScreen> {
  final heightCtrl = TextEditingController();
  final weightCtrl = TextEditingController();
  DateTime? dob;
  Sex? sex;

  bool get _valid =>
      double.tryParse(heightCtrl.text) != null &&
      double.tryParse(weightCtrl.text) != null &&
      dob != null &&
      sex != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Total steps grows by one when the user selects Female, because the
    // conditional Pregnancy step joins the flow. Recomputed live so the
    // progress bar reflects the user's current selection.
    final totalSteps = sex == Sex.female ? 6 : 5;
    return OnboardingScaffold(
      step: 2,
      totalSteps: totalSteps,
      ctaLabel: 'Continue',
      onCta: _valid
          ? () {
              ref.read(onboardingProvider.notifier).setBodyStats(
                    heightCm: double.parse(heightCtrl.text),
                    weightKg: double.parse(weightCtrl.text),
                    dob: dob,
                    sex: sex,
                  );
              final next = sex == Sex.female
                  ? const OnboardingPregnancyScreen()
                  : const OnboardingActivityScreen();
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => next));
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tell us about you.', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text('We use this to compute your daily targets.',
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
          const SizedBox(height: AppSpacing.xl),
          _NumberField(controller: heightCtrl, label: 'Height', suffix: 'cm', onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.lg),
          _NumberField(controller: weightCtrl, label: 'Current weight', suffix: 'kg', onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.lg),
          _DobField(value: dob, onChanged: (d) => setState(() => dob = d)),
          const SizedBox(height: AppSpacing.lg),
          Text('Sex', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: Sex.values
                .map((s) => ChoiceChip(
                      label: Text(s.name[0].toUpperCase() + s.name.substring(1)),
                      selected: sex == s,
                      onSelected: (_) => setState(() => sex = s),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.mist,
                      labelStyle: TextStyle(
                        color: sex == s ? AppColors.paper : AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: const StadiumBorder(side: BorderSide(color: Colors.transparent)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String suffix;
  final ValueChanged<String> onChanged;
  const _NumberField({required this.controller, required this.label, required this.suffix, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: label,
        suffixText: suffix,
      ),
    );
  }
}

class _DobField extends StatelessWidget {
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  const _DobField({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final txt = value == null ? 'Pick your date of birth' : '${value!.day}/${value!.month}/${value!.year}';
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime(now.year - 30, now.month, now.day),
          firstDate: DateTime(1920),
          lastDate: now,
        );
        if (picked != null) onChanged(picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.mist,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            const Icon(Icons.cake_outlined, color: AppColors.muted),
            const SizedBox(width: 12),
            Text(txt, style: TextStyle(
                color: value == null ? AppColors.muted : AppColors.ink,
                fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}