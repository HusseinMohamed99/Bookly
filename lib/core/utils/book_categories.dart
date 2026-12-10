import 'package:flutter/material.dart';

/// A browsable shelf category. [query] is the Google Books `subject:` term;
/// labels + a distinctive icon are shown on the home chip rail.
class BookCategory {
  const BookCategory({
    required this.query,
    required this.arabicLabel,
    required this.englishLabel,
    required this.icon,
  });

  final String query;
  final String arabicLabel;
  final String englishLabel;
  final IconData icon;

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
