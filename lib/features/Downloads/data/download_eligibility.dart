import 'package:raff/features/Home/data/models/book_model/book_model.dart';

/// A legitimately free offline copy offered by Google Books itself.
class DownloadOffer {
  const DownloadOffer({required this.format, required this.url});

  /// 'epub' or 'pdf'.
  final String format;
  final String url;
}

/// Honest eligibility: a download is offered ONLY when Google Books marks
/// the book public-domain or free AND returns a direct https download
/// link for an available epub/pdf. ACS token links (DRM fulfillment) are
/// never treated as downloads, and nothing is scraped or bypassed.
abstract final class DownloadEligibility {
  static DownloadOffer? offerFor(BookModel book) {
    final access = book.accessInfo;
    if (access == null) return null;
    final isFree =
        access.publicDomain == true ||
        access.accessViewStatus == 'FULL_PUBLIC_DOMAIN' ||
        book.saleInfo?.saleability == 'FREE';
    if (!isFree) return null;
    final epub = access.epub;
    if (epub?.isAvailable == true && _isHttps(epub?.downloadLink)) {
      return DownloadOffer(format: 'epub', url: epub!.downloadLink!);
    }
    final pdf = access.pdf;
    if (pdf?.isAvailable == true && _isHttps(pdf?.downloadLink)) {
      return DownloadOffer(format: 'pdf', url: pdf!.downloadLink!);
    }
    return null;
  }

  static bool _isHttps(String? url) =>
      url != null && url.trim().startsWith('https://');
}
