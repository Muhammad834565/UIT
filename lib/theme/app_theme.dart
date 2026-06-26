import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ---- Brand colours ----
  static const Color primaryColor  = Color(0xFFFF6B6B);
  static const Color accentColor   = Color(0xFFFF8E53);

  // ---- Dark palette ----
  static const Color darkBg   = Color(0xFF0F1117);
  static const Color darkCard = Color(0xFF1A1A2E);
  static const Color darkDeep = Color(0xFF16213E);

  // ---- Light palette ----
  static const Color lightBg   = Color(0xFFF4F6FB);
  static const Color lightCard = Colors.white;

  // ---- Gradient ----
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, accentColor],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient onboardGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ----------------------------------------------------------------
  // DARK THEME
  // ----------------------------------------------------------------
  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: darkBg,
        primaryColor: primaryColor,
        cardColor: darkCard,
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          secondary: accentColor,
          surface: darkCard,
        ),
        textTheme:
            GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? primaryColor
                  : Colors.grey),
          trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? primaryColor.withValues(alpha: 0.4)
                  : Colors.grey.withValues(alpha: 0.3)),
        ),
      );

  // ----------------------------------------------------------------
  // LIGHT THEME
  // ----------------------------------------------------------------
  static ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: lightBg,
        primaryColor: primaryColor,
        cardColor: lightCard,
        colorScheme: const ColorScheme.light(
          primary: primaryColor,
          secondary: accentColor,
          surface: lightCard,
        ),
        textTheme:
            GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? primaryColor
                  : Colors.grey.shade400),
          trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? primaryColor.withValues(alpha: 0.35)
                  : Colors.grey.withValues(alpha: 0.25)),
        ),
      );
}
