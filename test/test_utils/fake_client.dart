import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/network/dio_client.dart';

import 'fake_http_adapter.dart';

/// A real [DioClient] whose requests go to [adapter] (no network): for
/// checking the exact bodies the data sources send.
DioClient fakeClient(FakeHttpAdapter adapter) {
  final client = DioClient(
    config: AppConfig(
      apiBaseUrl: 'https://api.test/api/v1',
      apiTimeout: const Duration(seconds: 5),
      environment: AppEnvironment.dev,
      useSampleData: false,
    ),
    interceptors: const [],
  );
  client.dio.httpClientAdapter = adapter;
  return client;
}

/// `{success: true, data: …}`.
FakeRouteResponse ok(Object? data, [int status = 200]) =>
    FakeRouteResponse(status, {'success': true, 'data': data});
