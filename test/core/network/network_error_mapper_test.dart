import 'dart:io';

import 'package:dio/dio.dart';
import 'package:cleany/core/network/network_error_mapper.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dioError(DioExceptionType type, {int? statusCode, dynamic data}) {
  final requestOptions = RequestOptions(path: '/test');
  return DioException(
    requestOptions: requestOptions,
    type: type,
    response: statusCode == null
        ? null
        : Response(
            requestOptions: requestOptions,
            statusCode: statusCode,
            data: data,
          ),
  );
}

void main() {
  group('NetworkErrorMapper', () {
    test('maps timeout types to NetworkTimeoutException', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(
          NetworkErrorMapper.fromDioException(_dioError(type)),
          isA<NetworkTimeoutException>(),
        );
      }
    });

    test('maps connectionError to NoInternetException', () {
      expect(
        NetworkErrorMapper.fromDioException(
          _dioError(DioExceptionType.connectionError),
        ),
        isA<NoInternetException>(),
      );
    });

    test('maps badResponse status codes to the matching exception', () {
      final cases = {
        400: BadRequestException,
        401: UnauthorizedException,
        403: ForbiddenException,
        404: NotFoundException,
        422: ValidationException,
        429: TooManyRequestsException,
        500: ServerException,
        503: ServerException,
      };

      for (final entry in cases.entries) {
        final exception = NetworkErrorMapper.fromDioException(
          _dioError(DioExceptionType.badResponse, statusCode: entry.key),
        );
        expect(
          exception.runtimeType,
          entry.value,
          reason: 'status ${entry.key}',
        );
        expect(exception.statusCode, entry.key);
      }
    });

    test('extracts a server-provided message when present', () {
      final exception = NetworkErrorMapper.fromDioException(
        _dioError(
          DioExceptionType.badResponse,
          statusCode: 400,
          data: {'message': 'Email already taken'},
        ),
      );
      expect(exception.message, 'Email already taken');
    });

    test('extracts a server-provided error code from a flat body', () {
      final exception = NetworkErrorMapper.fromDioException(
        _dioError(
          DioExceptionType.badResponse,
          statusCode: 400,
          data: {'message': 'Email already taken', 'code': 'EMAIL_TAKEN'},
        ),
      );
      expect(exception.errorCode, 'EMAIL_TAKEN');
    });

    test('extracts message/code from the {success,data,message,code} envelope shape', () {
      final exception = NetworkErrorMapper.fromDioException(
        _dioError(
          DioExceptionType.badResponse,
          statusCode: 401,
          data: {
            'success': false,
            'data': null,
            'message': 'Session expired',
            'code': 'SESSION_EXPIRED',
          },
        ),
      );
      expect(exception, isA<UnauthorizedException>());
      expect(exception.message, 'Session expired');
      expect(exception.errorCode, 'SESSION_EXPIRED');
    });

    test('extracts field errors for 422 responses', () {
      final exception = NetworkErrorMapper.fromDioException(
        _dioError(
          DioExceptionType.badResponse,
          statusCode: 422,
          data: {
            'message': 'Validation failed',
            'errors': {
              'email': ['is invalid'],
            },
          },
        ),
      );
      expect(exception, isA<ValidationException>());
      expect((exception as ValidationException).fieldErrors['email'], [
        'is invalid',
      ]);
    });

    test('extracts nested field errors from common alternate keys', () {
      final exception = NetworkErrorMapper.fromDioException(
        _dioError(
          DioExceptionType.badResponse,
          statusCode: 422,
          data: {
            'fieldErrors': {
              'password': {'message': 'is too short'},
            },
          },
        ),
      );

      expect((exception as ValidationException).fieldErrors['password'], [
        'is too short',
      ]);
    });
  });

  test('a socket error right after the network returns is no internet, '
      'not a generic error (QA r4)', () {
    for (final cause in [
      const SocketException('Failed host lookup: app-api.cleany.qa'),
      const HttpException('Connection closed before full header was received'),
      const HandshakeException('Connection terminated during handshake'),
    ]) {
      final e = NetworkErrorMapper.fromDioException(
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: DioExceptionType.unknown,
          error: cause,
        ),
      );
      expect(e, isA<NoInternetException>(), reason: '$cause');
    }
  });
}
