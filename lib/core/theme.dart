import 'package:flutter/material.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: Color(AppConstants.primaryColor),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(AppConstants.accentColor),
      primary: Color(AppConstants.primaryColor),
      secondary: Color(AppConstants.accentColor),
      surface: Color(AppConstants.surfaceColor),
      background: Color(AppConstants.backgroundColor),
    ),
    scaffoldBackgroundColor: Color(AppConstants.backgroundColor),
    appBarTheme: AppBarTheme(
      backgroundColor: Color(AppConstants.primaryColor),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(AppConstants.accentColor),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Color(AppConstants.surfaceColor),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Color(AppConstants.textColor),
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Color(AppConstants.textColor),
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: Color(AppConstants.textColor),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: Color(AppConstants.textSecondaryColor),
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Color(AppConstants.surfaceColor),
      selectedItemColor: Color(AppConstants.accentColor),
      unselectedItemColor: Color(AppConstants.textSecondaryColor),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    fontFamily: 'Inter', // Modern font as specified
  );

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    primaryColor: Color(AppConstants.primaryColor),
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(AppConstants.accentColor),
      brightness: Brightness.dark,
      primary: Color(AppConstants.accentColor),
      secondary: Color(AppConstants.primaryColor),
      surface: Color(AppConstants.primaryColor).withOpacity(0.1),
      background: Color(AppConstants.primaryColor),
    ),
    scaffoldBackgroundColor: Color(AppConstants.primaryColor),
    appBarTheme: AppBarTheme(
      backgroundColor: Color(AppConstants.primaryColor),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(AppConstants.accentColor),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Color(AppConstants.primaryColor).withOpacity(0.2),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}