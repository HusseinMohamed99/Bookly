import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/theme/app_theme.dart';

void main() {
  test('app theme is dark only', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
  });
}
