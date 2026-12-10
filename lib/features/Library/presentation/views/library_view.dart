import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:flutter/services.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:raff/features/Home/presentation/views/widgets/custom_app_bar.dart';
import 'package:raff/features/Library/data/models/custom_shelf.dart';
import 'package:raff/features/Library/presentation/views/widgets/book_personal_actions.dart';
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

enum _LibrarySort { recent, title, rating, progress }

class _LibraryViewBodyState extends State<LibraryViewBody> {
  BookStatus? _filter;
  String? _shelfFilter;
  String _query = '';
  _LibrarySort _sort = _LibrarySort.recent;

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
        final query = _query.trim().toLowerCase();
        final visible =
            state.books
                .where(
                  (book) =>
                      (_filter == null || book.status == _filter) &&
                      (_shelfFilter == null ||
                          book.shelfIds.contains(_shelfFilter)) &&
                      (query.isEmpty ||
                          book.title.toLowerCase().contains(query) ||
                          (book.author ?? '').toLowerCase().contains(query)),
                )
                .toList()
              ..sort((a, b) {
                switch (_sort) {
                  case _LibrarySort.recent:
                    final at = a.lastOpenedAt;
                    final bt = b.lastOpenedAt;
                    if (at == null && bt == null) return 0;
                    if (at == null) return 1;
                    if (bt == null) return -1;
                    return bt.compareTo(at);
                  case _LibrarySort.title:
                    return a.title.toLowerCase().compareTo(
                      b.title.toLowerCase(),
                    );
                  case _LibrarySort.rating:
                    return b.personalRating.compareTo(a.personalRating);
                  case _LibrarySort.progress:
                    return (b.progressFraction ?? 0).compareTo(
                      a.progressFraction ?? 0,
                    );
                }
              });
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: <Widget>[
            const CustomAppBar(),
            const SizedBox(height: 22),
            Text(
              strings.shelfTitle,
              style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              strings.shelfSubtitle,
              style: AppTextStyles.textStyle16(color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () =>
                  GoRouter.of(context).push(AppRouter.downloadsView),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.amber,
                side: const BorderSide(color: AppColors.wood),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.download_rounded),
              label: Text(strings.downloadsTitle),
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
            const SizedBox(height: 16),
            _GoalCard(state: state),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    strings.myShelves,
                    style: AppTextStyles.textStyle18(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _createShelf(context),
                  icon: const Icon(Icons.add_rounded, color: AppColors.coral),
                  label: Text(
                    strings.newShelf,
                    style: AppTextStyles.textStyle14(
                      color: AppColors.coral,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            if (state.shelves.isNotEmpty)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  for (final shelf in state.shelves)
                    InputChip(
                      label: Text(
                        '${shelf.name} (${state.booksOnShelf(shelf.id).length})',
                      ),
                      selected: _shelfFilter == shelf.id,
                      onSelected: (selected) => setState(
                        () => _shelfFilter = selected ? shelf.id : null,
                      ),
                      onDeleted: () => _shelfMenu(context, shelf),
                      deleteIcon: const Icon(Icons.more_vert_rounded, size: 18),
                      selectedColor: AppColors.amber,
                      backgroundColor: AppColors.navyCard,
                      labelStyle: TextStyle(
                        color: _shelfFilter == shelf.id
                            ? AppColors.navy
                            : AppColors.cream,
                        fontWeight: FontWeight.w700,
                      ),
                      side: const BorderSide(color: AppColors.wood),
                      showCheckmark: false,
                    ),
                ],
              ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _exportBackup(context),
                    style: _backupStyle(),
                    icon: const Icon(Icons.upload_rounded),
                    label: Text(strings.exportBackup),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _importBackup(context),
                    style: _backupStyle(),
                    icon: const Icon(Icons.download_rounded),
                    label: Text(strings.importBackup),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: strings.librarySearchHint,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.coral,
                ),
                filled: true,
                fillColor: AppColors.navyCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.wood),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.wood),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.coral),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text(
                  strings.sortLibrary,
                  style: AppTextStyles.textStyle14(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final (sort, label) in <(_LibrarySort, String)>[
                        (_LibrarySort.recent, strings.sortRecent),
                        (_LibrarySort.title, strings.sortTitle),
                        (_LibrarySort.rating, strings.sortRating),
                        (_LibrarySort.progress, strings.sortProgress),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: _sort == sort,
                          onSelected: (_) => setState(() => _sort = sort),
                          selectedColor: AppColors.coral,
                          backgroundColor: AppColors.navyCard,
                          labelStyle: TextStyle(
                            color: _sort == sort
                                ? AppColors.navy
                                : AppColors.cream,
                            fontWeight: FontWeight.w700,
                          ),
                          side: const BorderSide(color: AppColors.wood),
                          showCheckmark: false,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
              ShelfEmptyView(
                message: query.isNotEmpty
                    ? strings.librarySearchEmpty
                    : strings.shelfFilterEmpty,
              )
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

  ButtonStyle _backupStyle() => OutlinedButton.styleFrom(
    foregroundColor: AppColors.amber,
    side: const BorderSide(color: AppColors.wood),
    padding: const EdgeInsets.symmetric(vertical: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  Future<void> _createShelf(BuildContext context) async {
    final strings = AppStrings.of(context);
    final name = await showTextInputDialog(
      context,
      title: strings.newShelf,
      hint: strings.shelfName,
    );
    if (name != null && context.mounted) {
      await context.read<FavoritesCubit>().createShelf(name);
    }
  }

  Future<void> _shelfMenu(BuildContext context, CustomShelf shelf) async {
    final strings = AppStrings.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.navyCard,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: AppColors.amber),
              title: Text(
                strings.renameShelf,
                style: AppTextStyles.textStyle16(),
              ),
              onTap: () => Navigator.pop(sheetContext, 'rename'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.coral,
              ),
              title: Text(
                strings.deleteShelf,
                style: AppTextStyles.textStyle16(),
              ),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) {
      return;
    }
    if (action == 'delete') {
      if (_shelfFilter == shelf.id) {
        setState(() => _shelfFilter = null);
      }
      await context.read<FavoritesCubit>().deleteShelf(shelf.id);
    } else {
      final name = await showTextInputDialog(
        context,
        title: strings.renameShelf,
        hint: strings.shelfName,
        initial: shelf.name,
      );
      if (name != null && context.mounted) {
        await context.read<FavoritesCubit>().renameShelf(shelf.id, name);
      }
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    final strings = AppStrings.of(context);
    await Clipboard.setData(
      ClipboardData(text: context.read<FavoritesCubit>().exportJson()),
    );
    if (context.mounted) {
      customSnackBar(context, '${strings.copied} ${strings.exportHint}');
    }
  }

  Future<void> _importBackup(BuildContext context) async {
    final strings = AppStrings.of(context);
    final text = await showTextInputDialog(
      context,
      title: strings.importBackup,
      hint: strings.importHint,
      confirmLabel: strings.importConfirm,
      multiline: true,
    );
    if (text == null || !context.mounted) {
      return;
    }
    final ok = await context.read<FavoritesCubit>().importJson(text);
    if (context.mounted) {
      customSnackBar(context, ok ? strings.importDone : strings.importFailed);
    }
  }

  Widget _filterChip(AppStrings strings, String label, BookStatus? status) {
    final selected = _filter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = status),
      selectedColor: AppColors.coral,
      backgroundColor: AppColors.navyCard,
      labelStyle: TextStyle(
        color: selected ? AppColors.navy : AppColors.cream,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: selected ? AppColors.coral : AppColors.wood),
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
          color: AppColors.navyCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.wood),
        ),
        child: Column(
          children: <Widget>[
            Text(
              '$count',
              style: AppTextStyles.textStyle30(
                color: AppColors.amber,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.textStyle14(color: AppColors.muted),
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
      onTap: () =>
          GoRouter.of(context)
              .push(AppRouter.bookDetailsView, extra: book.toBookModel()),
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
                    style: AppTextStyles.textStyle16(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (author != null && author.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.textStyle14(color: AppColors.muted),
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (book.personalRating > 0 || book.note != null) ...<Widget>[
                    Row(
                      children: <Widget>[
                        if (book.personalRating > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              for (int i = 0; i < book.personalRating; i++)
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: AppColors.amber,
                                ),
                            ],
                          ),
                        if (book.note != null) ...<Widget>[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.sticky_note_2_rounded,
                            size: 16,
                            color: AppColors.muted,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (book.progressPage > 0) ...<Widget>[
                    Text(
                      strings.progressLabel(book.progressPage, book.pageCount),
                      style: AppTextStyles.textStyle14(color: AppColors.muted),
                    ),
                    if (book.progressFraction != null) ...<Widget>[
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: book.progressFraction,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: AppColors.navyLight,
                        color: AppColors.coral,
                      ),
                    ],
                    const SizedBox(height: 8),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navyLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.wood),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppTextStyles.textStyle14(
                        color: AppColors.amber,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<BookStatus>(
              tooltip: strings.changeStatus,
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.muted),
              color: AppColors.navyCard,
              onSelected: (status) =>
                  context.read<FavoritesCubit>().setStatus(book.id, status),
              itemBuilder: (context) => BookStatus.values
                  .map(
                    (status) => PopupMenuItem<BookStatus>(
                      value: status,
                      child: Text(
                        statusLabels[status] ?? status.name,
                        style: AppTextStyles.textStyle14(),
                      ),
                    ),
                  )
                  .toList(),
            ),
            IconButton(
              tooltip: strings.myNote,
              onPressed: () => showBookPersonalActions(context, book),
              icon: const Icon(Icons.tune_rounded, color: AppColors.amber),
            ),
            IconButton(
              tooltip: strings.removeFromShelf,
              onPressed: () => context.read<FavoritesCubit>().remove(book.id),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.coral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Yearly goal + streak card. Real local numbers only; tapping sets goal.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.state});

  final FavoritesState state;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final goal = state.yearlyGoal;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navyCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.wood),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.flag_rounded, color: AppColors.coral),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.readingGoal,
                  style: AppTextStyles.textStyle16(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final text = await showTextInputDialog(
                    context,
                    title: strings.setGoal,
                    hint: strings.goalBooksPerYear,
                    initial: goal > 0 ? '$goal' : '',
                    keyboardType: TextInputType.number,
                  );
                  final value = int.tryParse(text ?? '');
                  if (value != null && context.mounted) {
                    await context.read<FavoritesCubit>().setYearlyGoal(value);
                  }
                },
                child: Text(
                  strings.setGoal,
                  style: AppTextStyles.textStyle14(
                    color: AppColors.coral,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (goal > 0) ...<Widget>[
            Text(
              strings.goalProgress(state.finishedThisYear, goal),
              style: AppTextStyles.textStyle14(color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (state.finishedThisYear / goal).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: AppColors.navyLight,
              color: AppColors.amber,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const Icon(
                Icons.local_fire_department_rounded,
                size: 18,
                color: AppColors.amber,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.streakDays > 0
                      ? strings.streakLabel(state.streakDays)
                      : strings.noStreakYet,
                  style: AppTextStyles.textStyle14(color: AppColors.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
