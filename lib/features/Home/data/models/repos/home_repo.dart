import 'package:raff/core/errors/failures.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:dartz/dartz.dart';

abstract class HomeRepo {
  Future<Either<Failure, List<BookModel>>> getFeaturedBooks();
  Future<Either<Failure, List<BookModel>>> getNewestBooks();
  Future<Either<Failure, List<BookModel>>> getSimilarBooks();
}
