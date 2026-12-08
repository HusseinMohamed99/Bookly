import 'package:raff/core/localization/app_strings.dart';
import 'package:flutter/material.dart';

/// Convenience shortcuts on [BuildContext] for the values widgets reach
/// for most: localized strings and the active theme.
extension ContextExtensions on BuildContext {
  /// Bilingual UI strings for the current locale.
  AppStrings get strings => AppStrings.of(this);

  /// True when the current locale is Arabic (the default).
  bool get isArabic => strings.isArabic;

  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;
}
