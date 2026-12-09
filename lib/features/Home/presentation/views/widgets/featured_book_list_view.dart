import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/widgets/book_shelf_row.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_cubit.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeaturedBooksListView extends StatelessWidget {
  const FeaturedBooksListView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocBuilder<FeaturedBooksCubit, FeaturedBooksState>(
      builder: (context, state) {
        if (state is FeaturedBooksLoaded) {
          if (state.books.isEmpty) {
            return ShelfEmptyView(message: strings.emptyShelf);
          }
          return Column(
            children: <Widget>[
              if (state.fromCache) CacheBanner(cachedAt: state.cachedAt),
              BookShelfRow(books: state.books),
              if (state.hasMore || state.loadMoreError != null)
                LoadMoreButton(
                  loading: state.loadingMore,
                  error: state.loadMoreError,
                  onPressed: () =>
                      context.read<FeaturedBooksCubit>().loadMore(),
                ),
            ],
          );
        }
        if (state is FeaturedBooksError) {
          return ShelfErrorView(
            message: state.message,
            onRetry: () => context.read<FeaturedBooksCubit>().getFeaturedBooks(
              forceRefresh: true,
            ),
          );
        }
        return const ShelfShimmer();
      },
    );
  }
}
