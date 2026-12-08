import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_home_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SearchCubit', () {
    late FakeHomeRepo repo;
    late SharedPreferences preferences;
    late SearchCubit cubit;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      preferences = await SharedPreferences.getInstance();
      repo = FakeHomeRepo();
      cubit = SearchCubit(
        repo,
        preferences,
        debounceDuration: const Duration(milliseconds: 10),
      );
    });

    tearDown(() async {
      await cubit.close();
    });

    test('debounces rapid typing into a single search', () async {
      cubit.onQueryChanged('cl');
      cubit.onQueryChanged('cle');
      cubit.onQueryChanged('clean');

      expect(repo.searchQueries, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(repo.searchQueries, <String>['clean']);
      expect(cubit.state, isA<SearchLoaded>());
    });

    test('queries shorter than 2 characters never hit the API', () async {
      cubit.onQueryChanged('c');
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(repo.searchQueries, isEmpty);
      expect(cubit.state, isA<SearchInitial>());
    });

    test('recent searches persist, cap at 8, and clear', () async {
      for (int i = 0; i < 10; i++) {
        await cubit.search('query $i');
      }

      final recent = preferences.getStringList(SearchCubit.recentSearchesKey);
      expect(recent, isNotNull);
      expect(recent!.length, SearchCubit.maxRecentSearches);
      expect(recent.first, 'query 9');

      await cubit.clearRecentSearches();
      expect(
        preferences.getStringList(SearchCubit.recentSearchesKey),
        isNull,
      );
      final state = cubit.state;
      expect(state, isA<SearchInitial>());
      expect((state as SearchInitial).recentSearches, isEmpty);
    });
  });
}
