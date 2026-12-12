import 'package:raff/features/Library/data/models/custom_shelf.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Reader/data/page_highlight.dart';

/// Pure last-write-wins merge for optional cloud sync.
///
/// Per book/shelf id, the record with the newer `updatedAt` wins; a record
/// with no timestamp loses to one that has it, and exact ties keep local.
/// Nothing is ever dropped just for being absent on one side, so signing
/// in on a second device unions both shelves instead of erasing either.
abstract final class SyncMerge {
  static List<FavoriteBook> books(
    List<FavoriteBook> local,
    List<FavoriteBook> remote,
  ) {
    final byId = <String, FavoriteBook>{for (final b in local) b.id: b};
    for (final candidate in remote) {
      final current = byId[candidate.id];
      if (current == null || _isNewer(candidate.updatedAt, current.updatedAt)) {
        byId[candidate.id] = candidate;
      }
    }
    final merged = byId.values.toList()
      ..sort((a, b) {
        final at = a.updatedAt;
        final bt = b.updatedAt;
        if (at == null && bt == null) return 0;
        if (at == null) return 1;
        if (bt == null) return -1;
        return bt.compareTo(at);
      });
    return merged;
  }

  static List<CustomShelf> shelves(
    List<CustomShelf> local,
    List<CustomShelf> remote,
  ) {
    final byId = <String, CustomShelf>{for (final s in local) s.id: s};
    for (final candidate in remote) {
      final current = byId[candidate.id];
      if (current == null || _isNewer(candidate.updatedAt, current.updatedAt)) {
        byId[candidate.id] = candidate;
      }
    }
    return byId.values.toList();
  }

  /// Highlights merge per id like books; tombstones ([PageHighlight.deleted])
  /// participate so a deletion on one device wins over a stale live copy
  /// instead of the highlight resurrecting.
  static List<PageHighlight> highlights(
    List<PageHighlight> local,
    List<PageHighlight> remote,
  ) {
    final byId = <String, PageHighlight>{for (final h in local) h.id: h};
    for (final candidate in remote) {
      final current = byId[candidate.id];
      if (current == null || _isNewer(candidate.updatedAt, current.updatedAt)) {
        byId[candidate.id] = candidate;
      }
    }
    return byId.values.toList();
  }

  /// A goal set on either side survives; when both are set the larger
  /// (more recently raised in practice) wins rather than silently zeroing.
  static int yearlyGoal(int local, int remote) =>
      local > remote ? local : remote;

  static bool _isNewer(DateTime? candidate, DateTime? current) {
    if (candidate == null) return false;
    if (current == null) return true;
    return candidate.isAfter(current);
  }
}
