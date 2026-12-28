import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database/app_database.dart';

/// Persists core application preferences (`language_code`, `theme_mode`)
/// directly in SQLite `business_settings`.
class AppPreferencesRepository {
  AppPreferencesRepository(this._database);

  final AppDatabase _database;

  Future<({String languageCode, String themeMode})> loadPreferences() async {
    final List<Map<String, Object?>> rows = await _database.raw.query(
      'business_settings',
      columns: <String>['language_code', 'theme_mode'],
      where: 'id = ?',
      whereArgs: <Object?>[1],
      limit: 1,
    );

    if (rows.isEmpty) {
      return (languageCode: 'en', themeMode: 'system');
    }

    final Map<String, Object?> row = rows.first;
    return (
      languageCode: (row['language_code'] as String?) ?? 'en',
      themeMode: (row['theme_mode'] as String?) ?? 'system',
    );
  }

  Future<void> saveLanguageCode(String languageCode) async {
    await _database.raw.update(
      'business_settings',
      <String, Object?>{
        'language_code': languageCode,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object?>[1],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> saveThemeMode(String themeMode) async {
    await _database.raw.update(
      'business_settings',
      <String, Object?>{
        'theme_mode': themeMode,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: <Object?>[1],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }
}
