import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wefcho_ms/core/database/app_database.dart';
import 'package:wefcho_ms/core/localization/locale_cubit.dart';
import 'package:wefcho_ms/core/localization/supported_locales.dart';
import 'package:wefcho_ms/core/storage/app_preferences_repository.dart';

void main() {
  late AppDatabase db;
  late AppPreferencesRepository prefsRepo;
  late LocaleCubit cubit;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    prefsRepo = AppPreferencesRepository(db);
    cubit = LocaleCubit(prefsRepo);
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test('defaults to English and persists all 5 supported locales', () async {
    await cubit.loadSavedLocale();
    expect(cubit.state, SupportedLocales.en);

    for (final Locale locale in SupportedLocales.all) {
      await cubit.setLocale(locale);
      expect(cubit.state, locale);

      final saved = await prefsRepo.loadPreferences();
      expect(saved.languageCode, locale.languageCode);
    }
  });
}
