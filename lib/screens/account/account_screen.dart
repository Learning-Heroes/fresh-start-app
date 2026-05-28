import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_providers.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../bites_store_screen.dart';
import '../update_goal/update_goal_flow.dart';

/// Account hub — sectioned list-of-lists. Sub-screens are placeholders for
/// now; Bites is slightly richer (balance + buy CTA per task spec).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = ref.watch(userNameProvider);
    final bites = ref.watch(bitesProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
          children: [
            _Header(name: name, bites: bites),
            const SizedBox(height: AppSpacing.xl),
            _Section(
              title: 'You',
              tiles: [
                _Tile(
                  icon: Icons.person_outline,
                  title: 'Profile',
                  onTap: () => _push(context,
                      const _Placeholder(title: 'Profile', emoji: '👤')),
                ),
                _Tile(
                  icon: Icons.flag_outlined,
                  title: 'Goal & targets',
                  onTap: () => enterUpdateGoalFlow(context),
                ),
                _Tile(
                  icon: Icons.cookie_outlined,
                  title: 'Bites',
                  trailing: '$bites',
                  onTap: () => _push(context, const BitesStoreScreen()),
                ),
              ],
            ),
            _Section(
              title: 'Settings',
              tiles: [
                _Tile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  onTap: () => _push(
                      context,
                      const _Placeholder(
                          title: 'Notifications', emoji: '🔔')),
                ),
                _Tile(
                  icon: Icons.tune,
                  title: 'Preferences',
                  subtitle: 'Language · Units',
                  onTap: () => _push(context,
                      const _Placeholder(title: 'Preferences', emoji: '⚙️')),
                ),
                const _Tile(
                  icon: Icons.cable_outlined,
                  title: 'Connected services',
                  trailing: 'Soon',
                  disabled: true,
                ),
              ],
            ),
            _Section(
              title: 'Support',
              tiles: [
                _Tile(
                  icon: Icons.shield_outlined,
                  title: 'Privacy & data',
                  onTap: () => _push(
                      context,
                      const _Placeholder(
                          title: 'Privacy & data', emoji: '🔒')),
                ),
                _Tile(
                  icon: Icons.help_outline,
                  title: 'Help & support',
                  onTap: () => _push(context,
                      const _Placeholder(title: 'Help & support', emoji: '💬')),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: TextButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await ref.read(supabaseClientProvider).auth.signOut();
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(content: Text("Couldn't sign out: $e")),
                    );
                  }
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Sign out',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: Text(
                'v0.0.2 · build dev',
                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  static void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _Header extends StatelessWidget {
  final String name;
  final int bites;
  const _Header({required this.name, required this.bites});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primaryContainer,
          child: Text(
            _initials(name),
            style: const TextStyle(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                'Free plan',
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<_Tile> tiles;
  const _Section({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md, bottom: AppSpacing.sm),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Container(
              color: AppColors.mist,
              child: Column(
                children: [
                  for (var i = 0; i < tiles.length; i++) ...[
                    tiles[i],
                    if (i < tiles.length - 1)
                      Padding(
                        padding: const EdgeInsets.only(left: 56),
                        child: Divider(
                          height: 1,
                          color: Colors.black.withValues(alpha: 0.06),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback? onTap;
  final bool disabled;

  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = disabled ? AppColors.muted : AppColors.ink;
    final iconColor = disabled ? AppColors.muted : AppColors.primary;
    return InkWell(
      onTap: disabled ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Text(
                  trailing!,
                  style: AppTextStyles.tabularNum(const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  )),
                ),
              ),
            if (!disabled)
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Sub-screens ─────────────────────────────────────────────────────────

class _Placeholder extends StatelessWidget {
  final String title;
  final String emoji;
  const _Placeholder({required this.title, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Coming soon',
              style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

