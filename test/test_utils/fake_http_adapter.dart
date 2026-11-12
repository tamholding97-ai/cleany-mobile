import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A scripted response for one [FakeHttpAdapter] route.
class FakeRouteResponse {
  FakeRouteResponse(
    this.statusCode,
    this.data, {
    this.delay = Duration.zero,
    this.headers = const {},
  });

  final int statusCode;
  final Object? data;
  final Duration delay;

  /// Extra response headers (e.g. `date`).
  final Map<String, List<String>> headers;
}

typedef FakeRouteHandler = FakeRouteResponse Function(
  RequestOptions options,
  int callNumber,
);

/// A minimal [HttpClientAdapter] double, keyed by request path, for tests
/// that need a real [Dio] + real interceptor pipeline (so [AuthInterceptor]
/// / [RefreshTokenQueue] behavior is exercised for real) without touching
/// the network. `callNumber` starts at 1 and increments per path, so a
/// handler can behave differently on the 2nd/3rd/... call to the same
/// route — e.g. to simulate a request that only starts succeeding after a
/// token refresh.
///
/// Each call to [fetch] is independent — a per-route [FakeRouteResponse.delay]
/// runs concurrently across simultaneous callers, so tests that fire many
/// requests at once can assert on wall-clock time to prove the app isn't
/// accidentally serializing requests that should run in parallel.
class FakeHttpAdapter implements HttpClientAdapter {
  final Map<String, FakeRouteHandler> _routes = {};
  final Map<String, int> callCounts = {};

  /// Registers (or replaces) the handler for [path]. Call counts are not
  /// reset by re-registering a route.
  void on(String path, FakeRouteHandler handler) => _routes[path] = handler;

  int callsTo(String path) => callCounts[path] ?? 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final handler = _routes[options.path];
    if (handler == null) {
      throw DioException(
        requestOptions: options,
        message: 'FakeHttpAdapter: no route registered for ${options.path}',
      );
    }

    final callNumber = (callCounts[options.path] ?? 0) + 1;
    callCounts[options.path] = callNumber;

    final response = handler(options, callNumber);
    if (response.delay > Duration.zero) {
      await Future<void>.delayed(response.delay);
    }

    return ResponseBody.fromString(
      jsonEncode(response.data),
      response.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...response.headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
