import 'package:flutter/material.dart';

/// Font families are deferred: Alexandria (UI) and Amiri (headings) are
/// binary assets the owner adds later. Until then the platform default
/// family renders both Arabic and English.
class FontConstant {
  static const String? fontFamily = null;
}

class FontWeightManager {
  static const FontWeight thin = FontWeight.w100;
  static const FontWeight extraLight = FontWeight.w200;
  static const FontWeight light = FontWeight.w300;
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}

class FontSize {
  static const double s14 = 14.0;
  static const double s16 = 16.0;
  static const double s18 = 18.0;
  static const double s20 = 20.0;
  static const double s30 = 30.0;
}
