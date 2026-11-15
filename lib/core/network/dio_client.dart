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

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _run(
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
    () => dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    ),
  );

  Future<T> _run<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw NetworkErrorMapper.fromDioException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }
}
