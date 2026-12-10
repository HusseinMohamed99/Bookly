import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/features/Home/presentation/views/widgets/custom_app_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/features/Search/presentation/view_model/search_cubit/search_cubit.dart';
import 'package:raff/features/Search/presentation/views/widgets/custom_search_text_field.dart';
import 'package:raff/features/Search/presentation/views/widgets/search_filter_chips.dart';
import 'package:raff/features/Search/presentation/views/widgets/search_result_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchViewBody extends StatefulWidget {
  const SearchViewBody({super.key});

  @override
  State<SearchViewBody> createState() => _SearchViewBodyState();
}

class _SearchViewBodyState extends State<SearchViewBody> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String query) {
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    context.read<SearchCubit>().search(query);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: <Widget>[
        const CustomAppBar(),
        const SizedBox(height: 22),
        Text(
          strings.searchTitle,
          style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          strings.searchSubtitle,
          style: AppTextStyles.textStyle16(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        CustomSearchTextField(
          controller: _controller,
          onChanged: (query) {
            setState(() {});
            context.read<SearchCubit>().onQueryChanged(query);
          },
          onSubmitted: (query) => context.read<SearchCubit>().search(query),
          onClear: () {
            _controller.clear();
            setState(() {});
            context.read<SearchCubit>().onQueryChanged('');
          },
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => GoRouter.of(context).push(AppRouter.isbnScanView),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.amber,
            side: const BorderSide(color: AppColors.wood),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.qr_code_scanner_rounded),
          label: Text(strings.isbnScanTitle),
        ),
        const SizedBox(height: 16),
        const SearchFilterChips(),
        const SizedBox(height: 24),
        SearchResultListView(onRecentTap: _runSearch),
      ],
    );
  }
}
