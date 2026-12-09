import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Discovery/presentation/view_model/discovery_cubit/discovery_cubit.dart';
import 'package:raff/features/Discovery/presentation/view_model/discovery_cubit/discovery_state.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_home_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings persist theme, font, language, reminder', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    await cubit.setThemeMode(ThemeMode.light);
    await cubit.setReaderFontSize(99);
    await cubit.setResultsLanguage('ar');
    await cubit.setReminder(enabled: true, hour: 21, minute: 30);

    final restored = SettingsCubit(prefs);
    addTearDown(cubit.close);
    addTearDown(restored.close);
    expect(restored.state.themeMode, ThemeMode.light);
    expect(restored.state.readerFontSize, 28);
    expect(restored.state.resultsLanguage, 'ar');
    expect(restored.state.reminderEnabled, isTrue);
    expect(restored.state.reminderHour, 21);
  });

  test('discovery suggests from top shelf category, excludes saved', () async {
    final repo = FakeHomeRepo();
    final cubit = DiscoveryCubit(repo);
    addTearDown(cubit.close);
    await cubit.loadSuggestions(const <FavoriteBook>[
      FavoriteBook(id: '1', title: 'Saved', category: 'Computers'),
      FavoriteBook(id: '9', title: 'Other', category: 'Fiction'),
    ]);
    expect(repo.similarCategories, <String>['Computers']);
    final state = cubit.state;
    expect(state, isA<DiscoveryLoaded>());
    expect((state as DiscoveryLoaded).books.map((book) => book.id), <String>[
      '2',
    ]);
  });

  test('discovery with empty shelf makes no request', () async {
    final repo = FakeHomeRepo();
    final cubit = DiscoveryCubit(repo);
    addTearDown(cubit.close);
    await cubit.loadSuggestions(const <FavoriteBook>[]);
    expect(repo.similarCategories, isEmpty);
  });
}
