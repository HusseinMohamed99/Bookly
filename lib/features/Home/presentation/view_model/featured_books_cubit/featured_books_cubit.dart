import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Home/presentation/view_model/featured_books_cubit/featured_books_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FeaturedBooksCubit extends Cubit<FeaturedBooksState> {
  FeaturedBooksCubit(this.homeRepo) : super(const FeaturedBooksInitial());

  static FeaturedBooksCubit get(BuildContext context) =>
      BlocProvider.of(context);

  final HomeRepo homeRepo;

  /// In-memory per-category cache: the daily API quota is shared, so a
  /// shelf is fetched once per category unless explicitly refreshed.
  final Map<String, List<BookModel>> _cache = <String, List<BookModel>>{};

  String currentCategory = defaultCategoryQuery;

  Future<void> getFeaturedBooks({
    String? category,
    bool forceRefresh = false,
  }) async {
    final selected = category ?? currentCategory;
    currentCategory = selected;
    final cached = _cache[selected];
    if (!forceRefresh && cached != null) {
      emit(FeaturedBooksLoaded(cached));
      return;
    }
    emit(const FeaturedBooksLoading());
    final result = await homeRepo.getFeaturedBooks(category: selected);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(FeaturedBooksError(failure.message)),
      (books) {
        _cache[selected] = books;
        emit(FeaturedBooksLoaded(books));
      },
    );
  }
}
