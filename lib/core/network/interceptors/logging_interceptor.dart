import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../utils/app_logger.dart';

/// Logs every API call.
///
/// **Debug builds** ([verbose]): the request's headers and body, and the
/// response body (pretty-printed JSON) — so what the app sent and what
/// the server answered can be read straight from the console. Response
/// headers are left out: they're server/CDN boilerplate. Secrets are the
/// one exception: passwords are replaced with `••••`, and tokens (the
/// `Authorization` header, access / refresh / ID / challenge tokens) are
/// shortened, so a live credential never sits in the device log.
///
/// **Release builds**: one line per call (status, method, URL) and, on
/// failure, the server's error `code` — never headers or bodies.
///
/// Added last in the interceptor chain, so the logged request is exactly
/// what goes out (including the `Authorization` header added before it).
class AppLoggingInterceptor extends Interceptor {
  AppLoggingInterceptor(this._logger, {bool? verbose})
    : _verbose = verbose ?? kDebugMode;

  final AppLogger _logger;
  final bool _verbose;

  /// Body fields whose values are never logged.
  static const _hiddenFields = {
    'password',
    'currentPassword',
    'newPassword',
    'confirmPassword',
  };

  /// Body fields / headers holding credentials: logged shortened.
  static const _tokenFields = {
    'authorization',
    'accesstoken',
    'refreshtoken',
    'idtoken',
    'challengetoken',
    'secret',
    'otpauthuri',
  };

  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final line = 'Request ${options.method} ${options.uri}';
    _logger.debug(
      _verbose
          ? _join([
              line,
              _section('Headers', options.headers),
              if (options.data != null) _section('Body', options.data),
            ])
          : line,
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logger.debug(_responseLog(response));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    _logger.error(
      response == null
          // No answer at all (offline, timeout…): Dio's reason.
          ? 'No response ${err.requestOptions.method} '
                '${_where(err.requestOptions)}: '
                '${err.message ?? err.type.name}'
          : _responseLog(response),
    );
    handler.next(err);
  }

  /// Success or error, the same shape:
  ///
  /// ```
  /// Response POST https://…/auth/login
  /// Status code: 400
  /// Body:
  /// { … }
  /// ```
  ///
  /// Release builds get one line — no body — naming the server's error
  /// `code` instead.
  String _responseLog(Response response) {
    final request = response.requestOptions;
    final line = 'Response ${request.method} ${_where(request)}';
    final status = 'Status code: ${response.statusCode}';
    if (_verbose) {
      return _join([line, status, _section('Body', response.data)]);
    }
    final (code, _) = _serverError(response.data);
    return [line, status, ?code].join(' · ');
  }

  (String?, String?) _serverError(Object? data) {
    if (data is Map) {
      return (data['code']?.toString(), data['message']?.toString());
    }
    return (null, null);
  }

  String _section(String title, Object? value) =>
      '$title:\n${_pretty(_redact(value))}';

  String _join(List<String> parts) => parts.join('\n');

  String _pretty(Object? value) {
    if (value == null) return '(empty)';
    if (value is String) return value.isEmpty ? '(empty)' : value;
    if (value is FormData) {
      return [
        for (final field in value.fields) '${field.key}: ${field.value}',
        for (final file in value.files)
          '${file.key}: <file ${file.value.filename ?? ''}>',
      ].join('\n');
    }
    try {
      return _encoder.convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  /// A copy of [value] with secrets hidden or shortened, at any depth.
  Object? _redact(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString(): _redactField(entry.key.toString(), entry.value),
      };
    }
    if (value is List) return [for (final item in value) _redact(item)];
    return value;
  }

  Object? _redactField(String key, Object? value) {
    final name = key.toLowerCase();
    if (_hiddenFields.any((f) => f.toLowerCase() == name)) return '••••';
    if (_tokenFields.contains(name)) return _shorten(value);
    return _redact(value);
  }

  /// `Bearer eyJhbGciOi…(684 chars)` — enough to see it's there.
  static Object? _shorten(Object? value) {
    if (value is List) return [for (final item in value) _shorten(item)];
    if (value is! String || value.length <= 16) return value;
    return '${value.substring(0, 16)}…(${value.length} chars)';
  }

  /// The request's address for a log line: in full while developing; in a
  /// release only its path — search words, emails and other query values
  /// never reach the device log.
  static String _where(RequestOptions request) =>
      kReleaseMode ? request.uri.path : request.uri.toString();
}
