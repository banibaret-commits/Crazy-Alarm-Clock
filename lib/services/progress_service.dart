import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/progress_models.dart';
import 'xp_system.dart';

/// Stores completed sessions and derives all stats / XP / levels from them.
///
/// Uses its own database file so it never touches the alarm table or its
/// migrations (which belong to the alarm-setup part of the app).
class ProgressService {
  ProgressService({String? databasePath}) : _databasePath = databasePath;

  static final ProgressService instance = ProgressService();

  final String? _databasePath;
  Future<Database>? _opening;

  Future<Database> get _db => _opening ??= _open();

  Future<Database> _open() async {
    final path =
        _databasePath ?? join(await getDatabasesPath(), 'crazy_alarm_progress.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            completed_at INTEGER NOT NULL,
            equations_solved INTEGER NOT NULL,
            xp_earned INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<SessionRecord>> _allSessions() async {
    final db = await _db;
    final rows = await db.query('sessions', orderBy: 'completed_at ASC');
    return rows.map(SessionRecord.fromMap).toList();
  }

  /// Call this once when an alarm's math challenge is fully solved.
  Future<SessionResult> recordSession({
    required int equationsSolved,
    DateTime? now,
  }) async {
    final time = now ?? DateTime.now();
    final existing = await _allSessions();
    final before = ProgressStats.fromSessions(existing, now: time);

    // Streak as it will be once today's session counts.
    final days = before.sessionsByDay.keys.toSet()..add(dayOnly(time));
    final streak = ProgressStats.computeStreaks(days, time).current;

    final xp = XpSystem.xpForSession(
      equationsSolved: equationsSolved,
      streakDays: streak,
    );

    final db = await _db;
    await db.insert(
      'sessions',
      SessionRecord(
        completedAt: time,
        equationsSolved: equationsSolved,
        xpEarned: xp,
      ).toMap()
        ..remove('id'),
    );

    final newTotal = before.totalXp + xp;
    return SessionResult(
      xpEarned: xp,
      streak: streak,
      totalXp: newTotal,
      oldLevel: XpSystem.levelForXp(before.totalXp).level,
      newLevel: XpSystem.levelForXp(newTotal).level,
    );
  }

  Future<ProgressStats> loadStats({DateTime? now}) async {
    return ProgressStats.fromSessions(await _allSessions(), now: now);
  }

  Future<void> clearAll() async {
    final db = await _db;
    await db.delete('sessions');
  }
}
