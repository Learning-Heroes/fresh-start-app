import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/lookups/models/activity_type.dart';
import '../../features/lookups/providers/lookup_providers.dart';
import '../../mock/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Special-case code that prompts the user to type a free-form name and
/// generates a random kcal/min band per intensity. Matches the seed row.
const _customCode = 'custom';

/// kcal/min per (code, intensity) tuned for a ~75 kg adult. The schema doesn't
/// store burn rates — the UI owns this lookup. Codes not listed here fall back
/// to a moderate band.
const Map<String, _BurnRates> _burnRatesByCode = {
  'run': _BurnRates(easy: 9, moderate: 12, hard: 14),
  'gym': _BurnRates(easy: 5, moderate: 7, hard: 8),
  'cycling': _BurnRates(easy: 6, moderate: 9, hard: 11),
  'walk': _BurnRates(easy: 4, moderate: 5, hard: 6),
  'yoga': _BurnRates(easy: 3, moderate: 4, hard: 5),
  'swim': _BurnRates(easy: 7, moderate: 10, hard: 13),
  'hiit': _BurnRates(easy: 9, moderate: 12, hard: 14),
};

const _fallbackBurnRates = _BurnRates(easy: 4, moderate: 6, hard: 9);

class _BurnRates {
  final int easy;
  final int moderate;
  final int hard;
  const _BurnRates(
      {required this.easy, required this.moderate, required this.hard});

  int forIntensity(_Intensity i) => switch (i) {
        _Intensity.easy => easy,
        _Intensity.moderate => moderate,
        _Intensity.hard => hard,
      };
}

/// UI intensity buckets. Maps 1:1 to the schema's `low | medium | high`.
enum _Intensity {
  easy,
  moderate,
  hard;

  static _Intensity fromActivity(ActivityIntensity a) => switch (a) {
        ActivityIntensity.low => _Intensity.easy,
        ActivityIntensity.medium => _Intensity.moderate,
        ActivityIntensity.high => _Intensity.hard,
      };
}

/// Activity log entry — type chips + duration slider + intensity → kcal burn
/// auto-calculated from a per-(type,intensity) kcal/min lookup.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTypes = ref.watch(activityTypesProvider);
    return asyncTypes.when(
      data: (types) => _ActivityForm(types: types),
      loading: () => const _ActivityScaffold(child: SizedBox.shrink()),
      // The provider already swaps to the bundled fallback on failure, so
      // hitting the error branch is unexpected — show the empty form rather
      // than blocking the user.
      error: (_, _) => const _ActivityForm(types: <ActivityType>[]),
    );
  }
}

/// Plain scaffold reused while lookups load so the AppBar/back button is up
/// immediately even before the chips have data.
class _ActivityScaffold extends StatelessWidget {
  final Widget child;
  final Widget? bottom;
  const _ActivityScaffold({required this.child, this.bottom});

  @override
  Widget build(BuildContext context) {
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
      body: child,
      bottomNavigationBar: bottom,
    );
  }
}

class _ActivityForm extends ConsumerStatefulWidget {
  final List<ActivityType> types;
  const _ActivityForm({required this.types});

  @override
  ConsumerState<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends ConsumerState<_ActivityForm> {
  static final _rng = math.Random();

  int _typeIndex = 0;
  _Intensity _intensity = _Intensity.moderate;
  // Tracks whether the user has explicitly picked an intensity — until they
  // do, switching activity type re-prefills from the type's default_intensity.
  bool _intensityManuallyChosen = false;
  double _duration = 30; // minutes

  // Random kcal/min for "custom" — regenerated every time the user (re)selects
  // the custom chip, then held stable while they type the name and tweak
  // duration/intensity, so the burn estimate doesn't twitch under their hand.
  Map<_Intensity, int> _customKcalPerMin = const {};
  final _customNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.types.isNotEmpty) {
      // Default to "run" if it's in the list, else first row.
      final runIdx = widget.types.indexWhere((t) => t.code == 'run');
      _typeIndex = runIdx >= 0 ? runIdx : 0;
      _intensity = _Intensity.fromActivity(
          widget.types[_typeIndex].defaultIntensity);
    }
  }

  ActivityType? get _currentType =>
      widget.types.isEmpty ? null : widget.types[_typeIndex];

  bool get _isCustom => _currentType?.code == _customCode;

  int get _kcalPerMin {
    final t = _currentType;
    if (t == null) return 0;
    if (_isCustom) return _customKcalPerMin[_intensity] ?? 0;
    final rates = _burnRatesByCode[t.code] ?? _fallbackBurnRates;
    return rates.forIntensity(_intensity);
  }

  int get _kcalBurned => (_kcalPerMin * _duration).round();

  void _selectType(int i) {
    setState(() {
      _typeIndex = i;
      final t = widget.types[i];
      if (!_intensityManuallyChosen) {
        _intensity = _Intensity.fromActivity(t.defaultIntensity);
      }
      if (t.code == _customCode) _regenerateCustomKcal();
    });
  }

  void _regenerateCustomKcal() {
    // Sensible-looking bands per intensity for an unknown activity.
    _customKcalPerMin = {
      _Intensity.easy: 3 + _rng.nextInt(5), // 3..7
      _Intensity.moderate: 5 + _rng.nextInt(7), // 5..11
      _Intensity.hard: 8 + _rng.nextInt(7), // 8..14
    };
  }

  @override
  void dispose() {
    _customNameController.dispose();
    super.dispose();
  }

  void _save() {
    final t = _currentType;
    if (t == null) return;
    final typedName = _customNameController.text.trim();
    final lang = Localizations.localeOf(context).languageCode;
    final name = _isCustom && typedName.isNotEmpty ? typedName : t.label(lang);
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
    final lang = Localizations.localeOf(context).languageCode;
    final hasTypes = widget.types.isNotEmpty;
    return _ActivityScaffold(
      bottom: !hasTypes
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                    AppSpacing.lg),
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.paper,
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('Save activity'),
                ),
              ),
            ),
      child: !hasTypes
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  "Couldn't load activity types. Pull to retry.",
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
              children: [
                Text('Type', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (var i = 0; i < widget.types.length; i++)
                      _SelectableChip(
                        emoji: widget.types[i].emoji,
                        label: widget.types[i].label(lang),
                        selected: i == _typeIndex,
                        onTap: () => _selectType(i),
                      ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: _isCustom
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.md),
                          child: TextField(
                            controller: _customNameController,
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
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 9),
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
                          onTap: () => setState(() {
                            _intensity = i;
                            _intensityManuallyChosen = true;
                          }),
                          fillWidth: true,
                        ),
                      ),
                      if (i != _Intensity.hard)
                        const SizedBox(width: AppSpacing.sm),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                _BurnReadout(kcalBurned: _kcalBurned),
              ],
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
