import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:raff/features/Reviews/data/book_review.dart';

/// Real reviews/ratings on Firestore: `reviews/{bookId}/items/{uid}`.
///
/// Guests can read; only a signed-in user can write, and only their own
/// document (enforced again by firestore.rules — the owner must publish
/// the updated rules, see FIREBASE_SYNC.md). Every call is guarded like
/// cloud sync: Firebase not configured/initialized, signed out, or the
/// rules not published yet all surface as honest error keys, never a
/// crash and never a fake rating.
class ReviewsService {
  bool get isAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  User? get currentUser {
    if (!isAvailable) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authChanges {
    if (!isAvailable) return const Stream<User?>.empty();
    try {
      return FirebaseAuth.instance.authStateChanges();
    } catch (_) {
      return const Stream<User?>.empty();
    }
  }

  CollectionReference<Map<String, dynamic>> _items(String bookId) =>
      FirebaseFirestore.instance
          .collection('reviews')
          .doc(bookId)
          .collection('items');

  /// Live reviews for one book, newest first. Empty stream when Firebase
  /// is unavailable or the book has no real volume id; stream errors
  /// (e.g. rules not published yet) reach the UI as an honest failure.
  Stream<List<BookReview>> watchReviews(String? bookId) {
    if (!isAvailable || !BookReview.isValidBookId(bookId)) {
      return const Stream<List<BookReview>>.empty();
    }
    return _items(bookId!).snapshots().map((snapshot) {
      final reviews =
          snapshot.docs
              .map(
                (doc) => BookReview.fromJson(
                  doc.data(),
                  bookId: bookId,
                  uid: doc.id,
                ),
              )
              .where((review) => review.displayName.trim().isNotEmpty)
              .toList()
            ..sort((a, b) {
              final at = a.updatedAt ?? a.createdAt;
              final bt = b.updatedAt ?? b.createdAt;
              if (at == null && bt == null) return 0;
              if (at == null) return 1;
              if (bt == null) return -1;
              return bt.compareTo(at);
            });
      return reviews;
    });
  }

  /// Creates or updates the signed-in user's own review. Returns null on
  /// success or an error key: 'unavailable', 'signed-out', 'invalid',
  /// 'unknown'.
  Future<String?> upsertReview({
    required String? bookId,
    required String displayName,
    required int rating,
    required String text,
    DateTime? createdAt,
  }) async {
    if (!isAvailable) return 'unavailable';
    final user = currentUser;
    if (user == null) return 'signed-out';
    final now = DateTime.now().toUtc();
    final review = BookReview(
      bookId: bookId ?? '',
      uid: user.uid,
      displayName: displayName.trim(),
      rating: rating,
      text: text.trim(),
      createdAt: createdAt ?? now,
      updatedAt: now,
    );
    if (!review.isValid) return 'invalid';
    try {
      await _items(review.bookId).doc(user.uid).set(review.toJson());
      return null;
    } catch (error) {
      if (kDebugMode) debugPrint('Reviews upsert failed: $error');
      return 'unknown';
    }
  }

  /// Deletes the signed-in user's own review for [bookId].
  Future<String?> deleteReview(String? bookId) async {
    if (!isAvailable) return 'unavailable';
    final user = currentUser;
    if (user == null) return 'signed-out';
    if (!BookReview.isValidBookId(bookId)) return 'invalid';
    try {
      await _items(bookId!).doc(user.uid).delete();
      return null;
    } catch (error) {
      if (kDebugMode) debugPrint('Reviews delete failed: $error');
      return 'unknown';
    }
  }

  /// Flags someone else's review for the owner to look at. Reports are
  /// create-only for the reporter and readable by nobody from the app
  /// (owner reviews them in the Firebase console).
  Future<String?> reportReview({
    required String? bookId,
    required String reviewUid,
    required String reason,
  }) async {
    if (!isAvailable) return 'unavailable';
    final user = currentUser;
    if (user == null) return 'signed-out';
    if (!BookReview.isValidBookId(bookId) ||
        reviewUid.isEmpty ||
        reviewUid == user.uid ||
        reason.trim().isEmpty ||
        reason.trim().length > 500) {
      return 'invalid';
    }
    try {
      await FirebaseFirestore.instance.collection('reports').add(
        <String, dynamic>{
          'bookId': bookId,
          'reviewUid': reviewUid,
          'reporterUid': user.uid,
          'reason': reason.trim(),
          'createdAt': DateTime.now().toUtc().toIso8601String(),
        },
      );
      return null;
    } catch (error) {
      if (kDebugMode) debugPrint('Reviews report failed: $error');
      return 'unknown';
    }
  }
}
