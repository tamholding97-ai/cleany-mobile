import 'package:dio/dio.dart';
import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/network/api_envelope.dart';
import 'package:cleany/core/network/dio_client.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiEnvelope.fromJson', () {
    test('unwraps a successful envelope', () {
      final envelope = ApiEnvelope<String>.fromJson({
        'success': true,
        'data': 'hello',
        'message': 'ok',
        'code': 'OK',
      }, (json) => json as String);

      expect(envelope.success, isTrue);
      expect(envelope.data, 'hello');
      expect(envelope.message, 'ok');
      expect(envelope.code, 'OK');
    });

    test('handles a missing/null data field', () {
      final envelope = ApiEnvelope<String>.fromJson({
        'success': false,
        'message': 'nope',
      }, (json) => json as String);

      expect(envelope.success, isFalse);
      expect(envelope.data, isNull);
    });

    test('defaults success to false when absent', () {
      final envelope = ApiEnvelope<String>.fromJson(
        {},
        (json) => json as String,
      );
      expect(envelope.success, isFalse);
    });
  });

  group('DioClientEnvelope.unwrap', () {
    Response<dynamic> envelopeResponse(Map<String, dynamic> body) => Response(
      requestOptions: RequestOptions(path: '/test'),
      statusCode: 200,
      data: body,
    );

    test('returns the unwrapped data on success', () async {
      final result = await _client.unwrap<String>(
        () async => envelopeResponse({
          'success': true,
          'data': 'payload',
          'message': 'ok',
        }),
        fromJson: (json) => json as String,
      );

      expect(result, 'payload');
    });

    test('throws when success is false even on a 2xx response', () async {
      await expectLater(
        _client.unwrap<String>(
          () async =>
              envelopeResponse({'success': false, 'message': 'business error'}),
          fromJson: (json) => json as String,
        ),
        throwsA(isA<UnknownException>()),
      );
    });
  });
}

/// `unwrap` is an extension method on [DioClient] — it never touches the
/// network itself (the caller supplies the response), so a real client
/// with no interceptors is enough; nothing here makes an HTTP call.
final _client = DioClient(
  config: AppConfig(
    apiBaseUrl: 'https://example.com',
    apiTimeout: const Duration(seconds: 15),
    environment: AppEnvironment.dev,
  ),
  interceptors: const [],
);
