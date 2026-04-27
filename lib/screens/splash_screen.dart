import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'dev/design_system_gallery_screen.dart';
import 'onboarding/onboarding_welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingWelcomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onLongPress: kDebugMode
                  ? () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DesignSystemGalleryScreen(),
                        ),
                      )
                  : null,
              child: const Text('🥗', style: TextStyle(fontSize: 96)),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Fresh Start',
              style: GoogleFonts.interTight(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: AppColors.paper,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'one Bite at a time',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.paper.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}