import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raff/features/Downloads/data/download_service.dart';
import 'package:raff/features/Home/data/models/book_model/access_info.dart';
import 'package:raff/features/Home/data/models/book_model/book_model.dart';
import 'package:raff/features/Home/data/models/book_model/pdf.dart';
import 'package:raff/features/Home/data/models/book_model/volume_info.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

BookModel flatland() => const BookModel(
  id: 'HKackp-vG-YC',
  volumeInfo: VolumeInfo(title: 'Flatland', imageLinks: null),
  accessInfo: AccessInfo(
    publicDomain: true,
    accessViewStatus: 'FULL_PUBLIC_DOMAIN',
    pdf: Pdf(
      isAvailable: true,
      downloadLink: 'http://books.google.com/books/download/Flatland.pdf?id=HKackp-vG-YC&output=pdf',
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('raff_dl_test');
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<DownloadService> serviceWith(_FakeAdapter adapter) async {
    final dio = Dio()..httpClientAdapter = adapter;
    return DownloadService(
      await SharedPreferences.getInstance(),
      dio: dio,
      documentsDirectory: () async => tempDir,
    );
  }

  test('valid PDF accepted, browser UA sent, http link upgraded', () async {
    final adapter = _FakeAdapter(
      (_) async => ResponseBody.fromBytes(
        <int>[...'%PDF-1.4 fake'.codeUnits],
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/pdf'],
        },
      ),
    );
    final service = await serviceWith(adapter);
    final result = await service.download(flatland());

    expect(result.isSuccess, isTrue);
    expect(result.item?.format, 'pdf');
    expect(await File(result.item!.filePath).exists(), isTrue);
    expect(adapter.requests.single.uri.scheme, 'https');
    expect(
      adapter.requests.single.headers['User-Agent'],
      contains('Mozilla/5.0'),
    );
    expect(adapter.requests.single.followRedirects, isTrue);
  });

  test('HTML interstitial rejected as invalidFile, nothing saved', () async {
    final adapter = _FakeAdapter(
      (_) async => ResponseBody.fromString(
        '<html><title>302 Moved</title>sorry</html>',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['text/html; charset=UTF-8'],
        },
      ),
    );
    final service = await serviceWith(adapter);
    final result = await service.download(flatland());

    expect(result.failure, DownloadFailure.invalidFile);
    expect(service.list(), isEmpty);
    expect(
      await Directory('${tempDir.path}/raff_downloads').list().isEmpty,
      isTrue,
    );
  });

  test('403 reported unavailable without retry', () async {
    final adapter = _FakeAdapter(
      (_) async => ResponseBody.fromString('Forbidden', 403),
    );
    final service = await serviceWith(adapter);
    final result = await service.download(flatland());

    expect(result.failure, DownloadFailure.unavailable);
    expect(adapter.requests, hasLength(1));
  });

  test('transient connection error retried once then succeeds', () async {
    var calls = 0;
    final adapter = _FakeAdapter((options) async {
      calls++;
      if (calls == 1) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      }
      return ResponseBody.fromBytes(<int>[...'%PDF-1.7 ok'.codeUnits], 200);
    });
    final service = await serviceWith(adapter);
    final result = await service.download(flatland());

    expect(result.isSuccess, isTrue);
    expect(calls, 2);
  });

  test('persistent network failure reported after one retry', () async {
    final adapter = _FakeAdapter(
      (options) async => throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
      ),
    );
    final service = await serviceWith(adapter);
    final result = await service.download(flatland());

    expect(result.failure, DownloadFailure.network);
    expect(adapter.requests, hasLength(2));
  });
}
