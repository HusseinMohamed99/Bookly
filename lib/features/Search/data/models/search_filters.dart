import 'package:equatable/equatable.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';

/// Which field the query targets, mapped to Google Books qualifiers.
enum SearchField { all, title, author, isbn }

/// Result ordering supported by the API (`orderBy`).
enum SearchSort { relevance, newest }

/// Publication-year window. The API has no year parameter, so this filters
/// the returned page by each book's real `publishedDate` — books without a
/// parseable year are hidden only while a window is selected.
enum SearchYearWindow { any, from2020, from2010, before2010 }

/// Advanced-search selection. Immutable; the search cubit owns the current
/// value and re-runs the last query when it changes (one request, debounced
/// by the same quota rules as typing).
class SearchFilters extends Equatable {
  const SearchFilters({
    this.field = SearchField.all,
    this.language,
    this.sort = SearchSort.relevance,
    this.yearWindow = SearchYearWindow.any,
  });

  final SearchField field;

  /// `langRestrict` value (`ar`/`en`), null for any language.
  final String? language;
  final SearchSort sort;
  final SearchYearWindow yearWindow;

  SearchFilters copyWith({
    SearchField? field,
    String? language,
    bool clearLanguage = false,
    SearchSort? sort,
    SearchYearWindow? yearWindow,
  }) => SearchFilters(
    field: field ?? this.field,
    language: clearLanguage ? null : (language ?? this.language),
    sort: sort ?? this.sort,
    yearWindow: yearWindow ?? this.yearWindow,
  );

  /// Builds the `q` value with the field qualifier, e.g. `inauthor:نجيب`.
  String qualifiedQuery(String query) {
    final trimmed = query.trim();
    switch (field) {
      case SearchField.all:
        return trimmed;
      case SearchField.title:
        return 'intitle:$trimmed';
      case SearchField.author:
        return 'inauthor:$trimmed';
      case SearchField.isbn:
        return 'isbn:${trimmed.replaceAll(RegExp(r'[\s-]'), '')}';
    }
  }

  bool acceptsYear(BookModel book) {
    if (yearWindow == SearchYearWindow.any) {
      return true;
    }
    final published = book.volumeInfo.publishedDate;
    final year = published == null
        ? null
        : int.tryParse(
            published.substring(0, published.length < 4 ? published.length : 4),
          );
    if (year == null) {
      return false;
    }
    switch (yearWindow) {
      case SearchYearWindow.any:
        return true;
      case SearchYearWindow.from2020:
        return year >= 2020;
      case SearchYearWindow.from2010:
        return year >= 2010 && year < 2020;
      case SearchYearWindow.before2010:
        return year < 2010;
    }
  }

  @override
  List<Object?> get props => <Object?>[field, language, sort, yearWindow];
}
