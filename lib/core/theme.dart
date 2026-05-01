import 'package:flutter/material.dart';

/// Centralized app theme and color constants for ArduControl.
class AppTheme {
  AppTheme._();

  /// Builds a ThemeData using the provided accent color and brightness.
  static ThemeData buildTheme(Color accentColor, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    final Color bgColor = isDark
        ? const Color(0xFF0D0D0D)
        : const Color(0xFFF5F5F5);
    final Color surfaceColor = isDark
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFFFFFFF);
    final Color textPrimaryColor = isDark
        ? const Color(0xFFEDEDED)
        : const Color(0xFF1A1A1A);
    final Color textSecondaryColor = isDark
        ? const Color(0xFFB0B0B0)
        : const Color(0xFF666666);
    final Color textOnAccentColor = isDark
        ? const Color(0xFF001014)
        : const Color(0xFFFFFFFF);

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bgColor,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accentColor,
        secondary: accentColor,
        surface: surfaceColor,
        onSurface: textPrimaryColor,
        onPrimary: textOnAccentColor,
        tertiary: accentColor,
        error: brightness == Brightness.dark
            ? const Color(0xFFE53935)
            : const Color(0xFFD32F2F),
        onError: Colors.white,
        onSecondary: textOnAccentColor,
        onTertiary: textOnAccentColor,
        scrim: Colors.black,
        outline: textSecondaryColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: textPrimaryColor,
        elevation: 0,
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: textPrimaryColor),
        bodyMedium: TextStyle(color: textPrimaryColor),
        titleLarge: TextStyle(color: textPrimaryColor),
        labelSmall: TextStyle(color: textSecondaryColor),
      ),
      useMaterial3: true,
    );
  }
}

/// Shared color palette for the whole app.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color primaryAccent = Color(0xFFFF6D00);
  static const Color textPrimary = Color(0xFFEDEDED);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textOnAccent = Color(0xFF2B1200);

  /// Use for terminal/debug output widgets.
  static const TextStyle terminalTextStyle = TextStyle(
    fontFamily: 'monospace',
    color: textPrimary,
    fontSize: 13,
    height: 1.3,
  );
}
