import 'package:flutter/material.dart';

/// A browsable shelf category. [query] is the Google Books `subject:` term;
/// labels + a distinctive icon are shown on the home chip rail.
class BookCategory {
  const BookCategory({
    required this.query,
    required this.arabicLabel,
    required this.englishLabel,
    required this.icon,
    this.language,
    this.arabicSection = false,
  });

  final String query;
  final String arabicLabel;
  final String englishLabel;
  final IconData icon;

  /// `langRestrict` for this shelf (`ar` for curated Arabic sections).
  final String? language;
  final bool arabicSection;

  String label(bool isArabic) => isArabic ? arabicLabel : englishLabel;
}

/// Default shelf shown on first launch (Google Books uses `computers` for
/// programming free-ebooks; `subject:programming` returns 0 free-ebooks).
const String defaultCategoryQuery = 'computers';

/// Curated Arabic shelves: real Arabic Google Books queries restricted to
/// Arabic results, so Arabic books actually surface in Arabic UI.
const List<BookCategory> arabicBookCategories = <BookCategory>[
  BookCategory(
    query: 'أدب عربي',
    arabicLabel: 'أدب عربي',
    englishLabel: 'Arabic literature',
    icon: Icons.menu_book_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'روايات عربية',
    arabicLabel: 'روايات عربية',
    englishLabel: 'Arabic novels',
    icon: Icons.auto_stories_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'تاريخ عربي إسلامي',
    arabicLabel: 'تاريخ عربي وإسلامي',
    englishLabel: 'Arab & Islamic history',
    icon: Icons.mosque_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'سير وتراجم عربية',
    arabicLabel: 'سير وتراجم',
    englishLabel: 'Biographies',
    icon: Icons.person_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'شعر عربي',
    arabicLabel: 'شعر عربي',
    englishLabel: 'Arabic poetry',
    icon: Icons.format_quote_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'قصص أطفال عربية',
    arabicLabel: 'كتب أطفال عربية',
    englishLabel: 'Arabic children books',
    icon: Icons.child_care_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'تراث عربي كلاسيكي',
    arabicLabel: 'تراث وكلاسيكيات',
    englishLabel: 'Heritage & classics',
    icon: Icons.account_balance_rounded,
    language: 'ar',
    arabicSection: true,
  ),
  BookCategory(
    query: 'تنمية ذاتية بالعربي',
    arabicLabel: 'تنمية بالعربي',
    englishLabel: 'Self-development',
    icon: Icons.psychology_rounded,
    language: 'ar',
    arabicSection: true,
  ),
];

const String defaultArabicCategoryQuery = 'أدب عربي';

BookCategory? categoryByQuery(String query) {
  for (final c in bookCategories) {
    if (c.query == query) return c;
  }
  return null;
}

const List<BookCategory> generalBookCategories = <BookCategory>[
  BookCategory(
    query: 'computers',
    arabicLabel: 'برمجة',
    englishLabel: 'Programming',
    icon: Icons.terminal_rounded,
  ),
  BookCategory(
    query: 'fiction',
    arabicLabel: 'روايات',
    englishLabel: 'Fiction',
    icon: Icons.auto_stories_rounded,
  ),
  BookCategory(
    query: 'science',
    arabicLabel: 'علوم',
    englishLabel: 'Science',
    icon: Icons.science_rounded,
  ),
  BookCategory(
    query: 'history',
    arabicLabel: 'تاريخ',
    englishLabel: 'History',
    icon: Icons.account_balance_rounded,
  ),
  BookCategory(
    query: 'biography',
    arabicLabel: 'سير ذاتية',
    englishLabel: 'Biography',
    icon: Icons.person_rounded,
  ),
  BookCategory(
    query: 'business',
    arabicLabel: 'أعمال',
    englishLabel: 'Business',
    icon: Icons.business_center_rounded,
  ),
  BookCategory(
    query: 'cooking',
    arabicLabel: 'طبخ',
    englishLabel: 'Cooking',
    icon: Icons.restaurant_rounded,
  ),
  BookCategory(
    query: 'travel',
    arabicLabel: 'سفر',
    englishLabel: 'Travel',
    icon: Icons.flight_takeoff_rounded,
  ),
];

/// Arabic shelves first, then general shelves (one chip rail).
const List<BookCategory> bookCategories = <BookCategory>[
  ...arabicBookCategories,
  ...generalBookCategories,
];
