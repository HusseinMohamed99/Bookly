import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_page.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Featured shelf (relevance order).
/// In-memory per-category cache + explicit load-more: the daily API quota
/// is shared, so a shelf is fetched once per category and further pages
/// only on the owner's tap — never prefetched.
class FeaturedBooksCubit extends Cubit<FeaturedBooksState> {
  FeaturedBooksCubit(this.homeRepo, [this._preferences])
    : super(const FeaturedBooksInitial());

  static FeaturedBooksCubit get(BuildContext context) =>
      BlocProvider.of(context);

  final HomeRepo homeRepo;
  final SharedPreferences? _preferences;

  final Map<String, BookPage> _cache = <String, BookPage>{};

  late String currentCategory = _isArabicUi
      ? defaultArabicCategoryQuery
      : defaultCategoryQuery;

  bool get _isArabicUi => _preferences?.getString('raff_locale') != 'en';

  /// Category language wins; then saved results language; Arabic UI
  /// defaults to Arabic results, English UI stays unrestricted.
  String? get _language =>
      categoryByQuery(currentCategory)?.language ??
      _preferences?.getString('raff_results_language') ??
      (_isArabicUi ? 'ar' : null);

  Future<void> getFeaturedBooks({
    String? category,
    bool forceRefresh = false,
  }) async {
    final selected = category ?? currentCategory;
    currentCategory = selected;
    final cached = _cache[selected];
    if (!forceRefresh && cached != null) {
      emit(_loaded(cached));
      return;
    }
    emit(const FeaturedBooksLoading());
    final result = await homeRepo.getFeaturedBooks(
      category: selected,
      language: _language,
    );
    if (isClosed) {
      return;
    }
    result.fold((failure) => emit(FeaturedBooksError(failure.message)), (page) {
      _cache[selected] = page;
      emit(_loaded(page));
    });
  }

  /// Next page for the current category, appended without duplicates.
  /// A failure keeps the books already shown and reports inline.
  Future<void> loadMore() async {
    final current = state;
    if (current is! FeaturedBooksLoaded ||
        !current.hasMore ||
        current.loadingMore) {
      return;
    }
    final page = _cache[currentCategory];
    if (page == null) {
      return;
    }
    emit(_loaded(page, loadingMore: true));
    final result = await homeRepo.getFeaturedBooks(
      category: currentCategory,
      startIndex: page.startIndex + page.books.length,
      language: _language,
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(_loaded(page, loadMoreError: failure.message)),
      (next) {
        final seen = page.books.map((book) => book.favoriteId).toSet();
        final merged = BookPage(
          books: <BookModel>[
            ...page.books,
            ...next.books.where((book) => seen.add(book.favoriteId)),
          ],
          totalItems: next.totalItems,
          startIndex: 0,
        );
        _cache[currentCategory] = merged;
        emit(_loaded(merged));
      },
    );
  }

  FeaturedBooksLoaded _loaded(
    BookPage page, {
    bool loadingMore = false,
    String? loadMoreError,
  }) => FeaturedBooksLoaded(
    page.books,
    hasMore: page.hasMore,
    loadingMore: loadingMore,
    fromCache: page.fromCache,
    cachedAt: page.cachedAt,
    loadMoreError: loadMoreError,
  );
}
