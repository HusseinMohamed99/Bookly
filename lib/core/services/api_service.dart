import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:raff/core/services/app_config.dart';

/// Thrown when no Books key was compiled in. The [message] is safe to
/// show users in either language context (the UI localizes it further);
/// the developer remedy is logged in debug builds only, never displayed.
class MissingApiKeyException implements Exception {
  const MissingApiKeyException([
    this.message = 'Books are unavailable right now.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl = 'https://www.googleapis.com/books/v1/';
  static const String _envApiKey = AppConfig.googleBooksApiKey;

  final Dio _dio;
  final String _apiKey;

  ApiService(this._dio, {String apiKey = _envApiKey}) : _apiKey = apiKey.trim();

  static Uri buildRequestUri({
    required String endPoint,
    required String apiKey,
  }) {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      if (kDebugMode) {
        debugPrint(
          'Raff: GOOGLE_BOOKS_API_KEY dart-define absent; '
          'books unavailable in this run.',
        );
      }
      throw const MissingApiKeyException();
    }

    final normalizedEndPoint = endPoint.startsWith('/')
        ? endPoint.substring(1)
        : endPoint;
    final resolvedUri = Uri.parse(_baseUrl).resolve(normalizedEndPoint);
    final queryParameters = <String, dynamic>{
      ...resolvedUri.queryParametersAll,
      'key': trimmedKey,
    };
    return resolvedUri.replace(queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> get({required String endPoint}) async {
    final requestUri = buildRequestUri(endPoint: endPoint, apiKey: _apiKey);
    final response = await _dio.getUri<dynamic>(requestUri);
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw const FormatException('Unexpected API response format.');
  }
}
