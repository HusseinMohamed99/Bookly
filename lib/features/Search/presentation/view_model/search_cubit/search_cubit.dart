import 'dart:async';

import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Real search: debounced (quota), minimum 2 characters, recent searches
/// persisted locally (max 8).
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._homeRepo,
    this._preferences, {
    this._debounceDuration = const Duration(milliseconds: 600),
  }) : super(
         SearchInitial(
           _preferences.getStringList(recentSearchesKey) ?? const <String>[],
         ),
       );

  static const String recentSearchesKey = 'raff_recent_searches';
  static const int maxRecentSearches = 8;
  static const int minQueryLength = 2;

  final HomeRepo _homeRepo;
  final SharedPreferences _preferences;
  final Duration _debounceDuration;

  Timer? _debounceTimer;
  String _lastQuery = '';
  BookPage? _page;

  /// Arabic UI defaults to Arabic results (honest toggle in filter sheet
  /// to any language); a saved results language wins.
  SearchFilters get defaultFilters => SearchFilters(
    language:
        _preferences.getString('raff_results_language') ??
        (_preferences.getString('raff_locale') != 'en' ? 'ar' : null),
  );

  /// Current advanced filters; changing them re-runs the last query once.
  late SearchFilters filters = defaultFilters;

  Future<void> applyFilters(SearchFilters next) async {
    if (next == filters) {
      return;
    }
    filters = next;
    if (_lastQuery.length >= minQueryLength) {
      await search(_lastQuery);
    }
  }

  List<String> get recentSearches =>
      _preferences.getStringList(recentSearchesKey) ?? const <String>[];

  void onQueryChanged(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) {
      emit(SearchInitial(recentSearches));
      return;
    }
    _debounceTimer = Timer(_debounceDuration, () => search(trimmed));
  }

  Future<void> search(String query) async {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) {
      emit(SearchInitial(recentSearches));
      return;
    }
    _lastQuery = trimmed;
    emit(SearchLoading(trimmed));
    final result = await _homeRepo.searchBooks(trimmed, filters: filters);
    if (isClosed) {
      return;
    }
    await result.fold(
      (failure) async =>
          emit(SearchError(query: trimmed, message: failure.message)),
      (page) async {
        _page = page;
        await _rememberSearch(trimmed);
        if (!isClosed) {
          emit(_loaded(trimmed, page));
        }
      },
    );
  }

  Future<void> retry() => search(_lastQuery);

  /// Next results page on explicit tap only (shared quota).
  Future<void> loadMore() async {
    final current = state;
    final page = _page;
    if (current is! SearchLoaded ||
        page == null ||
        !current.hasMore ||
        current.loadingMore) {
      return;
    }
    emit(_loaded(_lastQuery, page, loadingMore: true));
    final result = await _homeRepo.searchBooks(
      _lastQuery,
      filters: filters,
      startIndex: page.startIndex + page.books.length,
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) =>
          emit(_loaded(_lastQuery, page, loadMoreError: failure.message)),
      (next) {
        final seen = page.books.map((book) => book.favoriteId).toSet();
        final merged = BookPage(
          books: <BookModel>[
            ...page.books,
            ...next.books.where((book) => seen.add(book.favoriteId)),
          ],
          totalItems: next.totalItems,
        );
        _page = merged;
        emit(_loaded(_lastQuery, merged));
      },
    );
  }

  SearchLoaded _loaded(
    String query,
    BookPage page, {
    bool loadingMore = false,
    String? loadMoreError,
  }) => SearchLoaded(
    query: query,
    books: page.books,
    hasMore: page.hasMore,
    loadingMore: loadingMore,
    fromCache: page.fromCache,
    cachedAt: page.cachedAt,
    loadMoreError: loadMoreError,
  );

  Future<void> clearRecentSearches() async {
    await _preferences.remove(recentSearchesKey);
    if (!isClosed) {
      emit(const SearchInitial(<String>[]));
    }
  }

  Future<void> _rememberSearch(String query) async {
    final updated = <String>[
      query,
      ...recentSearches.where(
        (recent) => recent.toLowerCase() != query.toLowerCase(),
      ),
    ].take(maxRecentSearches).toList();
    await _preferences.setStringList(recentSearchesKey, updated);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
