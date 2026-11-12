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

  // The live reply for a branch that's gone: 200, `success: false`, and a
  // `data` the page parser can't read (`branch: null`).
  test(
    "success: false isn't parsed — the server's message is thrown",
    () async {
      var parsed = false;
      await expectLater(
        dio.unwrap(
          () async => _reply({
            'success': false,
            'data': {'branch': null, 'items': <dynamic>[], 'total': 0},
            'message': "This branch isn't available anymore.",
            'code': 'BRANCH_NOT_FOUND',
          }),
          fromJson: (json) {
            parsed = true;
            return ((json as Map)['branch'] as Map)['id'] as String;
          },
        ),
        throwsA(
          isA<UnknownException>()
              .having(
                (e) => e.message,
                'message',
                "This branch isn't available anymore.",
              )
              .having((e) => e.errorCode, 'code', 'BRANCH_NOT_FOUND'),
        ),
      );
      expect(parsed, isFalse);
    },
  );

  test('success: true returns the parsed data', () async {
    final id = await dio.unwrap(
      () async => _reply({
        'success': true,
        'data': {'id': 'b1'},
      }),
      fromJson: (json) => (json as Map)['id'] as String,
    );
    expect(id, 'b1');
  });

  test('success: true with no data still fails', () async {
    await expectLater(
      dio.unwrap(
        () async => _reply({'success': true, 'data': null}),
        fromJson: (json) => json as String,
      ),
      throwsA(isA<UnknownException>()),
    );
  });
}
