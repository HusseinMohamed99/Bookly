import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Reviews/data/book_review.dart';

BookReview review({
  String uid = 'u1',
  int rating = 5,
  String name = 'قارئ',
  String text = 'جميل',
  String bookId = 'abc123',
}) => BookReview(
  bookId: bookId,
  uid: uid,
  displayName: name,
  rating: rating,
  text: text,
  createdAt: DateTime.utc(2026, 12, 12),
  updatedAt: DateTime.utc(2026, 12, 12),
);

void main() {
  group('ReviewStats (real reviews only)', () {
    test('no reviews means no average, never 0.0', () {
      final stats = ReviewStats.fromReviews(const <BookReview>[]);
      expect(stats.count, 0);
      expect(stats.average, isNull);
      expect(stats.distribution, isEmpty);
    });

    test('average and distribution come from the documents', () {
      final stats = ReviewStats.fromReviews(<BookReview>[
        review(uid: 'a', rating: 5),
        review(uid: 'b', rating: 4),
        review(uid: 'c', rating: 4),
        review(uid: 'd', rating: 1),
      ]);
      expect(stats.count, 4);
      expect(stats.average, closeTo(3.5, 0.0001));
      expect(stats.distribution, <int, int>{5: 1, 4: 2, 1: 1});
    });

    test('single review average is that rating', () {
      final stats = ReviewStats.fromReviews(<BookReview>[review(rating: 3)]);
      expect(stats.average, 3.0);
    });
  });

  group('BookReview validation', () {
    test('valid review passes', () {
      expect(review().isValid, isTrue);
      expect(review(text: '').isValid, isTrue);
    });

    test('rating must be 1..5 and name is required', () {
      expect(review(rating: 0).isValid, isFalse);
      expect(review(rating: 6).isValid, isFalse);
      expect(review(name: '  ').isValid, isFalse);
      expect(
        review(name: 'x' * (BookReview.maxNameLength + 1)).isValid,
        isFalse,
      );
      expect(
        review(text: 'x' * (BookReview.maxTextLength + 1)).isValid,
        isFalse,
      );
    });

    test('book id must be a real volume-id shape', () {
      expect(BookReview.isValidBookId('zyTCAlFPjgYC'), isTrue);
      expect(BookReview.isValidBookId('a-b_c9'), isTrue);
      expect(BookReview.isValidBookId(null), isFalse);
      expect(BookReview.isValidBookId(''), isFalse);
      expect(BookReview.isValidBookId('عنوان كتاب'), isFalse);
      expect(BookReview.isValidBookId('a/b'), isFalse);
      expect(review(bookId: 'a/b').isValid, isFalse);
    });

    test('suggested name never publishes the full email', () {
      expect(BookReview.suggestedName('hussein@example.com'), 'hussein');
      expect(BookReview.suggestedName(null), '');
      expect(BookReview.suggestedName('@example.com'), '');
      expect(
        BookReview.suggestedName('${'x' * 100}@example.com').length,
        BookReview.maxNameLength,
      );
    });
  });

  group('BookReview json', () {
    test('round-trips and trims', () {
      final original = review(name: '  حسين  ', text: '  رأي  ');
      final json = original.toJson();
      expect(json['displayName'], 'حسين');
      expect(json['text'], 'رأي');
      final restored = BookReview.fromJson(json, bookId: 'abc123', uid: 'u1');
      expect(restored.displayName, 'حسين');
      expect(restored.rating, 5);
      expect(restored.createdAt, DateTime.utc(2026, 12, 12));
    });

    test('decode clamps a corrupt rating instead of trusting it', () {
      final restored = BookReview.fromJson(
        <String, dynamic>{'displayName': 'x', 'rating': 99},
        bookId: 'abc123',
        uid: 'u1',
      );
      expect(restored.rating, 5);
      final zero = BookReview.fromJson(
        <String, dynamic>{'displayName': 'x', 'rating': 'five'},
        bookId: 'abc123',
        uid: 'u1',
      );
      expect(zero.rating, 1);
    });
  });
}
