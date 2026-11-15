import 'package:dio/dio.dart';

/// No network at all (airplane mode): the request isn't tried, it fails
/// at once as "no internet". The connect timeout doesn't cover the DNS
/// lookup, so offline used to take ~38 s on Help (QA A2). [online] is
/// asked per request (`connectivity_plus`); a check that fails lets the
/// request go.
class OfflineInterceptor extends Interceptor {
  OfflineInterceptor(this.online);

  final Future<bool> Function() online;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    var connected = true;
    try {
      connected = await online();
    } catch (_) {
      // Unknown: try the request.
    }
    if (connected) {
      handler.next(options);
    } else {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'No network connection',
        ),
      );
    }
  }
}
