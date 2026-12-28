import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wefcho_ms/core/database/app_database.dart';
import 'package:wefcho_ms/core/storage/app_preferences_repository.dart';
import 'package:wefcho_ms/core/theme/theme_cubit.dart';

void main() {
  late AppDatabase db;
  late AppPreferencesRepository prefsRepo;
  late ThemeCubit cubit;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    prefsRepo = AppPreferencesRepository(db);
    cubit = ThemeCubit(prefsRepo);
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test('persists light, dark, and system theme modes in SQLite', () async {
    await cubit.loadSavedTheme();
    expect(cubit.state, ThemeMode.system);

    await cubit.setThemeMode(ThemeMode.dark);
    expect(cubit.state, ThemeMode.dark);
    expect((await prefsRepo.loadPreferences()).themeMode, 'dark');

    await cubit.setThemeMode(ThemeMode.light);
    expect(cubit.state, ThemeMode.light);
    expect((await prefsRepo.loadPreferences()).themeMode, 'light');
  });
}
