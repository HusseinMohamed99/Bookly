import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/widgets/raff_icons.dart';
import 'package:raff/features/Search/data/models/search_filters.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';

/// Advanced-search chips: field (all/title/author/ISBN), language, sort and
/// year window. One horizontal row per group; changing a chip re-runs the
/// current query once through the cubit (quota rules unchanged).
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

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final filters = context.read<SearchCubit>().filters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        RaffChipRail<SearchField>(
          selected: filters.field,
          onSelected: (field) {
            if (field != null) _apply(filters.copyWith(field: field));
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
        const SizedBox(height: 8),
        RaffChipRail<String>(
          selected: filters.language ?? 'any',
          onSelected: (lang) => _apply(
            lang == null || lang == 'any'
                ? filters.copyWith(clearLanguage: true)
                : filters.copyWith(language: lang),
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
        const SizedBox(height: 8),
        RaffChipRail<SearchSort>(
          selected: filters.sort,
          onSelected: (sort) {
            if (sort != null) _apply(filters.copyWith(sort: sort));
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
        const SizedBox(height: 8),
        RaffChipRail<SearchYearWindow>(
          selected: filters.yearWindow,
          onSelected: (window) {
            if (window != null) _apply(filters.copyWith(yearWindow: window));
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
      ],
    );
  }
}
