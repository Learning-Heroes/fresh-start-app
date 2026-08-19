/// Single editable component of a confirmable meal — what AI detected, or
/// what the user typed manually. Aggregated to a `MockMeal` on save.
///
/// Mutable on purpose: the confirm surfaces hold a `List<MealItem>` in widget
/// state and replace entries wholesale after the editor sheet returns.
class MealItem {
  String name;
  String emoji;
  int kcal;
  int proteinG;
  int carbsG;
  int fatG;

  MealItem({
    required this.name,
    required this.emoji,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });
}

/// Empty row used to seed a manual entry and to back the `Add item` editor.
MealItem blankMealItem() =>
    MealItem(name: '', emoji: '🍽️', kcal: 0, proteinG: 0, carbsG: 0, fatG: 0);

/// Mock items shown after the camera "Analyzing…" overlay.
List<MealItem> mockDetectedMealItems() => [
      MealItem(
          name: 'Grilled chicken breast',
          emoji: '🍗',
          kcal: 220,
          proteinG: 38,
          carbsG: 0,
          fatG: 8),
      MealItem(
          name: 'Brown rice',
          emoji: '🍚',
          kcal: 200,
          proteinG: 4,
          carbsG: 42,
          fatG: 2),
      MealItem(
          name: 'Steamed broccoli',
          emoji: '🥦',
          kcal: 60,
          proteinG: 4,
          carbsG: 12,
          fatG: 1),
    ];
