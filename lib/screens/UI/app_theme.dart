import 'package:flutter/material.dart';

ThemeData buildVetTheme() {
  const p800 = Color(0xFF0F2A3A);
  const p700 = Color(0xFF14364A);
  const p600 = Color(0xFF1B465F);
  const p500 = Color(0xFF235A79);
  const p050 = Color(0xFFEEF6FA);

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: p050,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p500,
      primary: p600,
      secondary: p700,
      surface: Colors.white,
      background: p050,
      onPrimary: Colors.white,
      onSurface: const Color(0xFF0F172A),
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: p800,
      foregroundColor: Colors.white,
      elevation: 2,
      centerTitle: true,
    ),

    // ✅ AQUÍ EL CAMBIO
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.blueGrey.shade100),
      ),
      margin: const EdgeInsets.all(0),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blueGrey.shade200),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p600,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
  );
}
