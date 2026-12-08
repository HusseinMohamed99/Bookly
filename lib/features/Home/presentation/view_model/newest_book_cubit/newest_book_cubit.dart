import 'package:raff/core/utils/book_categories.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Home/presentation/view_model/newest_book_cubit/newest_book_state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewestBookCubit extends Cubit<NewestBookState> {
  NewestBookCubit(this.homeRepo) : super(const NewestBookInitial());

  static NewestBookCubit get(BuildContext context) => BlocProvider.of(context);

  final HomeRepo homeRepo;

  /// In-memory per-category cache (shared daily API quota).
  final Map<String, List<BookModel>> _cache = <String, List<BookModel>>{};

  String currentCategory = defaultCategoryQuery;

  Future<void> getNewestBooks({
    String? category,
    bool forceRefresh = false,
  }) async {
    final selected = category ?? currentCategory;
    currentCategory = selected;
    final cached = _cache[selected];
    if (!forceRefresh && cached != null) {
      emit(NewestBookSuccess(cached));
      return;
    }
    emit(const NewestBookLoading());
    final result = await homeRepo.getNewestBooks(category: selected);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(NewestBookFailure(failure.message)),
      (books) {
        _cache[selected] = books;
        emit(NewestBookSuccess(books));
      },
    );
  }
}
