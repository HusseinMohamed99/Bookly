import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:equatable/equatable.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Idle: shows recent searches (persisted, newest first, max 8).
class SearchInitial extends SearchState {
  const SearchInitial(this.recentSearches);

  final List<String> recentSearches;

  @override
  List<Object?> get props => <Object?>[recentSearches];
}

class SearchLoading extends SearchState {
  const SearchLoading(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

class SearchLoaded extends SearchState {
  const SearchLoaded({
    required this.query,
    required this.books,
    this.hasMore = false,
    this.loadingMore = false,
    this.fromCache = false,
    this.cachedAt,
    this.loadMoreError,
  });

  final String query;
  final List<BookModel> books;
  final bool hasMore;
  final bool loadingMore;
  final bool fromCache;
  final DateTime? cachedAt;
  final String? loadMoreError;

  @override
  List<Object?> get props => <Object?>[
    query,
    books,
    hasMore,
    loadingMore,
    fromCache,
    cachedAt,
    loadMoreError,
  ];
}

class SearchError extends SearchState {
  const SearchError({required this.query, required this.message});

  final String query;
  final String message;

  @override
  List<Object?> get props => <Object?>[query, message];
}
