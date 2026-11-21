import 'package:dio/dio.dart';

import '../constants/app_config.dart';
import 'network_error_mapper.dart';
import 'network_exception.dart';

/// The single, application-wide Dio instance. Feature code must go through
/// this (never instantiate `Dio()` itself) — see `app/providers/
/// app_providers.dart` for how interceptors are wired in via Riverpod.
///
/// Every method here throws [AppException], never a raw [DioException] —
/// datasources/repositories only need to catch [AppException].
class DioClient {
  DioClient({
    required AppConfig config,
    required List<Interceptor> interceptors,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: config.apiBaseUrl,
           // Offline fails fast: a connection takes at most 10 s to
           // open (QA r5: ~60 s of loading, then a bare Retry); the
           // answer itself may take the configured time.
           connectTimeout: config.apiTimeout < const Duration(seconds: 10)
               ? config.apiTimeout
               : const Duration(seconds: 10),
           receiveTimeout: config.apiTimeout,
           sendTimeout: config.apiTimeout,
           headers: const {
             'Content-Type': 'application/json',
             'Accept': 'application/json',
           },
         ),
       ) {
    dio.interceptors.addAll(interceptors);
  }

  final Dio dio;

  /// Told about every failed write (POST, PUT, PATCH, DELETE) with the
  /// message to show: the server's, or "No internet connection" and the
  /// like (owner, 17 Nov: every failed write shows a toast). Not for a
  /// write marked [silent], a session that ended (401: the sign-out says
  /// it), a cancelled request, or maintenance / update-required (the
  /// shell shows those). The app wires it to the toast.
  void Function(AppException error)? onWriteError;

  /// `options` for a background write that must never toast (device
  /// registration, marking a notice read, recent searches, the price
  /// estimate).
  static Options silent([Options? options]) => (options ?? Options()).copyWith(
    extra: {...?options?.extra, silentKey: true},
  );

  static const silentKey = 'silentWrite';

  /// Codes the screen answers itself, never as a toast: a maintenance or
  /// update notice, and a cart holding another shop's items (a sheet asks
  /// whether to start a new basket).
  static const _noticeCodes = {
    'MAINTENANCE',
    'APP_UPDATE_REQUIRED',
    'CART_OTHER_STORE',
  };
  static const _sessionCodes = {
    'TOKEN_EXPIRED',
    'AUTH_REQUIRED',
    'TOKEN_INVALID',
    'UNAUTHORIZED',
  };

  void _reportWrite(AppException e, {bool signedIn = false}) {
    // A signed-in call refused 401: the session ended and the sign-out
    // says so. A sign-in's own 401 (wrong password) is a failed write.
    if (e is UnauthorizedException && signedIn) return;
    if (e.message == 'Request was cancelled') return;
    final code = e.errorCode;
    if (code != null &&
        (_noticeCodes.contains(code) || _sessionCodes.contains(code))) {
      return;
    }
    onWriteError?.call(e);
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _run(
    write: false,
    options: options,
    () => dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) => _run(
    write: true,
    options: options,
    () => dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
    ),
  );

  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _run(
    write: true,
    options: options,
    () => dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<dynamic>> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _run(
    write: true,
    options: options,
    () => dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<dynamic>> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _run(
    write: true,
    options: options,
    () => dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<Response<dynamic>> _run(
    Future<Response<dynamic>> Function() request, {
    required bool write,
    Options? options,
  }) async {
    final report = write && options?.extra?[silentKey] != true;
    try {
      final response = await request();
      // Some failures answer 200 with `success: false`.
      final body = response.data;
      if (report && body is Map && body['success'] == false) {
        _reportWrite(
          UnknownException(
            body['message']?.toString() ?? 'Something went wrong',
            body['code']?.toString(),
          ),
        );
      }
      return response;
    } on DioException catch (e) {
      final error = NetworkErrorMapper.fromDioException(e);
      if (report) {
        _reportWrite(
          error,
          signedIn: e.requestOptions.headers.containsKey('Authorization'),
        );
      }
      throw error;
    } on AppException catch (e) {
      if (report) _reportWrite(e);
      rethrow;
    } catch (e) {
      final error = UnknownException(e.toString());
      if (report) _reportWrite(error);
      throw error;
    }
  }
}
