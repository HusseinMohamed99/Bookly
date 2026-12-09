import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:equatable/equatable.dart';

abstract class NewestBookState extends Equatable {
  const NewestBookState();

  @override
  List<Object?> get props => <Object?>[];
}

final class NewestBookInitial extends NewestBookState {
  const NewestBookInitial();
}

class NewestBookLoading extends NewestBookState {
  const NewestBookLoading();
}

class NewestBookSuccess extends NewestBookState {
  const NewestBookSuccess(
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

class NewestBookFailure extends NewestBookState {
  const NewestBookFailure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
