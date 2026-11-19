import 'package:dio/dio.dart';

/// Watches every answer for the two codes the API can give on **any** call
/// (guide §2 "On any call") and reports them with the server's `message`:
///
/// - `MAINTENANCE`: Cleany's team switched maintenance mode on;
/// - `APP_UPDATE_REQUIRED`: this build is below the minimum version.
///
/// Writes fail with HTTP 400, GETs answer HTTP 200 with `success: false`:
/// both are looked at. The request still fails (or answers) as usual; the
/// screens keep their own error states.
class ServerNoticeInterceptor extends Interceptor {
  ServerNoticeInterceptor(this._onNotice);

  final void Function(
    String code,
    String? message,
    Map<String, dynamic>? details,
  )
  _onNotice;

  static const maintenance = 'MAINTENANCE';
  static const updateRequired = 'APP_UPDATE_REQUIRED';

  void _check(Object? body) {
    if (body is! Map || body['success'] != false) return;
    final code = body['code']?.toString();
    if (code == maintenance || code == updateRequired) {
      // `details` (`{storeUrl, minVersion, latestVersion}` with an update).
      final details = body['details'] ?? body['data'];
      _onNotice(
        code!,
        body['message']?.toString(),
        details is Map ? details.cast<String, dynamic>() : null,
      );
    }
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _check(response.data);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _check(err.response?.data);
    handler.next(err);
  }
}
