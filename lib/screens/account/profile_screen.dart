import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/profile_providers.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/pregnancy_controls.dart';

/// Settings → Profile. Currently surfaces the editable pregnancy controls
/// when the persisted sex is Female; the rest is a placeholder until the
/// broader Profile editing surface lands.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text("Couldn't load your profile: $e",
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
          ),
        ),
        data: (profile) => ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          children: [
            if (profile.sex == Sex.female)
              _PregnancySection(profile: profile)
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Text(
                  'Profile editing is coming soon.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PregnancySection extends ConsumerStatefulWidget {
  final Profile profile;
  const _PregnancySection({required this.profile});

  @override
  ConsumerState<_PregnancySection> createState() => _PregnancySectionState();
}

class _PregnancySectionState extends ConsumerState<_PregnancySection> {
  bool _saving = false;

  Future<void> _persist(bool? isPregnant, DateTime? dueDate) async {
    if (isPregnant == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final maxDate = todayDate.add(const Duration(days: PregnancyControls.maxDaysAhead));
    final pickedValid = dueDate == null ||
        (!dueDate.isBefore(todayDate) && !dueDate.isAfter(maxDate));
    if (isPregnant && (dueDate == null || !pickedValid)) {
      // The picker enforces the range, but guard anyway.
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(profileProvider.notifier).updatePregnancy(
            isPregnant: isPregnant,
            dueDate: isPregnant ? dueDate : null,
          );
      // Mirror into the in-memory onboarding draft so update-goal recomputes
      // correctly without a reload.
      ref.read(onboardingProvider.notifier).setPregnancy(
            isPregnant: isPregnant,
            dueDate: isPregnant ? dueDate : null,
          );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text("Couldn't save: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = widget.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pregnancy', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Lets us adjust your daily targets for your trimester.',
          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.lg),
        Opacity(
          opacity: _saving ? 0.5 : 1,
          child: AbsorbPointer(
            absorbing: _saving,
            child: PregnancyControls(
              initialIsPregnant: profile.isPregnant,
              initialDueDate: profile.dueDate,
              onChanged: _persist,
            ),
          ),
        ),
        if (profile.isPregnant) ...[
          const SizedBox(height: AppSpacing.lg),
          const PregnancyDisclaimer(),
        ],
      ],
    );
  }
}
