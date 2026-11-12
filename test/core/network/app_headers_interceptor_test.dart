import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:cleany/core/network/interceptors/app_headers_interceptor.dart';

import '../../test_utils/fake_http_adapter.dart';
import '../../test_utils/hive_test_utils.dart';

void main() {
  late HiveTestHarness harness;
  late FakeHttpAdapter adapter;
  late Dio dio;
  late String language;
  final seen = <Map<String, dynamic>>[];

  setUp(() async {
    harness = HiveTestHarness();
    await harness.setUp();
    PackageInfo.setMockInitialValues(
      appName: 'Tamelite',
      packageName: 'com.sayndtech.temelite',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
    language = 'en';
    seen.clear();
    adapter = FakeHttpAdapter()
      ..on('/ping', (options, _) {
        seen.add(Map.of(options.headers));
        return FakeRouteResponse(200, {'success': true, 'data': {}});
      });
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AppHeadersInterceptor(
          hiveService: harness.hiveService,
          languageCode: () => language,
        ),
      );
  });
  tearDown(() => harness.tearDown());

  test(
    'sends version, platform, device id and language on every call',
    () async {
      await dio.get('/ping');
      final h = seen.single;

      expect(h['X-App-Version'], '1.2.3');
      expect(h['X-Platform'], anyOf('ios', 'android'));
      expect(h['X-Locale'], 'en');
      expect(h['Accept-Language'], 'en');
      // RFC 4122 v4, and within the API's pattern (^[A-Za-z0-9._:-]+$).
      expect(
        h['X-Device-Id'],
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    },
  );

  test('device id is created once and reused (even by a new client)', () async {
    await dio.get('/ping');
    await dio.get('/ping');
    final secondClient = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AppHeadersInterceptor(
          hiveService: harness.hiveService,
          languageCode: () => language,
        ),
      );
    await secondClient.get('/ping');

    expect(seen.map((h) => h['X-Device-Id']).toSet(), hasLength(1));
  });

  test('a language switch applies to the very next request', () async {
    await dio.get('/ping');
    language = 'ar';
    await dio.get('/ping');

    expect(seen.first['X-Locale'], 'en');
    expect(seen.last['X-Locale'], 'ar');
    expect(seen.last['Accept-Language'], 'ar');
  });

  test('an unsupported language falls back to English', () async {
    language = 'fr';
    await dio.get('/ping');

    expect(seen.single['X-Locale'], 'en');
  });

  test("the web sends no version or platform: the phones' minimum "
      "version can't be applied to it", () async {
    dio.interceptors
      ..clear()
      ..add(
        AppHeadersInterceptor(
          hiveService: harness.hiveService,
          languageCode: () => language,
          isWeb: true,
        ),
      );
    await dio.get('/ping');
    final h = seen.single;
    expect(h.containsKey('X-App-Version'), isFalse);
    expect(h.containsKey('X-Platform'), isFalse);
    expect(h['X-Device-Id'], isNotNull);
    expect(h['X-Locale'], 'en');
  });
}
