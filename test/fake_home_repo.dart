import 'package:dartz/dartz.dart';
import 'package:raff/core/errors/failures.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_model/volume_info.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';

BookModel fakeBook(String id, {String? title}) => BookModel(
  id: id,
  volumeInfo: VolumeInfo(
    title: title ?? 'Book $id',
    authors: <String>['Author $id'],
    categories: const <String>['Computers'],
    imageLinks: null,
  ),
);

/// Hand-written fake: records calls, returns canned pages. [totalItems]
/// defaults to the canned count (no next page); raise it to test load-more.
class FakeHomeRepo implements HomeRepo {
  FakeHomeRepo({List<BookModel>? books, int? totalItems})
    : books = books ?? <BookModel>[fakeBook('1'), fakeBook('2')],
      totalItems = totalItems ?? (books?.length ?? 2);

  final List<BookModel> books;
  final int totalItems;
  final List<String?> featuredCategories = <String?>[];
  final List<String?> newestCategories = <String?>[];
  final List<String> similarCategories = <String>[];
  final List<String> authorQueries = <String>[];
  final List<String> searchQueries = <String>[];
  final List<int> startIndexes = <int>[];

  BookPage _page(int startIndex, [List<BookModel>? subset]) => BookPage(
    books: subset ?? books,
    totalItems: totalItems,
    startIndex: startIndex,
  );

  @override
  Future<Either<Failure, BookPage>> getFeaturedBooks({
    String? category,
    int startIndex = 0,
    String? language,
  }) async {
    featuredCategories.add(category);
    startIndexes.add(startIndex);
    return right(_page(startIndex));
  }

  @override
  Future<Either<Failure, BookPage>> getNewestBooks({
    String? category,
    int startIndex = 0,
    String? language,
  }) async {
    newestCategories.add(category);
    startIndexes.add(startIndex);
    return right(_page(startIndex));
  }

  @override
  Future<Either<Failure, BookPage>> getSimilarBooks({
    required String category,
    String? excludeId,
  }) async {
    similarCategories.add(category);
    return right(
      _page(0, books.where((book) => book.id != excludeId).toList()),
    );
  }

  @override
  Future<Either<Failure, BookPage>> getAuthorBooks({
    required String author,
    String? excludeId,
  }) async {
    authorQueries.add(author);
    return right(
      _page(0, books.where((book) => book.id != excludeId).toList()),
    );
  }

  @override
  Future<Either<Failure, BookPage>> searchBooks(
    String query, {
    SearchFilters filters = const SearchFilters(),
    int startIndex = 0,
  }) async {
    searchQueries.add(query);
    startIndexes.add(startIndex);
    return right(_page(startIndex));
  }

  final List<String> isbnQueries = <String>[];

  @override
  Future<Either<Failure, BookPage>> getBookByIsbn(String isbn) async {
    isbnQueries.add(isbn);
    return right(_page(0, books.take(1).toList()));
  }
}
