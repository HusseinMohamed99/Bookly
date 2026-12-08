import 'package:raff/core/errors/failures.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:dartz/dartz.dart';

abstract class HomeRepo {
  /// Free ebooks for a `subject:` [category] (default shelf when null),
  /// ordered by relevance.
  Future<Either<Failure, List<BookModel>>> getFeaturedBooks({
    String? category,
  });

  /// Free ebooks for a `subject:` [category] (default shelf when null),
  /// ordered newest first.
  Future<Either<Failure, List<BookModel>>> getNewestBooks({String? category});

  /// Free ebooks on the same shelf: queried by the book's real [category],
  /// excluding the book itself ([excludeId]) from the results.
  Future<Either<Failure, List<BookModel>>> getSimilarBooks({
    required String category,
    String? excludeId,
  });

  /// Free-text search across free ebooks.
  Future<Either<Failure, List<BookModel>>> searchBooks(String query);
}
