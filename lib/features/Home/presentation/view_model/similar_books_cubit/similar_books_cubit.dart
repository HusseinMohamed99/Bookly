import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Home/presentation/view_model/similar_books_cubit/similar_books_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SimilarBooksCubit extends Cubit<SimilarBooksState> {
  SimilarBooksCubit(this.homeRepo) : super(const SimilarBooksInitial());

  static SimilarBooksCubit get(BuildContext context) =>
      BlocProvider.of(context);

  final HomeRepo homeRepo;

  /// Similar books come from the book's real first category. Google Books
  /// categories look like "Fiction / Romance"; the broad first segment is
  /// the shelf. Books without a category fall back to the default shelf.
  Future<void> getSimilarBooks({
    required String? category,
    String? excludeId,
  }) async {
    final shelf = _shelfOf(category);
    emit(const SimilarBooksLoading());
    final result = await homeRepo.getSimilarBooks(
      category: shelf,
      excludeId: excludeId,
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(SimilarBooksError(failure.message)),
      (page) => emit(SimilarBooksLoaded(page.books)),
    );
  }

  String _shelfOf(String? category) {
    if (category == null || category.trim().isEmpty) {
      return defaultCategoryQuery;
    }
    return category.split('/').first.trim();
  }
}
