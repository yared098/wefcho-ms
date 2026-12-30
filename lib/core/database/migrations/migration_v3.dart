import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database_migration.dart';

/// Adds worker records and daily attendance tracking.
class MigrationV3 extends DatabaseMigration {
  @override
  int get version => 3;

  @override
  Future<void> up(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE workers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        job_title TEXT NOT NULL,
        monthly_salary REAL NOT NULL CHECK(monthly_salary >= 0),
        phone TEXT,
        photo_path TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE worker_attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        worker_id INTEGER NOT NULL,
        attendance_date TEXT NOT NULL,
        status TEXT NOT NULL CHECK(status IN ('present', 'absent')),
        note TEXT,
        created_at TEXT NOT NULL,
        UNIQUE(worker_id, attendance_date),
        FOREIGN KEY(worker_id) REFERENCES workers(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_worker_attendance_date ON worker_attendance(attendance_date)',
    );
    // Existing installations already have roles but need a permission row for
    // the newly added module. Keep it admin-only until an admin grants access.
    await db.execute('''
      INSERT OR IGNORE INTO permissions
        (role_id, module_key, can_view, can_create, can_edit, can_delete)
      SELECT id, 'workers',
        CASE WHEN LOWER(name) = 'administrator' THEN 1 ELSE 0 END,
        CASE WHEN LOWER(name) = 'administrator' THEN 1 ELSE 0 END,
        CASE WHEN LOWER(name) = 'administrator' THEN 1 ELSE 0 END,
        CASE WHEN LOWER(name) = 'administrator' THEN 1 ELSE 0 END
      FROM roles
    ''');
  }
}
