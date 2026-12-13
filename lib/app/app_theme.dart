import 'package:flutter/material.dart';

enum AppThemeOption { dark, light, classic }

class AppTheme {
  AppTheme._();

  // Colores del tema oscuro.
  static const Color background = Color(0xFF080D0A);
  static const Color surface = Color(0xFF111B14);
  static const Color surfaceLight = Color(0xFF1A291D);

  static const Color primary = Color(0xFF8CFF75);
  static const Color secondary = Color(0xFFFF9638);

  static const Color textPrimary = Color(0xFFE5F5E5);
  static const Color textSecondary = Color(0xFF91A795);

  static const Color border = Color(0xFF35523A);
  static const Color error = Color(0xFFFF5555);

  // Colores del tema claro.
  static const Color lightBackground = Color(0xFFFFF8EE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFFFEBD5);

  static const Color lightPrimary = Color(0xFFFF8C00);
  static const Color lightSecondary = Color(0xFFE65C00);

  static const Color lightTextPrimary = Color(0xFF29221C);
  static const Color lightTextSecondary = Color(0xFF75685C);

  static const Color lightBorder = Color(0xFFE8C9A8);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        error: error,
        onPrimary: background,
        onSecondary: background,
        onSurface: textPrimary,
        onError: background,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: primary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: border),
        ),
      ),
      dividerColor: border,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        bodyMedium: TextStyle(color: textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        secondary: lightSecondary,
        surface: lightSurface,
        error: Color(0xFFBA1A1A),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: lightTextPrimary,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        foregroundColor: lightSecondary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: lightBorder),
        ),
      ),
      dividerColor: lightBorder,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: lightSecondary,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
        titleLarge: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.bold,
        ),
        bodyMedium: TextStyle(color: lightTextSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lightPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
    );
  }

  static ThemeData themeFor(AppThemeOption option) {
    switch (option) {
      case AppThemeOption.dark:
        return darkTheme;
      case AppThemeOption.light:
        return lightTheme;
      case AppThemeOption.classic:
        // El tema clásico todavía no está implementado.
        return darkTheme;
    }
  }
}
