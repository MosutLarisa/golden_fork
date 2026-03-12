import 'package:flutter/material.dart';

class ThemeManager with ChangeNotifier {
  // Implicit începem cu Light Mode
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // Această linie anunță toată aplicația să se redeseneze
  }
}

// O instanță globală simplă pentru acest exercițiu
final themeManager = ThemeManager();
