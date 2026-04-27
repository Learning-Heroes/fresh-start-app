import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/widgets.dart';

class DesignSystemGalleryScreen extends StatelessWidget {
  const DesignSystemGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        title: const Text('Design System'),
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        children: const [
          _SectionHeader('Greens'),
          _ColorGrid([
            _Swatch('primary', AppColors.primary, '#3BA983'),
            _Swatch('primaryDark', AppColors.primaryDark, '#2A8665'),
            _Swatch('primaryDeep', AppColors.primaryDeep, '#134B38'),
            _Swatch('mint', AppColors.mint, '#7FCFAA'),
            _Swatch('primaryContainer', AppColors.primaryContainer, '#C5E7D5',
                borderForLight: true),
            _Swatch('mintWash', AppColors.mintWash, '#E8F5EE',
                borderForLight: true),
          ]),
          SizedBox(height: AppSpacing.xl),

          _SectionHeader('Neutrals'),
          _ColorGrid([
            _Swatch('paper', AppColors.paper, '#FBFAF6', borderForLight: true),
            _Swatch('cloud', AppColors.cloud, '#F2F4F0', borderForLight: true),
            _Swatch('mist', AppColors.mist, '#E8EBE6', borderForLight: true),
            _Swatch('muted', AppColors.muted, '#6B7570'),
            _Swatch('ink', AppColors.ink, '#0B0F14'),
          ]),
          SizedBox(height: AppSpacing.xl),

          _SectionHeader('Joy — the single pop'),
          _ColorGrid([
            _Swatch('joy', AppColors.joy, '#FF7991'),
            _Swatch('joyContainer', AppColors.joyContainer, '#FFD9DF',
                borderForLight: true),
          ]),
          SizedBox(height: AppSpacing.xl),

          _SectionHeader('Semantic'),
          _ColorGrid([
            _Swatch('success', AppColors.success, '#2A8665'),
            _Swatch('warning', AppColors.warning, '#E0A04A'),
            _Swatch('danger', AppColors.danger, '#E5484D'),
          ]),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Typography'),
          _TypeScale(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Spacing scale'),
          _SpacingScale(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Radii'),
          _RadiiRow(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Buttons'),
          _Buttons(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Inputs'),
          _Inputs(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Progress'),
          _Progress(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Selectable card'),
          _SelectableCardDemo(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Components — KcalRing'),
          _RingShowcase(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Components — MacroBar'),
          _MacroShowcase(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Components — BitesChip'),
          _BitesShowcase(),
          SizedBox(height: AppSpacing.xxl),

          _SectionHeader('Components — StreakBadge'),
          _StreakShowcase(),
          SizedBox(height: AppSpacing.xxxl),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(label, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}

class _Swatch extends StatelessWidget {
  final String name;
  final Color color;
  final String hex;
  final bool borderForLight;
  const _Swatch(this.name, this.color, this.hex, {this.borderForLight = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Clipboard.setData(ClipboardData(text: hex)),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: borderForLight
              ? Border.all(color: AppColors.mist, width: 1)
              : null,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        height: 88,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
                style: TextStyle(
                  color: _onColor(color),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                )),
            Text(hex,
                style: TextStyle(
                  color: _onColor(color).withValues(alpha: 0.75),
                  fontSize: 11,
                  fontFeatures: const [FontFeature.tabularFigures()],
                )),
          ],
        ),
      ),
    );
  }

  static Color _onColor(Color bg) {
    final luminance = bg.computeLuminance();
    return luminance > 0.55 ? AppColors.ink : AppColors.paper;
  }
}

class _ColorGrid extends StatelessWidget {
  final List<_Swatch> swatches;
  const _ColorGrid(this.swatches);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 2.2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: swatches,
    );
  }
}

class _TypeScale extends StatelessWidget {
  const _TypeScale();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final entries = <_TypeEntry>[
      _TypeEntry('displayLarge', tt.displayLarge),
      _TypeEntry('displayMedium', tt.displayMedium),
      _TypeEntry('displaySmall', tt.displaySmall),
      _TypeEntry('headlineLarge', tt.headlineLarge),
      _TypeEntry('headlineMedium', tt.headlineMedium),
      _TypeEntry('headlineSmall', tt.headlineSmall),
      _TypeEntry('titleLarge', tt.titleLarge),
      _TypeEntry('titleMedium', tt.titleMedium),
      _TypeEntry('titleSmall', tt.titleSmall),
      _TypeEntry('bodyLarge', tt.bodyLarge),
      _TypeEntry('bodyMedium', tt.bodyMedium),
      _TypeEntry('bodySmall', tt.bodySmall),
      _TypeEntry('labelLarge', tt.labelLarge),
      _TypeEntry('labelMedium', tt.labelMedium),
      _TypeEntry('labelSmall', tt.labelSmall),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in entries) ...[
          Text(
            '${e.name} · ${e.style?.fontSize?.toStringAsFixed(0) ?? '–'}/${_weightLabel(e.style?.fontWeight)}',
            style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text('Fresh Start — one Bite at a time', style: e.style),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.sm),
        const Text('Tabular numerals (use for kcal, macros, Bites)',
            style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('1,234 / 1,800 kcal',
            style: AppTextStyles.tabularNum(tt.headlineMedium!)),
      ],
    );
  }

  static String _weightLabel(FontWeight? w) {
    if (w == null) return '–';
    return w.value.toString();
  }
}

class _TypeEntry {
  final String name;
  final TextStyle? style;
  _TypeEntry(this.name, this.style);
}

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  @override
  Widget build(BuildContext context) {
    const items = <_SpaceItem>[
      _SpaceItem('xs', AppSpacing.xs),
      _SpaceItem('sm', AppSpacing.sm),
      _SpaceItem('md', AppSpacing.md),
      _SpaceItem('lg', AppSpacing.lg),
      _SpaceItem('xl', AppSpacing.xl),
      _SpaceItem('xxl', AppSpacing.xxl),
      _SpaceItem('xxxl', AppSpacing.xxxl),
    ];
    return Column(
      children: [
        for (final i in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(i.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                          fontSize: 13)),
                ),
                SizedBox(
                  width: 44,
                  child: Text('${i.value.toStringAsFixed(0)}px',
                      style: AppTextStyles.tabularNum(const TextStyle(
                          color: AppColors.muted, fontSize: 12))),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  height: 16,
                  width: i.value,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SpaceItem {
  final String name;
  final double value;
  const _SpaceItem(this.name, this.value);
}

class _RadiiRow extends StatelessWidget {
  const _RadiiRow();

  @override
  Widget build(BuildContext context) {
    const items = [
      _RadiusItem('sm', AppSpacing.radiusSm),
      _RadiusItem('md', AppSpacing.radiusMd),
      _RadiusItem('lg', AppSpacing.radiusLg),
      _RadiusItem('full', AppSpacing.radiusFull),
    ];
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final i in items)
          Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.mist,
                  borderRadius: BorderRadius.circular(i.value),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text('radius${i.label[0].toUpperCase()}${i.label.substring(1)}',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
              Text(
                  i.value >= 999 ? '999' : i.value.toStringAsFixed(0),
                  style: AppTextStyles.tabularNum(const TextStyle(
                      fontSize: 11, color: AppColors.muted))),
            ],
          ),
      ],
    );
  }
}

class _RadiusItem {
  final String label;
  final double value;
  const _RadiusItem(this.label, this.value);
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Primary — primary green, the main affirmative action
        _ButtonTile(
          caption: 'Primary',
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.paper,
            ),
            child: const Text('Continue'),
          ),
        ),
        // Default — ink/paper, neutral high-contrast (e.g. onboarding flow)
        _ButtonTile(
          caption: 'Default',
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.paper,
            ),
            child: const Text('Continue'),
          ),
        ),
        // Tonal — softer primary using container + deep
        _ButtonTile(
          caption: 'Tonal',
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.primaryDeep,
            ),
            child: const Text('Continue'),
          ),
        ),
        // Outlined — primary border + text, medium emphasis
        _ButtonTile(
          caption: 'Outlined',
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            child: const Text('Continue'),
          ),
        ),
        // Text — low emphasis, primary
        _ButtonTile(
          caption: 'Text',
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text('Skip'),
          ),
        ),
        // Muted — quietest text action (e.g. "I already have an account")
        _ButtonTile(
          caption: 'Muted',
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(foregroundColor: AppColors.muted),
            child: const Text('Cancel'),
          ),
        ),
        // Destructive
        _ButtonTile(
          caption: 'Destructive',
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.paper,
            ),
            child: const Text('Delete'),
          ),
        ),
        // Disabled
        const _ButtonTile(
          caption: 'Disabled',
          child: FilledButton(onPressed: null, child: Text('Continue')),
        ),
      ],
    );
  }
}

