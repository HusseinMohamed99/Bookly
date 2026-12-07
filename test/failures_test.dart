import 'package:bookly/core/errors/failures.dart';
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

    test('preserves existing 400, 404, and 500 mappings', () {
      final badRequestWithMessage = ServerFailure.fromResponse(
        400,
        <String, dynamic>{
          'error': <String, dynamic>{'message': 'Invalid parameter'},
        },
      );
      final badRequestFallback = ServerFailure.fromResponse(400, null);
      final notFound = ServerFailure.fromResponse(404, null);
      final serverError = ServerFailure.fromResponse(500, null);

      expect(badRequestWithMessage.message, 'Invalid parameter');
      expect(
        badRequestFallback.message,
        'Something went wrong, Please try later!',
      );
      expect(notFound.message, 'Your request not found, Please try later!');
      expect(serverError.message, 'Internal Server Error, Please try later!');
    });
  });
}
