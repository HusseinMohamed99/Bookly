import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/core/localization/locale_cubit.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_theme.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:raff/features/Reader/data/reader_theme.dart';
import 'package:raff/features/Settings/presentation/views/settings_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('app theme is dark only', () {
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  test('reader page is always night', () {
    expect(ReaderNightTheme.pageColor, AppColors.navy);
    expect(ReaderNightTheme.textColor, AppColors.cream);
  });

  testWidgets('settings redesign: grouped cards, no theme options', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'raff_theme_mode': 'light', // legacy value must be ignored
    });
    final prefs = await SharedPreferences.getInstance();
    if (!getIt.isRegistered<SharedPreferences>()) {
      setupLocator(prefs);
    }
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(prefs)),
          BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(prefs)),
          BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit(prefs)),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const SettingsView(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('القراءة والنتائج'), findsOneWidget);
    expect(find.text('حجم خط القارئ'), findsOneWidget);
    expect(find.text('لغة النتائج'), findsOneWidget);
    // No light/system theme choices anywhere.
    expect(find.text('نهاري'), findsNothing);
    expect(find.text('حسب الجهاز'), findsNothing);
    expect(find.text('المظهر'), findsNothing);
    expect(find.text('لون الصفحة'), findsNothing);
    expect(find.text('ورقي'), findsNothing);
    expect(find.text('فاتح'), findsNothing);
    // No giant outlined-button stack.
    expect(find.byType(OutlinedButton), findsNothing);

    await tester.scrollUntilVisible(
      find.text('التنبيهات'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('تذكير قراءة يومي'), findsOneWidget);
    expect(find.text('اقتباس اليوم'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('مسح الكاش'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('لغة التطبيق'), findsOneWidget);
    expect(find.text('حدّث ويدجت الشاشة الرئيسية'), findsOneWidget);
  });
}
