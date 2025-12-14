import 'package:flutter/material.dart';

class ThemeController {
  ThemeController._();
  static final ThemeController I = ThemeController._();

  // Current theme mode (default: light — change to system if you prefer)
  final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.light);

  bool get isDark => mode.value == ThemeMode.dark;

  void setDark(bool dark) {
    mode.value = dark ? ThemeMode.dark : ThemeMode.light;
  }

  void setSystem() {
    mode.value = ThemeMode.system;
  }
}
