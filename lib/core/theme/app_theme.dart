import 'package:raff/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Night Shelf (رفّ الليل) theme.
abstract class AppTheme {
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
      chipTheme: const ChipThemeData(
        backgroundColor: AppColors.navyCard,
        selectedColor: AppColors.coral,
        labelStyle: TextStyle(color: AppColors.cream),
        side: BorderSide(color: AppColors.wood),
      ),
    );
  }
}
