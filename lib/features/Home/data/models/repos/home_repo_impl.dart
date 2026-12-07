import 'package:bookly/core/errors/failures.dart';
import 'package:bookly/core/utils/api_service.dart';
import 'package:bookly/features/Home/data/models/book_model/book_model.dart';
import 'package:bookly/features/Home/data/models/repos/home_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class HomeRepoImpl implements HomeRepo {
  final ApiService apiService;
  HomeRepoImpl(this.apiService);
  @override
  Future<Either<Failure, List<BookModel>>> getNewestBooks() => _fetchBooks(
    'volumes?Filtering=free-ebooks&Sorting=newest&q=subject:programming',
  );

  @override
  Future<Either<Failure, List<BookModel>>> getFeaturedBooks() =>
      _fetchBooks('volumes?Filtering=free-ebooks&q=programming');

  @override
  Future<Either<Failure, List<BookModel>>> getSimilarBooks() => _fetchBooks(
    'volumes?Filtering=free-ebooks&sorting=similar&q=programming',
  );

  Future<Either<Failure, List<BookModel>>> _fetchBooks(String endPoint) async {
    try {
      final Map<String, dynamic> data = await apiService.get(
        endPoint: endPoint,
      );
      final dynamic items = data['items'];
      final List<BookModel> books = [];
      if (items is List) {
        for (final dynamic book in items) {
          try {
            books.add(BookModel.fromJson(book as Map<String, dynamic>));
          } catch (_) {
            // Skip malformed items so valid books still load.
          }
        }
      }
      return right(books);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }
}
