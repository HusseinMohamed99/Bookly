import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/caching/app_cache_store.dart';
import 'package:raff/core/services/api_service.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:raff/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_home_repo.dart';

class _Api implements ApiService {
  _Api(this.handler);

  final Future<Map<String, dynamic>> Function(String endPoint) handler;
  final List<String> endpoints = <String>[];

  @override
  Future<Map<String, dynamic>> get({required String endPoint}) {
    endpoints.add(endPoint);
    return handler(endPoint);
  }
}

Map<String, dynamic> _book(String id, String year) => <String, dynamic>{
  'id': id,
  'volumeInfo': <String, dynamic>{
    'title': 'Book $id',
    'authors': <String>['Author'],
    'publishedDate': year,
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SearchFilters', () {
    test('qualifiers map to Google Books syntax', () {
      expect(
        const SearchFilters(field: SearchField.author)
            .qualifiedQuery('نجيب محفوظ'),
        'inauthor:نجيب محفوظ',
      );
      expect(
        const SearchFilters(field: SearchField.isbn)
            .qualifiedQuery('978-0-13-468599-1'),
        'isbn:9780134685991',
      );
      expect(const SearchFilters().qualifiedQuery(' dart '), 'dart');
    });

    test('year window filters by real publishedDate only', () {
      final filters = const SearchFilters(
        yearWindow: SearchYearWindow.from2020,
      );
      expect(filters.acceptsYear(fakeBook('1')), isFalse);
    });
  });

  group('HomeRepoImpl pagination + filters', () {
    test('startIndex/langRestrict/orderBy reach the endpoint', () async {
      final api = _Api(
        (_) async => <String, dynamic>{
          'totalItems': 45,
          'items': <dynamic>[_book('1', '2024-01-01')],
        },
      );
      final repo = HomeRepoImpl(api);

      final result = await repo.searchBooks(
        'dart',
        filters: const SearchFilters(
          field: SearchField.title,
          language: 'ar',
          sort: SearchSort.newest,
        ),
        startIndex: 20,
      );

      expect(
        api.endpoints.single,
        'volumes?q=intitle%3Adart&filter=free-ebooks&maxResults=20'
        '&orderBy=newest&langRestrict=ar&startIndex=20',
      );
      result.fold((f) => fail('$f'), (page) {
        expect(page.totalItems, 45);
        expect(page.hasMore, isTrue);
      });
    });

    test('year window drops out-of-window books from the page', () async {
      final api = _Api(
        (_) async => <String, dynamic>{
          'totalItems': 2,
          'items': <dynamic>[_book('1', '2023'), _book('2', '2001')],
        },
      );
      final result = await HomeRepoImpl(api).searchBooks(
        'x',
        filters: const SearchFilters(yearWindow: SearchYearWindow.from2020),
      );
      result.fold((f) => fail('$f'), (page) {
        expect(page.books.map((b) => b.id), <String>['1']);
      });
    });
  });

  group('AppCacheStore offline fallback', () {
    test('failed refresh serves the cached first page, labelled', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final store = AppCacheStore(prefs);
      var shouldFail = false;
      final api = _Api((_) async {
        if (shouldFail) {
          throw Exception('offline');
        }
        return <String, dynamic>{
          'totalItems': 1,
          'items': <dynamic>[_book('9', '2020')],
        };
      });
      final repo = HomeRepoImpl(api, cacheStore: store);

      final first = await repo.getFeaturedBooks(category: 'fiction');
      expect(first.isRight(), isTrue);

      shouldFail = true;
      final second = await repo.getFeaturedBooks(category: 'fiction');
      second.fold((f) => fail('$f'), (page) {
        expect(page.fromCache, isTrue);
        expect(page.cachedAt, isNotNull);
        expect(page.books.single.id, '9');
        expect(page.hasMore, isFalse);
      });

      await store.clearAll();
      expect(store.readPage('featured_fiction'), isNull);
    });

    test('BookPage.hasMore stops at totalItems', () {
      const page = BookPage(books: [], totalItems: 0);
      expect(page.hasMore, isFalse);
    });
  });
}
