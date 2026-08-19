import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../features/meals/domain/meal_item.dart';
import 'meal_confirm_screen.dart';

/// Mock camera screen for the Photo meal entry. Fake viewfinder + shutter;
/// after tapping shutter, a 1.5s "Analyzing…" overlay precedes the post-capture
/// step. By default that step is a `pushReplacement` to [MealConfirmScreen] with
/// mock detected items (the Log flow). Callers can pass [onConfirmed] to reuse
/// this exact capture mock while routing the confirmation elsewhere (e.g. the
/// "Can I?" verdict flow) without touching the default Log behavior.
class PhotoMealScreen extends StatefulWidget {
  /// Optional override for what happens once the mocked capture "completes".
  /// When null, the screen `pushReplacement`s to [MealConfirmScreen] as before.
  final void Function(BuildContext context)? onConfirmed;

  const PhotoMealScreen({super.key, this.onConfirmed});

  @override
  State<PhotoMealScreen> createState() => _PhotoMealScreenState();
}

class _PhotoMealScreenState extends State<PhotoMealScreen> {
  bool _analyzing = false;
  bool _flashOn = false;

  void _onShutter() {
    if (_analyzing) return;
    setState(() => _analyzing = true);
    Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      final onConfirmed = widget.onConfirmed;
      if (onConfirmed != null) {
        onConfirmed(context);
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MealConfirmScreen(
            initialItems: mockDetectedMealItems(),
            bitesCost: 1,
            sourceLabel: 'AI · Photo meal',
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: [Color(0xFF1A1F22), Colors.black],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
                child: _ViewfinderFrame(),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleIconButton(
                    icon: Icons.close,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  _CircleIconButton(
                    icon: _flashOn ? Icons.flash_on : Icons.flash_off,
                    onTap: () => setState(() => _flashOn = !_flashOn),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Center the meal in the frame',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _Shutter(onTap: _onShutter, disabled: _analyzing),
                  ],
                ),
              ),
            ),
          ),
          if (_analyzing) const _AnalyzingOverlay(),
        ],
      ),
    );
  }
}

class _ViewfinderFrame extends StatelessWidget {
  const _ViewfinderFrame();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BracketPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _BracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    const len = 28.0;

    canvas.drawLine(const Offset(0, 0), const Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, len), paint);
    canvas.drawLine(Offset(size.width - len, 0), Offset(size.width, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(
        Offset(0, size.height - len), Offset(0, size.height), paint);
    canvas.drawLine(Offset(size.width - len, size.height),
        Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - len),
        Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  final VoidCallback onTap;
  final bool disabled;
  const _Shutter({required this.onTap, required this.disabled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('photoShutter'),
      onTap: disabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: disabled ? 0.4 : 0.9),
            width: 4,
          ),
        ),
        padding: const EdgeInsets.all(6),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: disabled ? Colors.white54 : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _AnalyzingOverlay extends StatelessWidget {
  const _AnalyzingOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.6),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
              SizedBox(height: AppSpacing.lg),
              Text(
                'Analyzing your meal…',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                'This usually takes a couple of seconds',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
