import 'package:flutter/material.dart';

/// Light and Dark Material 3 desktop themes for Wefcho-MS.
///
/// Uses Unicode/Ethiopic-capable fallback font families for Linux desktop
/// so Amharic and Tigrinya scripts render cleanly alongside Latin scripts.
class AppTheme {
  AppTheme._();

  static const Color _seedColor = Color(0xFF1B5E20); // Deep Forest Green
  static const List<String> _fontFamilyFallback = <String>[
    'Noto Sans Ethiopic',
    'Abyssinica SIL',
    'Noto Sans',
    'DejaVu Sans',
  ];

  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    );
    return _baseTheme(scheme).copyWith(
      scaffoldBackgroundColor: const Color(0xFFF6F8F7),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );
    return _baseTheme(scheme).copyWith(
      scaffoldBackgroundColor: const Color(0xFF101412),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF181E1B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
        ),
      ),
    );
  }

  static ThemeData _baseTheme(ColorScheme scheme) {
    final TextTheme textTheme = ThemeData(
      brightness: scheme.brightness,
      useMaterial3: true,
    ).textTheme.apply(fontFamilyFallback: _fontFamilyFallback);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        isDense: true,
      ),
      dividerTheme: DividerThemeData(
        thickness: 1,
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
    );
  }
}
