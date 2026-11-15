import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/network/dio_client.dart';
import 'package:cleany/core/network/interceptors/offline_interceptor.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Never implements HttpClientAdapter {
  var calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    calls++;
    return Future.value(ResponseBody.fromString('{}', 200));
  }

  @override
  void close({bool force = false}) {}
}

/// QA A2: offline on Help took ~38 s (no network in airplane mode: the
/// DNS lookup isn't covered by the connect timeout). With no connection
/// the request isn't tried: "no internet" at once.
void main() {
  DioClient client(bool online, _Never adapter) {
    final c = DioClient(
      config: AppConfig(
        apiBaseUrl: 'https://example.invalid/api/v1',
        apiTimeout: const Duration(seconds: 30),
        environment: AppEnvironment.dev,
      ),
      interceptors: [OfflineInterceptor(() async => online)],
    );
    c.dio.httpClientAdapter = adapter;
    return c;
  }

  test('no connection: NoInternetException without a request', () async {
    final adapter = _Never();
    final sw = Stopwatch()..start();
    await expectLater(
      client(false, adapter).get('/support'),
      throwsA(isA<NoInternetException>()),
    );
    expect(sw.elapsed, lessThan(const Duration(seconds: 1)));
    expect(adapter.calls, 0);
  });

  test('a connection: the request goes', () async {
    final adapter = _Never();
    await client(true, adapter).get('/support');
    expect(adapter.calls, 1);
  });
}
