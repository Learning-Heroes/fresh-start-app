import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../providers/auth_providers.dart';
import 'sign_in_screen.dart';

class MagicLinkSentScreen extends ConsumerStatefulWidget {
  final String email;
  const MagicLinkSentScreen({super.key, required this.email});

  @override
  ConsumerState<MagicLinkSentScreen> createState() => _MagicLinkSentScreenState();
}

class _MagicLinkSentScreenState extends ConsumerState<MagicLinkSentScreen> {
  static const int _cooldownSeconds = 30;

  Timer? _tick;
  int _remaining = _cooldownSeconds;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _remaining = _cooldownSeconds;
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _remaining -= 1);
      if (_remaining <= 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    if (_remaining > 0 || _resending) return;
    setState(() => _resending = true);
    try {
      await ref.read(supabaseClientProvider).auth.signInWithOtp(
            email: widget.email,
            emailRedirectTo: authCallbackUrl,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New link sent.')),
      );
      _startCooldown();
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resendEnabled = _remaining <= 0 && !_resending;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxl),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  size: 56,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Check your inbox.', style: theme.textTheme.displayMedium),
              const SizedBox(height: AppSpacing.md),
              Text.rich(
                TextSpan(
                  style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.muted),
                  children: [
                    const TextSpan(text: 'We sent a login link to '),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const TextSpan(text: '. Tap it to sign in.'),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    side: const BorderSide(color: AppColors.mist, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Use a different email'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: TextButton(
                  onPressed: resendEnabled ? _resend : null,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    disabledForegroundColor: AppColors.muted,
                  ),
                  child: Text(
                    resendEnabled
                        ? "Didn't get it? Resend"
                        : "Didn't get it? Resend in ${_remaining}s",
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
