import 'package:flutter/material.dart';

class AppColors {
  static const Color creamBg = Color(0xFFFBF8EE);
  static const Color creamCircle = Color(0xFFF3EFE0);
  static const Color primaryNavy = Color(0xFF051B5E);
  static const Color navyDark = Color(0xFF031240);
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldBright = Color(0xFFFCE38A);
  static const Color diceYellow = Color(0xFFFFCA28);
  static const Color diceBorder = Color(0xFFD99B00);
  static const Color finishRed = Color(0xFFB71C1C);

  static const Color cardWhite = Colors.white;
  static const Color textPrimary = Color(0xFF051B5E);
  static const Color textBody = Color(0xFF5A6072);
  static const Color textMuted = Color(0xFF8C92A4);
  static const Color borderLight = Color(0xFFE6E8EF);

  static const Color bonusBg = Color(0xFFD7F3E3);
  static const Color bonusText = Color(0xFF1B7F4C);
  static const Color malusBg = Color(0xFFFBE2E5);
  static const Color malusText = Color(0xFFC62828);
  static const Color eventBg = Color(0xFFEDE7F6);
  static const Color eventText = Color(0xFF5E35B1);
  static const Color shortcutBg = Color(0xFFE0F2FE);
  static const Color shortcutText = Color(0xFF0277BD);

  static const List<Color> playerPalette = [
    Color(0xFF051B5E), // Navy
    Color(0xFFE91E63), // Pink/Crimson
    Color(0xFF1B8A5A), // Emerald
    Color(0xFFE68A00), // Amber
    Color(0xFF6A1B9A), // Purple
    Color(0xFF00838F), // Teal
  ];
}

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.creamBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryNavy,
        surface: AppColors.creamBg,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.primaryNavy,
        titleTextStyle: TextStyle(
          color: AppColors.primaryNavy,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
