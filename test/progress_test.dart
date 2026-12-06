import 'package:crazy_alarm_clock/models/progress_models.dart';
import 'package:crazy_alarm_clock/services/progress_service.dart';
import 'package:crazy_alarm_clock/services/xp_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // "Today" for all streak tests: Sunday, December 6, 2026.
  final now = DateTime(2026, 12, 6, 8, 0);
  DateTime day(int d) => DateTime(2026, 12, d);

  group('Streak rules', () {
    test('consecutive days ending today build the streak', () {
      final result = ProgressStats.computeStreaks({day(4), day(5), day(6)}, now);

      expect(result.current, 3);
      expect(result.longest, 3);
    });

    test('a streak stays alive if the last session was yesterday', () {
      // Nothing done yet today, but the user still has today to continue.
      final result = ProgressStats.computeStreaks({day(4), day(5)}, now);

      expect(result.current, 2);
    });

    test('a missed day resets the current streak but keeps the longest', () {
      // Streak of 3 (Dec 1-3), then a gap, then only today.
      final result =
      ProgressStats.computeStreaks({day(1), day(2), day(3), day(6)}, now);

      expect(result.current, 1);
      expect(result.longest, 3);
    });

    test('the streak is 0 once more than a day has been missed', () {
      final result = ProgressStats.computeStreaks({day(3)}, now);

      expect(result.current, 0);
      expect(result.longest, 1);
    });

    test('no sessions means no streak', () {
      final result = ProgressStats.computeStreaks({}, now);

      expect(result.current, 0);
      expect(result.longest, 0);
    });
  });

  group('XP and levels', () {
    test('session XP = base + per equation + streak bonus', () {
      // 50 base + 3 * 10 equations + 1 * 5 streak = 85
      expect(XpSystem.xpForSession(equationsSolved: 3, streakDays: 1), 85);
    });

    test('the streak bonus is capped at +50', () {
      final at10Days =
      XpSystem.xpForSession(equationsSolved: 3, streakDays: 10);
      final at40Days =
      XpSystem.xpForSession(equationsSolved: 3, streakDays: 40);

      expect(at10Days, 130); // 50 + 30 + 50
      expect(at40Days, 130); // still capped
    });

    test('levels change exactly at the XP boundaries', () {
      expect(XpSystem.levelForXp(0).level, 1);
      expect(XpSystem.levelForXp(99).level, 1);

      final atBoundary = XpSystem.levelForXp(100);
      expect(atBoundary.level, 2);
      expect(atBoundary.xpIntoLevel, 0);
      expect(atBoundary.xpForNextLevel, 150);

      // 100 (level 1 -> 2) + 150 (level 2 -> 3) = 250 total XP for level 3.
      expect(XpSystem.levelForXp(249).level, 2);
      expect(XpSystem.levelForXp(250).level, 3);
      expect(XpSystem.totalXpForLevel(3), 250);
    });

    test('the level title reflects the level', () {
      expect(XpSystem.titleForLevel(1), 'Sleepyhead');
      expect(XpSystem.titleForLevel(3), 'Wide Awake');
    });
  });

  group('ProgressService (SQLite)', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    // sqflite reuses the same in-memory database for the whole test file,
    // so empty it before every test to keep the tests independent.
    late ProgressService service;
    setUp(() async {
      service = ProgressService(databasePath: inMemoryDatabasePath);
      await service.clearAll();
    });

    test('recording sessions saves them and updates stats, streak and level',
            () async {
          final first = await service.recordSession(
            equationsSolved: 3,
            now: DateTime(2026, 12, 5, 7, 0),
          );
          expect(first.streak, 1);
          expect(first.xpEarned, 85);
          expect(first.leveledUp, isFalse);

          final second = await service.recordSession(
            equationsSolved: 3,
            now: DateTime(2026, 12, 6, 7, 0),
          );
          expect(second.streak, 2);
          expect(second.xpEarned, 90); // 50 + 30 + 2 * 5
          expect(second.totalXp, 175);
          expect(second.leveledUp, isTrue); // 175 XP crosses the 100 XP mark

          final stats = await service.loadStats(now: now);
          expect(stats.totalSessions, 2);
          expect(stats.totalEquations, 6);
          expect(stats.totalXp, 175);
          expect(stats.currentStreak, 2);
        });

    test('two sessions on the same day count as one streak day', () async {
      await service.recordSession(
        equationsSolved: 3,
        now: DateTime(2026, 12, 6, 6, 0),
      );
      final second = await service.recordSession(
        equationsSolved: 3,
        now: DateTime(2026, 12, 6, 7, 0),
      );

      expect(second.streak, 1);

      final stats = await service.loadStats(now: now);
      expect(stats.totalSessions, 2);
      expect(stats.sessionsByDay[day(6)], 2);
      expect(stats.currentStreak, 1);
    });

    test('clearAll removes every saved session', () async {
      await service.recordSession(equationsSolved: 3, now: now);
      await service.clearAll();

      final stats = await service.loadStats(now: now);
      expect(stats.totalSessions, 0);
      expect(stats.totalXp, 0);
      expect(stats.currentStreak, 0);
    });
  });
}