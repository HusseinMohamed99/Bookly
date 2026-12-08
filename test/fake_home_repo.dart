import 'package:raff/core/errors/failures.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_model/volume_info.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:dartz/dartz.dart';

BookModel fakeBook(String id, {String? title}) => BookModel(
  id: id,
  volumeInfo: VolumeInfo(
    title: title ?? 'Book $id',
    authors: <String>['Author $id'],
    categories: const <String>['Computers'],
    imageLinks: null,
  ),
);

/// Hand-written fake: records calls, returns canned books.
class FakeHomeRepo implements HomeRepo {
  FakeHomeRepo({List<BookModel>? books})
    : books = books ?? <BookModel>[fakeBook('1'), fakeBook('2')];

  final List<BookModel> books;
  final List<String?> featuredCategories = <String?>[];
  final List<String?> newestCategories = <String?>[];
  final List<String> similarCategories = <String>[];
  final List<String> searchQueries = <String>[];

  @override
  Future<Either<Failure, List<BookModel>>> getFeaturedBooks({
    String? category,
  }) async {
    featuredCategories.add(category);
    return right(books);
  }

  @override
  Future<Either<Failure, List<BookModel>>> getNewestBooks({
    String? category,
  }) async {
    newestCategories.add(category);
    return right(books);
  }

  @override
  Future<Either<Failure, List<BookModel>>> getSimilarBooks({
    required String category,
    String? excludeId,
  }) async {
    similarCategories.add(category);
    return right(books.where((book) => book.id != excludeId).toList());
  }

  @override
  Future<Either<Failure, List<BookModel>>> searchBooks(String query) async {
    searchQueries.add(query);
    return right(books);
  }
}
