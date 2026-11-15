import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

/// Offline fails at once as "no internet" instead of after the timeouts
/// (QA A2: ~38 s on Help, then 22–35 s: the connect timeout doesn't cover
/// the DNS lookup, which hangs in airplane mode).
///
/// - [online] (`connectivity_plus`): no network at all, the request
///   isn't tried.
/// - [resolve]: when nothing has answered for [fresh], the server's name
///   must resolve within [lookupTimeout] first; a lookup that fails or
///   hangs is "no internet" too. A check that throws something else, or
///   a network state that can't be read, lets the request go.
class OfflineInterceptor extends Interceptor {
  OfflineInterceptor(
    this.online, {
    Future<void> Function(String host)? resolve,
    this.lookupTimeout = const Duration(seconds: 4),
    this.fresh = const Duration(seconds: 20),
    DateTime Function()? now,
  }) : _resolve = resolve ?? _lookup,
       _now = now ?? DateTime.now;

  final Future<bool> Function() online;
  final Future<void> Function(String host) _resolve;
  final Duration lookupTimeout, fresh;
  final DateTime Function() _now;
  DateTime? _lastAnswer;

  static Future<void> _lookup(String host) async {
    final found = await InternetAddress.lookup(host);
    if (found.isEmpty) throw const SocketException('No address');
  }

  void _offline(RequestOptions options, RequestInterceptorHandler handler) =>
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'No network connection',
        ),
      );

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    bool connected;
    try {
      connected = await online();
    } catch (_) {
      // Unknown (no plugin: tests, web): try the request as it is.
      return handler.next(options);
    }
    if (!connected) return _offline(options, handler);
    final last = _lastAnswer;
    final host = options.uri.host;
    if (host.isNotEmpty && (last == null || _now().difference(last) > fresh)) {
      try {
        await _resolve(host).timeout(lookupTimeout);
      } on TimeoutException {
        return _offline(options, handler);
      } on SocketException {
        return _offline(options, handler);
      } catch (_) {
        // Unknown: try the request.
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler h) {
    _lastAnswer = _now();
    h.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // The server answered (an error status): the network works.
    if (err.response != null) _lastAnswer = _now();
    handler.next(err);
  }
}
