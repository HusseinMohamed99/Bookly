import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/views/widgets/books_list_view_item.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchResultListView extends StatelessWidget {
  const SearchResultListView({super.key, required this.onRecentTap});

  final ValueChanged<String> onRecentTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        if (state is SearchLoading) {
          return const ShelfShimmer(horizontal: false);
        }
        if (state is SearchError) {
          return ShelfErrorView(
            message: state.message,
            onRetry: () => context.read<SearchCubit>().retry(),
          );
        }
        if (state is SearchLoaded) {
          if (state.books.isEmpty) {
            return ShelfEmptyView(message: strings.searchEmpty);
          }
          return Column(
            children: state.books
                .map((book) => BooksListViewItem(bookModel: book))
                .toList(),
          );
        }
        final recent = (state as SearchInitial).recentSearches;
        if (recent.isEmpty) {
          return ShelfEmptyView(message: strings.searchIdle);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    strings.recentSearches,
                    style: StyleManager.textStyle18(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      context.read<SearchCubit>().clearRecentSearches(),
                  child: Text(
                    strings.clearAll,
                    style: StyleManager.textStyle14(
                      color: ColorManager.coral,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: recent
                  .map(
                    (query) => ActionChip(
                      avatar: const Icon(
                        Icons.history_rounded,
                        size: 18,
                        color: ColorManager.amber,
                      ),
                      label: Text(query),
                      backgroundColor: ColorManager.navyCard,
                      labelStyle: StyleManager.textStyle14(),
                      side: const BorderSide(color: ColorManager.wood),
                      onPressed: () => onRecentTap(query),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      },
    );
  }
}
