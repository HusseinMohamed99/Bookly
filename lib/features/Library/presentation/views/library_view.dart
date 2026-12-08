import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/app_router.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/views/widgets/custom_app_bar.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// رفّي tab: saved books with real counters and reading status.
class LibraryViewBody extends StatefulWidget {
  const LibraryViewBody({super.key});

  @override
  State<LibraryViewBody> createState() => _LibraryViewBodyState();
}

class _LibraryViewBodyState extends State<LibraryViewBody> {
  BookStatus? _filter;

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
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final visible = _filter == null
            ? state.books
            : state.books.where((book) => book.status == _filter).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: <Widget>[
            const CustomAppBar(),
            const SizedBox(height: 22),
            Text(
              strings.shelfTitle,
              style: StyleManager.textStyle30(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              strings.shelfSubtitle,
              style: StyleManager.textStyle16(color: ColorManager.muted),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                _CounterCard(
                  count: state.shelfCount,
                  label: strings.statusShelf,
                ),
                const SizedBox(width: 12),
                _CounterCard(
                  count: state.readingCount,
                  label: strings.statusReading,
                ),
                const SizedBox(width: 12),
                _CounterCard(
                  count: state.finishedCount,
                  label: strings.statusFinished,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: <Widget>[
                _filterChip(strings, strings.filterAll, null),
                for (final status in BookStatus.values)
                  _filterChip(strings, _statusLabel(strings, status), status),
              ],
            ),
            const SizedBox(height: 16),
            if (state.books.isEmpty)
              ShelfEmptyView(message: strings.shelfEmpty)
            else if (visible.isEmpty)
              ShelfEmptyView(message: strings.shelfFilterEmpty)
            else
              ...visible.map(
                (book) => _FavoriteRow(
                  book: book,
                  statusLabel: _statusLabel(strings, book.status),
                  statusLabels: <BookStatus, String>{
                    for (final status in BookStatus.values)
                      status: _statusLabel(strings, status),
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _filterChip(AppStrings strings, String label, BookStatus? status) {
    final selected = _filter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = status),
      selectedColor: ColorManager.coral,
      backgroundColor: ColorManager.navyCard,
      labelStyle: TextStyle(
        color: selected ? ColorManager.navy : ColorManager.cream,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: selected ? ColorManager.coral : ColorManager.wood,
      ),
      showCheckmark: false,
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: ColorManager.navyCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ColorManager.wood),
        ),
        child: Column(
          children: <Widget>[
            Text(
              '$count',
              style: StyleManager.textStyle30(
                color: ColorManager.amber,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: StyleManager.textStyle14(color: ColorManager.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteRow extends StatelessWidget {
  const _FavoriteRow({
    required this.book,
    required this.statusLabel,
    required this.statusLabels,
  });

  final FavoriteBook book;
  final String statusLabel;
  final Map<BookStatus, String> statusLabels;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final author = book.author;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => GoRouter.of(
        context,
      ).push(AppRouter.bookDetailsView, extra: book.toBookModel()),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: <Widget>[
            BookCover(
              imageUrl: book.thumbnail,
              title: book.title,
              width: 64,
              height: 94,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    book.title.isEmpty ? strings.untitled : book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: StyleManager.textStyle16(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (author != null && author.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: StyleManager.textStyle14(
                        color: ColorManager.muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ColorManager.navyLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ColorManager.wood),
                    ),
                    child: Text(
                      statusLabel,
                      style: StyleManager.textStyle14(
                        color: ColorManager.amber,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<BookStatus>(
              tooltip: strings.changeStatus,
              icon: const Icon(
                Icons.more_vert_rounded,
                color: ColorManager.muted,
              ),
              color: ColorManager.navyCard,
              onSelected: (status) =>
                  context.read<FavoritesCubit>().setStatus(book.id, status),
              itemBuilder: (context) => BookStatus.values
                  .map(
                    (status) => PopupMenuItem<BookStatus>(
                      value: status,
                      child: Text(
                        statusLabels[status] ?? status.name,
                        style: StyleManager.textStyle14(),
                      ),
                    ),
                  )
                  .toList(),
            ),
            IconButton(
              tooltip: strings.removeFromShelf,
              onPressed: () => context.read<FavoritesCubit>().remove(book.id),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: ColorManager.coral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
