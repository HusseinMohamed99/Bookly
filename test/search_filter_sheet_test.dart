import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';
import 'package:raff/features/Search/presentation/views/widgets/search_filter_chips.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_home_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SearchCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    cubit = SearchCubit(FakeHomeRepo(), preferences);
  });

  tearDown(() async => cubit.close());

  Future<void> pumpBar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: BlocProvider<SearchCubit>.value(
          value: cubit,
          child: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(20),
              child: SearchFilterChips(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('search screen shows ONE compact filter row, no stacked rails', (
    tester,
  ) async {
    await pumpBar(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('الفلاتر'), findsOneWidget);
    expect(find.text('عربي'), findsOneWidget); // Arabic default summary chip
    expect(find.text('1'), findsOneWidget);
    // The four old stacked groups are not on the screen anymore.
    expect(find.text('المؤلف'), findsNothing);
    expect(find.text('أي لغة'), findsNothing);
    expect(find.text('الأكثر صلة'), findsNothing);
    expect(find.text('أي سنة'), findsNothing);
    expect(tester.getSize(find.byType(SearchFilterChips)).height, 52);
  });

  testWidgets('sheet opens, selecting + apply shows summary chip', (
    tester,
  ) async {
    await pumpBar(tester);
    await tester.tap(find.text('الفلاتر'));
    await tester.pumpAndSettle();
    expect(find.text('ابحث في'), findsOneWidget);
    expect(find.text('سنة النشر'), findsOneWidget);
    expect(find.text('طبّق الفلاتر'), findsOneWidget);

    await tester.ensureVisible(find.text('المؤلف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المؤلف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عربي').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('طبّق الفلاتر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طبّق الفلاتر'));
    await tester.pumpAndSettle();

    expect(cubit.filters.field, SearchField.author);
    expect(cubit.filters.language, 'ar');
    // Summary chips + active count badge on the single row.
    expect(find.text('المؤلف'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    // Second summary chip lives in the scrollable row; scroll it in.
    await tester.drag(find.byType(ListView), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(find.text('عربي'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tapping a summary chip clears only that group.
    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();
    expect(cubit.filters.language, isNull);
    expect(cubit.filters.field, SearchField.author);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('reset in sheet clears all filters on apply', (tester) async {
    await cubit.applyFilters(
      const SearchFilters(
        field: SearchField.title,
        language: 'en',
        sort: SearchSort.newest,
        yearWindow: SearchYearWindow.from2020,
      ),
    );
    await pumpBar(tester);
    expect(find.text('4'), findsOneWidget);

    await tester.tap(find.text('الفلاتر'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('صفّر الكل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صفّر الكل'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('طبّق الفلاتر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طبّق الفلاتر'));
    await tester.pumpAndSettle();

    expect(cubit.filters, const SearchFilters(language: 'ar'));
    expect(find.text('عربي'), findsOneWidget);
    expect(find.text('4'), findsNothing);
  });
}
