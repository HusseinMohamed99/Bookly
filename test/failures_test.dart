import 'package:raff/core/errors/failures.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServerFailure.fromResponse', () {
    test('maps statusCode 429 to distinct daily quota message', () {
      final failure = ServerFailure.fromResponse(429, <String, dynamic>{
        'error': <String, dynamic>{'message': 'Quota exceeded.'},
      });

      expect(
        failure.message,
        'Daily book quota reached. Please try again later.',
      );

      final dioFailure = ServerFailure.fromDioError(
        DioException(
          requestOptions: RequestOptions(path: '/volumes'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/volumes'),
            statusCode: 429,
          ),
        ),
      );

      expect(
        dioFailure.message,
        'Daily book quota reached. Please try again later.',
      );
    });

    test('400, 404, 500 map to friendly message, raw server text hidden', () {
      final badRequestWithMessage = ServerFailure.fromResponse(
        400,
        <String, dynamic>{
          'error': <String, dynamic>{'message': 'Invalid parameter'},
        },
      );
      final badRequestFallback = ServerFailure.fromResponse(400, null);
      final notFound = ServerFailure.fromResponse(404, null);
      final serverError = ServerFailure.fromResponse(500, null);

      expect(badRequestWithMessage.message, 'Books are unavailable right now.');
      expect(
        badRequestFallback.message,
        'Books are unavailable right now.',
      );
      expect(notFound.message, 'Books are unavailable right now.');
      expect(serverError.message, 'Books are unavailable right now.');
    });
  });
}
