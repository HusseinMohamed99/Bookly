import 'package:raff/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Night Shelf (رفّ الليل) theme — dark only, by owner decision.
/// The reader page keeps its own night/sepia/light reading themes.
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
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.navy
              : AppColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.coral
              : AppColors.navyCard,
        ),
        trackOutlineColor: const WidgetStatePropertyAll<Color>(AppColors.wood),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.navyLight,
        titleTextStyle: TextStyle(
          color: AppColors.cream,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: TextStyle(color: AppColors.muted, fontSize: 15),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navyCard,
        labelStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.wood),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.wood),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.amber),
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
