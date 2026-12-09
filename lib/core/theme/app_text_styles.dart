import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/font_manager.dart';
import 'package:flutter/material.dart';

/// Text styles. Alexandria/Amiri font files are deferred (binary assets are
/// added by the owner), so the platform default family is used with strong
/// weights; only [fontFamily] needs to change once the fonts land.
class AppTextStyles {
  /// Set by the app shell from the active brightness so default text stays
  /// readable on both the navy room and the cream wall. Card-internal text
  /// passes an explicit cream where it sits on navy furniture.
  static bool lightMode = false;

  static Color get _defaultColor =>
      lightMode ? AppColors.navy : AppColors.cream;

  static TextStyle textStyle14({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s14,
        fontWeight: fontWeight ?? FontWeightManager.regular,
        color: color ?? _defaultColor,
      );

  static TextStyle textStyle16({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s16,
        fontWeight: fontWeight ?? FontWeightManager.medium,
        color: color ?? _defaultColor,
      );

  static TextStyle textStyle18({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s18,
        fontWeight: fontWeight ?? FontWeightManager.semiBold,
        color: color ?? _defaultColor,
      );

  static TextStyle textStyle20({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s20,
        fontWeight: fontWeight ?? FontWeightManager.bold,
        color: color ?? _defaultColor,
      );

  static TextStyle textStyle30({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s30,
        fontWeight: fontWeight ?? FontWeightManager.extraBold,
        color: color ?? _defaultColor,
      );
}
