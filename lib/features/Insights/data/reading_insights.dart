import 'package:raff/features/Library/data/models/favorite_book.dart';

/// Real-data reading insights: challenges, badges, deep stats and the
/// year-in-books summary. Everything is computed from the owner's own
/// library — nothing is invented or seeded.
class ReadingInsights {
  const ReadingInsights({
    required this.finishedThisMonth,
    required this.monthlyTarget,
    required this.finishedThisYear,
    required this.yearlyTarget,
    required this.pagesRead,
    required this.estimatedMinutes,
    required this.topAuthors,
    required this.topCategories,
    required this.badges,
    required this.yearBooks,
  });

  final int finishedThisMonth;
  final int monthlyTarget;
  final int finishedThisYear;
  final int yearlyTarget;

  /// Sum of real progress pages across the library.
  final int pagesRead;

  /// Honest estimate: ~2 minutes per page. Labelled as an estimate in UI.
  final int estimatedMinutes;
  final List<MapEntry<String, int>> topAuthors;
  final List<MapEntry<String, int>> topCategories;
  final List<RaffBadge> badges;
  final List<FavoriteBook> yearBooks;

  double get monthlyFraction =>
      monthlyTarget <= 0 ? 0 : (finishedThisMonth / monthlyTarget).clamp(0, 1);
  double get yearlyFraction =>
      yearlyTarget <= 0 ? 0 : (finishedThisYear / yearlyTarget).clamp(0, 1);

  String yearSummaryText({required bool arabic, required int year}) {
    final titles = yearBooks.map((b) => '• ${b.title}').join('\n');
    if (arabic) {
      return 'حصاد قراءتي $year على رفّ 📚\n'
          'خلّصت $finishedThisYear كتاب وقرأت $pagesRead صفحة.\n$titles';
    }
    return 'My $year in books on Raff 📚\n'
        'Finished $finishedThisYear books, read $pagesRead pages.\n$titles';
  }

  factory ReadingInsights.fromBooks(
    List<FavoriteBook> books, {
    required int yearlyGoal,
    required int streakDays,
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    final finished = books.where((b) => b.status == BookStatus.finished);
    final yearBooks =
        finished.where((b) => b.finishedAt?.year == date.year).toList()..sort(
          (a, b) => (b.finishedAt ?? date).compareTo(a.finishedAt ?? date),
        );
    final monthCount = yearBooks
        .where((b) => b.finishedAt?.month == date.month)
        .length;
    final yearlyTarget = yearlyGoal > 0 ? yearlyGoal : 12;
    final monthlyTarget = (yearlyTarget / 12).ceil().clamp(1, 31);
    final pages = books.fold<int>(0, (sum, b) => sum + b.progressPage);

    List<MapEntry<String, int>> top(String? Function(FavoriteBook) pick) {
      final counts = <String, int>{};
      for (final book in books) {
        final key = pick(book)?.trim();
        if (key != null && key.isNotEmpty) {
          counts[key] = (counts[key] ?? 0) + 1;
        }
      }
      final entries = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return entries.take(5).toList();
    }

    final arabicBooks = books
        .where((b) => RegExp(r'[\u0600-\u06FF]').hasMatch(b.title))
        .length;
    final categories = top((b) => b.category).length;
    final badges = <RaffBadge>[
      RaffBadge('first', books.isNotEmpty),
      RaffBadge('finished1', finished.isNotEmpty),
      RaffBadge('finished10', finished.length >= 10),
      RaffBadge('streak7', streakDays >= 7),
      RaffBadge('streak30', streakDays >= 30),
      RaffBadge('arabic5', arabicBooks >= 5),
      RaffBadge('explorer', categories >= 5),
      RaffBadge('challenge', yearBooks.length >= yearlyTarget),
      RaffBadge('pages1000', pages >= 1000),
    ];

    return ReadingInsights(
      finishedThisMonth: monthCount,
      monthlyTarget: monthlyTarget,
      finishedThisYear: yearBooks.length,
      yearlyTarget: yearlyTarget,
      pagesRead: pages,
      estimatedMinutes: pages * 2,
      topAuthors: top((b) => b.author),
      topCategories: top((b) => b.category),
      badges: badges,
      yearBooks: yearBooks,
    );
  }
}

class RaffBadge {
  const RaffBadge(this.id, this.earned);
  final String id;
  final bool earned;
}
