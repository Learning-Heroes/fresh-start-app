import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import 'dev/design_system_gallery_screen.dart';

/// Splash visuals only — pure presentation. Routing decisions live in
/// AuthGate, which shows this widget while the initial session is resolving.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(
          child: GestureDetector(
            onLongPress: kDebugMode
                ? () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DesignSystemGalleryScreen(),
                      ),
                    )
                : null,
            child: Image.asset(
              'assets/splash/splash_logo.png',
              width: 256,
              height: 256,
            ),
          ),
        ),
      ),
    );
  }
}
