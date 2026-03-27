import 'package:flutter/material.dart';

import 'constant_values.dart';

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: MyColors.primary,
      secondary: MyColors.secondary,
      surface: MyColors.darkSurface,
      error: MyColors.dead,
      onPrimary: MyColors.textPrimary,
      onSecondary: MyColors.textPrimary,
      onSurface: MyColors.textPrimary,
      onError: MyColors.textPrimary,
    ),
    scaffoldBackgroundColor: MyColors.darkBg,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: MyColors.darkBg,
      foregroundColor: MyColors.textPrimary,
      titleTextStyle: TextStyle(
        color: MyColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: MyColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: MyColors.darkCard,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: MyColors.darkSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MyColors.primary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MyColors.darkSurface),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MyColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(color: MyColors.textSecondary),
      hintStyle: const TextStyle(color: MyColors.textMuted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: MyColors.primary,
        foregroundColor: MyColors.textPrimary,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: MyColors.textPrimary),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: MyColors.darkSurface,
      deleteIconColor: MyColors.textSecondary,
      labelStyle: const TextStyle(color: MyColors.textPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(
      color: MyColors.darkSurface,
      thickness: 1,
    ),
  );
}
