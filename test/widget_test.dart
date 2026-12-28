import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wefcho_ms/core/database/app_database.dart';
import 'package:wefcho_ms/core/localization/locale_cubit.dart';
import 'package:wefcho_ms/core/storage/app_preferences_repository.dart';
import 'package:wefcho_ms/core/theme/theme_cubit.dart';

void main() {
  test('Database opens in-memory and persists locale & theme preferences',
      () async {
    final AppDatabase db = await AppDatabase.open(path: inMemoryDatabasePath);
    final AppPreferencesRepository prefs = AppPreferencesRepository(db);

    final LocaleCubit localeCubit = LocaleCubit(prefs);
    await localeCubit.loadSavedLocale();
    expect(localeCubit.state.languageCode, 'en');

    await localeCubit.setLocale(const Locale('am'));
    expect(localeCubit.state.languageCode, 'am');

    final ThemeCubit themeCubit = ThemeCubit(prefs);
    await themeCubit.loadSavedTheme();
    expect(themeCubit.state, ThemeMode.system);

    await themeCubit.setThemeMode(ThemeMode.dark);
    expect(themeCubit.state, ThemeMode.dark);

    await db.close();
  });
}
