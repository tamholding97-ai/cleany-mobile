import 'network_exception.dart';

/// Standardized outcome of a repository/use case call. The UI only ever
/// sees `ApiSuccess`/`ApiError` — never a raw `DioException` or platform
/// exception.
sealed class ApiResult<T> {
  const ApiResult();

  const factory ApiResult.success(T data) = ApiSuccess<T>;

  const factory ApiResult.error(AppException exception) = ApiError<T>;

  bool get isSuccess => this is ApiSuccess<T>;
  bool get isError => this is ApiError<T>;

  /// The success value, or `null` if this is an `ApiError`.
  T? get dataOrNull => switch (this) {
    ApiSuccess<T>(:final data) => data,
    ApiError<T>() => null,
  };

  /// The failure, or `null` if this is an `ApiSuccess`.
  AppException? get errorOrNull => switch (this) {
    ApiSuccess<T>() => null,
    ApiError<T>(:final exception) => exception,
  };

  R when<R>({
    required R Function(T data) success,
    required R Function(AppException exception) error,
  }) => switch (this) {
    ApiSuccess<T>(:final data) => success(data),
    ApiError<T>(:final exception) => error(exception),
  };

  ApiResult<R> map<R>(R Function(T data) transform) => switch (this) {
    ApiSuccess<T>(:final data) => ApiResult.success(transform(data)),
    ApiError<T>(:final exception) => ApiResult.error(exception),
  };
}

final class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);
  final T data;
}

final class ApiError<T> extends ApiResult<T> {
  const ApiError(this.exception);
  final AppException exception;

  String get message => exception.message;
  int? get statusCode => exception.statusCode;
  String? get errorCode => exception.errorCode;
}
