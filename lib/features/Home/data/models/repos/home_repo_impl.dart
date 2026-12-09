import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:raff/core/caching/app_cache_store.dart';
import 'package:raff/core/errors/failures.dart';
import 'package:raff/core/services/api_service.dart';
import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';

/// Google Books implementation. First pages are cached offline; when the
/// network or the daily quota fails, the cached page is served instead
/// (labelled by the UI with «آخر تحديث») rather than an empty shelf.
class HomeRepoImpl implements HomeRepo {
  HomeRepoImpl(this.apiService, {AppCacheStore? cacheStore})
    : _cacheStore = cacheStore;

  final ApiService apiService;
  final AppCacheStore? _cacheStore;

  static const int pageSize = 20;

  @override
  Future<Either<Failure, BookPage>> getFeaturedBooks({
    String? category,
    int startIndex = 0,
    String? language,
  }) => _fetchBooks(
    _subjectEndpoint(
      category,
      orderBy: 'relevance',
      startIndex: startIndex,
      language: language,
    ),
    cacheKey: 'featured_${category ?? defaultCategoryQuery}',
    startIndex: startIndex,
  );

  @override
  Future<Either<Failure, BookPage>> getNewestBooks({
    String? category,
    int startIndex = 0,
    String? language,
  }) => _fetchBooks(
    _subjectEndpoint(
      category,
      orderBy: 'newest',
      startIndex: startIndex,
      language: language,
    ),
    cacheKey: 'newest_${category ?? defaultCategoryQuery}',
    startIndex: startIndex,
  );

  @override
  Future<Either<Failure, BookPage>> getSimilarBooks({
    required String category,
    String? excludeId,
  }) async {
    final result = await _fetchBooks(
      _subjectEndpoint(category, orderBy: 'relevance'),
      cacheKey: 'similar_$category',
    );
    return result.map(
      (page) => page.copyWith(
        books: page.books.where((book) => book.id != excludeId).toList(),
      ),
    );
  }

  @override
  Future<Either<Failure, BookPage>> getAuthorBooks({
    required String author,
    String? excludeId,
  }) async {
    final encoded = Uri.encodeQueryComponent('inauthor:${author.trim()}');
    final result = await _fetchBooks(
      'volumes?q=$encoded&filter=free-ebooks&maxResults=$pageSize'
      '&orderBy=relevance',
      cacheKey: 'author_${author.trim().toLowerCase()}',
    );
    return result.map(
      (page) => page.copyWith(
        books: page.books.where((book) => book.id != excludeId).toList(),
      ),
    );
  }

  @override
  Future<Either<Failure, BookPage>> searchBooks(
    String query, {
    SearchFilters filters = const SearchFilters(),
    int startIndex = 0,
  }) async {
    final encodedQuery = Uri.encodeQueryComponent(
      filters.qualifiedQuery(query),
    );
    final orderBy = filters.sort == SearchSort.newest ? 'newest' : 'relevance';
    final result = await _fetchBooks(
      'volumes?q=$encodedQuery&filter=free-ebooks&maxResults=$pageSize'
      '&orderBy=$orderBy'
      '${filters.language == null ? '' : '&langRestrict=${filters.language}'}'
      '${startIndex > 0 ? '&startIndex=$startIndex' : ''}',
      cacheKey:
          'search_${filters.field.name}_${filters.language ?? 'any'}_'
          '${filters.sort.name}_${query.trim().toLowerCase()}',
      startIndex: startIndex,
    );
    // Year window filters the real returned page (no API parameter exists).
    return result.map(
      (page) =>
          page.copyWith(books: page.books.where(filters.acceptsYear).toList()),
    );
  }

  String _subjectEndpoint(
    String? category, {
    required String orderBy,
    int startIndex = 0,
    String? language,
  }) {
    final subject = (category == null || category.trim().isEmpty)
        ? defaultCategoryQuery
        : category.trim();
    final encodedSubject = Uri.encodeQueryComponent(subject);
    return 'volumes?q=subject:$encodedSubject&filter=free-ebooks'
        '&maxResults=$pageSize&orderBy=$orderBy'
        '${language == null ? '' : '&langRestrict=$language'}'
        '${startIndex > 0 ? '&startIndex=$startIndex' : ''}';
  }

  Future<Either<Failure, BookPage>> _fetchBooks(
    String endPoint, {
    required String cacheKey,
    int startIndex = 0,
  }) async {
    try {
      final Map<String, dynamic> data = await apiService.get(
        endPoint: endPoint,
      );
      final dynamic items = data['items'];
      final List<BookModel> books = <BookModel>[];
      if (items is List) {
        for (final dynamic book in items) {
          try {
            books.add(BookModel.fromJson(book as Map<String, dynamic>));
          } catch (_) {
            // Skip malformed items so valid books still load.
          }
        }
      }
      final totalItems = data['totalItems'] as int? ?? books.length;
      final page = BookPage(
        books: books,
        totalItems: totalItems,
        startIndex: startIndex,
      );
      if (startIndex == 0) {
        await _cacheStore?.savePage(cacheKey, page);
      }
      return right(page);
    } catch (e) {
      // Offline/quota fallback: serve the last real first page, labelled.
      if (startIndex == 0) {
        final cached = _cacheStore?.readPage(cacheKey);
        if (cached != null) {
          return right(cached);
        }
      }
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }
}
