import '../logic/verdict.dart';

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

class MockActivity {
  final String name;
  final String emoji;
  final int durationMin;
  final int kcalBurned;

  const MockActivity({
    required this.name,
    required this.emoji,
    required this.durationMin,
    required this.kcalBurned,
  });
}

class MockDay {
  final DateTime date;
  final Verdict verdict;
  final List<MockMeal> meals;
  final List<MockActivity> activities;
  final String? note;
  final double weightKg;

  const MockDay({
    required this.date,
    required this.verdict,
    required this.meals,
    required this.activities,
    required this.weightKg,
    this.note,
  });

  int get kcal => meals.fold(0, (s, m) => s + m.kcal);
  int get proteinG => meals.fold(0, (s, m) => s + m.proteinG);
  int get carbsG => meals.fold(0, (s, m) => s + m.carbsG);
  int get fatG => meals.fold(0, (s, m) => s + m.fatG);
}

const mockTodayMeals = <MockMeal>[
  MockMeal(name: 'Greek yogurt + berries', emoji: '🥣', time: '08:20',
      kcal: 320, proteinG: 28, carbsG: 32, fatG: 9),
  MockMeal(name: 'Chicken bowl', emoji: '🍱', time: '13:45',
      kcal: 640, proteinG: 52, carbsG: 65, fatG: 18),
  MockMeal(name: 'Protein shake', emoji: '🥤', time: '17:10',
      kcal: 220, proteinG: 35, carbsG: 12, fatG: 3),
];

/// Saved / favorite meals for the Saved tab in Diary. Tap to one-tap re-log
/// today. The `time` field is just the canonical time it's usually eaten —
/// when re-logged, the screen substitutes "now".
const mockSavedMeals = <MockMeal>[
  MockMeal(name: 'Morning coffee + oats', emoji: '☕', time: '08:00',
      kcal: 380, proteinG: 18, carbsG: 50, fatG: 12),
  MockMeal(name: 'Protein smoothie', emoji: '🥤', time: '10:30',
      kcal: 280, proteinG: 35, carbsG: 30, fatG: 4),
  MockMeal(name: 'Chicken caesar salad', emoji: '🥗', time: '13:00',
      kcal: 520, proteinG: 42, carbsG: 28, fatG: 26),
  MockMeal(name: 'Apple + peanut butter', emoji: '🍎', time: '16:00',
      kcal: 280, proteinG: 8, carbsG: 28, fatG: 16),
  MockMeal(name: 'Salmon + rice + greens', emoji: '🍣', time: '20:00',
      kcal: 580, proteinG: 45, carbsG: 60, fatG: 22),
  MockMeal(name: 'Greek yogurt + honey', emoji: '🥣', time: '21:30',
      kcal: 220, proteinG: 18, carbsG: 28, fatG: 5),
];

// ─── Day templates ─────────────────────────────────────────────────────────
// Reused across the 30-day window. Macros tuned against Targets.mock
// (2300 kcal / 175P / 220C / 75F) so they fall into the named verdict bucket
// when run through computeDayVerdict.

class _DayTemplate {
  final Verdict verdict;
  final List<MockMeal> meals;
  final List<MockActivity> activities;
  final String? note;
  const _DayTemplate({
    required this.verdict,
    required this.meals,
    required this.activities,
    this.note,
  });
}

const _perfect = _DayTemplate(
  verdict: Verdict.perfect,
  meals: [
    MockMeal(name: 'Greek yogurt + berries', emoji: '🥣', time: '08:00',
        kcal: 320, proteinG: 28, carbsG: 32, fatG: 9),
    MockMeal(name: 'Chicken bowl', emoji: '🍱', time: '13:30',
        kcal: 640, proteinG: 52, carbsG: 65, fatG: 18),
    MockMeal(name: 'Apple + almonds', emoji: '🍎', time: '16:00',
        kcal: 260, proteinG: 7, carbsG: 28, fatG: 16),
    MockMeal(name: 'Protein shake', emoji: '🥤', time: '18:00',
        kcal: 220, proteinG: 35, carbsG: 12, fatG: 3),
    MockMeal(name: 'Salmon + rice', emoji: '🍣', time: '20:30',
        kcal: 580, proteinG: 45, carbsG: 60, fatG: 22),
  ],
  activities: [
    MockActivity(name: 'Morning run', emoji: '🏃', durationMin: 35, kcalBurned: 320),
  ],
);

