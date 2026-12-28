import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/app_preferences_repository.dart';
import 'supported_locales.dart';

/// Manages the active application [Locale] and persists changes to SQLite.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._preferencesRepository, {Locale? initialLocale})
      : super(initialLocale ?? SupportedLocales.en);

  final AppPreferencesRepository _preferencesRepository;

  Future<void> loadSavedLocale() async {
    final prefs = await _preferencesRepository.loadPreferences();
    emit(SupportedLocales.fromCode(prefs.languageCode));
  }

  Future<void> setLocale(Locale locale) async {
    final Locale validated = SupportedLocales.fromCode(locale.languageCode);
    await _preferencesRepository.saveLanguageCode(validated.languageCode);
    emit(validated);
  }
}
