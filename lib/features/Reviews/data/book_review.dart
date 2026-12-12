import 'package:equatable/equatable.dart';

/// A real reader review, stored at `reviews/{bookId}/items/{uid}` — one
/// review per signed-in user per book, publicly readable, writable only
/// by its owner (see firestore.rules). There are no seeded, imported or
/// averaged-from-elsewhere ratings anywhere in Raff: every number shown
/// comes from documents like this one, or is not shown at all.
class BookReview extends Equatable {
  const BookReview({
    required this.bookId,
    required this.uid,
    required this.displayName,
    required this.rating,
    this.text = '',
    this.createdAt,
    this.updatedAt,
  });

  static const int maxTextLength = 1000;
  static const int maxNameLength = 60;

  final String bookId;
  final String uid;

  /// Name the reviewer chose to show publicly (never their full email
  /// unless they typed it themselves).
  final String displayName;

  /// 1–5 stars.
  final int rating;
  final String text;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isValid =>
      isValidBookId(bookId) &&
      uid.isNotEmpty &&
      displayName.trim().isNotEmpty &&
      displayName.trim().length <= maxNameLength &&
      rating >= 1 &&
      rating <= 5 &&
      text.trim().length <= maxTextLength;

  /// Reviews key on the real Google Books volume id. A book without one
  /// (or with characters Firestore paths cannot carry) simply has no
  /// reviews section data — never a made-up key.
  static bool isValidBookId(String? bookId) =>
      bookId != null && RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(bookId);

  /// Default public name from the account email: the part before `@`,
  /// so a full email is never published by accident. Editable in the form.
  static String suggestedName(String? email) {
    final local = (email ?? '').split('@').first.trim();
    if (local.isEmpty) return '';
    return local.length > maxNameLength
        ? local.substring(0, maxNameLength)
        : local;
  }

  factory BookReview.fromJson(
    Map<String, dynamic> json, {
    required String bookId,
    required String uid,
  }) {
    final rating = json['rating'] is int ? json['rating'] as int : 0;
    return BookReview(
      bookId: bookId,
      uid: uid,
      displayName: json['displayName'] as String? ?? '',
      rating: rating < 1 ? 1 : (rating > 5 ? 5 : rating),
      text: json['text'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'bookId': bookId,
    'uid': uid,
    'displayName': displayName.trim(),
    'rating': rating,
    'text': text.trim(),
    'createdAt': createdAt?.toUtc().toIso8601String(),
    'updatedAt': updatedAt?.toUtc().toIso8601String(),
  };

  BookReview copyWith({
    String? displayName,
    int? rating,
    String? text,
    DateTime? updatedAt,
  }) => BookReview(
    bookId: bookId,
    uid: uid,
    displayName: displayName ?? this.displayName,
    rating: rating ?? this.rating,
    text: text ?? this.text,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => <Object?>[
    bookId,
    uid,
    displayName,
    rating,
    text,
    createdAt,
    updatedAt,
  ];
}

/// Aggregate over real reviews only. [average] is null when there are no
/// reviews, so the UI shows an honest empty state instead of 0.0 stars.
class ReviewStats extends Equatable {
  const ReviewStats({
    required this.count,
    required this.average,
    required this.distribution,
  });

  factory ReviewStats.fromReviews(List<BookReview> reviews) {
    if (reviews.isEmpty) {
      return const ReviewStats(
        count: 0,
        average: null,
        distribution: <int, int>{},
      );
    }
    final distribution = <int, int>{};
    var total = 0;
    for (final review in reviews) {
      total += review.rating;
      distribution[review.rating] = (distribution[review.rating] ?? 0) + 1;
    }
    return ReviewStats(
      count: reviews.length,
      average: total / reviews.length,
      distribution: distribution,
    );
  }

  final int count;
  final double? average;

  /// Star value (1–5) → how many reviews gave it.
  final Map<int, int> distribution;

  @override
  List<Object?> get props => <Object?>[count, average, distribution];
}
