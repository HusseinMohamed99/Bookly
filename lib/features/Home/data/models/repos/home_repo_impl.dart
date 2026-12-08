import 'package:raff/core/errors/failures.dart';
import 'package:raff/core/utils/api_service.dart';
import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class HomeRepoImpl implements HomeRepo {
  HomeRepoImpl(this.apiService);

  final ApiService apiService;

  @override
  Future<Either<Failure, List<BookModel>>> getFeaturedBooks({
    String? category,
  }) => _fetchBooks(_subjectEndpoint(category, orderBy: 'relevance'));

  @override
  Future<Either<Failure, List<BookModel>>> getNewestBooks({
    String? category,
  }) => _fetchBooks(_subjectEndpoint(category, orderBy: 'newest'));

  @override
  Future<Either<Failure, List<BookModel>>> getSimilarBooks({
    required String category,
    String? excludeId,
  }) async {
    final result = await _fetchBooks(
      _subjectEndpoint(category, orderBy: 'relevance'),
    );
    return result.map(
      (books) => books.where((book) => book.id != excludeId).toList(),
    );
  }

  @override
  Future<Either<Failure, List<BookModel>>> searchBooks(String query) {
    final encodedQuery = Uri.encodeQueryComponent(query.trim());
    return _fetchBooks(
      'volumes?q=$encodedQuery&filter=free-ebooks&maxResults=20'
      '&orderBy=relevance',
    );
  }

  String _subjectEndpoint(String? category, {required String orderBy}) {
    final subject = (category == null || category.trim().isEmpty)
        ? defaultCategoryQuery
        : category.trim();
    final encodedSubject = Uri.encodeQueryComponent(subject);
    return 'volumes?q=subject:$encodedSubject&filter=free-ebooks'
        '&maxResults=20&orderBy=$orderBy';
  }

  Future<Either<Failure, List<BookModel>>> _fetchBooks(String endPoint) async {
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
      return right(books);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }
}
