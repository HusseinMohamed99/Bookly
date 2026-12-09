import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/utils/constants.dart';
import 'package:raff/core/widgets/book_cover.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:share_plus/share_plus.dart';

/// Branded share card rendered in-app and shared as a real PNG image file
/// via share_plus (approved by the owner by name, 2026-12-09), plus
/// copy/WhatsApp/email text sharing as fallbacks.
Future<void> showShareBookDialog(BuildContext context, BookModel book) {
  final strings = AppStrings.of(context);
  final text = strings.shareText(
    book.displayTitle.isEmpty ? strings.untitled : book.displayTitle,
    book.displayAuthor,
    book.volumeInfo.previewLink ?? book.volumeInfo.infoLink,
  );
  final cardKey = GlobalKey();
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.navy,
      title: Text(
        strings.shareBook,
        style: AppTextStyles.textStyle18(
          color: AppColors.cream,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          RepaintBoundary(
            key: cardKey,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[AppColors.navyLight, AppColors.navyCard],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.wood),
              ),
              child: Row(
                children: <Widget>[
                  BookCover(
                    imageUrl: book.thumbnailUrl,
                    title: book.displayTitle,
                    width: 72,
                    height: 106,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          book.displayTitle.isEmpty
                              ? strings.untitled
                              : book.displayTitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.textStyle18(
                            color: AppColors.cream,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (book.displayAuthor.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            book.displayAuthor,
                            style: AppTextStyles.textStyle14(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          strings.appTitle,
                          style: AppTextStyles.textStyle14(
                            color: AppColors.coral,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              ActionChip(
                avatar: const Icon(Icons.image_rounded, size: 18),
                label: Text(strings.shareAsImage),
                onPressed: () async {
                  try {
                    final boundary =
                        cardKey.currentContext!.findRenderObject()!
                            as RenderRepaintBoundary;
                    final image = await boundary.toImage(pixelRatio: 3);
                    final byteData = await image.toByteData(
                      format: ui.ImageByteFormat.png,
                    );
                    if (byteData == null) {
                      throw StateError('card capture returned no bytes');
                    }
                    await SharePlus.instance.share(
                      ShareParams(
                        files: <XFile>[
                          XFile.fromData(
                            byteData.buffer.asUint8List(),
                            name: 'raff-book.png',
                            mimeType: 'image/png',
                          ),
                        ],
                        text: text,
                      ),
                    );
                  } catch (_) {
                    if (dialogContext.mounted) {
                      customSnackBar(dialogContext, strings.shareImageFailed);
                    }
                  }
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.copy_rounded, size: 18),
                label: Text(strings.copyShareText),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (dialogContext.mounted) {
                    customSnackBar(dialogContext, strings.copied);
                  }
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.chat_rounded, size: 18),
                label: Text(strings.shareViaWhatsApp),
                onPressed: () => urlLauncher(
                  dialogContext,
                  'https://wa.me/?text=${Uri.encodeComponent(text)}',
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.mail_rounded, size: 18),
                label: Text(strings.shareViaEmail),
                onPressed: () => urlLauncher(
                  dialogContext,
                  'mailto:?subject=${Uri.encodeComponent(book.displayTitle)}'
                  '&body=${Uri.encodeComponent(text)}',
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
