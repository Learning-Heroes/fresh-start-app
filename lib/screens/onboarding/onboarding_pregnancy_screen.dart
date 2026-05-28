import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/profile_providers.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/pregnancy_controls.dart';
import '../../widgets/widgets.dart';
import 'onboarding_activity_screen.dart';

class OnboardingPregnancyScreen extends ConsumerStatefulWidget {
  const OnboardingPregnancyScreen({super.key});

  @override
  ConsumerState<OnboardingPregnancyScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingPregnancyScreen> {
  bool? _isPregnant;
  DateTime? _dueDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(onboardingProvider);
    _isPregnant = draft.isPregnant;
    _dueDate = draft.dueDate;
  }

  bool get _valid {
    if (_isPregnant == null) return false;
    if (_isPregnant == false) return true;
    if (_dueDate == null) return false;
    final today = _dateOnly(DateTime.now());
    final maxDate = today.add(const Duration(days: PregnancyControls.maxDaysAhead));
    final picked = _dateOnly(_dueDate!);
    return !picked.isBefore(today) && !picked.isAfter(maxDate);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _onContinue() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final isPregnant = _isPregnant!;
    final dueDate = isPregnant ? _dueDate : null;
    // Keep local draft in sync first so the user doesn't lose their answer if
    // the Supabase write fails and they retry later.
    ref.read(onboardingProvider.notifier).setPregnancy(
          isPregnant: isPregnant,
          dueDate: dueDate,
        );
    try {
      // Always include sex=Female here: this is the first place we persist
      // the profile, and a row without sex would defeat the visibility rule
      // in Settings → Profile.
      await ref.read(profileProvider.notifier).updatePregnancy(
            isPregnant: isPregnant,
            dueDate: dueDate,
            sex: Sex.female,
          );
    } catch (_) {
      // Per spec: surface a toast, keep local state, retry on next foreground;
      // do not advance past this step until the write succeeds.
      if (mounted) {
        setState(() => _saving = false);
        messenger.showSnackBar(
          const SnackBar(content: Text("Couldn't save. Check your connection and try again.")),
        );
      }
      return;
    }
    if (!mounted) return;
    navigator.push(MaterialPageRoute(builder: (_) => const OnboardingActivityScreen()));
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OnboardingScaffold(
      step: 3,
      totalSteps: 6,
      ctaLabel: _saving ? 'Saving…' : 'Continue',
      onCta: _valid && !_saving ? _onContinue : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Are you pregnant?', style: theme.textTheme.displaySmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            "If yes, we'll adjust your targets for your trimester.",
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.xl),
          PregnancyControls(
            initialIsPregnant: _isPregnant,
            initialDueDate: _dueDate,
            onChanged: (yes, due) {
              setState(() {
                _isPregnant = yes;
                _dueDate = due;
              });
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          const PregnancyDisclaimer(),
        ],
      ),
    );
  }
}
