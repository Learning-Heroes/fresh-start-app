import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../mock/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

enum _Intensity { easy, moderate, hard }

class _ActivityType {
  final String label;
  final String emoji;
  // kcal/min lookup per intensity. Tuned for a ~75 kg adult so the numbers
  // read sensibly without us needing real weight in state.
  final int easyKcalPerMin;
  final int moderateKcalPerMin;
  final int hardKcalPerMin;
  const _ActivityType(this.label, this.emoji,
      {required this.easyKcalPerMin,
      required this.moderateKcalPerMin,
      required this.hardKcalPerMin});

  int kcalPerMinFor(_Intensity i) => switch (i) {
        _Intensity.easy => easyKcalPerMin,
        _Intensity.moderate => moderateKcalPerMin,
        _Intensity.hard => hardKcalPerMin,
      };
}

const _types = <_ActivityType>[
  _ActivityType('Walk', '🚶',
      easyKcalPerMin: 4, moderateKcalPerMin: 5, hardKcalPerMin: 6),
  _ActivityType('Run', '🏃',
      easyKcalPerMin: 9, moderateKcalPerMin: 12, hardKcalPerMin: 14),
  _ActivityType('Bike', '🚴',
      easyKcalPerMin: 6, moderateKcalPerMin: 9, hardKcalPerMin: 11),
  _ActivityType('Strength', '🏋️',
      easyKcalPerMin: 5, moderateKcalPerMin: 7, hardKcalPerMin: 8),
  _ActivityType('HIIT', '🔥',
      easyKcalPerMin: 9, moderateKcalPerMin: 12, hardKcalPerMin: 14),
  _ActivityType('Yoga', '🧘',
      easyKcalPerMin: 3, moderateKcalPerMin: 4, hardKcalPerMin: 5),
  // Other — kcal/min are populated at runtime with random values per intensity
  // when the chip is selected. Constants here are unused.
  _ActivityType('Other', '✨',
      easyKcalPerMin: 0, moderateKcalPerMin: 0, hardKcalPerMin: 0),
];

const _otherIndex = 6;

/// Activity log entry — type chips + duration slider + intensity → kcal burn
/// auto-calculated from a per-(type,intensity) kcal/min lookup.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  static final _rng = math.Random();

  int _typeIndex = 1; // default Run
  _Intensity _intensity = _Intensity.moderate;
  double _duration = 30; // minutes

  // Random kcal/min for "Other" — regenerated every time the user (re)selects
  // the Other chip, then held stable while they type the name and tweak
  // duration/intensity, so the burn estimate doesn't twitch under their hand.
  Map<_Intensity, int> _otherKcalPerMin = const {};
  final _otherNameController = TextEditingController();

  bool get _isOther => _typeIndex == _otherIndex;

  int get _kcalPerMin => _isOther
      ? (_otherKcalPerMin[_intensity] ?? 0)
      : _types[_typeIndex].kcalPerMinFor(_intensity);

  int get _kcalBurned => (_kcalPerMin * _duration).round();

  void _selectType(int i) {
    setState(() {
      _typeIndex = i;
      if (i == _otherIndex) _regenerateOtherKcal();
    });
  }

  void _regenerateOtherKcal() {
    // Sensible-looking bands per intensity for an unknown activity.
    _otherKcalPerMin = {
      _Intensity.easy: 3 + _rng.nextInt(5), // 3..7
      _Intensity.moderate: 5 + _rng.nextInt(7), // 5..11
      _Intensity.hard: 8 + _rng.nextInt(7), // 8..14
    };
  }

  @override
  void dispose() {
    _otherNameController.dispose();
    super.dispose();
  }

  void _save() {
    final t = _types[_typeIndex];
    final typedName = _otherNameController.text.trim();
    final name = _isOther && typedName.isNotEmpty ? typedName : t.label;
    final activity = MockActivity(
      name: name,
      emoji: t.emoji,
      durationMin: _duration.round(),
      kcalBurned: _kcalBurned,
    );
    ref.read(todayActivitiesProvider.notifier).add(activity);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '$name · ${_duration.round()} min · $_kcalBurned kcal logged'),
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
        title: const Text('Activity'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
        children: [
          Text('Type', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < _types.length; i++)
                _SelectableChip(
                  emoji: _types[i].emoji,
                  label: _types[i].label,
                  selected: i == _typeIndex,
                  onTap: () => _selectType(i),
                ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _isOther
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: TextField(
                      controller: _otherNameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'What did you do?',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Duration', style: theme.textTheme.headlineSmall),
              Text('${_duration.round()} min',
                  style: AppTextStyles.tabularNum(const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink))),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.mist,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.12),
              valueIndicatorColor: AppColors.ink,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            ),
            child: Slider(
              min: 5,
              max: 120,
              divisions: 23,
              label: '${_duration.round()} min',
              value: _duration,
              onChanged: (v) => setState(() => _duration = v),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Intensity', style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final i in _Intensity.values) ...[
                Expanded(
                  child: _SelectableChip(
                    emoji: _intensityEmoji(i),
                    label: _intensityLabel(i),
                    selected: i == _intensity,
                    onTap: () => setState(() => _intensity = i),
                    fillWidth: true,
                  ),
                ),
                if (i != _Intensity.hard) const SizedBox(width: AppSpacing.sm),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          _BurnReadout(kcalBurned: _kcalBurned),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.paper,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            child: const Text('Save activity'),
          ),
        ),
      ),
    );
  }

  static String _intensityLabel(_Intensity i) => switch (i) {
        _Intensity.easy => 'Easy',
        _Intensity.moderate => 'Moderate',
        _Intensity.hard => 'Hard',
      };

  static String _intensityEmoji(_Intensity i) => switch (i) {
        _Intensity.easy => '🟢',
        _Intensity.moderate => '🟡',
        _Intensity.hard => '🔴',
      };
}

/// Animates the "≈ N kcal" estimate when type/intensity/duration change so
/// the number rolls smoothly instead of snapping. Driven by the parent
/// rebuild — the tween's end picks up the new [kcalBurned] each time.
class _BurnReadout extends StatelessWidget {
  final int kcalBurned;
  const _BurnReadout({required this.kcalBurned});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.mintWash,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 28)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                      begin: kcalBurned.toDouble(),
                      end: kcalBurned.toDouble()),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  builder: (context, value, _) {
                    return Text('≈ ${value.round()} kcal',
                        style: AppTextStyles.tabularNum(const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDeep)));
                  },
                ),
                const Text('estimated burn',
                    style: TextStyle(
                        color: AppColors.primaryDeep,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectableChip extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool fillWidth;
  const _SelectableChip({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
    this.fillWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryContainer : AppColors.mist,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: fillWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.primaryDeep
                        : AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
