import 'package:raff/core/errors/failures.dart';
import 'package:raff/core/services/api_service.dart';
import 'package:raff/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiService', () {
    test(
      'appends trimmed key query parameter and encodes URL query parameters',
      () async {
        final capturedUris = <Uri>[];
        final dio = Dio();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              capturedUris.add(options.uri);
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{'items': <dynamic>[]},
                ),
              );
            },
          ),
        );

        final apiService = ApiService(dio, apiKey: '  demo-test-key  ');
        final data = await apiService.get(
          endPoint: 'volumes?Filtering=free-ebooks&Sorting=newest&q=subject:programming',
        );

        expect(data['items'], isEmpty);
        expect(capturedUris, hasLength(1));
        final uri = capturedUris.single;
        expect(uri.scheme, 'https');
        expect(uri.host, 'www.googleapis.com');
        expect(uri.path, '/books/v1/volumes');
        expect(uri.queryParameters['Filtering'], 'free-ebooks');
        expect(uri.queryParameters['Sorting'], 'newest');
        expect(uri.queryParameters['q'], 'subject:programming');
        expect(uri.queryParameters['key'], 'demo-test-key');
        expect(uri.query, contains('q=subject%3Aprogramming'));
      },
    );

    test('builds valid Uri for endpoints without query strings or with leading slash', () {
      final uri = ApiService.buildRequestUri(
        endPoint: '/volumes',
        apiKey: 'demo-test-key',
      );

      expect(
        uri.toString(),
        'https://www.googleapis.com/books/v1/volumes?key=demo-test-key',
      );
    });

    test('throws MissingApiKeyException before making any request when key is empty', () async {
      var requestAttempted = false;
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requestAttempted = true;
            handler.next(options);
          },
        ),
      );

      final emptyKeyService = ApiService(dio, apiKey: '');
      final whitespaceKeyService = ApiService(dio, apiKey: '   ');

      await expectLater(
        emptyKeyService.get(endPoint: 'volumes?q=programming'),
        throwsA(isA<MissingApiKeyException>()),
      );
      await expectLater(
        whitespaceKeyService.get(endPoint: 'volumes?q=programming'),
        throwsA(isA<MissingApiKeyException>()),
      );
      expect(requestAttempted, isFalse);
    });

    test('HomeRepoImpl surfaces friendly message when key is empty', () async {
      final dio = Dio();
      final repo = HomeRepoImpl(ApiService(dio, apiKey: ''));

      final result = await repo.getFeaturedBooks();

      result.fold((failure) {
        expect(failure, isA<ServerFailure>());
        expect(failure.message, 'Books are unavailable right now.');
        expect(failure.message, isNot(contains('GOOGLE_BOOKS_API_KEY')));
        expect(failure.message, isNot(contains('--dart-define')));
      }, (_) => fail('Expected Left failure when API key is missing'));
    });
  });
}
