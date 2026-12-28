import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wefcho_ms/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
  });

  tearDown(() async {
    await db.close();
  });

  test('creates all 15 required tables and seeds business_settings', () async {
    final List<Map<String, Object?>> tables = await db.raw.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final Set<String> tableNames =
        tables.map((row) => row['name']! as String).toSet();

    expect(
      tableNames,
      containsAll(<String>[
        'users',
        'roles',
        'permissions',
        'business_settings',
        'products',
        'categories',
        'stock_movements',
        'customers',
        'sales',
        'sale_items',
        'payments',
        'credit_transactions',
        'credit_items',
        'notifications',
        'audit_logs',
      ]),
    );

    final List<Map<String, Object?>> settings =
        await db.raw.query('business_settings');
    expect(settings.length, 1);
    expect(settings.first['business_name'], 'Wefcho');
    expect(settings.first['currency_code'], 'ETB');
    expect(settings.first['language_code'], 'en');
    expect(settings.first['setup_completed'], 0);
  });

  test('enforces foreign key constraints', () async {
    final List<Map<String, Object?>> fkStatus =
        await db.raw.rawQuery('PRAGMA foreign_keys');
    expect(fkStatus.first['foreign_keys'], 1);

    await expectLater(
      db.raw.insert('users', <String, Object?>{
        'full_name': 'Test User',
        'username': 'testuser',
        'password_hash': 'hash',
        'password_salt': 'salt',
        'role_id': 9999,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }),
      throwsA(isA<DatabaseException>()),
    );
  });
}
