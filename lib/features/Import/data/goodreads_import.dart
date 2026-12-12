import 'package:raff/features/Library/data/models/favorite_book.dart';

/// Goodreads CSV export import. Parses the real export format, maps
/// shelves honestly, and never invents a match: books are added as local
/// library entries keyed by ISBN when present, else title+author.
class GoodreadsImportResult {
  const GoodreadsImportResult({
    required this.books,
    required this.skipped,
    required this.unmatched,
  });
  final List<FavoriteBook> books;
  final int skipped;
  final int unmatched;
}

List<List<String>> parseCsv(String input) {
  final rows = <List<String>>[];
  var row = <String>[];
  var field = StringBuffer();
  var inQuotes = false;
  final text = input.replaceAll('\r\n', '\n');
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (inQuotes) {
      if (char == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(char);
      }
    } else if (char == '"') {
      inQuotes = true;
    } else if (char == ',') {
      row.add(field.toString());
      field = StringBuffer();
    } else if (char == '\n') {
      row.add(field.toString());
      field = StringBuffer();
      if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      field.write(char);
    }
  }
  row.add(field.toString());
  if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
  return rows;
}

String _cleanIsbn(String raw) =>
    raw.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();

GoodreadsImportResult parseGoodreadsCsv(String csv) {
  final rows = parseCsv(csv);
  if (rows.length < 2) {
    return const GoodreadsImportResult(books: [], skipped: 0, unmatched: 0);
  }
  final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
  int col(String name) => header.indexOf(name);
  final titleI = col('title');
  final authorI = col('author');
  final isbn13I = col('isbn13');
  final isbnI = col('isbn');
  final ratingI = col('my rating');
  final shelfI = col('exclusive shelf');
  final dateReadI = col('date read');
  final pagesI = col('number of pages');

  final books = <FavoriteBook>[];
  var skipped = 0;
  var unmatched = 0;
  final seen = <String>{};
  for (final row in rows.skip(1)) {
    String get(int i) => (i >= 0 && i < row.length) ? row[i].trim() : '';
    final title = get(titleI);
    if (title.isEmpty) {
      skipped++;
      continue;
    }
    final author = get(authorI);
    final isbn = _cleanIsbn(
      get(isbn13I).isNotEmpty ? get(isbn13I) : get(isbnI),
    );
    final id = isbn.isNotEmpty
        ? 'isbn:$isbn'
        : 'gr:${title.toLowerCase()}|${author.toLowerCase()}';
    if (!seen.add(id)) {
      skipped++;
      continue;
    }
    if (isbn.isEmpty) unmatched++;
    final shelf = get(shelfI).toLowerCase();
    final status = shelf == 'read'
        ? BookStatus.finished
        : shelf == 'currently-reading'
        ? BookStatus.reading
        : BookStatus.shelf;
    books.add(
      FavoriteBook(
        id: id,
        title: title,
        author: author.isEmpty ? null : author,
        status: status,
        pageCount: int.tryParse(get(pagesI)),
        personalRating: (int.tryParse(get(ratingI)) ?? 0).clamp(0, 5),
        finishedAt: status == BookStatus.finished
            ? DateTime.tryParse(get(dateReadI).replaceAll('/', '-'))
            : null,
        updatedAt: DateTime.now(),
      ),
    );
  }
  return GoodreadsImportResult(
    books: books,
    skipped: skipped,
    unmatched: unmatched,
  );
}
