import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/routing/app_router.dart';
import 'package:raff/core/services/service_locator.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/theme/app_text_styles.dart';
import 'package:raff/core/widgets/custom_snack_bar.dart';
import 'package:raff/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:raff/features/Isbn/data/isbn.dart';

/// ISBN entry: camera barcode scan with manual fallback. A valid ISBN
/// (checksum-verified) is looked up on Google Books and opens the book
/// details, where it can be shelved like any other book.
class IsbnScanView extends StatefulWidget {
  const IsbnScanView({super.key});

  @override
  State<IsbnScanView> createState() => _IsbnScanViewState();
}

class _IsbnScanViewState extends State<IsbnScanView> {
  final MobileScannerController _scanner = MobileScannerController(
    formats: const <BarcodeFormat>[BarcodeFormat.ean13, BarcodeFormat.ean8],
  );
  final TextEditingController _manual = TextEditingController();
  bool _busy = false;
  bool _handled = false;

  @override
  void dispose() {
    _scanner.dispose();
    _manual.dispose();
    super.dispose();
  }

  Future<void> _lookup(String raw) async {
    if (_busy) return;
    final strings = context.strings;
    final isbn = Isbn.normalize(raw);
    if (isbn == null || !Isbn.isValid(isbn)) {
      customSnackBar(context, strings.isbnInvalid);
      return;
    }
    setState(() => _busy = true);
    final result = await getIt.get<HomeRepoImpl>().getBookByIsbn(isbn);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold((_) => customSnackBar(context, strings.isbnNotFound), (page) {
      if (page.books.isEmpty) {
        customSnackBar(context, strings.isbnNotFound);
      } else {
        GoRouter.of(
          context,
        ).pushReplacement(AppRouter.bookDetailsView, extra: page.books.first);
      }
    });
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || _busy) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && Isbn.isValid(value)) {
        _handled = true;
        _lookup(value);
        return;
      }
    }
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
                Text(
                  strings.isbnScanTitle,
                  style: AppTextStyles.textStyle30(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              strings.isbnScanHint,
              style: AppTextStyles.textStyle14(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 300,
                child: MobileScanner(
                  controller: _scanner,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => ColoredBox(
                    color: AppColors.navyCard,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          error.errorCode ==
                                  MobileScannerErrorCode.permissionDenied
                              ? strings.isbnCameraDenied
                              : strings.isbnCameraDenied,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.textStyle14(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _manual,
              keyboardType: TextInputType.text,
              decoration: InputDecoration(
                labelText: strings.isbnManualLabel,
                hintText: '978-…',
                border: const OutlineInputBorder(),
              ),
              onSubmitted: _lookup,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _busy ? null : () => _lookup(_manual.text),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search_rounded),
              label: Text(strings.isbnLookup),
            ),
          ],
        ),
      ),
    );
  }
}
