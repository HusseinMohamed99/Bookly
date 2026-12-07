import 'package:bookly/core/errors/failures.dart';
import 'package:bookly/core/utils/api_service.dart';
import 'package:bookly/features/Home/data/models/repos/home_repo_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeApiService implements ApiService {
  _FakeApiService({this.handler});

  final Future<Map<String, dynamic>> Function(String endPoint)? handler;
  final List<String> requestedEndpoints = <String>[];

  @override
  Future<Map<String, dynamic>> get({required String endPoint}) async {
    requestedEndpoints.add(endPoint);
    if (handler != null) {
      return handler!(endPoint);
    }
    return <String, dynamic>{};
  }
}

Map<String, dynamic> _validBookJson(String id, String title) =>
    <String, dynamic>{
      'id': id,
      'volumeInfo': <String, dynamic>{
        'title': title,
        'authors': <String>['Author $id'],
      },
    };

void main() {
  group('HomeRepoImpl', () {
    test(
      'returns parsed books for normal items across all endpoints',
      () async {
        final apiService = _FakeApiService(
          handler: (_) async => <String, dynamic>{
            'items': <dynamic>[
              _validBookJson('1', 'Book One'),
              _validBookJson('2', 'Book Two'),
            ],
          },
        );
        final repo = HomeRepoImpl(apiService);

        final newest = await repo.getNewestBooks();
        final featured = await repo.getFeaturedBooks();
        final similar = await repo.getSimilarBooks();

        expect(newest.isRight(), isTrue);
        newest.fold((failure) => fail('Expected Right, got $failure'), (books) {
          expect(books.length, 2);
          expect(books[0].id, '1');
          expect(books[1].volumeInfo.title, 'Book Two');
        });

        expect(featured.isRight(), isTrue);
        expect(similar.isRight(), isTrue);
        expect(apiService.requestedEndpoints, <String>[
          'volumes?Filtering=free-ebooks&Sorting=newest&q=subject:programming',
          'volumes?Filtering=free-ebooks&q=programming',
          'volumes?Filtering=free-ebooks&sorting=similar&q=programming',
        ]);
      },
    );

    test('returns empty list when data["items"] is null', () async {
      final apiService = _FakeApiService(
        handler: (_) async => <String, dynamic>{'items': null},
      );
      final repo = HomeRepoImpl(apiService);

      final result = await repo.getFeaturedBooks();

      result.fold(
        (failure) => fail('Expected Right, got $failure'),
        (books) => expect(books, isEmpty),
      );
    });

    test('skips malformed items while keeping valid books', () async {
      final apiService = _FakeApiService(
        handler: (_) async => <String, dynamic>{
          'items': <dynamic>[
            _validBookJson('1', 'Good Book First'),
            <String, dynamic>{'id': 'bad-missing-volumeInfo'},
            'not-a-map',
            _validBookJson('2', 'Good Book Second'),
          ],
        },
      );
      final repo = HomeRepoImpl(apiService);

      final result = await repo.getNewestBooks();

      result.fold((failure) => fail('Expected Right, got $failure'), (books) {
        expect(books.length, 2);
        expect(books[0].id, '1');
        expect(books[1].id, '2');
      });
    });

    test(
      'handles DioException with null response or null message safely',
      () async {
        final nullResponseApi = _FakeApiService(
          handler: (_) async => throw DioException(
            requestOptions: RequestOptions(path: '/volumes'),
            type: DioExceptionType.badResponse,
          ),
        );
        final nullMessageApi = _FakeApiService(
          handler: (_) async => throw DioException(
            requestOptions: RequestOptions(path: '/volumes'),
            type: DioExceptionType.unknown,
          ),
        );

        final res1 = await HomeRepoImpl(nullResponseApi).getFeaturedBooks();
        final res2 = await HomeRepoImpl(nullMessageApi).getFeaturedBooks();

        res1.fold(
          (failure) => expect(failure, isA<ServerFailure>()),
          (_) => fail('Expected Left failure'),
        );
        res2.fold(
          (failure) =>
              expect(failure.message, 'Unexpected Error, Please try again!'),
          (_) => fail('Expected Left failure'),
        );
      },
    );
  });
}
