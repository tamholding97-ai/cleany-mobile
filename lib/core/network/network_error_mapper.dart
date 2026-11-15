import 'dart:io';

import 'package:dio/dio.dart';

import 'network_exception.dart';

/// Maps Dio/platform exceptions and HTTP status codes into the
/// [AppException] hierarchy. This is the single place infrastructure
/// errors get translated into application-level errors.
abstract final class NetworkErrorMapper {
  static AppException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkTimeoutException();
      case DioExceptionType.connectionError:
        return const NoInternetException();
      case DioExceptionType.badCertificate:
        return const UnknownException('Untrusted server certificate');
      case DioExceptionType.cancel:
        return const UnknownException('Request was cancelled');
      case DioExceptionType.badResponse:
        return fromStatusCode(
          error.response?.statusCode,
          message: _extractMessage(error.response?.data),
          errorCode: _extractErrorCode(error.response?.data),
          fieldErrors: _extractFieldErrors(error.response?.data),
        );
      case DioExceptionType.unknown:
        // The first try after the network comes back often fails before
        // reaching the server (no DNS yet, a dropped connection): that's
        // still "no internet", not "something went wrong" (QA r4).
        final cause = error.error;
        if (cause is SocketException ||
            cause is HttpException ||
            cause is HandshakeException) {
          return const NoInternetException();
        }
        return const UnknownException();
    }
  }

  static AppException fromStatusCode(
    int? statusCode, {
    String? message,
    String? errorCode,
    Map<String, List<String>>? fieldErrors,
  }) {
    switch (statusCode) {
      // The App API's VALIDATION_ERROR is a 400 whose message names the
      // field: "Size: Number must be less than or equal to 100000".
      case 400 when errorCode == 'VALIDATION_ERROR':
        return ValidationException(
          message ?? 'Validation failed',
          fieldErrors: fieldErrors ?? fieldErrorsFromMessage(message),
          errorCode: errorCode,
        );
      case 400:
        return BadRequestException(
          message ?? 'Bad request',
          errorCode: errorCode,
        );
      case 401:
        return UnauthorizedException(message ?? 'Unauthorized', errorCode);
      case 403:
        return ForbiddenException(message ?? 'Forbidden', errorCode);
      case 404:
        return NotFoundException(message ?? 'Not found', errorCode);
      case 422:
        return ValidationException(
          message ?? 'Validation failed',
          fieldErrors: fieldErrors ?? const {},
          errorCode: errorCode,
        );
      case 429:
        return TooManyRequestsException(
          message ?? 'Too many requests',
          errorCode,
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            message ?? 'Server error',
            statusCode,
            errorCode,
          );
        }
        return UnknownException(message ?? 'Something went wrong', errorCode);
    }
  }

  /// Reads `message` from a flat `{message}` body or the API's
  /// `{success, message, code}` envelope (`core/network/api_envelope.dart`).
  static String? _extractMessage(dynamic data) {
    if (data is Map) {
      final message = data['message'] ?? data['error'];
      if (message is String) return message;
    }
    return null;
  }

  static String? _extractErrorCode(dynamic data) {
    if (data is Map) {
      final code = data['code'] ?? data['errorCode'];
      if (code is String) return code;
      if (code != null) return code.toString();
    }
    return null;
  }

  static Map<String, List<String>>? _extractFieldErrors(dynamic data) {
    if (data is Map) {
      final raw =
          data['errors'] ?? data['fieldErrors'] ?? data['validationErrors'];
      if (raw is! Map) return null;
      return raw.map(
        (key, value) =>
            MapEntry(key.toString(), _messagesFromFieldValue(value)),
      );
    }
    return null;
  }

  static List<String> _messagesFromFieldValue(dynamic value) {
    if (value is List) return value.map((item) => item.toString()).toList();
    if (value is Map) {
      final message = value['message'] ?? value['messages'] ?? value['error'];
      return _messagesFromFieldValue(message);
    }
    return value == null ? const [] : [value.toString()];
  }

  /// `"<Field>: <reason>"` (one per line or `;`) → `{field: [reason]}`,
  /// the field as the API's key (`Building name` → `buildingName`,
  /// `Contact.name` → `contact.name`). Empty when the message names none.
  static Map<String, List<String>> fieldErrorsFromMessage(String? message) {
    final out = <String, List<String>>{};
    for (final part in (message ?? '').split(RegExp(r'[\n;]'))) {
      final m = RegExp(r'^\s*([A-Za-z][A-Za-z .]{0,60}?)\s*:\s*(.+)$')
          .firstMatch(part);
      if (m == null) continue;
      final key = m[1]!
          .split('.')
          .map((seg) {
            final words = seg.trim().split(RegExp(r'\s+'));
            return [
              words.first.toLowerCase(),
              for (final w in words.skip(1))
                w.isEmpty
                    ? ''
                    : w[0].toUpperCase() + w.substring(1).toLowerCase(),
            ].join();
          })
          .join('.');
      (out[key] ??= []).add(m[2]!.trim());
    }
    return out;
  }
}
