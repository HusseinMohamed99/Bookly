import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:equatable/equatable.dart';

abstract class FeaturedBooksState extends Equatable {
  const FeaturedBooksState();

  @override
  List<Object?> get props => <Object?>[];
}

final class FeaturedBooksInitial extends FeaturedBooksState {
  const FeaturedBooksInitial();
}

class FeaturedBooksLoading extends FeaturedBooksState {
  const FeaturedBooksLoading();
}

class FeaturedBooksLoaded extends FeaturedBooksState {
  const FeaturedBooksLoaded(
    this.books, {
    this.hasMore = false,
    this.loadingMore = false,
    this.fromCache = false,
    this.cachedAt,
    this.loadMoreError,
  });

  final List<BookModel> books;
  final bool hasMore;
  final bool loadingMore;
  final bool fromCache;
  final DateTime? cachedAt;
  final String? loadMoreError;

  @override
  List<Object?> get props => <Object?>[
    books,
    hasMore,
    loadingMore,
    fromCache,
    cachedAt,
    loadMoreError,
  ];
}

class FeaturedBooksError extends FeaturedBooksState {
  const FeaturedBooksError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