const _perfectGymDay = _DayTemplate(
  verdict: Verdict.perfect,
  meals: [
    MockMeal(name: 'Oats + peanut butter', emoji: '🥣', time: '07:30',
        kcal: 420, proteinG: 18, carbsG: 50, fatG: 14),
    MockMeal(name: 'Tuna salad wrap', emoji: '🥙', time: '13:00',
        kcal: 540, proteinG: 42, carbsG: 48, fatG: 18),
    MockMeal(name: 'Cottage cheese', emoji: '🥛', time: '16:30',
        kcal: 200, proteinG: 24, carbsG: 12, fatG: 5),
    MockMeal(name: 'Steak + sweet potato', emoji: '🥩', time: '20:00',
        kcal: 720, proteinG: 58, carbsG: 70, fatG: 24),
    MockMeal(name: 'Casein shake', emoji: '🥤', time: '22:00',
        kcal: 180, proteinG: 28, carbsG: 8, fatG: 4),
  ],
  activities: [
    MockActivity(name: 'Strength — push day', emoji: '🏋️', durationMin: 55, kcalBurned: 380),
  ],
  note: 'Hit a new bench PR.',
);

const _closeProtein = _DayTemplate(
  verdict: Verdict.close,
  meals: [
    MockMeal(name: 'Toast + jam', emoji: '🍞', time: '08:30',
        kcal: 380, proteinG: 8, carbsG: 70, fatG: 6),
    MockMeal(name: 'Pasta primavera', emoji: '🍝', time: '13:00',
        kcal: 720, proteinG: 22, carbsG: 110, fatG: 18),
    MockMeal(name: 'Hummus + crackers', emoji: '🥖', time: '16:00',
        kcal: 280, proteinG: 8, carbsG: 32, fatG: 12),
    MockMeal(name: 'Veggie wrap', emoji: '🌯', time: '20:00',
        kcal: 540, proteinG: 18, carbsG: 65, fatG: 20),
  ],
  activities: [],
  note: 'Low-protein day — felt sluggish at the gym.',
);

const _closeKcalHigh = _DayTemplate(
  verdict: Verdict.close,
  meals: [
    MockMeal(name: 'Eggs + avocado toast', emoji: '🥑', time: '08:15',
        kcal: 460, proteinG: 22, carbsG: 30, fatG: 28),
    MockMeal(name: 'Burrito bowl + chips', emoji: '🌮', time: '13:00',
        kcal: 920, proteinG: 48, carbsG: 90, fatG: 35),
    MockMeal(name: 'Yogurt parfait', emoji: '🍦', time: '16:30',
        kcal: 320, proteinG: 14, carbsG: 38, fatG: 10),
    MockMeal(name: 'Steak + potatoes', emoji: '🥩', time: '20:30',
        kcal: 760, proteinG: 58, carbsG: 50, fatG: 30),
  ],
  activities: [
    MockActivity(name: 'Strength — pull day', emoji: '🏋️', durationMin: 50, kcalBurned: 280),
  ],
);

const _offBigDay = _DayTemplate(
  verdict: Verdict.off,
  meals: [
    MockMeal(name: 'Pancakes + syrup', emoji: '🥞', time: '09:30',
        kcal: 680, proteinG: 14, carbsG: 110, fatG: 22),
    MockMeal(name: 'Pizza', emoji: '🍕', time: '13:30',
        kcal: 1100, proteinG: 42, carbsG: 130, fatG: 48),
    MockMeal(name: 'Burger + fries', emoji: '🍔', time: '21:00',
        kcal: 980, proteinG: 38, carbsG: 95, fatG: 50),
    MockMeal(name: 'Ice cream', emoji: '🍨', time: '22:30',
        kcal: 380, proteinG: 6, carbsG: 48, fatG: 18),
  ],
  activities: [],
  note: 'Birthday — no regrets.',
);

