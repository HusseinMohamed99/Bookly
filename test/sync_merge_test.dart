import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Library/data/models/custom_shelf.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Sync/data/sync_merge.dart';

FavoriteBook book(String id, {DateTime? updatedAt, String? note}) =>
    FavoriteBook(id: id, title: 'Book $id', note: note, updatedAt: updatedAt);

void main() {
  group('SyncMerge.books (last-write-wins)', () {
    test('unions books present on only one side', () {
      final merged = SyncMerge.books(
        <FavoriteBook>[book('a')],
        <FavoriteBook>[book('b')],
      );
      expect(merged.map((b) => b.id).toSet(), <String>{'a', 'b'});
    });

    test('newer remote record wins, older remote loses', () {
      final local = book('a', updatedAt: DateTime(2026, 12, 10), note: 'local');
      final newerRemote = book(
        'a',
        updatedAt: DateTime(2026, 12, 11),
        note: 'remote',
      );
      expect(
        SyncMerge.books(
          <FavoriteBook>[local],
          <FavoriteBook>[newerRemote],
        ).single.note,
        'remote',
      );
      final olderRemote = book(
        'a',
        updatedAt: DateTime(2026, 12, 9),
        note: 'remote',
      );
      expect(
        SyncMerge.books(
          <FavoriteBook>[local],
          <FavoriteBook>[olderRemote],
        ).single.note,
        'local',
      );
    });

    test('timestamped record beats untimestamped; ties keep local', () {
      final untimestamped = book('a', note: 'old');
      final timestamped = book(
        'a',
        updatedAt: DateTime(2026, 1, 1),
        note: 'new',
      );
      expect(
        SyncMerge.books(
          <FavoriteBook>[untimestamped],
          <FavoriteBook>[timestamped],
        ).single.note,
        'new',
      );
      final tie = DateTime(2026, 12, 10);
      expect(
        SyncMerge.books(
          <FavoriteBook>[book('a', updatedAt: tie, note: 'local')],
          <FavoriteBook>[book('a', updatedAt: tie, note: 'remote')],
        ).single.note,
        'local',
      );
    });
  });

  group('SyncMerge.shelves / yearlyGoal', () {
    test('shelves merge last-write-wins and union', () {
      final merged = SyncMerge.shelves(
        <CustomShelf>[
          CustomShelf(
            id: 's1',
            name: 'Local',
            updatedAt: DateTime(2026, 12, 1),
          ),
        ],
        <CustomShelf>[
          CustomShelf(
            id: 's1',
            name: 'Remote',
            updatedAt: DateTime(2026, 12, 2),
          ),
          const CustomShelf(id: 's2', name: 'Other'),
        ],
      );
      expect(merged.length, 2);
      expect(merged.firstWhere((s) => s.id == 's1').name, 'Remote');
    });

    test('goal never silently zeroes', () {
      expect(SyncMerge.yearlyGoal(12, 0), 12);
      expect(SyncMerge.yearlyGoal(0, 20), 20);
      expect(SyncMerge.yearlyGoal(0, 0), 0);
    });
  });

  test('updatedAt survives JSON round-trip (old backups still parse)', () {
    final original = book('a', updatedAt: DateTime.utc(2026, 12, 10, 12));
    expect(FavoriteBook.fromJson(original.toJson()), original);
    final legacy = FavoriteBook.fromJson(<String, dynamic>{
      'id': 'x',
      'title': 'Legacy',
    });
    expect(legacy.updatedAt, isNull);
  });
}
