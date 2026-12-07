import 'package:bookly/core/utils/app_string.dart';
import 'package:bookly/features/Home/data/models/book_model/book_model.dart';
import 'package:bookly/features/Home/data/models/book_model/volume_info.dart';
import 'package:bookly/features/Home/presentation/views/widgets/books_list_view_item.dart';
import 'package:bookly/features/Home/presentation/views/widgets/books_view_details_section.dart';
import 'package:bookly/features/Home/presentation/views/widgets/custom_button_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const emptyAuthorNoPreviewBook = BookModel(
    id: 'test-1',
    volumeInfo: VolumeInfo(
      title: 'Test Book',
      authors: <String>[],
      imageLinks: null,
      previewLink: null,
    ),
  );

  testWidgets('BooksListViewItem renders safely when authors is empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BooksListViewItem(
            screenWidth: 400,
            screenHeight: 800,
            bookModel: emptyAuthorNoPreviewBook,
          ),
        ),
      ),
    );

    expect(find.text('Test Book'), findsOneWidget);
    expect(find.text(''), findsOneWidget);
  });

  testWidgets(
    'BooksViewDetailsSection and CustomButtonAction handle empty authors and null previewLink',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BooksViewDetailsSection(
                screenWidth: 400,
                bookModel: emptyAuthorNoPreviewBook,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test Book'), findsOneWidget);
      expect(find.text(AppString.notAvailable), findsOneWidget);

      await tester.ensureVisible(find.text(AppString.notAvailable));
      await tester.tap(find.text(AppString.notAvailable));
      await tester.pump();
    },
  );

  testWidgets(
    'CustomButtonAction shows Preview label when previewLink is present',
    (WidgetTester tester) async {
      const bookWithPreview = BookModel(
        id: 'test-2',
        volumeInfo: VolumeInfo(
          title: 'Previewable Book',
          authors: <String>['Jane Doe'],
          imageLinks: null,
          previewLink: 'https://books.google.com/books?id=test-2',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CustomButtonAction(bookModel: bookWithPreview)),
        ),
      );

      expect(find.text(AppString.preview), findsOneWidget);
    },
  );
}
