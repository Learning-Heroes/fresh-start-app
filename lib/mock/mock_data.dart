class MockMeal {
  final String name;
  final String emoji;
  final String time;
  final int kcal;
  final int proteinG;
  final int carbsG;
  final int fatG;

  const MockMeal({
    required this.name, required this.emoji, required this.time,
    required this.kcal, required this.proteinG, required this.carbsG, required this.fatG,
  });
}

const mockTodayMeals = <MockMeal>[
  MockMeal(name: 'Greek yogurt + berries', emoji: '🥣', time: '08:20',
      kcal: 320, proteinG: 28, carbsG: 32, fatG: 9),
  MockMeal(name: 'Chicken bowl', emoji: '🍱', time: '13:45',
      kcal: 640, proteinG: 52, carbsG: 65, fatG: 18),
  MockMeal(name: 'Protein shake', emoji: '🥤', time: '17:10',
      kcal: 220, proteinG: 35, carbsG: 12, fatG: 3),
];