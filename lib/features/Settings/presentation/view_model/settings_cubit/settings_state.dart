import 'package:equatable/equatable.dart';
import 'package:raff/features/Reader/data/reader_theme.dart';

/// Owner preferences. Defaults preserve the shipped experience: Night
/// Shelf dark, 18pt reader text, any results language, reminder off.
class SettingsState extends Equatable {
  const SettingsState({
    this.readerFontSize = 18,
    this.readerLineSpacing = ReaderLineSpacing.normal,
    this.resultsLanguage,
    this.reminderEnabled = false,
    this.reminderHour = 20,
    this.reminderMinute = 0,
  });

  final double readerFontSize;

  /// Reader text line height multiplier (see [ReaderLineSpacing]).
  final double readerLineSpacing;

  /// `ar`/`en` langRestrict for shelves+search, null = any.
  final String? resultsLanguage;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  SettingsState copyWith({
    double? readerFontSize,
    double? readerLineSpacing,
    String? resultsLanguage,
    bool clearResultsLanguage = false,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) => SettingsState(
    readerFontSize: readerFontSize ?? this.readerFontSize,
    readerLineSpacing: readerLineSpacing ?? this.readerLineSpacing,
    resultsLanguage: clearResultsLanguage
        ? null
        : (resultsLanguage ?? this.resultsLanguage),
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
  );

  @override
  List<Object?> get props => <Object?>[
    readerFontSize,
    readerLineSpacing,
    resultsLanguage,
    reminderEnabled,
    reminderHour,
    reminderMinute,
  ];
}
