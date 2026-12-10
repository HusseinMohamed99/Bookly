import 'package:dartz/dartz.dart';
import 'package:raff/core/errors/failures.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';

/// Book source contract. Every method returns one [BookPage]; failures are
/// values (Either), never throws, so cubits render honest states. Pagination
/// is explicit via [startIndex] — callers load more only on user action,
/// never prefetch, to protect the shared daily quota.
abstract class HomeRepo {
  /// Free ebooks for a `subject:` [category] (default shelf when null),
  /// ordered by relevance.
  Future<Either<Failure, BookPage>> getFeaturedBooks({
    String? category,
    int startIndex = 0,
    String? language,
  });

  /// Free ebooks for a `subject:` [category] (default shelf when null),
  /// ordered newest first.
  Future<Either<Failure, BookPage>> getNewestBooks({
    String? category,
    int startIndex = 0,
    String? language,
  });

  /// Free ebooks on the same shelf: queried by the book's real [category],
  /// excluding the book itself ([excludeId]) from the results.
  Future<Either<Failure, BookPage>> getSimilarBooks({
    required String category,
    String? excludeId,
  });

  /// Books by one [author] (`inauthor:`), for the author-tap discovery.
  Future<Either<Failure, BookPage>> getAuthorBooks({
    required String author,
    String? excludeId,
  });

  /// Search across free ebooks with advanced [filters].
  Future<Either<Failure, BookPage>> searchBooks(
    String query, {
    SearchFilters filters = const SearchFilters(),
    int startIndex = 0,
  });

  /// Exact lookup by ISBN (`isbn:` query, no free-ebooks filter so a
  /// scanned physical book is found even when it has no free copy).
  /// Returns a page with at most one book.
  Future<Either<Failure, BookPage>> getBookByIsbn(String isbn);
}
