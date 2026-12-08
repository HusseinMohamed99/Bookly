import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/constants.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/core/widgets/heart_button.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/presentation/views/widgets/similar_book_list_view.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Details with real metadata only: every chip/button below renders solely
/// when the API actually returned that field. No rating, no price.
class BookDetailsViewBody extends StatefulWidget {
  const BookDetailsViewBody({
    super.key,
    required this.bookModel,
    required this.onRetrySimilar,
  });

  final BookModel bookModel;
  final VoidCallback onRetrySimilar;

  @override
  State<BookDetailsViewBody> createState() => _BookDetailsViewBodyState();
}

class _BookDetailsViewBodyState extends State<BookDetailsViewBody> {
  bool _descriptionExpanded = false;

  String _statusLabel(AppStrings strings, BookStatus status) {
    switch (status) {
      case BookStatus.shelf:
        return strings.statusShelf;
      case BookStatus.reading:
        return strings.statusReading;
      case BookStatus.finished:
        return strings.statusFinished;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final book = widget.bookModel;
    final info = book.volumeInfo;
    final previewLink = info.previewLink;
    final description = info.description?.trim();
    final metadata = <String>[
      if (info.pageCount != null && info.pageCount! > 0)
        '${info.pageCount} ${strings.pages}',
      if (info.publisher != null && info.publisher!.isNotEmpty)
        info.publisher!,
      if (info.publishedDate != null && info.publishedDate!.isNotEmpty)
        info.publishedDate!,
      if (info.language != null && info.language!.isNotEmpty) info.language!,
      ...?info.categories?.where((category) => category.isNotEmpty),
    ];

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              onPressed: () => GoRouter.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: ColorManager.cream,
              ),
            ),
            const Spacer(),
            HeartButton(book: book),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: BookCover(
            imageUrl: book.thumbnailUrl,
            title: book.displayTitle,
            width: 176,
            height: 258,
            radius: 14,
          ),
        ),
        const SizedBox(height: 6),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 48),
          child: ShelfPlank(),
        ),
        const SizedBox(height: 22),
        Text(
          book.displayTitle.isEmpty ? strings.untitled : book.displayTitle,
          textAlign: TextAlign.center,
          style: StyleManager.textStyle30(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          book.displayAuthor.isEmpty
              ? strings.unknownAuthor
              : book.displayAuthor,
          textAlign: TextAlign.center,
          style: StyleManager.textStyle16(color: ColorManager.muted),
        ),
        if (metadata.isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: metadata
                .map(
                  (item) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: ColorManager.navyCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ColorManager.wood),
                    ),
                    child: Text(
                      item,
                      style: StyleManager.textStyle14(
                        color: ColorManager.amber,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            if (previewLink != null && previewLink.isNotEmpty) ...<Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => urlLauncher(context, previewLink),
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorManager.coral,
                    foregroundColor: ColorManager.navy,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(
                    strings.readPreview,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: BlocBuilder<FavoritesCubit, FavoritesState>(
                builder: (context, state) {
                  final isFavorite = state.isFavorite(book.favoriteId);
                  return OutlinedButton.icon(
                    onPressed: () =>
                        context.read<FavoritesCubit>().toggle(book),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isFavorite
                          ? ColorManager.coral
                          : ColorManager.cream,
                      side: BorderSide(
                        color: isFavorite
                            ? ColorManager.coral
                            : ColorManager.wood,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                    ),
                    label: Text(
                      isFavorite ? strings.onMyShelf : strings.addToShelf,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        BlocBuilder<FavoritesCubit, FavoritesState>(
          builder: (context, state) {
            final favorite = state.byId(book.favoriteId);
            if (favorite == null) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                children: BookStatus.values.map((status) {
                  final selected = favorite.status == status;
                  return ChoiceChip(
                    label: Text(_statusLabel(strings, status)),
                    selected: selected,
                    onSelected: (_) => context
                        .read<FavoritesCubit>()
                        .setStatus(favorite.id, status),
                    selectedColor: ColorManager.amber,
                    backgroundColor: ColorManager.navyCard,
                    labelStyle: TextStyle(
                      color: selected
                          ? ColorManager.navy
                          : ColorManager.cream,
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide(
                      color: selected ? ColorManager.amber : ColorManager.wood,
                    ),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
            );
          },
        ),
        if (description != null && description.isNotEmpty) ...<Widget>[
          const SizedBox(height: 28),
          ShelfSectionTitle(title: strings.aboutBook),
          const SizedBox(height: 12),
          Text(
            description,
            maxLines: _descriptionExpanded ? null : 5,
            overflow: _descriptionExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: StyleManager.textStyle16(color: ColorManager.muted),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(
                () => _descriptionExpanded = !_descriptionExpanded,
              ),
              child: Text(
                _descriptionExpanded ? strings.readLess : strings.readMore,
                style: StyleManager.textStyle14(
                  color: ColorManager.coral,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
        ShelfSectionTitle(title: strings.similarShelf),
        const SizedBox(height: 16),
        SimilarBooksListView(onRetry: widget.onRetrySimilar),
      ],
    );
  }
}