const _offLowDay = _DayTemplate(
  verdict: Verdict.off,
  meals: [
    MockMeal(name: 'Coffee', emoji: '☕', time: '08:00',
        kcal: 30, proteinG: 1, carbsG: 4, fatG: 1),
    MockMeal(name: 'Salad', emoji: '🥗', time: '13:30',
        kcal: 320, proteinG: 16, carbsG: 22, fatG: 18),
    MockMeal(name: 'Soup', emoji: '🍲', time: '19:30',
        kcal: 380, proteinG: 18, carbsG: 35, fatG: 14),
  ],
  activities: [
    MockActivity(name: 'Long walk', emoji: '🚶', durationMin: 60, kcalBurned: 240),
  ],
  note: 'Sick. Kept it light.',
);

// Pattern of templates, oldest first (i=0 → 30 days ago, i=29 → yesterday).
// Mix tuned so a streak walk-back from the most recent end yields 7 perfect
// days (with 3 close-day freezes) before hitting an `off` reset 11 days back
// — gives the streak badge / charts something alive to render.
const _pattern = <_DayTemplate>[
  _perfect,        // 30 days ago
  _closeProtein,
  _perfect,
  _perfectGymDay,
  _offBigDay,      // breaks an early streak
  _perfect,
  _perfectGymDay,
  _closeKcalHigh,
  _perfect,
  _perfect,
  _offLowDay,      // 20 days ago
  _closeProtein,
  _perfect,
  _perfectGymDay,
  _closeProtein,
  _perfect,
  _perfectGymDay,
  _perfect,
  _closeKcalHigh,
  _offBigDay,      // 11 days ago — most recent off, streak resets here
  _perfect,        // 10 days ago — start of current streak (3 perfects)
  _perfect,
  _closeProtein,   // freeze
  _perfectGymDay,
  _perfect,
  _closeKcalHigh,  // freeze
  _perfect,
  _perfect,
  _closeProtein,   // freeze
  _perfect,        // yesterday — count = 6 perfects across the run
];

/// 30 most-recent past days, oldest first. Yesterday is at the end.
/// Today is intentionally omitted — see `mockTodayMeals` and the live
/// today_screen for in-progress data.
final List<MockDay> mockPast30Days = _buildPast30Days();

List<MockDay> _buildPast30Days() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // Gentle 30-day weight trend (78.0 → 76.5 kg) with small per-day noise — gives
  // the Insights line chart a believable but readable curve. Index 0 is the
  // oldest day, last index is yesterday.
  const weightNoise = <double>[
     0.0,  0.2, -0.1,  0.4,  0.1,  0.0,
     0.3,  0.1, -0.2,  0.0,  0.3,  0.5,
     0.2, -0.1,  0.3,  0.0, -0.2, -0.1,
     0.2,  0.4,  0.1, -0.1,  0.3,  0.0,
    -0.2, -0.1,  0.0, -0.2, -0.1,  0.0,
  ];
  return List.generate(_pattern.length, (i) {
    final daysAgo = _pattern.length - i; // i=0 → 30, i=29 → 1
    final t = _pattern[i];
    final base = 78.0 - 1.5 * (i / (_pattern.length - 1));
    final weightKg = double.parse((base + weightNoise[i]).toStringAsFixed(1));
    return MockDay(
      date: today.subtract(Duration(days: daysAgo)),
      verdict: t.verdict,
      meals: t.meals,
      activities: t.activities,
      note: t.note,
      weightKg: weightKg,
    );
  });
}

class MockTopMeal {
  final String emoji;
  final String name;
  final int count;
  final int kcal;

  const MockTopMeal({
    required this.emoji,
    required this.name,
    required this.count,
    required this.kcal,
  });
}

const mockTopMeals = <MockTopMeal>[
  MockTopMeal(emoji: '🥤', name: 'Protein shake', count: 22, kcal: 220),
  MockTopMeal(emoji: '🥣', name: 'Greek yogurt + berries', count: 18, kcal: 320),
  MockTopMeal(emoji: '🍱', name: 'Chicken bowl', count: 12, kcal: 640),
  MockTopMeal(emoji: '🥩', name: 'Steak + sweet potato', count: 9, kcal: 720),
  MockTopMeal(emoji: '🥙', name: 'Tuna salad wrap', count: 7, kcal: 540),
];
