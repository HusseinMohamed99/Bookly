import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Library/data/models/custom_shelf.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// رفّي: favorites, status, custom shelves, notes, personal rating,
/// reading progress, yearly goal, streak and backup — persisted as JSON in
/// shared_preferences so the shelf renders offline. Every write emits
/// optimistically then persists (core preferences pattern).
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._preferences) : super(_loadAll(_preferences));

  static const String storageKey = 'raff_favorites';
  static const String shelvesKey = 'raff_custom_shelves';
  static const String goalKey = 'raff_yearly_goal';
  static const String readingDaysKey = 'raff_reading_days';
  static const String continueKey = 'raff_continue_reading';

  final SharedPreferences _preferences;

  static FavoritesState _loadAll(SharedPreferences preferences) {
    return FavoritesState(
      _loadBooks(preferences),
      shelves: _loadShelves(preferences),
      yearlyGoal: preferences.getInt(goalKey) ?? 0,
      streakDays: _streak(
        preferences.getStringList(readingDaysKey) ?? const <String>[],
      ),
      continueBook: _loadContinue(preferences),
    );
  }

  static List<FavoriteBook> _loadBooks(SharedPreferences preferences) {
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

  static List<CustomShelf> _loadShelves(SharedPreferences preferences) {
    final raw = preferences.getString(shelvesKey);
    if (raw == null || raw.isEmpty) {
      return const <CustomShelf>[];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const <CustomShelf>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CustomShelf.fromJson)
          .where((shelf) => shelf.id.isNotEmpty && shelf.name.isNotEmpty)
          .toList();
    } catch (_) {
      return const <CustomShelf>[];
    }
  }

  static FavoriteBook? _loadContinue(SharedPreferences preferences) {
    final raw = preferences.getString(continueKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final book = FavoriteBook.fromJson(decoded);
      return book.id.isEmpty ? null : book;
    } catch (_) {
      return null;
    }
  }

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static int _streak(List<String> days) {
    if (days.isEmpty) {
      return 0;
    }
    final set = days.toSet();
    var cursor = DateTime.now();
    if (!set.contains(_dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!set.contains(_dayKey(cursor))) {
        return 0;
      }
    }
    var streak = 0;
    while (set.contains(_dayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  bool isFavorite(BookModel book) => state.isFavorite(book.favoriteId);

  /// Adds imported books (e.g. Goodreads) skipping ids already shelved.
  /// Returns how many were actually added.
  Future<int> importBooks(List<FavoriteBook> imported) async {
    final existing = state.books.map((b) => b.id).toSet();
    final fresh = imported.where((b) => !existing.contains(b.id)).toList();
    if (fresh.isNotEmpty) {
      await _saveBooks(<FavoriteBook>[...fresh, ...state.books]);
    }
    return fresh.length;
  }

  Future<void> toggle(BookModel book) async {
    final id = book.favoriteId;
    if (id.isEmpty) {
      return;
    }
    if (state.isFavorite(id)) {
      await remove(id);
    } else {
      await _saveBooks(<FavoriteBook>[
        FavoriteBook.fromBook(book).copyWith(updatedAt: DateTime.now()),
        ...state.books,
      ]);
    }
  }

  Future<void> remove(String id) =>
      _saveBooks(state.books.where((book) => book.id != id).toList());

  Future<void> setStatus(String id, BookStatus status) async {
    await _updateBook(id, (book) {
      if (status == BookStatus.finished) {
        return book.copyWith(
          status: status,
          finishedAt: book.finishedAt ?? DateTime.now(),
          progressPage: book.pageCount ?? book.progressPage,
        );
      }
      return book.copyWith(status: status, clearFinishedAt: true);
    });
    if (status == BookStatus.finished || status == BookStatus.reading) {
      await _recordReadingDay();
    }
  }

  /// Records the last page reached; reaching the real page count finishes
  /// the book, any progress marks it reading and feeds the streak.
  Future<void> setProgress(String id, int page) async {
    final clamped = page < 0 ? 0 : page;
    await _updateBook(id, (book) {
      final total = book.pageCount;
      final finished = total != null && total > 0 && clamped >= total;
      return book.copyWith(
        progressPage: total == null
            ? clamped
            : (clamped > total ? total : clamped),
        status: finished ? BookStatus.finished : BookStatus.reading,
        finishedAt: finished ? (book.finishedAt ?? DateTime.now()) : null,
        clearFinishedAt: !finished,
        lastOpenedAt: DateTime.now(),
      );
    });
    // Keep the continue-reading snapshot in sync when it is this book.
    final continueBook = state.continueBook;
    if (continueBook != null && continueBook.id == id) {
      final updated = state.byId(id) ?? continueBook;
      await _saveContinue(
        updated.copyWith(progressPage: clamped, lastOpenedAt: DateTime.now()),
      );
    }
    if (clamped > 0) {
      await _recordReadingDay();
    }
  }

  Future<void> setNote(String id, String note) => _updateBook(
    id,
    (book) => note.trim().isEmpty
        ? book.copyWith(clearNote: true)
        : book.copyWith(note: note.trim()),
  );

  Future<void> setPersonalRating(String id, int rating) => _updateBook(
    id,
    (book) => book.copyWith(
      personalRating: rating < 0 ? 0 : (rating > 5 ? 5 : rating),
    ),
  );

  /// Remembers the last opened book for «كمّل قراءة» without forcing it
  /// onto the shelf; progress already saved on the favorite wins.
  Future<void> markOpened(BookModel book) async {
    final id = book.favoriteId;
    if (id.isEmpty) {
      return;
    }
    final existing = state.byId(id);
    final snapshot = (existing ?? FavoriteBook.fromBook(book)).copyWith(
      lastOpenedAt: DateTime.now(),
    );
    await _saveContinue(snapshot);
    if (existing != null) {
      await _updateBook(
        id,
        (favorite) => favorite.copyWith(lastOpenedAt: DateTime.now()),
      );
    }
  }

  // --- Custom shelves -----------------------------------------------------

  Future<void> createShelf(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final shelf = CustomShelf(
      id: 'shelf_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      updatedAt: DateTime.now(),
    );
    await _saveShelves(<CustomShelf>[...state.shelves, shelf]);
  }

  Future<void> renameShelf(String id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await _saveShelves(
      state.shelves
          .map(
            (shelf) => shelf.id == id
                ? shelf.copyWith(name: trimmed, updatedAt: DateTime.now())
                : shelf,
          )
          .toList(),
    );
  }

  /// Deleting a shelf never deletes books; they just leave the shelf.
  Future<void> deleteShelf(String id) async {
    await _saveShelves(state.shelves.where((shelf) => shelf.id != id).toList());
    await _saveBooks(
      state.books
          .map(
            (book) => book.shelfIds.contains(id)
                ? book.copyWith(
                    shelfIds: book.shelfIds
                        .where((shelfId) => shelfId != id)
                        .toList(),
                  )
                : book,
          )
          .toList(),
    );
  }

  Future<void> toggleBookShelf(String bookId, String shelfId) =>
      _updateBook(bookId, (book) {
        final ids = List<String>.of(book.shelfIds);
        if (ids.contains(shelfId)) {
          ids.remove(shelfId);
        } else {
          ids.add(shelfId);
        }
        return book.copyWith(shelfIds: ids);
      });

  // --- Goal / streak ------------------------------------------------------

  Future<void> setYearlyGoal(int goal) async {
    final value = goal < 0 ? 0 : goal;
    emit(_copy(yearlyGoal: value));
    await _preferences.setInt(goalKey, value);
  }

  Future<void> _recordReadingDay() async {
    final days = _preferences.getStringList(readingDaysKey) ?? const <String>[];
    final today = _dayKey(DateTime.now());
    if (!days.contains(today)) {
      final updated = <String>[...days, today]..sort();
      await _preferences.setStringList(readingDaysKey, updated);
      emit(_copy(streakDays: _streak(updated)));
    }
  }

  // --- Backup -------------------------------------------------------------

  /// Whole-shelf backup as JSON text (clipboard export — no file/share
  /// package is approved, so the owner pastes it wherever they keep it).
  String exportJson() => jsonEncode(<String, dynamic>{
    'app': 'raff',
    'version': 1,
    'exportedAt': DateTime.now().toIso8601String(),
    'yearlyGoal': state.yearlyGoal,
    'shelves': state.shelves.map((shelf) => shelf.toJson()).toList(),
    'books': state.books.map((book) => book.toJson()).toList(),
  });

  /// Replaces the shelf from a backup produced by [exportJson].
  /// Returns false (changing nothing) on any malformed input.
  Future<bool> importJson(String raw) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['app'] != 'raff') {
        return false;
      }
      final rawBooks = decoded['books'];
      final rawShelves = decoded['shelves'];
      if (rawBooks is! List || rawShelves is! List) {
        return false;
      }
      final books = rawBooks
          .whereType<Map<String, dynamic>>()
          .map(FavoriteBook.fromJson)
          .where((book) => book.id.isNotEmpty)
          .toList();
      final shelves = rawShelves
          .whereType<Map<String, dynamic>>()
          .map(CustomShelf.fromJson)
          .where((shelf) => shelf.id.isNotEmpty && shelf.name.isNotEmpty)
          .toList();
      await _saveShelves(shelves);
      await _saveBooks(books);
      final goal = decoded['yearlyGoal'];
      if (goal is int) {
        await setYearlyGoal(goal);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // --- Persistence helpers ------------------------------------------------

  FavoritesState _copy({
    List<FavoriteBook>? books,
    List<CustomShelf>? shelves,
    int? yearlyGoal,
    int? streakDays,
    FavoriteBook? continueBook,
  }) => FavoritesState(
    books ?? state.books,
    shelves: shelves ?? state.shelves,
    yearlyGoal: yearlyGoal ?? state.yearlyGoal,
    streakDays: streakDays ?? state.streakDays,
    continueBook: continueBook ?? state.continueBook,
  );

  /// Erases every piece of shelf data from the device (settings reset).
  /// Emits the empty state first, then removes persisted keys.
  Future<void> resetAll() async {
    if (!isClosed) {
      emit(const FavoritesState(<FavoriteBook>[]));
    }
    await Future.wait(<Future<bool>>[
      _preferences.remove(storageKey),
      _preferences.remove(shelvesKey),
      _preferences.remove(goalKey),
      _preferences.remove(readingDaysKey),
      _preferences.remove(continueKey),
    ]);
  }

  Future<void> _updateBook(
    String id,
    FavoriteBook Function(FavoriteBook book) update,
  ) => _saveBooks(
    state.books
        .map(
          (book) => book.id == id
              ? update(book).copyWith(updatedAt: DateTime.now())
              : book,
        )
        .toList(),
  );

  /// Applies a merged cloud-sync result (books, shelves, goal) locally.
  /// Records keep their own updatedAt so the next merge stays correct.
  Future<void> applySynced({
    required List<FavoriteBook> books,
    required List<CustomShelf> shelves,
    required int yearlyGoal,
  }) async {
    await _saveShelves(shelves);
    await _saveBooks(books);
    await setYearlyGoal(yearlyGoal);
  }

  Future<void> _saveBooks(List<FavoriteBook> books) async {
    if (!isClosed) {
      emit(_copy(books: books));
    }
    await _preferences.setString(
      storageKey,
      jsonEncode(books.map((book) => book.toJson()).toList()),
    );
  }

  Future<void> _saveShelves(List<CustomShelf> shelves) async {
    if (!isClosed) {
      emit(_copy(shelves: shelves));
    }
    await _preferences.setString(
      shelvesKey,
      jsonEncode(shelves.map((shelf) => shelf.toJson()).toList()),
    );
  }

  Future<void> _saveContinue(FavoriteBook book) async {
    if (!isClosed) {
      emit(_copy(continueBook: book));
    }
    await _preferences.setString(continueKey, jsonEncode(book.toJson()));
  }
}
