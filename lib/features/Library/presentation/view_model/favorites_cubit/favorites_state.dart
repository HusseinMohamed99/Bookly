import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:equatable/equatable.dart';

class FavoritesState extends Equatable {
  const FavoritesState(this.books);

  final List<FavoriteBook> books;

  int get totalCount => books.length;

  int countByStatus(BookStatus status) =>
      books.where((book) => book.status == status).length;

  int get shelfCount => countByStatus(BookStatus.shelf);
  int get readingCount => countByStatus(BookStatus.reading);
  int get finishedCount => countByStatus(BookStatus.finished);

  bool isFavorite(String id) => books.any((book) => book.id == id);

  FavoriteBook? byId(String id) {
    for (final book in books) {
      if (book.id == id) {
        return book;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => <Object?>[books];
}
