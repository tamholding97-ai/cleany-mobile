import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiResult', () {
    test('success exposes data and isSuccess/isError correctly', () {
      const result = ApiResult<int>.success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isError, isFalse);
      expect(result.dataOrNull, 42);
    });

    test('error exposes exception and isSuccess/isError correctly', () {
      const exception = ServerException('boom', 503);
      const result = ApiResult<int>.error(exception);

      expect(result.isSuccess, isFalse);
      expect(result.isError, isTrue);
      expect(result.dataOrNull, isNull);
      expect((result as ApiError<int>).message, 'boom');
      expect(result.statusCode, 503);
    });

    test('when() dispatches to the matching branch', () {
      const success = ApiResult<int>.success(1);
      const error = ApiResult<int>.error(UnknownException('nope'));

      expect(
        success.when(success: (d) => 'data:$d', error: (e) => 'error'),
        'data:1',
      );
      expect(
        error.when(
          success: (d) => 'data:$d',
          error: (e) => 'error:${e.message}',
        ),
        'error:nope',
      );
    });

    test('map() transforms success data and passes through errors', () {
      const success = ApiResult<int>.success(2);
      const error = ApiResult<int>.error(NotFoundException());

      final mappedSuccess = success.map((d) => d * 10);
      final mappedError = error.map((d) => d * 10);

      expect(mappedSuccess.dataOrNull, 20);
      expect(mappedError.isError, isTrue);
      expect((mappedError as ApiError<int>).statusCode, 404);
    });
  });
}
