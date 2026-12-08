import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Heart toggle: puts the book on رفّي or takes it off.
class HeartButton extends StatelessWidget {
  const HeartButton({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final isFavorite = state.isFavorite(book.favoriteId);
        return IconButton(
          tooltip: isFavorite ? strings.onMyShelf : strings.addToShelf,
          onPressed: () => context.read<FavoritesCubit>().toggle(book),
          icon: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFavorite ? ColorManager.coral : ColorManager.muted,
          ),
        );
      },
    );
  }
}
