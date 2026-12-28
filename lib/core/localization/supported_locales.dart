import 'package:flutter/material.dart';

/// Supported locales for Wefcho-MS:
/// English (default), Amharic, Afaan Oromo, Somali, Tigrinya.
class SupportedLocales {
  SupportedLocales._();

  static const Locale en = Locale('en');
  static const Locale am = Locale('am');
  static const Locale om = Locale('om');
  static const Locale so = Locale('so');
  static const Locale ti = Locale('ti');

  static const List<Locale> all = <Locale>[
    en,
    am,
    om,
    so,
    ti,
  ];

  static const Map<String, String> displayNames = <String, String>{
    'en': 'English',
    'am': 'አማርኛ (Amharic)',
    'om': 'Afaan Oromo',
    'so': 'Af-Soomaali (Somali)',
    'ti': 'ትግርኛ (Tigrinya)',
  };

  static Locale fromCode(String? code) {
    return all.firstWhere(
      (locale) => locale.languageCode == code,
      orElse: () => en,
    );
  }
}
