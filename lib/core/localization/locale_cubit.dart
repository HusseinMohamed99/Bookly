import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App locale, Arabic by default, persisted across launches.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._preferences) : super(_initialLocale(_preferences));

  static const String _localeKey = 'raff_locale';

  final SharedPreferences _preferences;

  static Locale _initialLocale(SharedPreferences preferences) {
    final saved = preferences.getString(_localeKey);
    return saved == 'en' ? const Locale('en') : const Locale('ar');
  }

  bool get isArabic => state.languageCode != 'en';

  Future<void> toggle() =>
      setLocale(isArabic ? const Locale('en') : const Locale('ar'));

  Future<void> setLocale(Locale locale) async {
    if (locale == state) {
      return;
    }
    emit(locale);
    await _preferences.setString(_localeKey, locale.languageCode);
  }
}
