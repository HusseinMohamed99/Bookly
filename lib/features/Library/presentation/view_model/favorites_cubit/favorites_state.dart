import 'package:equatable/equatable.dart';
import 'package:raff/features/Library/data/models/custom_shelf.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';

/// رفّي state: books, custom shelves, yearly goal, reading streak and the
/// continue-reading snapshot. All values are the owner's real local data.
class FavoritesState extends Equatable {
  const FavoritesState(
    this.books, {
    this.shelves = const <CustomShelf>[],
    this.yearlyGoal = 0,
    this.streakDays = 0,
    this.continueBook,
  });

  final List<FavoriteBook> books;
  final List<CustomShelf> shelves;

  /// Books the owner aims to finish this year; 0 = not set yet.
  final int yearlyGoal;

  /// Consecutive reading days ending today (or yesterday, so the streak
  /// is not shown broken before today's reading happens).
  final int streakDays;

  /// Last opened book snapshot for «كمّل قراءة», even if not favorited.
  final FavoriteBook? continueBook;

  int get totalCount => books.length;

  int countByStatus(BookStatus status) =>
      books.where((book) => book.status == status).length;

  int get shelfCount => countByStatus(BookStatus.shelf);
  int get readingCount => countByStatus(BookStatus.reading);
  int get finishedCount => countByStatus(BookStatus.finished);

  /// Finished with a real finish date in the current year (goal progress).
  int get finishedThisYear {
    final year = DateTime.now().year;
    return books
        .where(
          (book) =>
              book.status == BookStatus.finished &&
              book.finishedAt?.year == year,
        )
        .length;
  }

  bool isFavorite(String id) => books.any((book) => book.id == id);

  FavoriteBook? byId(String id) {
    for (final book in books) {
      if (book.id == id) {
        return book;
      }
    }
    return null;
  }

  List<FavoriteBook> booksOnShelf(String shelfId) =>
      books.where((book) => book.shelfIds.contains(shelfId)).toList();

  @override
  List<Object?> get props => <Object?>[
    books,
    shelves,
    yearlyGoal,
    streakDays,
    continueBook,
  ];
}
