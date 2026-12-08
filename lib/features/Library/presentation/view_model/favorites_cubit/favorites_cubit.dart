import 'dart:convert';

import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// رفّي: favorites + reading status, persisted as minimal JSON in
/// shared_preferences so the shelf renders offline.
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._preferences)
    : super(FavoritesState(_load(_preferences)));

  static const String storageKey = 'raff_favorites';

  final SharedPreferences _preferences;

  static List<FavoriteBook> _load(SharedPreferences preferences) {
    final raw = preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return const <FavoriteBook>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <FavoriteBook>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FavoriteBook.fromJson)
          .where((book) => book.id.isNotEmpty)
          .toList();
    } catch (_) {
      return const <FavoriteBook>[];
    }
  }

  bool isFavorite(BookModel book) => state.isFavorite(book.favoriteId);

  Future<void> toggle(BookModel book) async {
    final id = book.favoriteId;
    if (id.isEmpty) {
      return;
    }
    if (state.isFavorite(id)) {
      await remove(id);
    } else {
      await _save(<FavoriteBook>[FavoriteBook.fromBook(book), ...state.books]);
    }
  }

  Future<void> remove(String id) =>
      _save(state.books.where((book) => book.id != id).toList());

  Future<void> setStatus(String id, BookStatus status) => _save(
    state.books
        .map((book) => book.id == id ? book.copyWith(status: status) : book)
        .toList(),
  );

  Future<void> _save(List<FavoriteBook> books) async {
    emit(FavoritesState(books));
    await _preferences.setString(
      storageKey,
      jsonEncode(books.map((book) => book.toJson()).toList()),
    );
  }
}
