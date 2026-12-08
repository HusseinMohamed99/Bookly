import 'package:raff/bloc_observer.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/localization/locale_cubit.dart';
import 'package:raff/core/utils/app_router.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/service_locator.dart';
import 'package:raff/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_cubit.dart';
import 'package:raff/features/Home/presentation/view_model/newest_book_cubit/newest_book_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  setupLocator(preferences);
  Bloc.observer = MyBlocObserver();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = getIt.get<SharedPreferences>();
    final homeRepo = getIt.get<HomeRepoImpl>();
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<LocaleCubit>(
          create: (context) => LocaleCubit(preferences),
        ),
        BlocProvider<FeaturedBooksCubit>(
          create: (context) =>
              FeaturedBooksCubit(homeRepo)..getFeaturedBooks(),
        ),
        BlocProvider<NewestBookCubit>(
          create: (context) => NewestBookCubit(homeRepo)..getNewestBooks(),
        ),
        BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(homeRepo, preferences),
        ),
        BlocProvider<FavoritesCubit>(
          create: (context) => FavoritesCubit(preferences),
        ),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp.router(
            routerConfig: AppRouter.router,
            debugShowCheckedModeBanner: false,
            title: const AppStrings(true).appTitle,
            locale: locale,
            supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: _nightShelfTheme(),
          );
        },
      ),
    );
  }

  ThemeData _nightShelfTheme() {
    // Alexandria/Amiri are deferred binary assets; the platform default
    // family is used until the owner adds the font files.
    const colorScheme = ColorScheme.dark(
      primary: ColorManager.coral,
      onPrimary: ColorManager.navy,
      secondary: ColorManager.amber,
      onSecondary: ColorManager.navy,
      surface: ColorManager.navyLight,
      onSurface: ColorManager.cream,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ColorManager.navy,
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: ColorManager.cream),
        bodyMedium: TextStyle(color: ColorManager.cream),
        bodySmall: TextStyle(color: ColorManager.muted),
        titleLarge: TextStyle(color: ColorManager.cream),
        titleMedium: TextStyle(color: ColorManager.cream),
        labelLarge: TextStyle(color: ColorManager.cream),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: ColorManager.navyLight,
        indicatorColor: ColorManager.coral,
        labelTextStyle: WidgetStatePropertyAll<TextStyle>(
          TextStyle(color: ColorManager.cream, fontWeight: FontWeight.w700),
        ),
        iconTheme: WidgetStatePropertyAll<IconThemeData>(
          IconThemeData(color: ColorManager.cream),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: ColorManager.navyCard,
        selectedColor: ColorManager.coral,
        labelStyle: TextStyle(color: ColorManager.cream),
        side: BorderSide(color: ColorManager.wood),
      ),
    );
  }
}
