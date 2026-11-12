import 'package:equatable/equatable.dart';

/// Application-level exception hierarchy. Infrastructure errors (Dio,
/// sockets, Hive) are mapped into one of these by
/// `NetworkErrorMapper`/repository code — the UI and domain layers must
/// never see a raw `DioException`.
sealed class AppException extends Equatable implements Exception {
  const AppException(this.message, {this.statusCode, this.errorCode});

  final String message;
  final int? statusCode;
  final String? errorCode;

  @override
  List<Object?> get props => [message, statusCode, errorCode];

  /// Whether a failed action should show [message] as an error toast.
  /// False for "next step" outcomes that aren't really errors.
  bool get showsErrorToast => true;

  @override
  String toString() => '$runtimeType($statusCode): $message';
}

final class NoInternetException extends AppException {
  const NoInternetException([super.message = 'No internet connection']);
}

/// Named to avoid colliding with `dart:async`'s `TimeoutException`.
final class NetworkTimeoutException extends AppException {
  const NetworkTimeoutException([super.message = 'Request timed out']);
}

final class BadRequestException extends AppException {
  const BadRequestException(super.message, {super.errorCode})
    : super(statusCode: 400);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Unauthorized',
    String? errorCode,
  ]) : super(statusCode: 401, errorCode: errorCode);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Forbidden', String? errorCode])
    : super(statusCode: 403, errorCode: errorCode);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found', String? errorCode])
    : super(statusCode: 404, errorCode: errorCode);
}

final class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    this.fieldErrors = const {},
    super.errorCode,
  }) : super(statusCode: 422);

  final Map<String, List<String>> fieldErrors;

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

final class TooManyRequestsException extends AppException {
  const TooManyRequestsException([
    super.message = 'Too many requests',
    String? errorCode,
  ]) : super(statusCode: 429, errorCode: errorCode);
}

final class ServerException extends AppException {
  const ServerException([
    super.message = 'Server error',
    int? statusCode,
    String? errorCode,
  ]) : super(statusCode: statusCode ?? 500, errorCode: errorCode);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}

final class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something went wrong',
    String? errorCode,
  ]) : super(errorCode: errorCode);
}
