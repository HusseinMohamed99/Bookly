import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/features/Reader/data/reader_theme.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferences cubit: synchronous initial state from pre-initialised
/// storage (no theme flash), optimistic updates persisted immediately.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._preferences) : super(_load(_preferences));

  static const String themeKey = 'raff_theme_mode';
  static const String readerFontKey = 'raff_reader_font_size';
  static const String readerLineSpacingKey = 'raff_reader_line_spacing';
  static const String readerThemeKey = 'raff_reader_theme';
  static const String resultsLanguageKey = 'raff_results_language';
  static const String reminderEnabledKey = 'raff_reminder_enabled';
  static const String reminderHourKey = 'raff_reminder_hour';
  static const String reminderMinuteKey = 'raff_reminder_minute';

  final SharedPreferences _preferences;

  static SettingsState _load(SharedPreferences preferences) {
    final theme = preferences.getString(themeKey);
    return SettingsState(
      themeMode: theme == 'light'
          ? ThemeMode.light
          : theme == 'system'
          ? ThemeMode.system
          : ThemeMode.dark,
      readerFontSize: preferences.getDouble(readerFontKey) ?? 18,
      readerLineSpacing: ReaderLineSpacing.clamp(
        preferences.getDouble(readerLineSpacingKey) ?? ReaderLineSpacing.normal,
      ),
      readerTheme: ReaderTheme.fromName(preferences.getString(readerThemeKey)),
      resultsLanguage: preferences.getString(resultsLanguageKey),
      reminderEnabled: preferences.getBool(reminderEnabledKey) ?? false,
      reminderHour: preferences.getInt(reminderHourKey) ?? 20,
      reminderMinute: preferences.getInt(reminderMinuteKey) ?? 0,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _preferences.setString(themeKey, mode.name);
  }

  Future<void> setReaderFontSize(double size) async {
    final value = size < 14 ? 14.0 : (size > 28 ? 28.0 : size);
    emit(state.copyWith(readerFontSize: value));
    await _preferences.setDouble(readerFontKey, value);
  }

  Future<void> setReaderLineSpacing(double spacing) async {
    final value = ReaderLineSpacing.clamp(spacing);
    emit(state.copyWith(readerLineSpacing: value));
    await _preferences.setDouble(readerLineSpacingKey, value);
  }

  Future<void> setReaderTheme(ReaderTheme theme) async {
    emit(state.copyWith(readerTheme: theme));
    await _preferences.setString(readerThemeKey, theme.name);
  }

  Future<void> setResultsLanguage(String? language) async {
    emit(
      language == null
          ? state.copyWith(clearResultsLanguage: true)
          : state.copyWith(resultsLanguage: language),
    );
    if (language == null) {
      await _preferences.remove(resultsLanguageKey);
    } else {
      await _preferences.setString(resultsLanguageKey, language);
    }
  }

  Future<void> setReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    emit(
      state.copyWith(
        reminderEnabled: enabled,
        reminderHour: hour,
        reminderMinute: minute,
      ),
    );
    await _preferences.setBool(reminderEnabledKey, enabled);
    if (hour != null) {
      await _preferences.setInt(reminderHourKey, hour);
    }
    if (minute != null) {
      await _preferences.setInt(reminderMinuteKey, minute);
    }
  }
}
