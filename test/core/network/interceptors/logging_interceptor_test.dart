import 'package:dio/dio.dart';
import 'package:cleany/core/network/interceptors/logging_interceptor.dart';
import 'package:cleany/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_utils/fake_http_adapter.dart';

/// A test double that records every message instead of writing to the
/// real `logger` package sink, so tests can assert on exactly what would
/// have been logged.
class _RecordingLogger extends AppLogger {
  final List<String> debugMessages = [];
  final List<String> errorMessages = [];

  @override
  void debug(String message) => debugMessages.add(message);

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      errorMessages.add(message);
}

void main() {
  late _RecordingLogger logger;
  late FakeHttpAdapter adapter;
  late Dio dio;

  setUp(() {
    logger = _RecordingLogger();
    adapter = FakeHttpAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      // Release-style logging: one line per call, no headers or bodies.
      ..interceptors.add(AppLoggingInterceptor(logger, verbose: false));
  });

  test(
    'logs a request line and a response line for a successful call',
    () async {
      adapter.on(
        '/users',
        (options, callNumber) => FakeRouteResponse(200, {'id': 1}),
      );

      await dio.get<void>(
        '/users',
        options: Options(
          headers: {'Authorization': 'Bearer super-secret-token'},
        ),
      );

      expect(logger.debugMessages, hasLength(2));
      expect(logger.debugMessages[0], contains('GET'));
      expect(logger.debugMessages[0], contains('/users'));
      expect(logger.debugMessages[1], contains('200'));
      expect(logger.debugMessages[1], contains('GET'));
      expect(logger.errorMessages, isEmpty);

      // Every logged line, over the whole request/response cycle, must never
      // contain the token or a raw body — only method/path/status.
      for (final line in [...logger.debugMessages, ...logger.errorMessages]) {
        expect(line, isNot(contains('super-secret-token')));
        expect(line, isNot(contains('Authorization')));
      }
    },
  );

  test('logs an error line (with status code) for a failed call', () async {
    adapter.on(
      '/broken',
      (options, callNumber) => FakeRouteResponse(500, {'password': 'hunter2'}),
    );

    await expectLater(dio.get<void>('/broken'), throwsA(isA<DioException>()));

    expect(logger.debugMessages, hasLength(1)); // request line only
    expect(logger.errorMessages, hasLength(1));
    expect(logger.errorMessages.single, contains('500'));
    expect(logger.errorMessages.single, contains('/broken'));
    expect(logger.errorMessages.single, isNot(contains('hunter2')));
  });

  test('logs exactly one request and one response/error line per call under '
      '100 concurrent requests (no lost or duplicated log lines)', () async {
    adapter.on(
      '/items',
      (options, callNumber) => FakeRouteResponse(200, {'n': callNumber}),
    );

    await Future.wait(List.generate(100, (_) => dio.get<void>('/items')));

    expect(
      logger.debugMessages.where((m) => m.startsWith('Request ')),
      hasLength(100),
    );
    expect(
      logger.debugMessages.where((m) => m.startsWith('Response ')),
      hasLength(100),
    );
    expect(logger.errorMessages, isEmpty);
  });

  test('release: a failure also names the server error code', () async {
    adapter.on(
      '/auth/google',
      (options, callNumber) => FakeRouteResponse(400, {
        'success': false,
        'message': 'Choose a card first',
        'code': 'CARD_TYPE_REQUIRED',
      }),
    );
    await expectLater(
      dio.post<void>('/auth/google'),
      throwsA(isA<DioException>()),
    );
    expect(
      logger.errorMessages.single,
      'Response POST https://api.test/auth/google · Status code: 400 · '
      'CARD_TYPE_REQUIRED',
    );
  });

  group('debug (verbose)', () {
    late Dio verboseDio;
    setUp(() {
      verboseDio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter
        ..interceptors.add(AppLoggingInterceptor(logger, verbose: true));
    });

    test(
      'shows headers and bodies, hiding passwords and shortening tokens',
      () async {
        adapter.on(
          '/auth/login',
          (options, callNumber) => FakeRouteResponse(200, {
            'success': true,
            'data': {
              'accessToken': 'eyJhbGciOiJIUzI1NiJ9.long-access-token-value',
              'member': {'name': 'Sara'},
            },
          }),
        );
        await verboseDio.post<void>(
          '/auth/login',
          data: {'email': 'sara@example.com', 'password': 'hunter2'},
          options: Options(
            headers: {'Authorization': 'Bearer super-secret-token-abcdef'},
          ),
        );

        final request = logger.debugMessages[0];
        final response = logger.debugMessages[1];
        expect(request, contains('Headers:'));
        expect(request, contains('Authorization'));
        expect(request, contains('"email": "sara@example.com"'));
        expect(response, contains('"name": "Sara"'));

        final all = [...logger.debugMessages, ...logger.errorMessages].join();
        expect(all, isNot(contains('hunter2')));
        expect(all, contains('••••'));
        expect(all, isNot(contains('super-secret-token-abcdef')));
        expect(all, isNot(contains('long-access-token-value')));
      },
    );

    test('shows the error body', () async {
      adapter.on(
        '/auth/google',
        (options, callNumber) => FakeRouteResponse(400, {
          'success': false,
          'message': 'Choose a card first',
          'code': 'CARD_TYPE_REQUIRED',
        }),
      );
      await expectLater(
        verboseDio.post<void>('/auth/google', data: {'idToken': 'x' * 40}),
        throwsA(isA<DioException>()),
      );
      // Same shape as a normal response: URL, status code, then body.
      final lines = logger.errorMessages.single.split('\n');
      expect(lines[0], 'Response POST https://api.test/auth/google');
      expect(lines[1], 'Status code: 400');
      expect(logger.errorMessages.single, contains('Body:'));
      expect(
        logger.errorMessages.single,
        contains('"code": "CARD_TYPE_REQUIRED"'),
      );
      expect(logger.debugMessages.single, isNot(contains('x' * 40)));
    });
  });
}