class _ButtonTile extends StatelessWidget {
  final String caption;
  final Widget child;
  const _ButtonTile({required this.caption, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        const SizedBox(height: 4),
        Text(
          caption,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Inputs extends StatelessWidget {
  const _Inputs();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Weight',
            suffixText: 'kg',
          ),
        ),
        SizedBox(height: AppSpacing.md),
        TextField(
          decoration: InputDecoration(
            hintText: 'Notes',
          ),
        ),
        SizedBox(height: AppSpacing.md),
        TextField(
          decoration: InputDecoration(
            hintText: 'you@example.com',
            prefixIcon: Icon(Icons.mail_outline),
          ),
        ),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          child: const LinearProgressIndicator(
            value: 0.35,
            minHeight: 6,
            backgroundColor: AppColors.mist,
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          child: const LinearProgressIndicator(
            value: 0.7,
            minHeight: 8,
            backgroundColor: AppColors.mist,
            valueColor: AlwaysStoppedAnimation(AppColors.mint),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class _SelectableCardDemo extends StatefulWidget {
  const _SelectableCardDemo();

  @override
  State<_SelectableCardDemo> createState() => _SelectableCardDemoState();
}

class _SelectableCardDemoState extends State<_SelectableCardDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final options = ['Lose weight', 'Maintain', 'Gain muscle'];
    return Column(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: _selected == i
                    ? AppColors.primaryContainer
                    : AppColors.mist,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(
                  color: _selected == i ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _selected == i
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: _selected == i
                        ? AppColors.primary
                        : AppColors.muted,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(options[i],
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          if (i < options.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _RingShowcase extends StatelessWidget {
  const _RingShowcase();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.lg,
      alignment: WrapAlignment.center,
      children: const [
        _RingTile(label: 'Under', consumed: 600, target: 1800),
        _RingTile(label: 'Halfway', consumed: 900, target: 1800),
        _RingTile(label: 'Over', consumed: 2000, target: 1800),
      ],
    );
  }
}

class _RingTile extends StatelessWidget {
  final String label;
  final int consumed;
  final int target;
  const _RingTile(
      {required this.label, required this.consumed, required this.target});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        KcalRing(consumed: consumed, target: target, size: 160),
        const SizedBox(height: AppSpacing.xs),
        Text(label,
            style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _MacroShowcase extends StatelessWidget {
  const _MacroShowcase();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        MacroBar(label: 'Protein', value: 90, target: 140, color: AppColors.primary),
        SizedBox(height: AppSpacing.md),
        MacroBar(label: 'Carbs', value: 180, target: 220, color: AppColors.mint),
        SizedBox(height: AppSpacing.md),
        MacroBar(label: 'Fats', value: 70, target: 60, color: AppColors.warning),
      ],
    );
  }
}

class _BitesShowcase extends StatelessWidget {
  const _BitesShowcase();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        BitesChip(count: 0, onTap: () {}),
        BitesChip(count: 3, onTap: () {}),
        BitesChip(count: 12, onTap: () {}),
      ],
    );
  }
}

class _StreakShowcase extends StatelessWidget {
  const _StreakShowcase();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        StreakBadge(count: 0),
        StreakBadge(count: 3),
        StreakBadge(count: 14),
      ],
    );
  }
}
