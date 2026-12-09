import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/schedule_model.dart';
import '../models/task_model.dart';

/// Singleton DatabaseService untuk cache lokal SQLite (`sqflite`)
/// dengan isolasi data ketat berdasarkan `user_id` dan parameterized queries.
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  static const String _dbName = 'kampusku_cache.db';
  static const int _dbVersion = 1;

  static const String tableSchedules = 'schedules_cache';
  static const String tableTasks = 'tasks_cache';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = join(await getDatabasesPath(), _dbName);
    return openDatabase(dbPath, version: _dbVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableSchedules (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        course_name TEXT NOT NULL,
        lecturer TEXT NOT NULL,
        day_of_week INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        classroom TEXT NOT NULL,
        color INTEGER NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_schedules_user ON $tableSchedules(user_id, day_of_week)',
    );

    await db.execute('''
      CREATE TABLE $tableTasks (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        course_name TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        priority TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_tasks_user ON $tableTasks(user_id, deadline)',
    );
  }

  // ==================== SCHEDULES CACHE ====================

  Future<List<ScheduleModel>> getCachedSchedules(String uid) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      tableSchedules,
      where: 'user_id = ?',
      whereArgs: <Object>[uid],
      orderBy: 'day_of_week ASC, start_time ASC',
    );
    return rows.map(ScheduleModel.fromSqliteMap).toList();
  }

  Future<void> replaceUserSchedules(
    String uid,
    List<ScheduleModel> schedules,
  ) async {
    final Database db = await database;
    await db.transaction((Transaction txn) async {
      await txn.delete(
        tableSchedules,
        where: 'user_id = ?',
        whereArgs: <Object>[uid],
      );
      for (final ScheduleModel item in schedules) {
        await txn.insert(
          tableSchedules,
          item.toSqliteMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> upsertCachedSchedule(ScheduleModel schedule) async {
    final Database db = await database;
    await db.insert(
      tableSchedules,
      schedule.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCachedSchedule(String uid, String scheduleId) async {
    final Database db = await database;
    await db.delete(
      tableSchedules,
      where: 'id = ? AND user_id = ?',
      whereArgs: <Object>[scheduleId, uid],
    );
  }

  // ==================== TASKS CACHE ====================

  Future<List<TaskModel>> getCachedTasks(String uid) async {
    final Database db = await database;
    final List<Map<String, dynamic>> rows = await db.query(
      tableTasks,
      where: 'user_id = ?',
      whereArgs: <Object>[uid],
      orderBy: 'deadline ASC',
    );
    return rows.map(TaskModel.fromSqliteMap).toList();
  }

  Future<void> replaceUserTasks(String uid, List<TaskModel> tasks) async {
    final Database db = await database;
    await db.transaction((Transaction txn) async {
      await txn.delete(
        tableTasks,
        where: 'user_id = ?',
        whereArgs: <Object>[uid],
      );
      for (final TaskModel item in tasks) {
        await txn.insert(
          tableTasks,
          item.toSqliteMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> upsertCachedTask(TaskModel task) async {
    final Database db = await database;
    await db.insert(
      tableTasks,
      task.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCachedTask(String uid, String taskId) async {
    final Database db = await database;
    await db.delete(
      tableTasks,
      where: 'id = ? AND user_id = ?',
      whereArgs: <Object>[taskId, uid],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
