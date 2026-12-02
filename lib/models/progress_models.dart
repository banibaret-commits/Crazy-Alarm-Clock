/// One successfully completed alarm session (all math questions solved).
class SessionRecord {
  final int? id;
  final DateTime completedAt;
  final int equationsSolved;
  final int xpEarned;

  const SessionRecord({
    this.id,
    required this.completedAt,
    required this.equationsSolved,
    required this.xpEarned,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'completed_at': completedAt.millisecondsSinceEpoch,
        'equations_solved': equationsSolved,
        'xp_earned': xpEarned,
      };

  factory SessionRecord.fromMap(Map<String, dynamic> map) => SessionRecord(
        id: map['id'] as int?,
        completedAt:
            DateTime.fromMillisecondsSinceEpoch(map['completed_at'] as int),
        equationsSolved: map['equations_solved'] as int,
        xpEarned: map['xp_earned'] as int,
      );
}

/// Strips the time portion so days can be compared / used as map keys.
DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Aggregated numbers shown on the Progress screen.
class ProgressStats {
  final int totalXp;
  final int totalSessions;
  final int totalEquations;
  final int currentStreak;
  final int longestStreak;
  final Map<DateTime, int> sessionsByDay;
  final Map<DateTime, int> equationsByDay;

  const ProgressStats({
    required this.totalXp,
    required this.totalSessions,
    required this.totalEquations,
    required this.currentStreak,
    required this.longestStreak,
    required this.sessionsByDay,
    required this.equationsByDay,
  });

  static const empty = ProgressStats(
    totalXp: 0,
    totalSessions: 0,
    totalEquations: 0,
    currentStreak: 0,
    longestStreak: 0,
    sessionsByDay: {},
    equationsByDay: {},
  );

  factory ProgressStats.fromSessions(
    List<SessionRecord> sessions, {
    DateTime? now,
  }) {
    final sessionsByDay = <DateTime, int>{};
    final equationsByDay = <DateTime, int>{};
    var xp = 0;
    var equations = 0;

    for (final s in sessions) {
      final day = dayOnly(s.completedAt);
      sessionsByDay[day] = (sessionsByDay[day] ?? 0) + 1;
      equationsByDay[day] = (equationsByDay[day] ?? 0) + s.equationsSolved;
      xp += s.xpEarned;
      equations += s.equationsSolved;
    }

    final streaks = computeStreaks(sessionsByDay.keys.toSet(), now ?? DateTime.now());

    return ProgressStats(
      totalXp: xp,
      totalSessions: sessions.length,
      totalEquations: equations,
      currentStreak: streaks.current,
      longestStreak: streaks.longest,
      sessionsByDay: sessionsByDay,
      equationsByDay: equationsByDay,
    );
  }

  /// A streak is a run of consecutive calendar days with at least one session.
  /// The current streak stays alive if the last session was yesterday (you
  /// still have today to keep it going).
  static ({int current, int longest}) computeStreaks(
    Set<DateTime> days,
    DateTime now,
  ) {
    if (days.isEmpty) return (current: 0, longest: 0);

    final normalized = days.map(dayOnly).toSet();
    final today = dayOnly(now);
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    var current = 0;
    DateTime? cursor;
    if (normalized.contains(today)) {
      cursor = today;
    } else if (normalized.contains(yesterday)) {
      cursor = yesterday;
    }
    while (cursor != null && normalized.contains(cursor)) {
      current++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    final sorted = normalized.toList()..sort();
    var longest = 1;
    var run = 1;
    for (var i = 1; i < sorted.length; i++) {
      final prev = sorted[i - 1];
      final expected = DateTime(prev.year, prev.month, prev.day + 1);
      if (sorted[i] == expected) {
        run++;
      } else {
        run = 1;
      }
      if (run > longest) longest = run;
    }

    return (current: current, longest: longest);
  }
}

/// What happened when a session was recorded (used for the "+XP / Level up!" popup).
class SessionResult {
  final int xpEarned;
  final int streak;
  final int totalXp;
  final int oldLevel;
  final int newLevel;

  const SessionResult({
    required this.xpEarned,
    required this.streak,
    required this.totalXp,
    required this.oldLevel,
    required this.newLevel,
  });

  bool get leveledUp => newLevel > oldLevel;
}
