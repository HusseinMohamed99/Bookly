import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Reader/data/page_highlight.dart';
import 'package:raff/features/Reader/data/reader_theme.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:raff/features/Sync/data/sync_merge.dart';
import 'package:shared_preferences/shared_preferences.dart';

PageHighlight highlight(
  String id, {
  String bookId = 'book-1',
  int page = 10,
  String quote = 'جملة جميلة',
  String note = '',
  bool deleted = false,
  DateTime? updatedAt,
}) => PageHighlight(
  id: id,
  bookId: bookId,
  page: page,
  quote: quote,
  note: note,
  deleted: deleted,
  createdAt: DateTime(2026, 12, 1),
  updatedAt: updatedAt ?? DateTime(2026, 12, 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('reader settings persistence', () {
    test('theme and line spacing persist and restore', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      expect(cubit.state.readerTheme, ReaderTheme.night);
      expect(cubit.state.readerLineSpacing, ReaderLineSpacing.normal);

      await cubit.setReaderTheme(ReaderTheme.sepia);
      await cubit.setReaderLineSpacing(ReaderLineSpacing.relaxed);
      await cubit.setReaderFontSize(21);

      final restored = SettingsCubit(prefs);
      addTearDown(restored.close);
      expect(restored.state.readerTheme, ReaderTheme.sepia);
      expect(restored.state.readerLineSpacing, ReaderLineSpacing.relaxed);
      expect(restored.state.readerFontSize, 21);
    });

    test('line spacing clamps and unknown theme falls back to night', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SettingsCubit.readerLineSpacingKey: 99.0,
        SettingsCubit.readerThemeKey: 'neon',
      });
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      expect(cubit.state.readerLineSpacing, 2.4);
      expect(cubit.state.readerTheme, ReaderTheme.night);

      await cubit.setReaderLineSpacing(0.5);
      expect(cubit.state.readerLineSpacing, 1.2);
    });
  });

  group('PageHighlight model', () {
    test('json round-trips every field', () {
      final original = highlight(
        'h1',
        page: 42,
        note: 'ملاحظة',
        updatedAt: DateTime.utc(2026, 12, 12, 10),
      ).copyWith(colorIndex: 2);
      final restored = PageHighlight.fromJson(original.toJson());
      expect(restored, original);
    });

    test('decode clamps page and colour, tolerates junk', () {
      final decoded = PageHighlight.fromJson(<String, dynamic>{
        'id': 'h1',
        'bookId': 'b',
        'page': -5,
        'colorIndex': 99,
      });
      expect(decoded.page, 0);
      expect(decoded.colorIndex, PageHighlight.colorCount - 1);
      expect(decoded.quote, isEmpty);
    });

    test('validation needs a quote or a note and respects caps', () {
      expect(highlight('h1').isValid, isTrue);
      expect(highlight('h1', quote: '', note: 'فكرة').isValid, isTrue);
      expect(highlight('h1', quote: '  ', note: '').isValid, isFalse);
      expect(highlight('h1', page: -1).isValid, isFalse);
      expect(
        highlight(
          'h1',
          quote: 'x' * (PageHighlight.maxQuoteLength + 1),
        ).isValid,
        isFalse,
      );
    });
  });

  group('ReaderHighlightsStore', () {
    test('upsert, per-book filter, page order, tombstone delete', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final store = ReaderHighlightsStore(prefs);

      expect(await store.upsert(highlight('h2', page: 30)), isTrue);
      expect(await store.upsert(highlight('h1', page: 5)), isTrue);
      expect(
        await store.upsert(highlight('h3', bookId: 'other', page: 1)),
        isTrue,
      );
      expect(
        await store.upsert(highlight('bad', quote: '', note: '')),
        isFalse,
      );

      expect(store.forBook('book-1').map((h) => h.id), <String>['h1', 'h2']);
      expect(store.forBook('other').single.id, 'h3');

      // Editing replaces in place instead of duplicating.
      await store.upsert(highlight('h1', page: 6, note: 'معدّلة'));
      expect(store.forBook('book-1').length, 2);
      expect(store.forBook('book-1').first.note, 'معدّلة');

      await store.remove('h1');
      expect(store.forBook('book-1').map((h) => h.id), <String>['h2']);
      // Tombstone is retained for sync merge, not erased.
      expect(store.loadAll().singleWhere((h) => h.id == 'h1').deleted, isTrue);
    });
  });

  group('highlights export text', () {
    test('arabic export is page-sorted with quote and note', () {
      final text = buildHighlightsExport(
        title: 'كتاب',
        author: 'مؤلف',
        isArabic: true,
        highlights: <PageHighlight>[
          highlight('h2', page: 30, quote: 'ثانية'),
          highlight('h1', page: 5, quote: 'أولى', note: 'لمستني'),
          highlight('h3', page: 9, deleted: true),
        ],
      );
      expect(text, contains('علاماتي من رفّ'));
      expect(text, contains('كتاب — مؤلف'));
      expect(text.indexOf('صفحة 5'), lessThan(text.indexOf('صفحة 30')));
      expect(text, contains('«أولى»'));
      expect(text, contains('📝 لمستني'));
      expect(text, isNot(contains('صفحة 9')));
    });

    test('english export and empty list stay honest', () {
      final text = buildHighlightsExport(
        title: 'Book',
        author: '',
        isArabic: false,
        highlights: const <PageHighlight>[],
      );
      expect(text, contains('My highlights from Raff'));
      expect(text, contains('Book'));
      expect(text, isNot(contains('Page')));
    });
  });

  group('SyncMerge.highlights', () {
    test('unions both sides, newer wins, tombstone beats stale copy', () {
      final local = <PageHighlight>[
        highlight('h1', note: 'local', updatedAt: DateTime(2026, 12, 10)),
        highlight('h2', updatedAt: DateTime(2026, 12, 10)),
      ];
      final remote = <PageHighlight>[
        highlight(
          'h1',
          note: 'remote newer',
          updatedAt: DateTime(2026, 12, 11),
        ),
        highlight('h2', deleted: true, updatedAt: DateTime(2026, 12, 11)),
        highlight('h3', updatedAt: DateTime(2026, 12, 9)),
      ];
      final merged = SyncMerge.highlights(local, remote);
      expect(merged.map((h) => h.id).toSet(), <String>{'h1', 'h2', 'h3'});
      expect(merged.singleWhere((h) => h.id == 'h1').note, 'remote newer');
      expect(merged.singleWhere((h) => h.id == 'h2').deleted, isTrue);
    });

    test('older remote never overwrites newer local', () {
      final merged = SyncMerge.highlights(
        <PageHighlight>[
          highlight('h1', note: 'new', updatedAt: DateTime(2026, 12, 11)),
        ],
        <PageHighlight>[
          highlight('h1', note: 'old', updatedAt: DateTime(2026, 12, 10)),
        ],
      );
      expect(merged.single.note, 'new');
    });
  });
}
