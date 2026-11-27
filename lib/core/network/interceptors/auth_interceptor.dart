import 'dart:convert';

import 'package:dio/dio.dart';

import '../../storage/secure_storage_service.dart';
import '../../storage/storage_manager.dart';
import '../api_endpoints.dart';

/// How a refresh went.
enum _Refresh { renewed, ended, failed }

/// Attaches the access token to every request (unless `extra['skipAuth']`
/// is set, e.g. for login) and keeps the sign-in going, as the API's
/// "Tokens and sessions" describes:
///
/// - a 401 `TOKEN_EXPIRED` refreshes once (`POST /auth/refresh`, which
///   answers a new access **and** refresh token) and retries the request
///   once; requests failing together share one refresh, and a request
///   starting while a refresh runs waits for it and goes with the new
///   token (never two refreshes in parallel: the second would count as a
///   reused refresh token and end the session everywhere);
/// - the session ends only when the refresh itself answers 401
///   (`REFRESH_TOKEN_*`, a blocked account), or a signed-in request answers
///   401 with another code (`TOKEN_INVALID`, `ACCOUNT_SUSPENDED`...): the
///   session is cleared and [_onSessionExpired] sends the member to sign in;
/// - a time-out or lost connection never ends it: the tokens are kept.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required SecureStorageService secureStorageService,
    required this._storageManager,
    required this._onSessionExpired,
  }) : _secureStorage = secureStorageService;

  final Dio _dio;
  final SecureStorageService _secureStorage;
  final StorageManager _storageManager;
  final void Function() _onSessionExpired;

  /// The refresh in flight, shared by every request that needs it.
  Future<_Refresh>? _refreshing;

  static String _bearer(String token) => 'Bearer $token';

  static const _retried = 'authRetried';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // The member's token only ever goes to the Cleany API (its own host)
    // — never to another site an absolute URL might point at.
    if (options.extra['skipAuth'] != true && _isApi(options)) {
      // Queued behind a refresh in flight (the refresh itself is skipAuth).
      final refreshing = _refreshing;
      if (refreshing != null) await refreshing;
      var token = await _secureStorage.getAccessToken();
      // Expired (or about to): renewed first, once for all, instead of
      // every request failing with TOKEN_EXPIRED and going again.
      if (token != null && expiresSoon(token)) {
        if (await _refresh() == _Refresh.renewed) {
          token = await _secureStorage.getAccessToken();
        }
      }
      if (token != null) options.headers['Authorization'] = _bearer(token);
    }
    handler.next(options);
  }

  /// The JWT's `exp` is within [margin] (or past). Not a JWT, or no `exp`:
  /// false (the server's 401 still renews it).
  static bool expiresSoon(
    String token, {
    Duration margin = const Duration(seconds: 30),
    DateTime? now,
  }) {
    final parts = token.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload is Map ? payload['exp'] : null;
      if (exp is! num) return false;
      final at = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      return !at.isAfter((now ?? DateTime.now()).add(margin));
    } catch (_) {
      return false;
    }
  }

  bool _isApi(RequestOptions options) {
    final base = Uri.tryParse(_dio.options.baseUrl);
    final target = options.uri;
    return base == null ||
        base.host.isEmpty ||
        (target.host == base.host && target.scheme == base.scheme);
  }

  static String? _code(Response<dynamic>? response) {
    final body = response?.data;
    return body is Map ? body['code']?.toString() : null;
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final sent = options.headers['Authorization'];
    if (err.response?.statusCode != 401 || sent == null) {
      return handler.next(err);
    }
    final token = await _secureStorage.getAccessToken();
    // Only if it's still the current token: a late 401 from the previous
    // session mustn't sign out a member who has just signed in.
    if (token == null) return handler.next(err);
    final stale = sent != _bearer(token);

    if (_code(err.response) == 'TOKEN_EXPIRED' &&
        options.extra[_retried] != true) {
      // Another request has already refreshed: retry with its token.
      final outcome = stale ? _Refresh.renewed : await _refresh();
      if (outcome != _Refresh.renewed) return handler.next(err);
      final fresh = await _secureStorage.getAccessToken();
      if (fresh == null) return handler.next(err);
      options
        ..headers['Authorization'] = _bearer(fresh)
        ..extra[_retried] = true;
      try {
        return handler.resolve(await _dio.fetch<dynamic>(options));
      } on DioException catch (e) {
        return handler.next(e);
      }
    }

    if (!stale) await _endSession();
    handler.next(err);
  }

  Future<_Refresh> _refresh() =>
      _refreshing ??= _runRefresh().whenComplete(() => _refreshing = null);

  Future<_Refresh> _runRefresh() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken == null) {
      await _endSession();
      return _Refresh.ended;
    }
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
        options: Options(extra: {'skipAuth': true}),
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      final access = data is Map ? data['accessToken']?.toString() : null;
      final next = data is Map ? data['refreshToken']?.toString() : null;
      if (body is! Map || body['success'] != true || access == null) {
        return _Refresh.failed;
      }
      await _storageManager.saveSession(
        accessToken: access,
        refreshToken: next,
      );
      return _Refresh.renewed;
    } on DioException catch (e) {
      // Only the refresh answering 401 ends the sign-in; anything else
      // (offline, a time-out, maintenance) keeps the tokens for later.
      if (e.response?.statusCode == 401) {
        await _endSession();
        return _Refresh.ended;
      }
      return _Refresh.failed;
    }
  }

  Future<void> _endSession() async {
    await _storageManager.clearSession();
    _onSessionExpired();
  }
}
