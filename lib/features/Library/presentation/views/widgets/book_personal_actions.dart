import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';

/// Shared text-input dialog (shelf name, note, goal, backup paste).
/// Returns null on cancel; empty string is a valid answer (clears note).
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String hint,
  String initial = '',
  String? confirmLabel,
  bool multiline = false,
  TextInputType? keyboardType,
}) async {
  final strings = AppStrings.of(context);
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.navyCard,
      title: Text(title, style: AppTextStyles.textStyle18()),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLines: multiline ? 6 : 1,
        keyboardType: keyboardType,
        style: AppTextStyles.textStyle16(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.textStyle14(color: AppColors.muted),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(
            strings.cancel,
            style: AppTextStyles.textStyle14(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text),
          child: Text(
            confirmLabel ?? strings.save,
            style: AppTextStyles.textStyle14(
              color: AppColors.coral,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

/// Bottom sheet for one saved book: progress, personal rating, note and
/// custom-shelf membership. Everything here is the owner's own data.
Future<void> showBookPersonalActions(BuildContext context, FavoriteBook book) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.navyCard,
    isScrollControlled: true,
    builder: (sheetContext) => BlocProvider<FavoritesCubit>.value(
      value: context.read<FavoritesCubit>(),
      child: _PersonalActionsSheet(bookId: book.id),
    ),
  );
}

class _PersonalActionsSheet extends StatelessWidget {
  const _PersonalActionsSheet({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final book = state.byId(bookId);
        if (book == null) {
          return const SizedBox.shrink();
        }
        final cubit = context.read<FavoritesCubit>();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textStyle18(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        strings.progressLabel(
                          book.progressPage,
                          book.pageCount,
                        ),
                        style: AppTextStyles.textStyle14(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final text = await showTextInputDialog(
                          context,
                          title: strings.updateProgress,
                          hint: strings.currentPage,
                          initial: '${book.progressPage}',
                          keyboardType: TextInputType.number,
                        );
                        final page = int.tryParse(text ?? '');
                        if (page != null) {
                          await cubit.setProgress(book.id, page);
                        }
                      },
                      child: Text(
                        strings.updateProgress,
                        style: AppTextStyles.textStyle14(
                          color: AppColors.coral,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                if (book.pageCount != null && book.pageCount! > 0)
                  Slider(
                    value: book.progressPage.toDouble(),
                    max: book.pageCount!.toDouble(),
                    activeColor: AppColors.coral,
                    inactiveColor: AppColors.navyLight,
                    onChanged: (value) =>
                        cubit.setProgress(book.id, value.round()),
                  ),
                const SizedBox(height: 8),
                Text(
                  strings.myRating,
                  style: AppTextStyles.textStyle14(color: AppColors.muted),
                ),
                Row(
                  children: <Widget>[
                    for (int star = 1; star <= 5; star++)
                      IconButton(
                        onPressed: () => cubit.setPersonalRating(
                          book.id,
                          book.personalRating == star ? 0 : star,
                        ),
                        icon: Icon(
                          star <= book.personalRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.amber,
                        ),
                      ),
                  ],
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.sticky_note_2_rounded,
                    color: AppColors.amber,
                  ),
                  title: Text(
                    book.note ?? strings.editNote,
                    style: AppTextStyles.textStyle14(
                      color: book.note == null
                          ? AppColors.muted
                          : AppColors.cream,
                    ),
                  ),
                  onTap: () async {
                    final note = await showTextInputDialog(
                      context,
                      title: strings.myNote,
                      hint: strings.noteHint,
                      initial: book.note ?? '',
                      multiline: true,
                    );
                    if (note != null) {
                      await cubit.setNote(book.id, note);
                    }
                  },
                ),
                if (state.shelves.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    strings.addToShelfNamed,
                    style: AppTextStyles.textStyle14(color: AppColors.muted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final shelf in state.shelves)
                        FilterChip(
                          label: Text(shelf.name),
                          selected: book.shelfIds.contains(shelf.id),
                          onSelected: (_) =>
                              cubit.toggleBookShelf(book.id, shelf.id),
                          selectedColor: AppColors.amber,
                          backgroundColor: AppColors.navyLight,
                          labelStyle: TextStyle(
                            color: book.shelfIds.contains(shelf.id)
                                ? AppColors.navy
                                : AppColors.cream,
                            fontWeight: FontWeight.w700,
                          ),
                          side: const BorderSide(color: AppColors.wood),
                          showCheckmark: false,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
