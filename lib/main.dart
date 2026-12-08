import 'package:raff/bloc_observer.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/localization/locale_cubit.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_theme.dart';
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
          create: (context) => FeaturedBooksCubit(homeRepo)..getFeaturedBooks(),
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
            theme: AppTheme.dark,
          );
        },
      ),
    );
  }
}
