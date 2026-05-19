import 'package:flutter/material.dart';

class AppTheme {
  // Culori constante (rămân la fel indiferent de temă)
  static const Color primary = Color.fromARGB(255, 219, 154, 97);
  static const Color secondary = Color(0xFFFF9800);

  // Acestea sunt culorile care provocau erori. Le-am pus aici ca să dispară liniile roșii.
  static const Color background = Color(0xFFF8F9FA);
  static const Color textDark = Color(0xFF2D3436);
  static const Color textLight = Color(0xFF636E72);

  // --- TEMA LIGHT ---
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    cardColor: Colors.white,
    primaryColor: primary,
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      titleTextStyle: TextStyle(
        color: textDark,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: textDark),
    ),
  );

  // --- TEMA DARK ---
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardColor: const Color(0xFF1E1E1E),
    primaryColor: primary,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121212),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
  );
}
