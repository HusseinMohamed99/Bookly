import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_cubit.dart';
import 'package:raff/features/Home/presentation/view_model/newest_book_cubit/newest_book_cubit.dart';
import 'package:raff/features/Discovery/presentation/view_model/discovery_cubit/discovery_cubit.dart';
import 'package:raff/features/Discovery/presentation/view_model/discovery_cubit/discovery_state.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_state.dart';
import 'package:raff/features/Home/presentation/views/widgets/books_list_view_item.dart';
import 'package:raff/features/Home/presentation/views/widgets/custom_app_bar.dart';
import 'package:raff/features/Home/presentation/views/widgets/featured_book_list_view.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/features/Home/presentation/views/widgets/newest_list_view.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:go_router/go_router.dart';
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
    final strings = context.strings;
    return RefreshIndicator(
      color: AppColors.coral,
      backgroundColor: AppColors.navyCard,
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
            style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            strings.greetingSubtitle,
            style: AppTextStyles.textStyle16(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onSearchTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: AppColors.navyCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.wood),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.search_rounded, color: AppColors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.searchHint,
                      style: AppTextStyles.textStyle16(color: AppColors.muted),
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
                  selectedColor: AppColors.coral,
                  backgroundColor: AppColors.navyCard,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.navy : AppColors.cream,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.coral : AppColors.wood,
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),
          BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, state) {
              final book = state.continueBook;
              if (book == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 24),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => GoRouter.of(
                    context,
                  ).push(AppRouter.bookDetailsView, extra: book.toBookModel()),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.navyCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.coral),
                    ),
                    child: Row(
                      children: <Widget>[
                        BookCover(
                          imageUrl: book.thumbnail,
                          title: book.title,
                          width: 48,
                          height: 70,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                strings.continueReading,
                                style: AppTextStyles.textStyle14(
                                  color: AppColors.coral,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                book.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.textStyle16(
                                  color: AppColors.cream,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (book.progressPage > 0) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  strings.progressLabel(
                                    book.progressPage,
                                    book.pageCount,
                                  ),
                                  style: AppTextStyles.textStyle14(
                                    color: AppColors.muted,
                                  ),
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
                              ],
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.play_circle_fill_rounded,
                          color: AppColors.coral,
                          size: 32,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 26),
          ShelfSectionTitle(title: strings.featuredShelf),
          const SizedBox(height: 16),
          const FeaturedBooksListView(),
          const SizedBox(height: 28),
          ShelfSectionTitle(title: strings.newestShelf),
          const SizedBox(height: 10),
          const NewestListView(),
          BlocBuilder<FeaturedBooksCubit, FeaturedBooksState>(
            builder: (context, state) {
              if (state is! FeaturedBooksLoaded || state.books.isEmpty) {
                return const SizedBox.shrink();
              }
              // Deterministic daily pick from real featured books.
              final now = DateTime.now();
              final seed = now.year * 372 + now.month * 31 + now.day;
              final book = state.books[seed % state.books.length];
              return Padding(
                padding: const EdgeInsets.only(top: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ShelfSectionTitle(title: strings.bookOfTheDay),
                    const SizedBox(height: 10),
                    BooksListViewItem(bookModel: book),
                  ],
                ),
              );
            },
          ),
          BlocConsumer<FavoritesCubit, FavoritesState>(
            listenWhen: (previous, current) =>
                previous.books.length != current.books.length,
            listener: (context, state) =>
                context.read<DiscoveryCubit>().loadSuggestions(state.books),
            builder: (context, favorites) {
              if (favorites.books.isEmpty) {
                return const SizedBox.shrink();
              }
              return BlocBuilder<DiscoveryCubit, DiscoveryState>(
                builder: (context, state) {
                  if (state is! DiscoveryLoaded || state.books.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ShelfSectionTitle(title: strings.suggestionsForYou),
                        const SizedBox(height: 10),
                        ...state.books
                            .take(5)
                            .map((book) => BooksListViewItem(bookModel: book)),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
