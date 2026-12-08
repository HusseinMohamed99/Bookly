import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/core/utils/color_manager.dart';
import 'package:raff/core/utils/style_manager.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_cubit.dart';
import 'package:raff/features/Home/presentation/view_model/newest_book_cubit/newest_book_cubit.dart';
import 'package:raff/features/Home/presentation/views/widgets/custom_app_bar.dart';
import 'package:raff/features/Home/presentation/views/widgets/featured_book_list_view.dart';
import 'package:raff/features/Home/presentation/views/widgets/newest_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeViewBody extends StatefulWidget {
  const HomeViewBody({super.key, required this.onSearchTap});

  /// Switches the shell to the search tab.
  final VoidCallback onSearchTap;

  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  String _selectedCategory = defaultCategoryQuery;

  void _selectCategory(BookCategory category) {
    if (category.query == _selectedCategory) {
      return;
    }
    setState(() => _selectedCategory = category.query);
    // A category is fetched only when its chip is tapped (shared quota);
    // the cubits serve repeats from their in-memory cache.
    context.read<FeaturedBooksCubit>().getFeaturedBooks(
      category: category.query,
    );
    context.read<NewestBookCubit>().getNewestBooks(category: category.query);
  }

  Future<void> _refresh() async {
    await Future.wait<void>(<Future<void>>[
      context.read<FeaturedBooksCubit>().getFeaturedBooks(
        category: _selectedCategory,
        forceRefresh: true,
      ),
      context.read<NewestBookCubit>().getNewestBooks(
        category: _selectedCategory,
        forceRefresh: true,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return RefreshIndicator(
      color: ColorManager.coral,
      backgroundColor: ColorManager.navyCard,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: <Widget>[
          const CustomAppBar(),
          const SizedBox(height: 22),
          Text(
            strings.greeting,
            style: StyleManager.textStyle30(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            strings.greetingSubtitle,
            style: StyleManager.textStyle16(color: ColorManager.muted),
          ),
          const SizedBox(height: 20),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onSearchTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: ColorManager.navyCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ColorManager.wood),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.search_rounded,
                    color: ColorManager.amber,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.searchHint,
                      style: StyleManager.textStyle16(
                        color: ColorManager.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: bookCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = bookCategories[index];
                final selected = category.query == _selectedCategory;
                return ChoiceChip(
                  label: Text(category.label(strings.isArabic)),
                  selected: selected,
                  onSelected: (_) => _selectCategory(category),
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
              },
            ),
          ),
          const SizedBox(height: 26),
          ShelfSectionTitle(title: strings.featuredShelf),
          const SizedBox(height: 16),
          const FeaturedBooksListView(),
          const SizedBox(height: 28),
          ShelfSectionTitle(title: strings.newestShelf),
          const SizedBox(height: 10),
          const NewestListView(),
        ],
      ),
    );
  }
}
