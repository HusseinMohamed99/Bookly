import 'package:raff/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Night Shelf (رفّ الليل) theme.
abstract class AppTheme {
  /// Light mode keeps the wooden Night-Shelf furniture (navy cards) on a
  /// cream wall, so identity survives while the room gets daylight.
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.coral,
      onPrimary: AppColors.navy,
      secondary: AppColors.amber,
      onSecondary: AppColors.navy,
      surface: AppColors.cream,
      onSurface: AppColors.navy,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xffF7EEDD),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.navy),
        bodyMedium: TextStyle(color: AppColors.navy),
        bodySmall: TextStyle(color: AppColors.woodDark),
        titleLarge: TextStyle(color: AppColors.navy),
        titleMedium: TextStyle(color: AppColors.navy),
        labelLarge: TextStyle(color: AppColors.navy),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.cream,
        indicatorColor: AppColors.coral,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700),
        ),
        iconTheme: WidgetStatePropertyAll<IconThemeData>(
          IconThemeData(color: AppColors.navy),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.navyCard,
        selectedColor: AppColors.coral,
        labelStyle: const TextStyle(
          color: AppColors.cream,
          fontWeight: FontWeight.w800,
        ),
        side: const BorderSide(color: AppColors.wood),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        showCheckmark: false,
      ),
    );
  }

  static ThemeData get dark {
    // Alexandria/Amiri are deferred binary assets; the platform default
    // family is used until the owner adds the font files.
    const colorScheme = ColorScheme.dark(
      primary: AppColors.coral,
      onPrimary: AppColors.navy,
      secondary: AppColors.amber,
      onSecondary: AppColors.navy,
      surface: AppColors.navyLight,
      onSurface: AppColors.cream,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.navy,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.cream),
        bodyMedium: TextStyle(color: AppColors.cream),
        bodySmall: TextStyle(color: AppColors.muted),
        titleLarge: TextStyle(color: AppColors.cream),
        titleMedium: TextStyle(color: AppColors.cream),
        labelLarge: TextStyle(color: AppColors.cream),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.navyLight,
        indicatorColor: AppColors.coral,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          TextStyle(color: AppColors.cream, fontWeight: FontWeight.w700),
        ),
        iconTheme: WidgetStatePropertyAll<IconThemeData>(
          IconThemeData(color: AppColors.cream),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.navyCard,
        selectedColor: AppColors.coral,
        labelStyle: const TextStyle(
          color: AppColors.cream,
          fontWeight: FontWeight.w800,
        ),
        side: const BorderSide(color: AppColors.wood),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        showCheckmark: false,
      ),
    );
  }
}
