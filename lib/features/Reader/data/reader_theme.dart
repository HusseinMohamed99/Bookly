import 'package:flutter/material.dart';
import 'package:raff/core/theme/app_colors.dart';

/// Reader page themes, independent of the app theme: a reader can sit on
/// a sepia page inside the Night Shelf app. The theme styles Raff's own
/// reader text (description, highlights, notes); the Google Books preview
/// embed controls its own rendering and cannot be re-themed from here.
enum ReaderTheme {
  night,
  sepia,
  light;

  static ReaderTheme fromName(String? name) => ReaderTheme.values.firstWhere(
    (theme) => theme.name == name,
    orElse: () => ReaderTheme.night,
  );

  /// Page background behind the reader text.
  Color get pageColor => switch (this) {
    ReaderTheme.night => AppColors.navy,
    ReaderTheme.sepia => const Color(0xffF1E3C6),
    ReaderTheme.light => const Color(0xffFAF7F0),
  };

  /// Card surface on the page.
  Color get cardColor => switch (this) {
    ReaderTheme.night => AppColors.navyCard,
    ReaderTheme.sepia => const Color(0xffE7D3AC),
    ReaderTheme.light => const Color(0xffFFFFFF),
  };

  /// Main reading text colour, readable on [pageColor]/[cardColor].
  Color get textColor => switch (this) {
    ReaderTheme.night => AppColors.cream,
    ReaderTheme.sepia => const Color(0xff4A3517),
    ReaderTheme.light => const Color(0xff241B45),
  };

  /// Secondary text colour on the page.
  Color get mutedColor => switch (this) {
    ReaderTheme.night => AppColors.muted,
    ReaderTheme.sepia => const Color(0xff8A6D3B),
    ReaderTheme.light => const Color(0xff6B6390),
  };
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
