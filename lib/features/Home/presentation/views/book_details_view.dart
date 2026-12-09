import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/presentation/view_model/similar_books_cubit/similar_books_cubit.dart';
import 'package:raff/features/Home/presentation/views/widgets/book_details_view_body.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookDetailsView extends StatefulWidget {
  const BookDetailsView({super.key, required this.bookModel});

  final BookModel bookModel;

  @override
  State<BookDetailsView> createState() => _BookDetailsViewState();
}

class _BookDetailsViewState extends State<BookDetailsView> {
  @override
  void initState() {
    super.initState();
    _loadSimilar();
    context.read<FavoritesCubit>().markOpened(widget.bookModel);
  }

  void _loadSimilar() {
    final categories = widget.bookModel.volumeInfo.categories;
    final category = (categories != null && categories.isNotEmpty)
        ? categories.first
        : null;
    context.read<SimilarBooksCubit>().getSimilarBooks(
      category: category,
      excludeId: widget.bookModel.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BookDetailsViewBody(
          bookModel: widget.bookModel,
          onRetrySimilar: _loadSimilar,
        ),
      ),
    );
  }
}
