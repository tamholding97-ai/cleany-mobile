import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:cleany/core/network/api_envelope.dart';
import 'package:cleany/core/network/dio_client.dart';
import 'package:cleany/core/network/network_exception.dart';

class _MockDio extends Mock implements DioClient {}

Response<dynamic> _reply(Map<String, dynamic> body) =>
    Response(requestOptions: RequestOptions(), statusCode: 200, data: body);

void main() {
  late _MockDio dio;
  setUp(() => dio = _MockDio());

  test('success with data: null is a success (e.g. 2FA disable)', () async {
    await expectLater(
      dio.unwrapVoid(
        () async => _reply({
          'success': true,
          'data': null,
          'message': 'Two-factor authentication is off.',
          'code': 'OK',
        }),
      ),
      completes,
    );
  });

  test("success: false throws with the server's message and code", () async {
    await expectLater(
      dio.unwrapVoid(
        () async => _reply({
          'success': false,
          'message': 'Please sign in.',
          'code': 'AUTH_REQUIRED',
        }),
      ),
      throwsA(
        isA<UnknownException>()
            .having((e) => e.message, 'message', 'Please sign in.')
            .having((e) => e.errorCode, 'code', 'AUTH_REQUIRED'),
      ),
    );
  });
}
