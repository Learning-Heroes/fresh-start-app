import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../screens/home_shell.dart';
import '../../../screens/onboarding/onboarding_welcome_screen.dart';
import '../../../screens/splash_screen.dart';
import '../providers/auth_providers.dart';
import '../screens/sign_in_screen.dart';

/// Root gate that decides which surface to show based on auth + profile state:
///   loading session                  → Splash
///   no session                       → SignInScreen
///   session, no profiles row         → OnboardingWelcomeScreen (v0.0.1 flow, untouched)
///   session, profiles row exists     → HomeShell
///
/// Deep links (the magic-link callback `freshstart://auth-callback?code=...`)
/// are handled by supabase_flutter's built-in observer — it subscribes to
/// app_links itself (uriLinkStream + getInitialLink) and runs the PKCE
/// exchange automatically. Adding a second listener here would race and
/// silently consume the single-use code, which is what was breaking sign-in.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);

    return authAsync.when(
      loading: () => const SplashScreen(),
      error: (_, _) => const SignInScreen(),
      data: (state) {
        final session = state.session;
        if (session == null) return const SignInScreen();
        final profileExists = ref.watch(profileExistsProvider);
        return profileExists.when(
          loading: () => const SplashScreen(),
          error: (_, _) => const OnboardingWelcomeScreen(),
          data: (exists) =>
              exists ? const HomeShell() : const OnboardingWelcomeScreen(),
        );
      },
    );
  }
}
