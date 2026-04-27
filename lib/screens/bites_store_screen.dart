import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class _Pack {
  final String emoji;
  final String name;
  final int bites;
  final double priceUsd;
  final String tagline;
  final String? badge;
  const _Pack({
    required this.emoji,
    required this.name,
    required this.bites,
    required this.priceUsd,
    required this.tagline,
    this.badge,
  });

  double get pricePerBiteCents => (priceUsd / bites) * 100;
}

const _packs = <_Pack>[
  _Pack(
    emoji: '🍿',
    name: 'Snack',
    bites: 50,
    priceUsd: 4.99,
    tagline: 'About 50 meal photos',
  ),
  _Pack(
    emoji: '🍱',
    name: 'Meal',
    bites: 150,
    priceUsd: 11.99,
    tagline: '~3 photos a day for a month',
    badge: 'Best value',
  ),
  _Pack(
    emoji: '🎉',
    name: 'Feast',
    bites: 500,
    priceUsd: 34.99,
    tagline: "Power-user stash",
  ),
];

/// Bites store / paywall mock. Three packs (Snack/Meal/Feast) with mock buy
/// buttons that credit the local [bitesProvider]. Real IAP wires up in v0.1.
class BitesStoreScreen extends ConsumerWidget {
  const BitesStoreScreen({super.key});

  void _buy(BuildContext context, WidgetRef ref, _Pack pack) {
    ref.read(bitesProvider.notifier).credit(pack.bites);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('+${pack.bites} Bites added (mocked)')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final balance = ref.watch(bitesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bites store')),
      body: ListView(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.joyContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              children: [
                const Text('🍪', style: TextStyle(fontSize: 32)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$balance Bites',
                        style: AppTextStyles.tabularNum(
                            theme.textTheme.headlineMedium!),
                      ),
                      const Text(
                        'Current balance',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          for (final pack in _packs) ...[
            _PackTile(pack: pack, onBuy: () => _buy(context, ref, pack)),
            const SizedBox(height: AppSpacing.md),
          ],
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Each meal photo analysis uses 1 Bite. New users get 10 Bites free. '
            'Real in-app purchases are wired in v0.1.',
            style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _PackTile extends StatelessWidget {
  final _Pack pack;
  final VoidCallback onBuy;
  const _PackTile({required this.pack, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    final highlighted = pack.badge != null;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primaryContainer : AppColors.mist,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: highlighted
            ? Border.all(color: AppColors.primary, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(pack.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(pack.name,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink)),
                        if (pack.badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusFull),
                            ),
                            child: Text(
                              pack.badge!,
                              style: const TextStyle(
                                  color: AppColors.paper,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pack.tagline,
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${pack.bites} Bites',
                      style: AppTextStyles.tabularNum(const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                    ),
                    Text(
                      '${pack.pricePerBiteCents.toStringAsFixed(1)}¢ / Bite',
                      style: AppTextStyles.tabularNum(const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: onBuy,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.paper,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                ),
                child: Text(
                  '\$${pack.priceUsd.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
