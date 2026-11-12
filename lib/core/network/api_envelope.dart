import 'package:dio/dio.dart';

import 'dio_client.dart';
import 'network_exception.dart';
import 'paged.dart';

/// Unwraps the common `{success, data, message, code}` response envelope
/// some backends use for every response, success or error.
///
/// HTTP status still drives `ApiResult`/`AppException` (see
/// `NetworkErrorMapper` — a 400/401/etc. is mapped before this is ever
/// reached); this only unwraps the `data` payload on a 2xx response and
/// exposes `message`/`code` from the body.
///
/// Every Cleany API reply uses it.
class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.success,
    this.data,
    this.message,
    this.code,
  });

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    final rawData = json['data'];
    return ApiEnvelope(
      success: json['success'] as bool? ?? false,
      data: rawData == null ? null : fromJsonT(rawData),
      message: json['message'] as String?,
      code: json['code']?.toString(),
    );
  }

  final bool success;
  final T? data;
  final String? message;
  final String? code;
}

/// `dioClient.unwrap(() => dioClient.post(...), fromJson: ...)` — calls the
/// request, parses the `{success, data, message, code}` envelope, and
/// returns just the unwrapped `data`. Throws if the body's own `success`
/// flag is false or `data` is missing even on a 2xx response (defensive —
/// with correct HTTP status codes this shouldn't happen, but costs nothing
/// to check).
extension DioClientEnvelope on DioClient {
  Future<T> unwrap<T>(
    Future<Response<dynamic>> Function() call, {
    required T Function(dynamic json) fromJson,
  }) async {
    final response = await call();
    final json = response.data as Map<String, dynamic>;
    // The flag first: a `success: false` reply (some come back 200, e.g.
    // BRANCH_NOT_FOUND) carries an error-shaped `data` that mustn't be
    // parsed — its message is what the member should see.
    if (json['success'] != true || json['data'] == null) {
      throw UnknownException(
        json['message'] as String? ?? 'Request failed',
        json['code']?.toString(),
      );
    }
    return ApiEnvelope<T>.fromJson(json, fromJson).data as T;
  }

  /// For lists: `meta` sits beside `data` in the reply, so this reads the
  /// whole body (see [pagedFromJson]) rather than only `data`.
  Future<Paged<T>> unwrapPaged<T>(
    Future<Response<dynamic>> Function() call, {
    required T Function(Map<String, dynamic> json) item,
  }) async {
    final response = await call();
    final json = response.data as Map<String, dynamic>;
    if (json['success'] != true) {
      throw UnknownException(
        json['message'] as String? ?? 'Request failed',
        json['code']?.toString(),
      );
    }
    return pagedFromJson(json, item);
  }

  /// For calls whose reply `data` the app doesn't use: succeeds whenever
  /// the body says `success: true` — even when `data` is `null` (e.g.
  /// `POST /auth/2fa/disable`) — and throws with the server's message
  /// and code otherwise.
  Future<void> unwrapVoid(Future<Response<dynamic>> Function() call) async {
    final response = await call();
    final body = response.data;
    final json = body is Map<String, dynamic>
        ? body
        : const <String, dynamic>{};
    if (json['success'] != true) {
      throw UnknownException(
        json['message'] as String? ?? 'Request failed',
        json['code']?.toString(),
      );
    }
  }
}
