import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database_migration.dart';

/// Adds local "Remember me" session persistence columns to `business_settings`.
class MigrationV2 extends DatabaseMigration {
  @override
  int get version => 2;

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute(
      'ALTER TABLE business_settings ADD COLUMN remembered_user_id INTEGER REFERENCES users(id) ON DELETE SET NULL',
    );
    await db.execute(
      'ALTER TABLE business_settings ADD COLUMN last_username TEXT',
    );
  }
}
