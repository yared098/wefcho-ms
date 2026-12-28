import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Base contract for versioned SQLite schema migrations.
abstract class DatabaseMigration {
  int get version;
  Future<void> up(DatabaseExecutor db);
}
