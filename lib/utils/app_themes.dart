import 'package:flutter/material.dart';

// Define your custom colors
class AppColors {
  // Dark Theme Colors
  static const Color primaryDarkBackground = Color(0xFF1A1A2E); // Main dark background
  static const Color cardDarkBackground = Color(0xFF363658);    // Slightly lighter dark card background for contrast
  static const Color textDarkPrimary = Colors.white; // Primary text for dark mode
  static const Color textDarkSecondary = Colors.white70; // Secondary text for dark mode
  static const Color textDarkHint = Colors.grey; // Hint text for dark mode

  // Light Theme Colors
  static const Color primaryLightBackground = Colors.white; // Main light background
  static const Color cardLightBackground = Colors.white; // Pure white for cards in light mode
  static const Color appBarLightBackground = Color(0xFF607D8B); // Blue Grey for light AppBar
  static const Color textLightPrimary = Colors.black; // Pure black text for light mode (FIXED for visibility)
  static const Color textLightSecondary = Colors.black54; // Secondary dark text for light mode
  static const Color textLightHint = Colors.grey; // Hint text for light mode

  // Common/Accent Colors
  static const Color accentPurple = Color(0xFF8A2BE2); // Purple accent (FAB, primary buttons)
  static const Color deepPurple = Colors.deepPurple; // General primary color
  static const Color redAccent = Colors.redAccent; // For delete icons
  static const Color textWhite = Colors.white; // Pure white for specific elements (e.g., on colored buttons)
}

// Define your application themes
class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.blueGrey, // Primary color for light theme
    primaryColor: AppColors.deepPurple, // Explicit primary color for ColorScheme
    colorScheme: const ColorScheme.light(
      primary: AppColors.deepPurple,
      secondary: AppColors.accentPurple,
      background: AppColors.primaryLightBackground,
      surface: AppColors.cardLightBackground,
      onPrimary: AppColors.textWhite,
      onSecondary: AppColors.textWhite,
      onBackground: AppColors.textLightPrimary,
      onSurface: AppColors.textLightPrimary,
    ),
    fontFamily: 'Roboto',
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: AppColors.primaryLightBackground, // Light background for Scaffold
    hintColor: AppColors.textLightHint, // Default hint color for text fields

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.appBarLightBackground, // Light AppBar background (FIXED)
      foregroundColor: AppColors.textWhite, // Text and icon color on AppBar
      iconTheme: IconThemeData(color: AppColors.textWhite),
      elevation: 4.0,
    ),
    cardColor: AppColors.cardLightBackground, // Light card background (FIXED)
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.deepPurple,
      foregroundColor: AppColors.textWhite,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: AppColors.textLightPrimary), // Welcome Back title
      bodyLarge: TextStyle(color: AppColors.textLightPrimary), // General body text
      bodyMedium: TextStyle(color: AppColors.textLightSecondary), // Subtitles, hints
      titleLarge: TextStyle(color: Color.fromARGB(255, 106, 106, 105)), // AppBar title, 'Today' header (FIXED)
      titleMedium: TextStyle(color: AppColors.textLightPrimary), // For card titles in light mode
      titleSmall: TextStyle(color: AppColors.textLightSecondary), // For card time/date in light mode
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: AppColors.textLightPrimary),
      hintStyle: const TextStyle(color: AppColors.textLightHint),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.textLightHint),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.deepPurple, width: 2),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.textLightHint),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.deepPurple,
        foregroundColor: AppColors.textWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.deepPurple,
        side: const BorderSide(color: AppColors.deepPurple, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.deepPurple,
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.deepPurple, // Primary color for dark theme
    primaryColor: AppColors.deepPurple, // Explicit primary color for ColorScheme
    colorScheme: const ColorScheme.dark(
      primary: AppColors.deepPurple,
      secondary: AppColors.accentPurple,
      background: AppColors.primaryDarkBackground,
      surface: AppColors.cardDarkBackground, // Use the slightly lighter card background (FIXED)
      onPrimary: AppColors.textWhite,
      onSecondary: AppColors.textWhite,
      onBackground: AppColors.textDarkPrimary,
      onSurface: AppColors.textDarkPrimary,
    ),
    fontFamily: 'Roboto',
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: AppColors.primaryDarkBackground, // Dark background for Scaffold
    hintColor: AppColors.textDarkHint, // Default hint color for text fields

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primaryDarkBackground, // Dark AppBar background
      foregroundColor: AppColors.textWhite, // Text and icon color on AppBar
      iconTheme: IconThemeData(color: AppColors.textWhite),
      elevation: 4.0,
    ),
    cardColor: AppColors.cardDarkBackground, // Dark card background (FIXED)
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accentPurple,
      foregroundColor: AppColors.textWhite,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: AppColors.textDarkPrimary),
      bodyLarge: TextStyle(color: AppColors.textDarkPrimary),
      bodyMedium: TextStyle(color: AppColors.textDarkSecondary),
      titleLarge: TextStyle(color: AppColors.textDarkPrimary), // AppBar title, 'Today' header (FIXED)
      titleMedium: TextStyle(color: AppColors.textDarkPrimary), // For card titles in dark mode
      titleSmall: TextStyle(color: AppColors.textDarkSecondary), // For card time/date in dark mode
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: AppColors.textDarkSecondary),
      hintStyle: const TextStyle(color: AppColors.textDarkHint),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.textDarkHint),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.deepPurple, width: 2),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: AppColors.textDarkHint),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.deepPurple,
        foregroundColor: AppColors.textWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.deepPurple,
        side: const BorderSide(color: AppColors.deepPurple, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.deepPurple,
      ),
    ),
  );
}
