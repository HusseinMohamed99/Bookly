import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/widgets/raff_icons.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_state.dart';

/// Compact search filters: ONE row on the search screen — a filter button
/// with an active-count badge plus summary chips for the active filters
/// only (tap a chip to clear that group). Every filter group lives in a
/// bottom sheet, so results get the screen instead of four stacked rails.
class SearchFilterChips extends StatefulWidget {
  const SearchFilterChips({super.key});

  @override
  State<SearchFilterChips> createState() => _SearchFilterChipsState();
}

class _SearchFilterChipsState extends State<SearchFilterChips> {
  void _apply(SearchFilters next) {
    setState(() {});
    context.read<SearchCubit>().applyFilters(next);
  }

  Future<void> _openSheet() async {
    final cubit = context.read<SearchCubit>();
    final strings = context.strings;
    var draft = cubit.filters;
    final applied = await showModalBottomSheet<SearchFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.navyLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final state = cubit.state;
            return SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppColors.wood,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          const RaffIconBadge(
                            icon: Icons.tune_rounded,
                            filled: true,
                            size: 42,
                            iconSize: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              strings.filtersTitle,
                              style: const TextStyle(
                                color: AppColors.cream,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (state is SearchLoaded)
                            Text(
                              strings.currentResults(state.books.length),
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          RaffIconButton(
                            icon: Icons.close_rounded,
                            tooltip: strings.close,
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      RaffChipRail<SearchField>(
                        caption: strings.filterFieldCaption,
                        captionIcon: Icons.manage_search_rounded,
                        selected: draft.field,
                        onSelected: (field) {
                          if (field != null) {
                            setSheetState(
                              () => draft = draft.copyWith(field: field),
                            );
                          }
                        },
                        options: <RaffChipOption<SearchField>>[
                          RaffChipOption<SearchField>(
                            value: SearchField.all,
                            label: strings.filterFieldAll,
                            icon: Icons.grid_view_rounded,
                          ),
                          RaffChipOption<SearchField>(
                            value: SearchField.title,
                            label: strings.filterFieldTitle,
                            icon: Icons.title_rounded,
                          ),
                          RaffChipOption<SearchField>(
                            value: SearchField.author,
                            label: strings.filterFieldAuthor,
                            icon: Icons.person_rounded,
                          ),
                          RaffChipOption<SearchField>(
                            value: SearchField.isbn,
                            label: strings.filterFieldIsbn,
                            icon: Icons.qr_code_2_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      RaffChipRail<String>(
                        caption: strings.filterLanguageCaption,
                        captionIcon: Icons.translate_rounded,
                        selected: draft.language ?? 'any',
                        onSelected: (lang) => setSheetState(
                          () => draft = lang == null || lang == 'any'
                              ? draft.copyWith(clearLanguage: true)
                              : draft.copyWith(language: lang),
                        ),
                        options: <RaffChipOption<String>>[
                          RaffChipOption<String>(
                            value: 'any',
                            label: strings.filterLanguageAny,
                            icon: Icons.public_rounded,
                          ),
                          RaffChipOption<String>(
                            value: 'ar',
                            label: strings.filterLanguageArabic,
                            icon: Icons.translate_rounded,
                          ),
                          RaffChipOption<String>(
                            value: 'en',
                            label: strings.filterLanguageEnglish,
                            icon: Icons.language_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      RaffChipRail<SearchSort>(
                        caption: strings.filterSortCaption,
                        captionIcon: Icons.swap_vert_rounded,
                        selected: draft.sort,
                        onSelected: (sort) {
                          if (sort != null) {
                            setSheetState(
                              () => draft = draft.copyWith(sort: sort),
                            );
                          }
                        },
                        options: <RaffChipOption<SearchSort>>[
                          RaffChipOption<SearchSort>(
                            value: SearchSort.relevance,
                            label: strings.sortRelevance,
                            icon: Icons.auto_awesome_rounded,
                          ),
                          RaffChipOption<SearchSort>(
                            value: SearchSort.newest,
                            label: strings.sortNewest,
                            icon: Icons.new_releases_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      RaffChipRail<SearchYearWindow>(
                        caption: strings.filterYearCaption,
                        captionIcon: Icons.calendar_month_rounded,
                        selected: draft.yearWindow,
                        onSelected: (window) {
                          if (window != null) {
                            setSheetState(
                              () => draft = draft.copyWith(yearWindow: window),
                            );
                          }
                        },
                        options: <RaffChipOption<SearchYearWindow>>[
                          RaffChipOption<SearchYearWindow>(
                            value: SearchYearWindow.any,
                            label: strings.yearAny,
                            icon: Icons.calendar_month_rounded,
                          ),
                          RaffChipOption<SearchYearWindow>(
                            value: SearchYearWindow.from2020,
                            label: strings.yearFrom2020,
                            icon: Icons.event_rounded,
                          ),
                          RaffChipOption<SearchYearWindow>(
                            value: SearchYearWindow.from2010,
                            label: strings.yearFrom2010,
                            icon: Icons.event_note_rounded,
                          ),
                          RaffChipOption<SearchYearWindow>(
                            value: SearchYearWindow.before2010,
                            label: strings.yearBefore2010,
                            icon: Icons.history_rounded,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => setSheetState(
                                () => draft = const SearchFilters(),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.amber,
                                side: const BorderSide(color: AppColors.wood),
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: Text(
                                strings.resetFilters,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: () =>
                                  Navigator.of(sheetContext).pop(draft),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.coral,
                                foregroundColor: AppColors.navy,
                                minimumSize: const Size.fromHeight(52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.check_rounded),
                              label: Text(
                                strings.applyFilters,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (applied != null && mounted) {
      _apply(applied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final filters = context.read<SearchCubit>().filters;
    final active = <_ActiveFilter>[
      if (filters.field != SearchField.all)
        _ActiveFilter(
          label: switch (filters.field) {
            SearchField.title => strings.filterFieldTitle,
            SearchField.author => strings.filterFieldAuthor,
            SearchField.isbn => strings.filterFieldIsbn,
            SearchField.all => strings.filterFieldAll,
          },
          icon: Icons.manage_search_rounded,
          onClear: () => _apply(filters.copyWith(field: SearchField.all)),
        ),
      if (filters.language != null)
        _ActiveFilter(
          label: filters.language == 'ar'
              ? strings.filterLanguageArabic
              : strings.filterLanguageEnglish,
          icon: Icons.translate_rounded,
          onClear: () => _apply(filters.copyWith(clearLanguage: true)),
        ),
      if (filters.sort != SearchSort.relevance)
        _ActiveFilter(
          label: strings.sortNewest,
          icon: Icons.new_releases_rounded,
          onClear: () => _apply(filters.copyWith(sort: SearchSort.relevance)),
        ),
      if (filters.yearWindow != SearchYearWindow.any)
        _ActiveFilter(
          label: switch (filters.yearWindow) {
            SearchYearWindow.from2020 => strings.yearFrom2020,
            SearchYearWindow.from2010 => strings.yearFrom2010,
            SearchYearWindow.before2010 => strings.yearBefore2010,
            SearchYearWindow.any => strings.yearAny,
          },
          icon: Icons.calendar_month_rounded,
          onClear: () =>
              _apply(filters.copyWith(yearWindow: SearchYearWindow.any)),
        ),
    ];

    return SizedBox(
      height: 52,
      child: Row(
        children: <Widget>[
          Semantics(
            button: true,
            label: strings.filtersTitle,
            child: InkWell(
              onTap: _openSheet,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                height: 52,
                padding: const EdgeInsetsDirectional.only(start: 6, end: 14),
                decoration: BoxDecoration(
                  color: AppColors.navyCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: active.isEmpty
                        ? AppColors.wood.withValues(alpha: 0.75)
                        : AppColors.amber,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        RaffIconBadge(
                          icon: Icons.tune_rounded,
                          filled: active.isNotEmpty,
                          size: 40,
                          iconSize: 21,
                        ),
                        if (active.isNotEmpty)
                          PositionedDirectional(
                            top: -6,
                            end: -6,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.amber,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.navy),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${active.length}',
                                style: const TextStyle(
                                  color: AppColors.navy,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Text(
                      strings.filtersTitle,
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: active.isEmpty
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      strings.noActiveFilters,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: active.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final filter = active[index];
                      return Center(
                        child: Semantics(
                          button: true,
                          label: '${strings.clearFilter}: ${filter.label}',
                          child: InkWell(
                            onTap: filter.onClear,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 44,
                              padding: const EdgeInsetsDirectional.only(
                                start: 12,
                                end: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    AppColors.coral,
                                    AppColors.amber,
                                  ],
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    filter.icon,
                                    size: 17,
                                    color: AppColors.navy,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    filter.label,
                                    style: const TextStyle(
                                      color: AppColors.navy,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.navy,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFilter {
  const _ActiveFilter({
    required this.label,
    required this.icon,
    required this.onClear,
  });

  final String label;
  final IconData icon;
  final VoidCallback onClear;
}
