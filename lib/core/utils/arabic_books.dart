import 'package:raff/features/Home/data/models/book_model/book_model.dart';

final RegExp _arabicScript = RegExp(r'[\u0600-\u06FF]');

bool containsArabicScript(String? text) =>
    text != null && _arabicScript.hasMatch(text);

/// A book is Arabic when Google metadata says so, or its real title/author
/// is written in Arabic script. Titles are never translated or faked.
bool isArabicBook(BookModel book) {
  if (book.volumeInfo.language == 'ar') {
    return true;
  }
  if (containsArabicScript(book.volumeInfo.title)) {
    return true;
  }
  return (book.volumeInfo.authors ?? const <dynamic>[]).any(
    (author) => containsArabicScript(author?.toString()),
  );
}

/// In Arabic mode keep Arabic books only when the page has any; otherwise
/// return the page unchanged rather than an empty shelf.
List<BookModel> preferArabicBooks(List<BookModel> books) {
  final arabic = books.where(isArabicBook).toList();
  return arabic.isEmpty ? books : arabic;
}
