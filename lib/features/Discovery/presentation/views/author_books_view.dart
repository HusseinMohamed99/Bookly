import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/shelf_widgets.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:raff/features/Home/presentation/views/widgets/books_list_view_item.dart';

/// Author tap → that author's free books (`inauthor:`), excluding the
/// book the owner came from.
class AuthorBooksView extends StatefulWidget {
  const AuthorBooksView({super.key, required this.author, this.excludeId});

  final String author;
  final String? excludeId;

  @override
  State<AuthorBooksView> createState() => _AuthorBooksViewState();
}

class _AuthorBooksViewState extends State<AuthorBooksView> {
  late Future<List<BookModel>?> _future;
  String? _error;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<BookModel>?> _load() async {
    final result = await getIt.get<HomeRepoImpl>().getAuthorBooks(
      author: widget.author,
      excludeId: widget.excludeId,
    );
    return result.fold((failure) {
      _error = failure.message;
      return null;
    }, (page) => page.books);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: <Widget>[
            Row(
              children: <Widget>[
                IconButton(
                  onPressed: () => GoRouter.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        strings.authorBooks,
                        style: AppTextStyles.textStyle20(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        widget.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.textStyle14(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FutureBuilder<List<BookModel>?>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const ShelfShimmer(horizontal: false);
                }
                final books = snapshot.data;
                if (books == null) {
                  return ShelfErrorView(
                    message: _error ?? strings.somethingWentWrong,
                    onRetry: () => setState(() => _future = _load()),
                  );
                }
                if (books.isEmpty) {
                  return ShelfEmptyView(message: strings.emptyShelf);
                }
                return Column(
                  children: books
                      .map((book) => BooksListViewItem(bookModel: book))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
