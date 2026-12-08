import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_home_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FavoritesCubit', () {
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

    test('toggle adds and removes, counters follow status', () async {
      await cubit.toggle(fakeBook('1'));
      await cubit.toggle(fakeBook('2'));

      expect(cubit.state.totalCount, 2);
      expect(cubit.state.shelfCount, 2);
      expect(cubit.isFavorite(fakeBook('1')), isTrue);

      await cubit.setStatus('1', BookStatus.reading);
      await cubit.setStatus('2', BookStatus.finished);
      expect(cubit.state.shelfCount, 0);
      expect(cubit.state.readingCount, 1);
      expect(cubit.state.finishedCount, 1);

      await cubit.toggle(fakeBook('1'));
      expect(cubit.state.totalCount, 1);
      expect(cubit.state.readingCount, 0);
    });

    test('favorites persist across cubit instances (round-trip)', () async {
      await cubit.toggle(fakeBook('7', title: 'Persisted Book'));
      await cubit.setStatus('7', BookStatus.reading);

      final restored = FavoritesCubit(preferences);
      addTearDown(restored.close);

      expect(restored.state.totalCount, 1);
      final book = restored.state.books.single;
      expect(book.id, '7');
      expect(book.title, 'Persisted Book');
      expect(book.author, 'Author 7');
      expect(book.category, 'Computers');
      expect(book.status, BookStatus.reading);

      // The restored favorite rebuilds a details-ready BookModel.
      final model = book.toBookModel();
      expect(model.id, '7');
      expect(model.volumeInfo.title, 'Persisted Book');
      expect(model.volumeInfo.authors, <String>['Author 7']);
    });

    test('remove updates counters immediately', () async {
      await cubit.toggle(fakeBook('1'));
      await cubit.remove('1');

      expect(cubit.state.books, isEmpty);
      expect(cubit.state.totalCount, 0);
    });
  });
}
