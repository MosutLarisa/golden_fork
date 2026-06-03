import 'package:flutter/material.dart';

class AppTheme {
  // Culori constante (rămân la fel indiferent de temă)
  static const Color primary = Color.fromARGB(255, 219, 154, 97);
  static const Color secondary = Color(0xFFFF9800);

  // AICI AM MODIFICAT: Un portocaliu deschis, cald și prietenos pentru fundal
  static const Color background = Color(0xFFFFF3E0);

  static const Color textDark = Color(0xFF2D3436);
  static const Color textLight = Color(0xFF636E72);

  // --- TEMA LIGHT ---
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    cardColor: Colors
        .white, // Cardurile albe pe fundal portocaliu deschis vor arăta excelent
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
  // Am păstrat tema de noapte neschimbată, deoarece un portocaliu deschis
  // te-ar orbi noaptea. A rămas exact pe nuanțele tale de gri închis.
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
