import 'package:cleany/core/network/interceptors/server_notice_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/fake_http_adapter.dart';

/// `MAINTENANCE` and `APP_UPDATE_REQUIRED` can come from any call: a GET as
/// HTTP 200 with `success: false`, a write as HTTP 400.
void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;
  late List<(String, String?)> seen;

  setUp(() {
    seen = [];
    adapter = FakeHttpAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ServerNoticeInterceptor((c, m, _) => seen.add((c, m))));
  });

  test('a GET answering MAINTENANCE reports the team message', () async {
    adapter.on(
      '/catalog',
      (_, _) => FakeRouteResponse(200, {
        'success': false,
        'code': 'MAINTENANCE',
        'message': 'Back at 10:00',
        'data': null,
      }),
    );
    await dio.get<dynamic>('/catalog');
    expect(seen, [('MAINTENANCE', 'Back at 10:00')]);
  });

  test('a write answering APP_UPDATE_REQUIRED (400) is reported', () async {
    adapter.on(
      '/bookings',
      (_, _) => FakeRouteResponse(400, {
        'success': false,
        'code': 'APP_UPDATE_REQUIRED',
        'message': 'Please update',
      }),
    );
    await expectLater(dio.post<dynamic>('/bookings'), throwsA(anything));
    expect(seen.single.$1, 'APP_UPDATE_REQUIRED');
  });

  test('other failures and successes say nothing', () async {
    adapter
      ..on('/a', (_, _) => FakeRouteResponse(200, {'success': true, 'data': 1}))
      ..on(
        '/b',
        (_, _) => FakeRouteResponse(400, {
          'success': false,
          'code': 'SLOT_TAKEN',
          'message': 'x',
        }),
      );
    await dio.get<dynamic>('/a');
    await expectLater(dio.post<dynamic>('/b'), throwsA(anything));
    expect(seen, isEmpty);
  });
}
