import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDbRepository {
  Database? _database;

  Future<Database> get db async {
    if (_database == null || !(_database?.isOpen ?? false)) {
      _database = await _open();
    }
    return _database!;
  }

  Future<Database> _open() async {
    final String path = p.join(await getDatabasesPath(), 'health_data.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE steps_raw (
            id TEXT PRIMARY KEY,
            ts INTEGER NOT NULL,
            count INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE hr_raw (
            id TEXT PRIMARY KEY,
            ts INTEGER NOT NULL,
            bpm INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE agg_hourly (
            date TEXT NOT NULL,
            hour INTEGER NOT NULL,
            steps INTEGER NOT NULL DEFAULT 0,
            hr_avg INTEGER,
            hr_p95 INTEGER,
            PRIMARY KEY (date, hour)
          )
        ''');
        await db.execute('''
          CREATE TABLE agg_daily (
            date TEXT PRIMARY KEY,
            steps INTEGER NOT NULL DEFAULT 0,
            zone2_mins INTEGER DEFAULT 0,
            active_mins INTEGER DEFAULT 0,
            hit_target INTEGER DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE kv (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await db.execute('CREATE INDEX idx_steps_ts ON steps_raw(ts)');
        await db.execute('CREATE INDEX idx_hr_ts ON hr_raw(ts)');
      },
    );
  }

  Future<void> insertSteps(String id, int ts, int count) async {
    final Database database = await db;
    await database.insert(
      'steps_raw',
      <String, Object?>{'id': id, 'ts': ts, 'count': count},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> insertHr(String id, int ts, int bpm) async {
    final Database database = await db;
    await database.insert(
      'hr_raw',
      <String, Object?>{'id': id, 'ts': ts, 'bpm': bpm},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, Object?>>> getRecentSteps(int minutes) async {
    final Database database = await db;
    final int cutoff = DateTime.now()
        .subtract(Duration(minutes: minutes))
        .millisecondsSinceEpoch;
    return database.query(
      'steps_raw',
      where: 'ts >= ?',
      whereArgs: <Object>[cutoff],
      orderBy: 'ts ASC',
    );
  }

  Future<List<Map<String, Object?>>> getRecentHr(int minutes) async {
    final Database database = await db;
    final int cutoff = DateTime.now()
        .subtract(Duration(minutes: minutes))
        .millisecondsSinceEpoch;
    return database.query(
      'hr_raw',
      where: 'ts >= ?',
      whereArgs: <Object>[cutoff],
      orderBy: 'ts ASC',
    );
  }

  Future<void> compact() async {
    final Database database = await db;
    final int sevenDaysAgo =
        DateTime.now().subtract(const Duration(days: 7)).millisecondsSinceEpoch;
    final String thirtyDaysAgo = DateTime.now()
        .subtract(const Duration(days: 30))
        .toIso8601String()
        .substring(0, 10);

    await database.delete(
      'steps_raw',
      where: 'ts < ?',
      whereArgs: <Object>[sevenDaysAgo],
    );
    await database.delete(
      'hr_raw',
      where: 'ts < ?',
      whereArgs: <Object>[sevenDaysAgo],
    );
    await database.delete(
      'agg_hourly',
      where: 'date < ?',
      whereArgs: <Object>[thirtyDaysAgo],
    );
    await database.delete(
      'agg_daily',
      where: 'date < ?',
      whereArgs: <Object>[thirtyDaysAgo],
    );
  }

  Future<void> close() async {
    if (_database?.isOpen ?? false) {
      await _database?.close();
    }
    _database = null;
  }
}
