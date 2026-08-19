import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import 'can_i_bottom_sheet.dart';

/// Joy-pink secondary CTA that mirrors the Log FAB's shape/elevation/typography
/// but in the joy accent. The label is intentionally hardcoded English in every
/// locale (single-question UX product decision) — no localization key.
class CanIButton extends StatelessWidget {
  const CanIButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      // Distinct hero tag so it can coexist with the Log FAB in the same stack.
      heroTag: 'canIFab',
      backgroundColor: AppColors.joy,
      foregroundColor: Colors.white,
      onPressed: () => showCanISheet(context),
      icon: const Icon(Icons.help_outline),
      label: const Text('Can I?', style: TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
