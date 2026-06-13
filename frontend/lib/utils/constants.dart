import 'package:flutter/material.dart';

class AppConstants {
  static const String baseUrl = 'http://localhost:5000/api'; // Chrome / iOS simulator
  // For Android emulator use: http://10.0.2.2:5000/api
  // For physical device use: http://YOUR_PC_IP:5000/api
}

class AppColors {
  static const Color primary     = Color(0xFFE91E8C);
  static const Color primaryDark = Color(0xFFC2185B);
  static const Color accent      = Color(0xFFF48FB1);
  static const Color background  = Color(0xFFFFF0F6);
  static const Color surface     = Color(0xFFFFFFFF);
  static const Color textDark    = Color(0xFF2D2D2D);
  static const Color textMid     = Color(0xFF757575);
  static const Color textLight   = Color(0xFFBDBDBD);
  static const Color success     = Color(0xFF4CAF50);
  static const Color error       = Color(0xFFF44336);
  static const Color divider     = Color(0xFFEEEEEE);
}

ThemeData glowCartTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textDark,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}
