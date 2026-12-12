import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:raff/features/Library/data/models/custom_shelf.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Reader/data/page_highlight.dart';
import 'package:raff/features/Sync/data/sync_merge.dart';

/// Optional account + cloud sync (guest-first).
///
/// The app is fully usable signed out. Every call is guarded: when the
/// Firebase dart-defines are absent, Firebase failed to initialize, the
/// owner has not enabled Email/Password auth + Firestore in the console,
/// or the network is down, methods return an honest failure string key
/// instead of throwing. Data lives under `users/{uid}` only, protected by
/// the owner-only rules in `firestore.rules`.
class CloudSyncService {
  bool _persistenceReady = false;

  /// True only when Firebase actually initialized (defines present).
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

  Future<void> _ensurePersistence() async {
    if (_persistenceReady || !isAvailable) return;
    try {
      // Offline queue: writes made offline sync when connectivity returns.
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
    } catch (error) {
      if (kDebugMode) debugPrint('CloudSync persistence skipped: $error');
    }
    _persistenceReady = true;
  }

  /// Returns null on success, or an error key: 'unavailable',
  /// 'invalid-email', 'weak-password', 'email-in-use', 'wrong-credentials',
  /// 'network', 'unknown'.
  Future<String?> signUp(String email, String password) async {
    if (!isAvailable) return 'unavailable';
    try {
      await _ensurePersistence();
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _authErrorKey(e.code);
    } catch (_) {
      return 'unknown';
    }
  }

  Future<String?> signIn(String email, String password) async {
    if (!isAvailable) return 'unavailable';
    try {
      await _ensurePersistence();
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _authErrorKey(e.code);
    } catch (_) {
      return 'unknown';
    }
  }

  Future<void> signOut() async {
    if (!isAvailable) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Signing out must never crash the shelf.
    }
  }

  String _authErrorKey(String code) {
    switch (code) {
      case 'invalid-email':
        return 'invalid-email';
      case 'weak-password':
        return 'weak-password';
      case 'email-already-in-use':
        return 'email-in-use';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'wrong-credentials';
      case 'network-request-failed':
        return 'network';
      case 'operation-not-allowed':
        return 'unavailable';
      default:
        return 'unknown';
    }
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  /// Pulls the cloud copy, merges last-write-wins with [localBooks] /
  /// [localShelves] / [localGoal], pushes the merged result back, and
  /// returns it for the caller to apply locally. Returns null on any
  /// failure (signed out, console not enabled yet, offline first run).
  Future<
    ({
      List<FavoriteBook> books,
      List<CustomShelf> shelves,
      int yearlyGoal,
      List<PageHighlight> highlights,
    })?
  >
  syncNow({
    required List<FavoriteBook> localBooks,
    required List<CustomShelf> localShelves,
    required int localGoal,
    List<PageHighlight> localHighlights = const <PageHighlight>[],
  }) async {
    final user = currentUser;
    if (!isAvailable || user == null) return null;
    try {
      await _ensurePersistence();
      final doc = _userDoc(user.uid);
      final snapshot = await doc.get();
      final data = snapshot.data() ?? const <String, dynamic>{};
      final remoteBooks = _decodeBooks(data['books']);
      final remoteShelves = _decodeShelves(data['shelves']);
      final remoteGoal = data['yearlyGoal'] is int
          ? data['yearlyGoal'] as int
          : 0;
      final mergedBooks = SyncMerge.books(localBooks, remoteBooks);
      final mergedShelves = SyncMerge.shelves(localShelves, remoteShelves);
      final mergedGoal = SyncMerge.yearlyGoal(localGoal, remoteGoal);
      // Reading position rides inside each book (progressPage); page
      // highlights/notes sync alongside under their own key. Payloads
      // from older builds simply have no such key, so local highlights
      // survive the union untouched.
      final mergedHighlights = SyncMerge.highlights(
        localHighlights,
        _decodeHighlights(data['readerHighlights']),
      );
      await doc.set(<String, dynamic>{
        'books': mergedBooks.map((b) => b.toJson()).toList(),
        'shelves': mergedShelves.map((s) => s.toJson()).toList(),
        'yearlyGoal': mergedGoal,
        'readerHighlights': mergedHighlights.map((h) => h.toJson()).toList(),
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
      return (
        books: mergedBooks,
        shelves: mergedShelves,
        yearlyGoal: mergedGoal,
        highlights: mergedHighlights,
      );
    } catch (error) {
      if (kDebugMode) debugPrint('CloudSync syncNow failed: $error');
      return null;
    }
  }

  List<FavoriteBook> _decodeBooks(Object? raw) {
    if (raw is! List) return const <FavoriteBook>[];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (m) =>
              FavoriteBook.fromJson(m.map((k, v) => MapEntry(k.toString(), v))),
        )
        .where((b) => b.id.isNotEmpty)
        .toList();
  }

  List<PageHighlight> _decodeHighlights(Object? raw) {
    if (raw is! List) return const <PageHighlight>[];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (m) => PageHighlight.fromJson(
            m.map((k, v) => MapEntry(k.toString(), v)),
          ),
        )
        .where((h) => h.id.isNotEmpty && h.bookId.isNotEmpty)
        .toList();
  }

  List<CustomShelf> _decodeShelves(Object? raw) {
    if (raw is! List) return const <CustomShelf>[];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (m) =>
              CustomShelf.fromJson(m.map((k, v) => MapEntry(k.toString(), v))),
        )
        .where((s) => s.id.isNotEmpty && s.name.isNotEmpty)
        .toList();
  }

  /// Deletes the synced document, then the auth account itself.
  /// Returns null on success or an error key ('unavailable',
  /// 'requires-recent-login', 'unknown'). Local shelf data is untouched;
  /// erasing that stays the separate settings reset.
  Future<String?> deleteAccount() async {
    final user = currentUser;
    if (!isAvailable || user == null) return 'unavailable';
    try {
      await _userDoc(user.uid).delete();
      await user.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code == 'requires-recent-login'
          ? 'requires-recent-login'
          : 'unknown';
    } catch (_) {
      return 'unknown';
    }
  }
}
