import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_model/volume_info.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_home_repo.dart';

BookModel pagedBook(String id, int pages) => BookModel(
  id: id,
  volumeInfo: VolumeInfo(
    title: 'Book $id',
    authors: const <String>['Author'],
    categories: const <String>['Fiction'],
    imageLinks: null,
    pageCount: pages,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Library full package', () {
    late SharedPreferences preferences;
    late FavoritesCubit cubit;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      preferences = await SharedPreferences.getInstance();
      cubit = FavoritesCubit(preferences);
    });

    tearDown(() async {
      await cubit.close();
    });

    test('progress marks reading, finishing at page count, streak', () async {
      await cubit.toggle(pagedBook('1', 100));
      await cubit.setProgress('1', 40);
      var book = cubit.state.byId('1')!;
      expect(book.status, BookStatus.reading);
      expect(book.progressFraction, 0.4);
      expect(cubit.state.streakDays, 1);

      await cubit.setProgress('1', 150);
      book = cubit.state.byId('1')!;
      expect(book.progressPage, 100);
      expect(book.status, BookStatus.finished);
      expect(book.finishedAt, isNotNull);
      expect(cubit.state.finishedThisYear, 1);
    });

    test('custom shelves, note and personal rating persist', () async {
      await cubit.toggle(fakeBook('2'));
      await cubit.createShelf('رمضان');
      final shelf = cubit.state.shelves.single;
      await cubit.toggleBookShelf('2', shelf.id);
      await cubit.setNote('2', 'أقرأه بعد الفجر');
      await cubit.setPersonalRating('2', 5);

      final restored = FavoritesCubit(preferences);
      addTearDown(restored.close);
      expect(restored.state.shelves.single.name, 'رمضان');
      expect(restored.state.booksOnShelf(shelf.id).single.id, '2');
      expect(restored.state.byId('2')!.note, 'أقرأه بعد الفجر');
      expect(restored.state.byId('2')!.personalRating, 5);

      await cubit.deleteShelf(shelf.id);
      expect(cubit.state.shelves, isEmpty);
      expect(cubit.state.byId('2')!.shelfIds, isEmpty);
      expect(cubit.state.totalCount, 1);
    });

    test('goal and continue-reading snapshot', () async {
      await cubit.setYearlyGoal(12);
      await cubit.markOpened(pagedBook('3', 200));
      expect(cubit.state.yearlyGoal, 12);
      expect(cubit.state.continueBook!.id, '3');
      expect(cubit.state.totalCount, 0);
    });

    test('backup export/import round-trip, garbage rejected', () async {
      await cubit.toggle(pagedBook('4', 50));
      await cubit.createShelf('شغل');
      await cubit.setYearlyGoal(6);
      final backup = cubit.exportJson();

      await cubit.remove('4');
      expect(cubit.state.totalCount, 0);
      expect(await cubit.importJson('not json'), isFalse);
      expect(await cubit.importJson(backup), isTrue);
      expect(cubit.state.totalCount, 1);
      expect(cubit.state.shelves.single.name, 'شغل');
      expect(cubit.state.yearlyGoal, 6);
    });
  });
}
