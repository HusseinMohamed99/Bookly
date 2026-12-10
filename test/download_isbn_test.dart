import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Downloads/data/download_eligibility.dart';
import 'package:raff/features/Home/data/models/book_model/access_info.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_model/epub.dart';
import 'package:raff/features/Home/data/models/book_model/pdf.dart';
import 'package:raff/features/Home/data/models/book_model/sale_info.dart';
import 'package:raff/features/Home/data/models/book_model/volume_info.dart';
import 'package:raff/features/Isbn/data/isbn.dart';

BookModel book({AccessInfo? access, SaleInfo? sale}) => BookModel(
  id: 'x',
  volumeInfo: const VolumeInfo(title: 'T', imageLinks: null),
  accessInfo: access,
  saleInfo: sale,
);

void main() {
  group('DownloadEligibility', () {
    test('public domain epub download link is eligible', () {
      final offer = DownloadEligibility.offerFor(
        book(
          access: const AccessInfo(
            publicDomain: true,
            epub: Epub(
              isAvailable: true,
              downloadLink: 'https://books.google.example/x.epub',
            ),
          ),
        ),
      );
      expect(offer?.format, 'epub');
    });

    test('free saleability pdf is eligible when epub absent', () {
      final offer = DownloadEligibility.offerFor(
        book(
          access: const AccessInfo(
            pdf: Pdf(
              isAvailable: true,
              downloadLink: 'https://books.google.example/x.pdf',
            ),
          ),
          sale: const SaleInfo(saleability: 'FREE'),
        ),
      );
      expect(offer?.format, 'pdf');
    });

    test('paid / not-public-domain books are never eligible', () {
      expect(
        DownloadEligibility.offerFor(
          book(
            access: const AccessInfo(
              publicDomain: false,
              epub: Epub(
                isAvailable: true,
                downloadLink: 'https://books.google.example/x.epub',
              ),
            ),
            sale: const SaleInfo(saleability: 'FOR_SALE'),
          ),
        ),
        isNull,
      );
    });

    test('ACS token link alone is not a download', () {
      expect(
        DownloadEligibility.offerFor(
          book(
            access: const AccessInfo(
              publicDomain: true,
              epub: Epub(
                isAvailable: true,
                acsTokenLink: 'https://books.google.example/acs',
              ),
            ),
          ),
        ),
        isNull,
      );
    });

    test('http non-Google or unavailable or missing access rejected', () {
      expect(
        DownloadEligibility.offerFor(
          book(
            access: const AccessInfo(
              publicDomain: true,
              pdf: Pdf(
                isAvailable: true,
                downloadLink: 'http://evil.example/x.pdf',
              ),
            ),
          ),
        ),
        isNull,
      );
      expect(
        DownloadEligibility.offerFor(
          book(
            access: const AccessInfo(
              publicDomain: true,
              pdf: Pdf(
                isAvailable: false,
                downloadLink: 'https://books.google.example/x.pdf',
              ),
            ),
          ),
        ),
        isNull,
      );
      expect(DownloadEligibility.offerFor(book()), isNull);
    });

    test('http Google Books pdf link (Flatland-style) normalized to https', () {
      final offer = DownloadEligibility.offerFor(
        book(
          access: const AccessInfo(
            publicDomain: true,
            accessViewStatus: 'FULL_PUBLIC_DOMAIN',
            pdf: Pdf(
              isAvailable: true,
              downloadLink: 'http://books.google.com/books/download/Flatland.pdf?id=HKackp-vG-YC&output=pdf',
            ),
          ),
        ),
      );
      expect(offer?.format, 'pdf');
      expect(
        offer?.url,
        'https://books.google.com/books/download/Flatland.pdf?id=HKackp-vG-YC&output=pdf',
      );
    });

    test('downloadLink parses from Google Books JSON shape', () {
      final parsed = BookModel.fromJson(<String, dynamic>{
        'id': 'x',
        'volumeInfo': <String, dynamic>{'title': 'T'},
        'accessInfo': <String, dynamic>{
          'publicDomain': true,
          'epub': <String, dynamic>{
            'isAvailable': true,
            'downloadLink': 'https://books.google.example/x.epub',
          },
        },
      });
      expect(DownloadEligibility.offerFor(parsed)?.format, 'epub');
    });
  });

  group('Isbn', () {
    test('valid ISBN-13 with and without hyphens', () {
      expect(Isbn.isValid('978-0-13-468599-1'), isTrue);
      expect(Isbn.normalize('978 0 13 468599 1'), '9780134685991');
    });

    test('valid ISBN-10 including X check digit', () {
      expect(Isbn.isValid('0-13-468599-7'), isTrue);
      expect(Isbn.isValid('0-8044-2957-X'), isTrue);
    });

    test('bad checksum rejected', () {
      expect(Isbn.isValid('978-0-13-468599-2'), isFalse);
      expect(Isbn.isValid('0-13-468599-8'), isFalse);
    });

    test('garbage shapes rejected', () {
      expect(Isbn.isValid(''), isFalse);
      expect(Isbn.isValid('12345'), isFalse);
      expect(Isbn.isValid('97801346859912'), isFalse);
      expect(Isbn.isValid('abcdefghij'), isFalse);
      expect(Isbn.normalize('978-0-13'), isNull);
    });
  });
}
