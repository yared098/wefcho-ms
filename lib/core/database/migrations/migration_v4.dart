import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database_migration.dart';

/// Stores the user's default history cleanup retention period.
class MigrationV4 extends DatabaseMigration {
  @override
  int get version => 4;

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute(
      'ALTER TABLE business_settings ADD COLUMN cleanup_retention_months INTEGER NOT NULL DEFAULT 3',
    );
  }
}
