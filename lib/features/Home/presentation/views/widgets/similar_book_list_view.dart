import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/widgets/book_shelf_row.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/view_model/similar_books_cubit/similar_books_cubit.dart';
import 'package:raff/features/Home/presentation/view_model/similar_books_cubit/similar_books_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SimilarBooksListView extends StatelessWidget {
  const SimilarBooksListView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocBuilder<SimilarBooksCubit, SimilarBooksState>(
      builder: (context, state) {
        if (state is SimilarBooksLoaded) {
          if (state.books.isEmpty) {
            return ShelfEmptyView(message: strings.emptyShelf);
          }
          return BookShelfRow(books: state.books);
        }
        if (state is SimilarBooksError) {
          return ShelfErrorView(message: state.message, onRetry: onRetry);
        }
        return const ShelfShimmer();
      },
    );
  }
}
