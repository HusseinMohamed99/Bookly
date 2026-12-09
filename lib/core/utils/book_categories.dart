/// A browsable shelf category. [query] is the Google Books `subject:` term;
/// labels are shown on the home chips.
class BookCategory {
  const BookCategory({
    required this.query,
    required this.arabicLabel,
    required this.englishLabel,
  });

  final String query;
  final String arabicLabel;
  final String englishLabel;

  String label(bool isArabic) => isArabic ? arabicLabel : englishLabel;
}

/// Default shelf shown on first launch (Google Books uses `computers` for
/// programming free-ebooks; `subject:programming` returns 0 free-ebooks).
const String defaultCategoryQuery = 'computers';

const List<BookCategory> bookCategories = <BookCategory>[
  BookCategory(
    query: 'computers',
    arabicLabel: 'برمجة',
    englishLabel: 'Programming',
  ),
  BookCategory(
    query: 'fiction',
    arabicLabel: 'روايات',
    englishLabel: 'Fiction',
  ),
  BookCategory(query: 'science', arabicLabel: 'علوم', englishLabel: 'Science'),
  BookCategory(query: 'history', arabicLabel: 'تاريخ', englishLabel: 'History'),
  BookCategory(
    query: 'biography',
    arabicLabel: 'سير ذاتية',
    englishLabel: 'Biography',
  ),
  BookCategory(
    query: 'business',
    arabicLabel: 'أعمال',
    englishLabel: 'Business',
  ),
  BookCategory(query: 'cooking', arabicLabel: 'طبخ', englishLabel: 'Cooking'),
  BookCategory(query: 'travel', arabicLabel: 'سفر', englishLabel: 'Travel'),
];
