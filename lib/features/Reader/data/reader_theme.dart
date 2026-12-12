import 'package:flutter/material.dart';
import 'package:raff/core/theme/app_colors.dart';

/// The reader page is always night, like the rest of Raff: dark-only
/// everywhere, by owner decision. These colours style Raff's own reader
/// text (description, highlights, notes); the Google Books preview embed
/// controls its own rendering and cannot be re-themed from here.
abstract final class ReaderNightTheme {
  static const Color pageColor = AppColors.navy;
  static const Color cardColor = AppColors.navyCard;
  static const Color textColor = AppColors.cream;
  static const Color mutedColor = AppColors.muted;
}

/// Line-spacing presets offered in the reader settings sheet. Stored as
/// the raw double so a future finer control needs no migration.
abstract final class ReaderLineSpacing {
  static const double compact = 1.4;
  static const double normal = 1.7;
  static const double relaxed = 2.0;
  static const List<double> presets = <double>[compact, normal, relaxed];

  static double clamp(double value) =>
      value < 1.2 ? 1.2 : (value > 2.4 ? 2.4 : value);
}
