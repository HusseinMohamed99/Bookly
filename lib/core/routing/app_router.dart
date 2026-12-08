import 'package:raff/core/services/service_locator.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:raff/features/Home/presentation/view_model/similar_books_cubit/similar_books_cubit.dart';
import 'package:raff/features/Home/presentation/views/book_details_view.dart';
import 'package:raff/features/Home/presentation/views/home_view.dart';
import 'package:raff/features/Search/presentation/views/search_view.dart';
import 'package:raff/features/Splash/presentation/views/splash_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

abstract class AppRouter {
  static const homeView = '/homeView';
  static const bookDetailsView = '/bookDetailsView';
  static const searchView = '/searchView';

  static final router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (context, state) => const SplashView()),
      GoRoute(path: homeView, builder: (context, state) => const HomeView()),
      GoRoute(
        path: bookDetailsView,
        builder: (context, state) => BlocProvider<SimilarBooksCubit>(
          create: (context) => SimilarBooksCubit(getIt.get<HomeRepoImpl>()),
          child: BookDetailsView(bookModel: state.extra as BookModel),
        ),
      ),
      GoRoute(
        path: searchView,
        builder: (context, state) => const SearchView(),
      ),
    ],
  );
}
