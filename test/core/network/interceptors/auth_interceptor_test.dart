import 'package:cleany/core/network/interceptors/auth_interceptor.dart';
import 'package:cleany/core/storage/secure_storage_service.dart';
import 'package:cleany/core/storage/storage_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Secure extends Mock implements SecureStorageService {}

class _Storage extends Mock implements StorageManager {}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.status);

  int status;
  RequestOptions? last;
  final requests = <RequestOptions>[];

  /// A scripted server: (status, body) per request; null = [status], `{}`.
  (int, String)? Function(RequestOptions options)? script;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    requests.add(options);
    final scripted = script?.call(options);
    return ResponseBody.fromString(
      scripted?.$2 ?? '{}',
      scripted?.$1 ?? status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Secure secure;
  late _Storage storage;
  late _Adapter adapter;
  late Dio dio;
  late int expired;

  setUp(() {
    secure = _Secure();
    storage = _Storage();
    adapter = _Adapter(200);
    expired = 0;
    dio = Dio(BaseOptions(baseUrl: 'https://app-api.cleany.qa/api/v1'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        secureStorageService: secure,
        storageManager: storage,
        onSessionExpired: () => expired++,
      ),
    );
    when(() => secure.getAccessToken()).thenAnswer((_) async => 'token-1');
    when(() => storage.clearSession()).thenAnswer((_) async {});
  });

  test('sends the token to the API', () async {
    await dio.get<dynamic>('/auth/me');
    expect(adapter.last!.headers['Authorization'], 'Bearer token-1');
  });

  test('skipAuth sends no token', () async {
    await dio.post<dynamic>(
      '/auth/login',
      options: Options(extra: {'skipAuth': true}),
    );
    expect(adapter.last!.headers.containsKey('Authorization'), isFalse);
  });

  test('never sends the token to another host', () async {
    await dio.get<dynamic>('https://example.com/file');
    expect(adapter.last!.headers.containsKey('Authorization'), isFalse);
  });

  test('a 401 ends the session', () async {
    adapter.status = 401;
    await expectLater(
      dio.get<dynamic>('/auth/me'),
      throwsA(isA<DioException>()),
    );
    verify(() => storage.clearSession()).called(1);
    expect(expired, 1);
  });

  test('a wrong password (401 without a token) keeps the session', () async {
    adapter.status = 401;
    await expectLater(
      dio.post<dynamic>(
        '/auth/login',
        options: Options(extra: {'skipAuth': true}),
      ),
      throwsA(isA<DioException>()),
    );
    verifyNever(() => storage.clearSession());
    expect(expired, 0);
  });

  test('a late 401 from an earlier session keeps the new one', () async {
    adapter.status = 401;
    var reads = 0;
    when(() => secure.getAccessToken())
        .thenAnswer((_) async => reads++ == 0 ? 'old-token' : 'new-token');
    await expectLater(
      dio.get<dynamic>('/orders'),
      throwsA(isA<DioException>()),
    );
    verifyNever(() => storage.clearSession());
    expect(expired, 0);
  });

  test('other errors leave the session alone', () async {
    adapter.status = 500;
    await expectLater(
      dio.get<dynamic>('/auth/me'),
      throwsA(isA<DioException>()),
    );
    verifyNever(() => storage.clearSession());
  });

  group('refresh', () {
    const expiredBody =
        '{"success":false,"message":"Expired","code":"TOKEN_EXPIRED"}';
    const tokens =
        '{"success":true,"data":{"tokenType":"Bearer","accessToken":"token-2",'
        '"refreshToken":"refresh-2","expiresIn":900}}';
    late String current;

    setUp(() {
      current = 'token-1';
      when(() => secure.getAccessToken()).thenAnswer((_) async => current);
      when(() => secure.getRefreshToken()).thenAnswer((_) async => 'refresh-1');
      when(
        () => storage.saveSession(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
        ),
      ).thenAnswer((inv) async {
        current = inv.namedArguments[#accessToken] as String;
      });
    });

    test(
      'an expired token is refreshed once and the request retried',
      () async {
        adapter.script = (o) {
          if (o.path == '/auth/refresh') return (200, tokens);
          return o.headers['Authorization'] == 'Bearer token-2'
              ? (200, '{"success":true,"data":{}}')
              : (401, expiredBody);
        };

        final response = await dio.get<dynamic>('/profile');

        expect(response.statusCode, 200);
        verify(
          () => storage.saveSession(
            accessToken: 'token-2',
            refreshToken: 'refresh-2',
          ),
        ).called(1);
        final refresh = adapter.requests.singleWhere(
          (o) => o.path == '/auth/refresh',
        );
        expect(refresh.data, {'refreshToken': 'refresh-1'});
        expect(refresh.headers.containsKey('Authorization'), isFalse);
        expect(expired, 0);
      },
    );

    test('requests expiring together share one refresh', () async {
      adapter.script = (o) {
        if (o.path == '/auth/refresh') return (200, tokens);
        return o.headers['Authorization'] == 'Bearer token-2'
            ? (200, '{"success":true,"data":{}}')
            : (401, expiredBody);
      };

      await Future.wait([dio.get<dynamic>('/a'), dio.get<dynamic>('/b')]);

      expect(
        adapter.requests.where((o) => o.path == '/auth/refresh'),
        hasLength(1),
      );
    });

    test(
      'a request starting during a refresh waits and sends the new token',
      () async {
        var refreshes = 0;
        adapter.script = (o) {
          if (o.path == '/auth/refresh') {
            refreshes++;
            return (200, tokens);
          }
          return o.headers['Authorization'] == 'Bearer token-2'
              ? (200, '{"success":true,"data":{}}')
              : (401, expiredBody);
        };

        // `/a` expires and starts the refresh; `/b` starts while it runs.
        final a = dio.get<dynamic>('/a');
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        final b = dio.get<dynamic>('/b');
        await Future.wait([a, b]);

        expect(refreshes, 1);
        final sentB = adapter.requests.where((o) => o.path == '/b').toList();
        expect(sentB.first.headers['Authorization'], 'Bearer token-2');
      },
    );

    test('a refresh answering 401 ends the session', () async {
      adapter.script = (o) => o.path == '/auth/refresh'
          ? (401, '{"success":false,"code":"REFRESH_TOKEN_EXPIRED"}')
          : (401, expiredBody);

      await expectLater(
        dio.get<dynamic>('/profile'),
        throwsA(isA<DioException>()),
      );

      verify(() => storage.clearSession()).called(1);
      expect(expired, 1);
    });

    test('a refresh failing for another reason keeps the session', () async {
      adapter.script = (o) => o.path == '/auth/refresh'
          ? (500, '{"success":false,"code":"SERVER"}')
          : (401, expiredBody);

      await expectLater(
        dio.get<dynamic>('/profile'),
        throwsA(isA<DioException>()),
      );

      verifyNever(() => storage.clearSession());
      expect(expired, 0);
    });
  });
}
