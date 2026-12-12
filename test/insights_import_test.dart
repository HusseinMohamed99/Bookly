import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Import/data/goodreads_import.dart';
import 'package:raff/features/Insights/data/reading_insights.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';

void main() {
  test('insights from real books', () {
    final now = DateTime(2026, 12, 12);
    final books = <FavoriteBook>[
      FavoriteBook(
        id: '1',
        title: 'كتاب عربي',
        author: 'مؤلف',
        category: 'أدب',
        status: BookStatus.finished,
        progressPage: 200,
        finishedAt: DateTime(2026, 12, 1),
      ),
      const FavoriteBook(
        id: '2',
        title: 'Flatland',
        author: 'Abbott',
        status: BookStatus.reading,
        progressPage: 50,
      ),
    ];
    final insights = ReadingInsights.fromBooks(
      books,
      yearlyGoal: 12,
      streakDays: 7,
      now: now,
    );
    expect(insights.finishedThisMonth, 1);
    expect(insights.monthlyTarget, 1);
    expect(insights.pagesRead, 250);
    expect(insights.estimatedMinutes, 500);
    expect(insights.badges.firstWhere((b) => b.id == 'streak7').earned, isTrue);
    expect(
      insights.yearSummaryText(arabic: true, year: 2026),
      contains('كتاب عربي'),
    );
  });

  test('goodreads csv parse with quoted commas and shelves', () {
    const csv =
        'Title,Author,ISBN,ISBN13,My Rating,Exclusive Shelf,Date Read,Number of Pages\n'
        '"Pride, and Prejudice",Jane Austen,="0141439513",="9780141439518",5,read,2026/01/02,432\n'
        'Flatland,Edwin Abbott,,,0,currently-reading,,96\n'
        ',No Title,,,,to-read,,\n';
    final result = parseGoodreadsCsv(csv);
    expect(result.books.length, 2);
    expect(result.books.first.id, 'isbn:9780141439518');
    expect(result.books.first.status, BookStatus.finished);
    expect(result.books.first.personalRating, 5);
    expect(result.books.last.status, BookStatus.reading);
    expect(result.skipped, 1);
    expect(result.unmatched, 1);
  });
}
