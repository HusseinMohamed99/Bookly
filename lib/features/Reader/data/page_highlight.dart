import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A reader highlight: a quote the owner copied from a page plus their
/// own note about it. Raff cannot extract text from the Google Books
/// preview embed, so the quote is what the owner pastes/types — the UI
/// says so honestly instead of pretending to highlight inside the embed.
///
/// Deletions are tombstones ([deleted]) so cloud sync merge can tell
/// "deleted on another device" from "never seen" and not resurrect them.
class PageHighlight extends Equatable {
  const PageHighlight({
    required this.id,
    required this.bookId,
    required this.page,
    this.quote = '',
    this.note = '',
    this.colorIndex = 0,
    this.deleted = false,
    this.createdAt,
    this.updatedAt,
  });

  static const int maxQuoteLength = 500;
  static const int maxNoteLength = 1000;
  static const int colorCount = 3;

  final String id;
  final String bookId;

  /// Page the highlight belongs to (0 = before page 1 / unspecified).
  final int page;
  final String quote;
  final String note;

  /// 0 amber, 1 coral, 2 lavender — clamped on decode.
  final int colorIndex;
  final bool deleted;
  final DateTime? createdAt;

  /// Last local change; cloud sync merges last-write-wins on this.
  final DateTime? updatedAt;

  /// A highlight must carry something: a quote, a note, or both.
  bool get isValid =>
      id.isNotEmpty &&
      bookId.isNotEmpty &&
      page >= 0 &&
      (quote.trim().isNotEmpty || note.trim().isNotEmpty) &&
      quote.length <= maxQuoteLength &&
      note.length <= maxNoteLength;

  factory PageHighlight.fromJson(Map<String, dynamic> json) {
    final color = json['colorIndex'] as int? ?? 0;
    final page = json['page'] as int? ?? 0;
    return PageHighlight(
      id: json['id'] as String? ?? '',
      bookId: json['bookId'] as String? ?? '',
      page: page < 0 ? 0 : page,
      quote: json['quote'] as String? ?? '',
      note: json['note'] as String? ?? '',
      colorIndex: color < 0
          ? 0
          : (color >= colorCount ? colorCount - 1 : color),
      deleted: json['deleted'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'bookId': bookId,
    'page': page,
    'quote': quote,
    'note': note,
    'colorIndex': colorIndex,
    'deleted': deleted,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  PageHighlight copyWith({
    int? page,
    String? quote,
    String? note,
    int? colorIndex,
    bool? deleted,
    DateTime? updatedAt,
  }) => PageHighlight(
    id: id,
    bookId: bookId,
    page: page ?? this.page,
    quote: quote ?? this.quote,
    note: note ?? this.note,
    colorIndex: colorIndex ?? this.colorIndex,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    bookId,
    page,
    quote,
    note,
    colorIndex,
    deleted,
    createdAt,
    updatedAt,
  ];
}

/// Local persistence for highlights (all books in one JSON list, like the
/// shelf). Tombstones stay stored so sync merge stays correct; the UI
/// only ever sees live highlights via [forBook].
class ReaderHighlightsStore {
  const ReaderHighlightsStore(this._preferences);

  static const String storageKey = 'raff_reader_highlights';

  final SharedPreferences _preferences;

  List<PageHighlight> loadAll() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return const <PageHighlight>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <PageHighlight>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PageHighlight.fromJson)
          .where((highlight) => highlight.id.isNotEmpty)
          .toList();
    } catch (_) {
      return const <PageHighlight>[];
    }
  }

  /// Live highlights for one book, in page order.
  List<PageHighlight> forBook(String bookId) {
    final highlights =
        loadAll()
            .where(
              (highlight) => highlight.bookId == bookId && !highlight.deleted,
            )
            .toList()
          ..sort((a, b) {
            final byPage = a.page.compareTo(b.page);
            if (byPage != 0) return byPage;
            final at = a.createdAt;
            final bt = b.createdAt;
            if (at == null || bt == null) return 0;
            return at.compareTo(bt);
          });
    return highlights;
  }

  Future<void> saveAll(List<PageHighlight> highlights) =>
      _preferences.setString(
        storageKey,
        jsonEncode(highlights.map((h) => h.toJson()).toList()),
      );

  /// Inserts or replaces by id. Returns false when [highlight] is not
  /// valid, leaving storage untouched.
  Future<bool> upsert(PageHighlight highlight) async {
    if (!highlight.isValid) return false;
    final all = List<PageHighlight>.of(loadAll());
    final index = all.indexWhere((h) => h.id == highlight.id);
    if (index >= 0) {
      all[index] = highlight;
    } else {
      all.add(highlight);
    }
    await saveAll(all);
    return true;
  }

  /// Soft-deletes (tombstone) so the deletion can win a sync merge.
  Future<void> remove(String id) async {
    final all = List<PageHighlight>.of(loadAll());
    final index = all.indexWhere((h) => h.id == id);
    if (index < 0) return;
    all[index] = all[index].copyWith(deleted: true, updatedAt: DateTime.now());
    await saveAll(all);
  }
}

/// Plain-text export of one book's highlights/notes for share/clipboard.
/// Pure and sorted by page; empty input yields just the header so the
/// caller can disable export instead of sharing an empty shell.
String buildHighlightsExport({
  required String title,
  required String author,
  required List<PageHighlight> highlights,
  required bool isArabic,
}) {
  final live = highlights.where((h) => !h.deleted).toList()
    ..sort((a, b) => a.page.compareTo(b.page));
  final buffer = StringBuffer();
  buffer.writeln(isArabic ? '✨ علاماتي من رفّ' : '✨ My highlights from Raff');
  buffer.writeln(author.isEmpty ? title : '$title — $author');
  for (final highlight in live) {
    buffer.writeln();
    buffer.writeln(
      isArabic ? '📄 صفحة ${highlight.page}' : '📄 Page ${highlight.page}',
    );
    if (highlight.quote.trim().isNotEmpty) {
      buffer.writeln('«${highlight.quote.trim()}»');
    }
    if (highlight.note.trim().isNotEmpty) {
      buffer.writeln(
        isArabic
            ? '📝 ${highlight.note.trim()}'
            : '📝 ${highlight.note.trim()}',
      );
    }
  }
  return buffer.toString().trim();
}
