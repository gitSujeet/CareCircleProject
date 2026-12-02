import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../logging/app_logger.dart';

class AppDatabase {
  AppDatabase._(this._database);

  final Database _database;

  static Future<AppDatabase> open() async {
    final databasePath = path.join(await getDatabasesPath(), 'care_circle.db');
    final database = await openDatabase(
      databasePath,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profiles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            display_name TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE medicines (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            profile_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            instructions TEXT NOT NULL DEFAULT '',
            is_active INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL,
            FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE dose_schedules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            medicine_id INTEGER NOT NULL,
            hour INTEGER NOT NULL,
            minute INTEGER NOT NULL,
            is_enabled INTEGER NOT NULL DEFAULT 1,
            FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE dose_events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            schedule_id INTEGER NOT NULL,
            scheduled_for TEXT NOT NULL,
            status TEXT NOT NULL,
            recorded_at TEXT NOT NULL,
            UNIQUE (schedule_id, scheduled_for),
            FOREIGN KEY (schedule_id) REFERENCES dose_schedules(id) ON DELETE CASCADE
          )
        ''');
        await db.insert('profiles', {
          'display_name': 'My reminders',
          'created_at': DateTime.now().toIso8601String(),
        });
      },
    );
    AppLogger.debug('database', 'Local database opened.');
    return AppDatabase._(database);
  }

  Future<List<Map<String, Object?>>> query(
    String table, {
    bool distinct = false,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) => _database.query(
    table,
    distinct: distinct,
    columns: columns,
    where: where,
    whereArgs: whereArgs,
    orderBy: orderBy,
  );

  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) => _database.rawQuery(sql, arguments);

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm? conflictAlgorithm,
  }) => _database.insert(table, values, conflictAlgorithm: conflictAlgorithm);

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    required String where,
    required List<Object?> whereArgs,
  }) => _database.update(table, values, where: where, whereArgs: whereArgs);

  Future<int> delete(
    String table, {
    required String where,
    required List<Object?> whereArgs,
  }) => _database.delete(table, where: where, whereArgs: whereArgs);

  // Keep related table changes atomic so a partial save cannot corrupt a plan.
  Future<T> transaction<T>(Future<T> Function(AppDatabaseTransaction) action) =>
      _database.transaction((txn) => action(AppDatabaseTransaction._(txn)));

  Future<void> close() => _database.close();
}

class AppDatabaseTransaction {
  AppDatabaseTransaction._(this._transaction);

  final Transaction _transaction;

  Future<List<Map<String, Object?>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) => _transaction.query(table, where: where, whereArgs: whereArgs);

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm? conflictAlgorithm,
  }) =>
      _transaction.insert(table, values, conflictAlgorithm: conflictAlgorithm);

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    required String where,
    required List<Object?> whereArgs,
  }) => _transaction.update(table, values, where: where, whereArgs: whereArgs);

  Future<int> delete(
    String table, {
    required String where,
    required List<Object?> whereArgs,
  }) => _transaction.delete(table, where: where, whereArgs: whereArgs);
}
