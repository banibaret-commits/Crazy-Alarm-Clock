import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/alarm.dart';

class AlarmDatabase {
  AlarmDatabase._();

  static final instance = AlarmDatabase._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final path = join(
      await getDatabasesPath(),
      'crazy_alarm.db',
    );

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE alarms (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            hour INTEGER NOT NULL,
            minute INTEGER NOT NULL,
            days TEXT NOT NULL,
            enabled INTEGER NOT NULL,
            song TEXT NOT NULL,
            math_count INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS alarms');
          await db.execute('''
            CREATE TABLE alarms (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              hour INTEGER NOT NULL,
              minute INTEGER NOT NULL,
              days TEXT NOT NULL,
              enabled INTEGER NOT NULL,
              song TEXT NOT NULL,
              math_count INTEGER NOT NULL
            )
          ''');
        }
      },
    );

    return _database!;
  }

  Future<int> insertAlarm(Alarm alarm) async {
    final db = await database;
    final data = alarm.toMap()..remove('id');
    return db.insert('alarms', data);
  }

  Future<List<Alarm>> getAlarms() async {
    final db = await database;
    final rows = await db.query('alarms');

    return rows.map((row) => Alarm.fromMap(row)).toList();
  }

  Future<Alarm?> getAlarmById(int id) async {
    final db = await database;
    final rows = await db.query(
      'alarms',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (rows.isEmpty) return null;
    return Alarm.fromMap(rows.first);
  }

  Future<void> updateAlarm(Alarm alarm) async {
    final db = await database;
    final data = alarm.toMap()..remove('id');

    await db.update(
      'alarms',
      data,
      where: 'id = ?',
      whereArgs: [alarm.id],
    );
  }

  Future<void> deleteAlarm(int id) async {
    final db = await database;

    await db.delete(
      'alarms',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}