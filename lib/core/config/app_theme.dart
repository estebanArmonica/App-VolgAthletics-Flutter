import 'package:flutter/material.dart';

class AppTheme {
  // Paleta del mockup (versión morado principal + naranjo acento)
  static const Color primaryPurple = Color(0xFF5B21B6);
  static const Color buttonPurple = Color(0xFF6D28D9);
  static const Color deepPurple = Color(0xFF4C1D95);
  static const Color orangeDark = Color(0xFFC2410C);
  static const Color accentOrange = Color(0xFFFF6A13);
  static const Color orangeDeep = Color(0xFFEA580C);
  static const Color bgLight = Color(0xFFF6F4FB);
  static const Color orangeTint = Color(0xFFFFF1E6);
  static const Color textDark = Color(0xFF1E1B4B);
  static const Color textGrey = Color(0xFF4B5563);
  static const Color border = Color(0xFFD1D5DB);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bgLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPurple,
        primary: buttonPurple,
        secondary: accentOrange,
        surface: bgLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textDark),
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonPurple,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}