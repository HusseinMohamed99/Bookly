import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/font_manager.dart';
import 'package:flutter/material.dart';

/// Text styles. Alexandria/Amiri font files are deferred (binary assets are
/// added by the owner), so the platform default family is used with strong
/// weights; only [fontFamily] needs to change once the fonts land.
class StyleManager {
  static TextStyle textStyle14({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s14,
        fontWeight: fontWeight ?? FontWeightManager.regular,
        color: color ?? ColorManager.cream,
      );

  static TextStyle textStyle16({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s16,
        fontWeight: fontWeight ?? FontWeightManager.medium,
        color: color ?? ColorManager.cream,
      );

  static TextStyle textStyle18({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s18,
        fontWeight: fontWeight ?? FontWeightManager.semiBold,
        color: color ?? ColorManager.cream,
      );

  static TextStyle textStyle20({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s20,
        fontWeight: fontWeight ?? FontWeightManager.bold,
        color: color ?? ColorManager.cream,
      );

  static TextStyle textStyle30({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontSize: FontSize.s30,
        fontWeight: fontWeight ?? FontWeightManager.extraBold,
        color: color ?? ColorManager.cream,
      );
}
