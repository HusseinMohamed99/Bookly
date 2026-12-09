import 'dart:convert';

import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline copy of the last successful first page per shelf/search.
///
/// Why: the shared Google Books quota (or a dropped connection) should not
/// blank the app — the last real results stay readable, labelled with
/// «آخر تحديث». Only first pages are cached (bounded size, quota-friendly);
/// writes return bool so callers can roll back, per the core pattern.
class AppCacheStore {
  AppCacheStore(this._preferences);

  static const String _prefix = 'raff_books_cache_';

  final SharedPreferences _preferences;

  Future<bool> savePage(String key, BookPage page) {
    if (page.books.isEmpty) {
      return Future<bool>.value(false);
    }
    return _preferences.setString(
      '$_prefix$key',
      jsonEncode(<String, dynamic>{
        'cachedAt': DateTime.now().toIso8601String(),
        'totalItems': page.totalItems,
        'books': page.books.map((book) => book.toJson()).toList(),
      }),
    );
  }

  /// The cached page for [key], or null when absent/corrupt (never throws:
  /// infrastructure defaults safely instead of crashing the shelf).
  BookPage? readPage(String key) {
    final raw = _preferences.getString('$_prefix$key');
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final rawBooks = decoded['books'];
      if (rawBooks is! List) {
        return null;
      }
      final books = <BookModel>[];
      for (final item in rawBooks) {
        try {
          books.add(BookModel.fromJson(item as Map<String, dynamic>));
        } catch (_) {
          // Skip a malformed cached book; the rest still render offline.
        }
      }
      if (books.isEmpty) {
        return null;
      }
      return BookPage(
        books: books,
        totalItems: decoded['totalItems'] as int? ?? books.length,
        fromCache: true,
        cachedAt: DateTime.tryParse(decoded['cachedAt'] as String? ?? ''),
      );
    } catch (_) {
      return null;
    }
  }

  /// Settings «مسح الكاش»: removes every cached page, keeps the shelf,
  /// preferences and recent searches untouched.
  Future<void> clearAll() async {
    final keys = _preferences
        .getKeys()
        .where((key) => key.startsWith(_prefix))
        .toList();
    for (final key in keys) {
      await _preferences.remove(key);
    }
  }
}
