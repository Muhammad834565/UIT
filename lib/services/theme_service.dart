import 'package:flutter/material.dart';

/// Controls the app-wide theme (dark / light).
/// Uses a [ValueNotifier] so [MaterialApp] can rebuild reactively
/// without any external state-management library.
class ThemeService {
  ThemeService._();

  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);

  static void toggleTheme() {
    themeNotifier.value = themeNotifier.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }

  static bool get isDark => themeNotifier.value == ThemeMode.dark;
}
