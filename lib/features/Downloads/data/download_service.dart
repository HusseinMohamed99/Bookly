import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raff/features/Downloads/data/download_eligibility.dart';
import 'package:raff/features/Downloads/data/downloaded_book.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline copies of legitimately free books, stored under the app
/// documents directory (`raff_downloads/`) with metadata in preferences.
/// Only [DownloadEligibility] offers are ever downloaded.
class DownloadService {
  DownloadService(this._preferences, {Dio? dio}) : _dio = dio ?? Dio();

  static const String storageKey = 'raff_downloads';

  final SharedPreferences _preferences;
  final Dio _dio;

  List<DownloadedBook> list() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const <DownloadedBook>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <DownloadedBook>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DownloadedBook.fromJson)
          .where((d) => d.bookId.isNotEmpty && d.filePath.isNotEmpty)
          .toList()
        ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    } catch (_) {
      return const <DownloadedBook>[];
    }
  }

  DownloadedBook? byBookId(String bookId) {
    for (final item in list()) {
      if (item.bookId == bookId) return item;
    }
    return null;
  }

  int get totalSizeBytes =>
      list().fold<int>(0, (sum, item) => sum + item.sizeBytes);

  /// Downloads the free offer for [book]. Returns the stored copy, or
  /// null when ineligible or the download fails (partial file removed).
  Future<DownloadedBook?> download(BookModel book) async {
    final offer = DownloadEligibility.offerFor(book);
    final bookId = book.favoriteId;
    if (offer == null || bookId.isEmpty) return null;
    final existing = byBookId(bookId);
    if (existing != null && await File(existing.filePath).exists()) {
      return existing;
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/raff_downloads');
      await dir.create(recursive: true);
      final safeId = bookId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final path = '${dir.path}/$safeId.${offer.format}';
      await _dio.download(offer.url, path);
      final file = File(path);
      final size = await file.length();
      if (size <= 0) {
        await file.delete();
        return null;
      }
      final item = DownloadedBook(
        bookId: bookId,
        title: book.displayTitle,
        author: book.displayAuthor.isEmpty ? null : book.displayAuthor,
        thumbnail: book.thumbnailUrl,
        format: offer.format,
        filePath: path,
        sizeBytes: size,
        downloadedAt: DateTime.now(),
      );
      await _save(<DownloadedBook>[
        item,
        ...list().where((d) => d.bookId != bookId),
      ]);
      return item;
    } catch (_) {
      return null;
    }
  }

  Future<void> delete(String bookId) async {
    final item = byBookId(bookId);
    if (item != null) {
      try {
        final file = File(item.filePath);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Metadata removal below still frees the listing.
      }
    }
    await _save(list().where((d) => d.bookId != bookId).toList());
  }

  Future<void> _save(List<DownloadedBook> items) => _preferences.setString(
    storageKey,
    jsonEncode(items.map((d) => d.toJson()).toList()),
  );
}
