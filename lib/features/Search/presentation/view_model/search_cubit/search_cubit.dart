import 'dart:async';

import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Real search: debounced (quota), minimum 2 characters, recent searches
/// persisted locally (max 8).
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(
    this._homeRepo,
    this._preferences, {
    Duration debounceDuration = const Duration(milliseconds: 600),
  }) : _debounceDuration = debounceDuration,
       super(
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
    final result = await _homeRepo.searchBooks(trimmed);
    if (isClosed) {
      return;
    }
    await result.fold(
      (failure) async =>
          emit(SearchError(query: trimmed, message: failure.message)),
      (books) async {
        await _rememberSearch(trimmed);
        if (!isClosed) {
          emit(SearchLoaded(query: trimmed, books: books));
        }
      },
    );
  }

  Future<void> retry() => search(_lastQuery);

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
