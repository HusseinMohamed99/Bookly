import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:equatable/equatable.dart';

abstract class SimilarBooksState extends Equatable {
  const SimilarBooksState();

  @override
  List<Object?> get props => <Object?>[];
}

final class SimilarBooksInitial extends SimilarBooksState {
  const SimilarBooksInitial();
}

class SimilarBooksLoading extends SimilarBooksState {
  const SimilarBooksLoading();
}

class SimilarBooksLoaded extends SimilarBooksState {
  const SimilarBooksLoaded(this.books);

  final List<BookModel> books;

  @override
  List<Object?> get props => <Object?>[books];
}

class SimilarBooksError extends SimilarBooksState {
  const SimilarBooksError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
