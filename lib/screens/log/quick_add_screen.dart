import 'package:flutter/material.dart';

import '../../features/meals/domain/meal_item.dart';
import 'meal_confirm_screen.dart';

/// Manual / quick-add entry — opens the editable Meal confirm flow with a
/// single empty starter item and no Bites cost.
class QuickAddScreen extends StatelessWidget {
  const QuickAddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MealConfirmScreen(
      initialItems: <MealItem>[],
      bitesCost: 0,
      sourceLabel: 'Quick add',
    );
  }
}
