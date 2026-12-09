import 'package:equatable/equatable.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';

/// One page of Google Books results.
///
/// Consumers: home shelves, search, discovery. [totalItems] is the API's
/// own count (never invented); [hasMore] is derived from it so load-more
/// stops instead of burning the shared daily quota. [fromCache]/[cachedAt]
/// mark the honest offline copy served when the network/quota fails.
class BookPage extends Equatable {
  const BookPage({
    required this.books,
    this.totalItems = 0,
    this.startIndex = 0,
    this.fromCache = false,
    this.cachedAt,
  });

  final List<BookModel> books;
  final int totalItems;
  final int startIndex;
  final bool fromCache;
  final DateTime? cachedAt;

  bool get hasMore =>
      !fromCache && books.isNotEmpty && startIndex + books.length < totalItems;

  BookPage copyWith({List<BookModel>? books}) => BookPage(
    books: books ?? this.books,
    totalItems: totalItems,
    startIndex: startIndex,
    fromCache: fromCache,
    cachedAt: cachedAt,
  );

  @override
  List<Object?> get props => <Object?>[
    books,
    totalItems,
    startIndex,
    fromCache,
    cachedAt,
  ];
}
