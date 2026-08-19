import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../meals/domain/meal_item.dart';
import 'can_i_review_screen.dart';

/// Manual entry alternative to the image flow: a single text field whose
/// Continue is enabled only when there is at least one non-whitespace
/// character. The typed dish name is held in memory only — never persisted —
/// and submitting routes to [CanIReviewScreen], seeded with that name as its
/// single item (macros start at zero for the user to fill in).
class ManualEntryScreen extends StatefulWidget {
  const ManualEntryScreen({super.key});

  @override
  State<ManualEntryScreen> createState() => _ManualEntryScreenState();
}

class _ManualEntryScreenState extends State<ManualEntryScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _canContinue => _controller.text.trim().isNotEmpty;

  void _continue() {
    if (!_canContinue) return;
    // Replaces this route, so the system back gesture from the review screen
    // lands on Home rather than returning here — the discard semantics the
    // review screen promises.
    showCanIReview(context, items: [
      MealItem(
        name: _controller.text.trim(),
        emoji: '🍽️',
        kcal: 0,
        proteinG: 0,
        carbsG: 0,
        fatG: 0,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Can I?'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _continue(),
                decoration: InputDecoration(
                  labelText: 'What are you about to eat?',
                  filled: true,
                  fillColor: AppColors.mist,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _canContinue ? _continue : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.paper,
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
