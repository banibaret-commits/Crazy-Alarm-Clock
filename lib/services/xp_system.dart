/// Pure XP / level rules. No Flutter or database code so it is easy to test
/// and easy for the team to tweak the numbers.
class LevelInfo {
  final int level;
  final int xpIntoLevel;
  final int xpForNextLevel;
  final String title;

  const LevelInfo({
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.title,
  });

  double get progress =>
      xpForNextLevel == 0 ? 0 : (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);
}

class XpSystem {
  XpSystem._();

  static const int baseSessionXp = 50;
  static const int perEquationXp = 10;
  static const int streakBonusPerDay = 5;
  static const int maxStreakBonus = 50;

  /// XP for one successful session.
  /// 50 base + 10 per equation + 5 per streak day (capped at +50).
  static int xpForSession({required int equationsSolved, required int streakDays}) {
    final streakBonus =
        (streakDays * streakBonusPerDay).clamp(0, maxStreakBonus).toInt();
    return baseSessionXp + equationsSolved * perEquationXp + streakBonus;
  }

  /// XP needed to go from [level] to [level] + 1 (100, 150, 200, ...).
  static int xpToNextLevel(int level) => 100 + (level - 1) * 50;

  /// Total XP needed to reach [level] from zero.
  static int totalXpForLevel(int level) {
    final n = level - 1;
    return 100 * n + 25 * n * (n - 1);
  }

  static LevelInfo levelForXp(int totalXp) {
    var level = 1;
    var remaining = totalXp < 0 ? 0 : totalXp;
    while (remaining >= xpToNextLevel(level)) {
      remaining -= xpToNextLevel(level);
      level++;
    }
    return LevelInfo(
      level: level,
      xpIntoLevel: remaining,
      xpForNextLevel: xpToNextLevel(level),
      title: titleForLevel(level),
    );
  }

  static String titleForLevel(int level) {
    if (level >= 20) return 'Legendary Early Bird';
    if (level >= 15) return 'Morning Master';
    if (level >= 10) return 'Math Wizard';
    if (level >= 7) return 'Sunrise Champion';
    if (level >= 5) return 'Rise & Shine Pro';
    if (level >= 3) return 'Wide Awake';
    return 'Sleepyhead';
  }
}
