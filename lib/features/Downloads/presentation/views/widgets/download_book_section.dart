import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:raff/features/Downloads/data/download_eligibility.dart';
import 'package:raff/features/Downloads/data/download_service.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';

/// Offline-copy action on book details. Shows the download button only
/// when Google Books legitimately offers a free epub/pdf; otherwise an
/// honest unavailable note. Already-downloaded books link to the list.
class DownloadBookSection extends StatefulWidget {
  const DownloadBookSection({super.key, required this.book});

  final BookModel book;

  @override
  State<DownloadBookSection> createState() => _DownloadBookSectionState();
}

class _DownloadBookSectionState extends State<DownloadBookSection> {
  bool _busy = false;

  DownloadService get _service => getIt.get<DownloadService>();

  Future<void> _download() async {
    final strings = context.strings;
    setState(() => _busy = true);
    final result = await _service.download(widget.book);
    if (!mounted) return;
    setState(() => _busy = false);
    final message = switch (result.failure) {
      null => strings.downloadDone,
      DownloadFailure.unavailable ||
      DownloadFailure.ineligible => strings.downloadFailedUnavailable,
      DownloadFailure.invalidFile => strings.downloadFailedInvalid,
      DownloadFailure.network => strings.downloadFailed,
    };
    customSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final offer = DownloadEligibility.offerFor(widget.book);
    final existing = _service.byBookId(widget.book.favoriteId);
    if (existing != null) {
      return OutlinedButton.icon(
        onPressed: () => GoRouter.of(context).push(AppRouter.downloadsView),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.amber,
          side: const BorderSide(color: AppColors.wood),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.download_done_rounded),
        label: Text('${strings.downloadedBadge} • ${strings.downloadsTitle}'),
      );
    }
    if (offer == null) {
      return Text(
        strings.downloadUnavailable,
        textAlign: TextAlign.center,
        style: AppTextStyles.textStyle14(color: AppColors.muted),
      );
    }
    return OutlinedButton.icon(
      onPressed: _busy ? null : _download,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.amber,
        side: const BorderSide(color: AppColors.wood),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.download_rounded),
      label: Text(
        _busy
            ? strings.downloading
            : '${strings.downloadOffline} (${offer.format.toUpperCase()})',
      ),
    );
  }
}
