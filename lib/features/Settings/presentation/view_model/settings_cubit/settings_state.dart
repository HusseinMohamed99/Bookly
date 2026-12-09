import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Owner preferences. Defaults preserve the shipped experience: Night
/// Shelf dark, 18pt reader text, any results language, reminder off.
class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.dark,
    this.readerFontSize = 18,
    this.resultsLanguage,
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
  });

  final ThemeMode themeMode;
  final double readerFontSize;

  /// `ar`/`en` langRestrict for shelves+search, null = any.
  final String? resultsLanguage;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  SettingsState copyWith({
    ThemeMode? themeMode,
    double? readerFontSize,
    String? resultsLanguage,
    bool clearResultsLanguage = false,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) => SettingsState(
    themeMode: themeMode ?? this.themeMode,
    readerFontSize: readerFontSize ?? this.readerFontSize,
    resultsLanguage: clearResultsLanguage
        ? null
        : (resultsLanguage ?? this.resultsLanguage),
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
  );

  @override
  List<Object?> get props => <Object?>[
    themeMode,
    readerFontSize,
    resultsLanguage,
    reminderEnabled,
    reminderHour,
    reminderMinute,
  ];
}
