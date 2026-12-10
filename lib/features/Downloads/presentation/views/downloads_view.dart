import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/features/Downloads/data/download_service.dart';
import 'package:raff/features/Downloads/data/downloaded_book.dart';
import 'package:share_plus/share_plus.dart';

/// Offline copies: list, storage used, open (system viewer via share
/// sheet), delete. Only legitimately free Google Books copies land here.
class DownloadsView extends StatefulWidget {
  const DownloadsView({super.key});

  @override
  State<DownloadsView> createState() => _DownloadsViewState();
}

class _DownloadsViewState extends State<DownloadsView> {
  DownloadService get _service => getIt.get<DownloadService>();

  String _sizeLabel(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _open(DownloadedBook item) async {
    // Hand the file to the system viewer apps (PDF/EPUB readers).
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[XFile(item.filePath)], subject: item.title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final items = _service.list();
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
                  strings.downloadsTitle,
                  style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              strings.downloadsStorage(_sizeLabel(_service.totalSizeBytes)),
              style: AppTextStyles.textStyle14(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            if (items.isEmpty)
              Text(
                strings.downloadsEmpty,
                style: AppTextStyles.textStyle16(color: AppColors.muted),
              )
            else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: <Widget>[
                      BookCover(
                        imageUrl: item.thumbnail,
                        title: item.title,
                        width: 52,
                        height: 76,
                        radius: 8,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textStyle16(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${item.format.toUpperCase()} • '
                              '${_sizeLabel(item.sizeBytes)}',
                              style: AppTextStyles.textStyle14(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: strings.openDownload,
                        onPressed: () => _open(item),
                        icon: const Icon(
                          Icons.menu_book_rounded,
                          color: AppColors.amber,
                        ),
                      ),
                      IconButton(
                        tooltip: strings.deleteDownload,
                        onPressed: () async {
                          await _service.delete(item.bookId);
                          if (mounted) setState(() {});
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.coral,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
