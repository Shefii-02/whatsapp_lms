import 'package:flutter/material.dart';

class NexusColors {
  static const red = Color(0xFFD32F2F);
  static const redLight = Color(0xFFFFEBEE);
  static const redDark = Color(0xFFB71C1C);
  static const redHeader = Color(0xFFC62828);
  static const orange = Color(0xFFFF6F00);
  static const yellow = Color(0xFFFFC107);
  static const yellowBg = Color(0xFFFFF8E1);
  static const green = Color(0xFF2E7D32);
  static const greenLight = Color(0xFFE8F5E9);
  static const greenBadge = Color(0xFF43A047);
  static const blue = Color(0xFF1565C0);
  static const blueBright = Color(0xFF1976D2);
  static const bg = Color(0xFFF5F5F5);
  static const white = Colors.white;
  static const TextDark = Color(0xFF1A1A1A);
  static const TextMid = Color(0xFF555555);
  static const TextLight = Color(0xFF888888);
  static const Divider = Color(0xFFE0E0E0);
  static const cardBg = Colors.white;
  static const absentRed = Color(0xFFE53935);
}

class NexusTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: false,
    primaryColor: NexusColors.red,
    scaffoldBackgroundColor: NexusColors.bg,
    colorScheme: const ColorScheme.light(
      primary: NexusColors.red,
      secondary: NexusColors.blue,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: NexusColors.red,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: NexusColors.red,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
  );
}
