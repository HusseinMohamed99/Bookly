import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raff/features/Discovery/presentation/view_model/discovery_cubit/discovery_state.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/repos/home_repo.dart';
import 'package:raff/features/Library/data/models/favorite_book.dart';

/// Suggestions from the owner's real shelf: the most common category among
/// saved books drives one similar-books request. No shelf, no request
/// (quota) and the section simply does not render.
class DiscoveryCubit extends Cubit<DiscoveryState> {
  DiscoveryCubit(this._homeRepo) : super(const DiscoveryInitial());

  final HomeRepo _homeRepo;
  String? _loadedCategory;

  Future<void> loadSuggestions(List<FavoriteBook> shelf) async {
    final counts = <String, int>{};
    for (final book in shelf) {
      final category = book.category?.split('/').first.trim();
      if (category != null && category.isNotEmpty) {
        counts[category] = (counts[category] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) {
      emit(const DiscoveryInitial());
      return;
    }
    final top = counts.entries.reduce((a, b) => b.value > a.value ? b : a);
    if (top.key == _loadedCategory && state is DiscoveryLoaded) {
      return;
    }
    _loadedCategory = top.key;
    emit(const DiscoveryLoading());
    final result = await _homeRepo.getSimilarBooks(category: top.key);
    if (isClosed) {
      return;
    }
    result.fold((failure) => emit(DiscoveryError(failure.message)), (page) {
      final savedIds = shelf.map((book) => book.id).toSet();
      emit(
        DiscoveryLoaded(
          page.books
              .where((book) => !savedIds.contains(book.favoriteId))
              .take(10)
              .toList(),
        ),
      );
    });
  }
}
