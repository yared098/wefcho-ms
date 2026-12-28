import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Fallback [MaterialLocalizations] delegate for locales not natively bundled
/// in Flutter's [GlobalMaterialLocalizations] (such as `om`, `so`, and `ti`).
///
/// Delegates material widget strings to [DefaultMaterialLocalizations] while
/// allowing [AppLocalizations] to provide full translated UI text.
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  static const Set<String> _fallbackCodes = <String>{'om', 'so', 'ti'};

  @override
  bool isSupported(Locale locale) =>
      _fallbackCodes.contains(locale.languageCode);

  @override
  Future<MaterialLocalizations> load(Locale locale) async =>
      const DefaultMaterialLocalizations();

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

/// Fallback [CupertinoLocalizations] delegate for `om`, `so`, and `ti`.
class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  static const Set<String> _fallbackCodes = <String>{'om', 'so', 'ti'};

  @override
  bool isSupported(Locale locale) =>
      _fallbackCodes.contains(locale.languageCode);

  @override
  Future<CupertinoLocalizations> load(Locale locale) async =>
      const DefaultCupertinoLocalizations();

  @override
  bool shouldReload(FallbackCupertinoLocalizationsDelegate old) => false;
}
