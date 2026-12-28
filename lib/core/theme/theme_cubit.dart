import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/app_preferences_repository.dart';

/// Manages the active [ThemeMode] and persists changes to SQLite.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._preferencesRepository, {ThemeMode? initialThemeMode})
      : super(initialThemeMode ?? ThemeMode.system);

  final AppPreferencesRepository _preferencesRepository;

  Future<void> loadSavedTheme() async {
    final prefs = await _preferencesRepository.loadPreferences();
    emit(_fromString(prefs.themeMode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _preferencesRepository.saveThemeMode(_toString(mode));
    emit(mode);
  }

  static ThemeMode _fromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _toString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
