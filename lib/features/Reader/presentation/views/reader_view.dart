import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/utils/constants.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_cubit.dart';
import 'package:raff/features/Library/presentation/view_model/favorites_cubit/favorites_state.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:raff/features/Settings/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// In-app reader: the Google Books preview embedded via WebView (package
/// approved by the owner by name, 2026-12-09), progress tracking and a
/// comfortable-font description. Preview availability is publisher-set;
/// when there is no preview link, or the embed fails to load, the UI says
/// so honestly and offers the browser as a fallback.
class ReaderView extends StatefulWidget {
  const ReaderView({super.key, required this.bookModel});

  final BookModel bookModel;

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  WebViewController? _previewController;
  bool _previewLoading = true;
  bool _previewFailed = false;
  final DateTime _sessionStart = DateTime.now();
  Timer? _sessionTimer;
  int _sessionMinutes = 0;
  List<int> _bookmarks = <int>[];

  String get _bookmarksKey => 'raff_reader_bookmarks_${bookModel.favoriteId}';

  BookModel get bookModel => widget.bookModel;

  @override
  void initState() {
    super.initState();
    _loadPreview();
    _bookmarks =
        (getIt.get<SharedPreferences>().getStringList(_bookmarksKey) ??
                const <String>[])
            .map(int.tryParse)
            .whereType<int>()
            .toList()
          ..sort();
    _sessionTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(
          () => _sessionMinutes = DateTime.now()
              .difference(_sessionStart)
              .inMinutes,
        );
      }
    });
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    super.dispose();
  }

  Future<void> _toggleBookmark(int page) async {
    setState(() {
      if (_bookmarks.contains(page)) {
        _bookmarks.remove(page);
      } else {
        _bookmarks = <int>[..._bookmarks, page]..sort();
      }
    });
    await getIt.get<SharedPreferences>().setStringList(
      _bookmarksKey,
      _bookmarks.map((page) => '$page').toList(),
    );
  }

  /// Builds the embeddable Google Books preview URL from the real volume
  /// id when present; otherwise falls back to the API preview link.
  Uri? get _previewUri {
    final id = bookModel.id;
    if (id != null && id.isNotEmpty) {
      return Uri.https('books.google.com', '/books', <String, String>{
        'id': id,
        'pg': 'PA1',
        'jscmd': 'SearchWithinVolume2',
        'output': 'embed',
      });
    }
    final link = bookModel.volumeInfo.previewLink;
    final uri = link == null ? null : Uri.tryParse(link);
    return (uri != null && uri.scheme == 'https') ? uri : null;
  }

  void _loadPreview() {
    final uri = _previewUri;
    if (uri == null) return;
    _previewLoading = true;
    _previewFailed = false;
    _previewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _previewLoading = false);
          },
          onWebResourceError: (error) {
            // Sub-resource errors are common inside the embed; only a
            // main-frame failure means the preview itself did not load.
            if (error.isForMainFrame ?? false) {
              if (mounted) {
                setState(() {
                  _previewLoading = false;
                  _previewFailed = true;
                });
              }
            }
          },
        ),
      )
      ..loadRequest(uri);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final info = bookModel.volumeInfo;
    final description = info.description?.trim();
    final previewLink = info.previewLink;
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
                Text(
                  strings.readerTitle,
                  style: AppTextStyles.textStyle20(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                BlocBuilder<SettingsCubit, SettingsState>(
                  builder: (context, state) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        onPressed: () => context
                            .read<SettingsCubit>()
                            .setReaderFontSize(state.readerFontSize - 1),
                        icon: const Icon(Icons.text_decrease_rounded),
                      ),
                      IconButton(
                        onPressed: () => context
                            .read<SettingsCubit>()
                            .setReaderFontSize(state.readerFontSize + 1),
                        icon: const Icon(Icons.text_increase_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: BookCover(
                imageUrl: bookModel.thumbnailUrl,
                title: bookModel.displayTitle,
                width: 140,
                height: 205,
                radius: 14,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              bookModel.displayTitle.isEmpty
                  ? strings.untitled
                  : bookModel.displayTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              bookModel.displayAuthor.isEmpty
                  ? strings.unknownAuthor
                  : bookModel.displayAuthor,
              textAlign: TextAlign.center,
              style: AppTextStyles.textStyle16(color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, state) {
                final favorite = state.byId(bookModel.favoriteId);
                final progress =
                    favorite?.progressPage ??
                    (state.continueBook?.id == bookModel.favoriteId
                        ? state.continueBook!.progressPage
                        : 0);
                final total = info.pageCount;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      strings.progressLabel(progress, total),
                      style: AppTextStyles.textStyle14(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (total != null && total > 0)
                      Slider(
                        value: progress.toDouble(),
                        max: total.toDouble(),
                        activeColor: AppColors.coral,
                        onChanged: favorite == null
                            ? null
                            : (value) => context
                                  .read<FavoritesCubit>()
                                  .setProgress(favorite.id, value.round()),
                      ),
                    if (favorite == null)
                      Text(
                        strings.addToShelf,
                        style: AppTextStyles.textStyle14(
                          color: AppColors.muted,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      strings.sessionMinutes(_sessionMinutes),
                      style: AppTextStyles.textStyle14(color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            strings.readerBookmarks,
                            style: AppTextStyles.textStyle16(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: favorite == null
                              ? null
                              : () => _toggleBookmark(progress),
                          icon: Icon(
                            _bookmarks.contains(progress)
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: AppColors.coral,
                          ),
                          label: Text(strings.addBookmark),
                        ),
                      ],
                    ),
                    if (_bookmarks.isEmpty)
                      Text(
                        strings.noBookmarks,
                        style: AppTextStyles.textStyle14(
                          color: AppColors.muted,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final page in _bookmarks)
                            InputChip(
                              label: Text(strings.bookmarkPage(page)),
                              avatar: const Icon(
                                Icons.bookmark_rounded,
                                size: 18,
                                color: AppColors.coral,
                              ),
                              onPressed: favorite == null
                                  ? null
                                  : () => context
                                        .read<FavoritesCubit>()
                                        .setProgress(favorite.id, page),
                              onDeleted: () => _toggleBookmark(page),
                              backgroundColor: AppColors.navyCard,
                              side: const BorderSide(color: AppColors.wood),
                            ),
                        ],
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            if (_previewController != null && !_previewFailed) ...<Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 520,
                  child: Stack(
                    children: <Widget>[
                      WebViewWidget(controller: _previewController!),
                      if (_previewLoading)
                        ColoredBox(
                          color: AppColors.navyCard,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const CircularProgressIndicator(
                                  color: AppColors.coral,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  strings.previewLoading,
                                  style: AppTextStyles.textStyle14(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ] else
              Text(
                _previewFailed
                    ? strings.previewFailed
                    : strings.previewUnavailable,
                style: AppTextStyles.textStyle14(color: AppColors.muted),
              ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                if (_previewFailed)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(_loadPreview),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(strings.retryPreview),
                    ),
                  ),
                if (_previewFailed &&
                    previewLink != null &&
                    previewLink.isNotEmpty)
                  const SizedBox(width: 10),
                if (previewLink != null && previewLink.isNotEmpty)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => urlLauncher(context, previewLink),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        foregroundColor: AppColors.navy,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_browser_rounded),
                      label: Text(
                        strings.openPreviewExternal,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              strings.readerHonestNote,
              style: AppTextStyles.textStyle14(color: AppColors.muted),
            ),
            const SizedBox(height: 28),
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, state) => Text(
                (description == null || description.isEmpty)
                    ? strings.noDescription
                    : description,
                style: TextStyle(fontSize: state.readerFontSize, height: 1.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
