import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/theme/app_colors.dart';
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
        _row(<Widget>[
          _chip(
            strings.filterFieldAll,
            filters.field == SearchField.all,
            () => _apply(filters.copyWith(field: SearchField.all)),
          ),
          _chip(
            strings.filterFieldTitle,
            filters.field == SearchField.title,
            () => _apply(filters.copyWith(field: SearchField.title)),
          ),
          _chip(
            strings.filterFieldAuthor,
            filters.field == SearchField.author,
            () => _apply(filters.copyWith(field: SearchField.author)),
          ),
          _chip(
            strings.filterFieldIsbn,
            filters.field == SearchField.isbn,
            () => _apply(filters.copyWith(field: SearchField.isbn)),
          ),
        ]),
        const SizedBox(height: 8),
        _row(<Widget>[
          _chip(
            strings.filterLanguageAny,
            filters.language == null,
            () => _apply(filters.copyWith(clearLanguage: true)),
          ),
          _chip(
            strings.filterLanguageArabic,
            filters.language == 'ar',
            () => _apply(filters.copyWith(language: 'ar')),
          ),
          _chip(
            strings.filterLanguageEnglish,
            filters.language == 'en',
            () => _apply(filters.copyWith(language: 'en')),
          ),
          _chip(
            strings.sortRelevance,
            filters.sort == SearchSort.relevance,
            () => _apply(filters.copyWith(sort: SearchSort.relevance)),
          ),
          _chip(
            strings.sortNewest,
            filters.sort == SearchSort.newest,
            () => _apply(filters.copyWith(sort: SearchSort.newest)),
          ),
        ]),
        const SizedBox(height: 8),
        _row(<Widget>[
          _chip(
            strings.yearAny,
            filters.yearWindow == SearchYearWindow.any,
            () => _apply(filters.copyWith(yearWindow: SearchYearWindow.any)),
          ),
          _chip(
            strings.yearFrom2020,
            filters.yearWindow == SearchYearWindow.from2020,
            () =>
                _apply(filters.copyWith(yearWindow: SearchYearWindow.from2020)),
          ),
          _chip(
            strings.yearFrom2010,
            filters.yearWindow == SearchYearWindow.from2010,
            () =>
                _apply(filters.copyWith(yearWindow: SearchYearWindow.from2010)),
          ),
          _chip(
            strings.yearBefore2010,
            filters.yearWindow == SearchYearWindow.before2010,
            () => _apply(
              filters.copyWith(yearWindow: SearchYearWindow.before2010),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _row(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: <Widget>[
        for (int i = 0; i < chips.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 8),
          chips[i],
        ],
      ],
    ),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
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
