import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Onboarding/presentation/views/onboarding_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('new product strings exist in Arabic and English', () {
    const ar = AppStrings(true);
    const en = AppStrings(false);
    expect(ar.onboardingStart, isNotEmpty);
    expect(en.onboardingStart, 'Start reading');
    expect(ar.librarySearchHint, isNot(en.librarySearchHint));
    expect(en.reminderContinueBody('Dune'), contains('Dune'));
    expect(ar.bookmarkPage(12), contains('12'));
    expect(en.sessionMinutes(5), contains('5'));
  });

  test('resetAll erases shelf data and persisted keys', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final cubit = FavoritesCubit(preferences);
    await preferences.setString(FavoritesCubit.storageKey, '[]');
    await preferences.setInt(FavoritesCubit.goalKey, 12);
    await cubit.resetAll();
    expect(cubit.state.books, isEmpty);
    expect(cubit.state.shelves, isEmpty);
    expect(cubit.state.yearlyGoal, 0);
    expect(preferences.getString(FavoritesCubit.storageKey), isNull);
    expect(preferences.getInt(FavoritesCubit.goalKey), isNull);
    await cubit.close();
  });

  test('progress fraction uses real page count only', () {
    const book = FavoriteBook(
      id: '1',
      title: 'T',
      pageCount: 200,
      progressPage: 50,
    );
    expect(book.progressFraction, 0.25);
    const unknown = FavoriteBook(id: '2', title: 'T', progressPage: 50);
    expect(unknown.progressFraction, isNull);
  });

  testWidgets('onboarding renders first page with skip and next', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    if (!getIt.isRegistered<SharedPreferences>()) {
      getIt.registerSingleton<SharedPreferences>(preferences);
    }
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        supportedLocales: <Locale>[Locale('ar'), Locale('en')],
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: OnboardingView(),
      ),
    );
    await tester.pump();
    expect(find.text('تخطّي'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('رفّك اللي شايل كل كتبك'), findsOneWidget);
  });
}
