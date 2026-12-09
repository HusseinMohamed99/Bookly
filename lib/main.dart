import 'package:raff/bloc_observer.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/localization/locale_cubit.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/services/firebase_service.dart';
import 'package:raff/core/services/remote_config_snapshot.dart';
import 'package:raff/core/services/sentry_service.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/widgets/app_gate.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/theme/app_theme.dart';
import 'package:raff/features/Discovery/presentation/view_model/discovery_cubit/discovery_cubit.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_state.dart';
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
  // Guarded: no-ops (returning false) when the FIREBASE_* dart-defines are
  // absent or initialization fails; the app runs on Remote Config defaults.
  final firebaseService = getIt.get<FirebaseService>();
  await firebaseService.init();
  // Guarded: runs the app directly when SENTRY_DSN is absent.
  await SentryService.runGuarded(
    () => runApp(MyApp(firebaseService: firebaseService)),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.firebaseService});

  /// Optional so tests/previews can pump the app without Firebase; the
  /// gate then stays on Remote Config defaults and never blocks.
  final FirebaseService? firebaseService;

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
              FeaturedBooksCubit(homeRepo, preferences)..getFeaturedBooks(),
        ),
        BlocProvider<NewestBookCubit>(
          create: (context) =>
              NewestBookCubit(homeRepo, preferences)..getNewestBooks(),
        ),
        BlocProvider<SearchCubit>(
          create: (context) => SearchCubit(homeRepo, preferences),
        ),
        BlocProvider<FavoritesCubit>(
          create: (context) => FavoritesCubit(preferences),
        ),
        BlocProvider<SettingsCubit>(
          create: (context) => SettingsCubit(preferences),
        ),
        BlocProvider<DiscoveryCubit>(
          create: (context) => DiscoveryCubit(homeRepo),
        ),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              AppTextStyles.lightMode =
                  settings.themeMode == ThemeMode.light ||
                  (settings.themeMode == ThemeMode.system &&
                      MediaQuery.platformBrightnessOf(context) ==
                          Brightness.light);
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
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: settings.themeMode,
                builder: (context, child) {
                  final service = firebaseService;
                  final app = child ?? const SizedBox.shrink();
                  if (service == null) {
                    return AppGate(
                      snapshot: RemoteConfigSnapshot.defaults,
                      child: app,
                    );
                  }
                  return StreamBuilder<RemoteConfigSnapshot>(
                    stream: service.snapshots,
                    initialData: service.currentSnapshot,
                    builder: (context, snapshot) => AppGate(
                      snapshot: snapshot.data ?? RemoteConfigSnapshot.defaults,
                      child: app,
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
