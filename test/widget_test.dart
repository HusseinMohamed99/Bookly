import 'package:bookly/core/utils/api_service.dart';
import 'package:bookly/core/utils/app_string.dart';
import 'package:bookly/core/widgets/loading_indicator.dart';
import 'package:bookly/features/Home/data/models/book_model/book_model.dart';
import 'package:bookly/features/Home/data/models/book_model/volume_info.dart';
import 'package:bookly/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:bookly/features/Home/presentation/view_model/featured_books_cubit/featured_books_cubit.dart';
import 'package:bookly/features/Home/presentation/view_model/similar_books_cubit/similar_books_cubit.dart';
import 'package:bookly/features/Home/presentation/view_model/similar_books_cubit/similar_books_state.dart';
import 'package:bookly/features/Home/presentation/views/widgets/books_list_view_item.dart';
import 'package:bookly/features/Home/presentation/views/widgets/books_view_details_section.dart';
import 'package:bookly/features/Home/presentation/views/widgets/custom_book_image.dart';
import 'package:bookly/features/Home/presentation/views/widgets/custom_button_action.dart';
import 'package:bookly/features/Home/presentation/views/widgets/featured_book_list_view.dart';
import 'package:bookly/features/Home/presentation/views/widgets/similar_book_list_view.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  testWidgets(
    'FeaturedBooksListView shows clear error instead of loading when API key is empty',
    (WidgetTester tester) async {
      final cubit = FeaturedBooksCubit(
        HomeRepoImpl(ApiService(Dio(), apiKey: '')),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<FeaturedBooksCubit>.value(
              value: cubit..getFeaturedBooks(),
              child: const FeaturedBooksListView(screenHeight: 800),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AdaptiveIndicator), findsNothing);
      expect(find.textContaining('GOOGLE_BOOKS_API_KEY'), findsOneWidget);

      await cubit.close();
    },
  );

  testWidgets(
    'SimilarBooksListView renders safely with fewer than 10 books and null imageLinks',
    (WidgetTester tester) async {
      final cubit = _StubSimilarBooksCubit(const <BookModel>[
        emptyAuthorNoPreviewBook,
        emptyAuthorNoPreviewBook,
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlocProvider<SimilarBooksCubit>.value(
              value: cubit,
              child: const SimilarBooksListView(screenHeight: 800),
            ),
          ),
        ),
      );

      expect(find.byType(CustomBookImage), findsNWidgets(2));
      await cubit.close();
    },
  );
}

class _StubSimilarBooksCubit extends Cubit<SimilarBooksState>
    implements SimilarBooksCubit {
  _StubSimilarBooksCubit(List<BookModel> books)
    : super(SimilarBooksLoaded(books));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
