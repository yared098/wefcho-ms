import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database_migration.dart';
import 'migrations/migration_v1.dart';
import 'migrations/migration_v2.dart';
import 'migrations/migration_v3.dart';
import 'migrations/migration_v4.dart';

/// Centralized SQLite database manager using `sqflite_common_ffi`.
///
/// Ensures foreign keys are always enabled and runs versioned migrations
/// inside atomic transactions.
class AppDatabase {
  AppDatabase._(this._db);

  Database _db;

  Database get raw => _db;

  static final List<DatabaseMigration> _migrations = <DatabaseMigration>[
    MigrationV1(),
    MigrationV2(),
    MigrationV3(),
    MigrationV4(),
  ];

  static int get latestVersion =>
      _migrations.map((m) => m.version).reduce((a, b) => a > b ? a : b);

  static bool _ffiInitialized = false;

  static void ensureFfiInitialized() {
    if (!_ffiInitialized) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialized = true;
    }
  }

  /// Opens a SQLite database at [path] (use [inMemoryDatabasePath] for tests).
  static Future<AppDatabase> open({required String path}) async {
    ensureFfiInitialized();

    final Database db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: latestVersion,
        onConfigure: (Database database) async {
          await database.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database database, int version) async {
          await database.transaction((Transaction txn) async {
            for (final DatabaseMigration migration in _migrations) {
              if (migration.version <= version) {
                await migration.up(txn);
              }
            }
          });
        },
        onUpgrade: (Database database, int oldVersion, int newVersion) async {
          await database.transaction((Transaction txn) async {
            for (final DatabaseMigration migration in _migrations) {
              if (migration.version > oldVersion &&
                  migration.version <= newVersion) {
                await migration.up(txn);
              }
            }
          });
        },
      ),
    );

    return AppDatabase._(db);
  }

  Future<void> close() => _db.close();

  /// Switches all repositories sharing this manager to another copied database.
  Future<void> switchTo(String path) async {
    final AppDatabase replacement = await AppDatabase.open(path: path);
    final Database previous = _db;
    _db = replacement._db;
    await previous.close();
  }
}
