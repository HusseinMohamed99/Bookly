import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/view_model/newest_book_cubit/newest_book_cubit.dart';
import 'package:raff/features/Home/presentation/view_model/newest_book_cubit/newest_book_state.dart';
import 'package:raff/features/Home/presentation/views/widgets/books_list_view_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewestListView extends StatelessWidget {
  const NewestListView({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocBuilder<NewestBookCubit, NewestBookState>(
      builder: (context, state) {
        if (state is NewestBookSuccess) {
          if (state.books.isEmpty) {
            return ShelfEmptyView(message: strings.emptyShelf);
          }
          return Column(
            children: <Widget>[
              if (state.fromCache) CacheBanner(cachedAt: state.cachedAt),
              ...state.books.map((book) => BooksListViewItem(bookModel: book)),
              if (state.hasMore || state.loadMoreError != null)
                LoadMoreButton(
                  loading: state.loadingMore,
                  error: state.loadMoreError,
                  onPressed: () => context.read<NewestBookCubit>().loadMore(),
                ),
            ],
          );
        }
        if (state is NewestBookFailure) {
          return ShelfErrorView(
            message: state.message,
            onRetry: () => context.read<NewestBookCubit>().getNewestBooks(
              forceRefresh: true,
            ),
          );
        }
        return const ShelfShimmer(horizontal: false);
      },
    );
  }
}
