import 'dart:convert';
import 'dart:typed_data';

import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/network/dio_client.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cleany/features/booking/data/datasources/address_remote_data_source.dart';
import 'package:cleany/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:cleany/features/legal/data/datasources/legal_remote_data_source.dart';
import 'package:cleany/features/profile/data/datasources/account_remote_data_source.dart';
import 'package:cleany/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:cleany/features/support/data/datasources/help_remote_data_source.dart';
import 'package:cleany/features/support/data/datasources/support_requests_remote_data_source.dart';
import 'package:cleany/features/updates/data/datasources/inbox_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Owner, 17 Nov: every failed write (POST, PUT, PATCH, DELETE) shows a
/// toast with the server's message — "Create account" failed with nothing
/// on screen. [DioClient.onWriteError] is the one place they all pass.

/// Answers every call with [status] and [body]; or fails to connect.
class _Server implements HttpClientAdapter {
  _Server(this.status, this.body, {this.offline = false});

  final int status;
  final Map<String, dynamic> body;
  final bool offline;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _says = {
  'success': false,
  'data': null,
  'message': 'This mobile number already has an account.',
  'code': 'PHONE_ALREADY_EXISTS',
};

({DioClient client, List<AppException> told}) _client(
  HttpClientAdapter server, {
  bool signedIn = false,
}) {
  final client = DioClient(
    config: AppConfig(
      apiBaseUrl: 'https://example.invalid/api/v1',
      apiTimeout: const Duration(seconds: 1),
      environment: AppEnvironment.dev,
    ),
    interceptors: [
      if (signedIn)
        InterceptorsWrapper(
          onRequest: (o, h) {
            o.headers['Authorization'] = 'Bearer t';
            h.next(o);
          },
        ),
    ],
  );
  client.dio.httpClientAdapter = server;
  final told = <AppException>[];
  client.onWriteError = told.add;
  return (client: client, told: told);
}

Future<void> _fails(Future<Object?> Function() call) async {
  try {
    await call();
  } on AppException {
    // Expected: the write failed.
  }
}

const AuthIdentifier _mobile = (email: null, phone: '+97455123456');

void main() {
  group('the hook', () {
    test('sign-up refused (400): the server\'s message', () async {
      final c = _client(_Server(400, _says));
      await _fails(
        () => AuthRemoteDataSource(c.client)
            .register(name: 'Mona', identifier: _mobile, password: 'Abcdef1!'),
      );
      expect(c.told.map((e) => e.message), [
        'This mobile number already has an account.',
      ]);
    });

    test(
      'a weak password (422 with field errors) and a server error (500)',
      () async {
        final weak = _client(
          _Server(422, {
            'success': false,
            'message': 'Use at least 8 characters.',
            'code': 'VALIDATION_ERROR',
            'errors': {
              'password': ['Use at least 8 characters.'],
            },
          }),
        );
        await _fails(
          () =>
              AuthRemoteDataSource(weak.client)
                  .register(name: 'Mona', identifier: _mobile, password: 'a'),
        );
        expect(weak.told, hasLength(1));
        final down = _client(_Server(500, {'success': false}));
        await _fails(
          () => AuthRemoteDataSource(down.client).forgotPassword(_mobile),
        );
        expect(down.told, hasLength(1));
      },
    );

    test('a 200 with success: false counts too', () async {
      final c = _client(_Server(200, _says));
      await _fails(
        () => AuthRemoteDataSource(c.client)
            .register(name: 'Mona', identifier: _mobile, password: 'Abcdef1!'),
      );
      expect(c.told.single.message, _says['message']);
    });

    test('offline: "No internet connection"', () async {
      final c = _client(_Server(0, const {}, offline: true));
      await _fails(
        () =>
            AuthRemoteDataSource(c.client)
                .login(identifier: _mobile, password: 'x'),
      );
      expect(c.told.single, isA<NoInternetException>());
    });

    test('a wrong password (401 on sign-in) is told; a session that ended '
        '(401 on a signed-in call) is not: the sign-out says it', () async {
      final signIn = _client(
        _Server(401, {
          'success': false,
          'message': 'Wrong mobile number or password.',
          'code': 'INVALID_CREDENTIALS',
        }),
      );
      await _fails(
        () =>
            AuthRemoteDataSource(signIn.client)
                .login(identifier: _mobile, password: 'x'),
      );
      expect(signIn.told, hasLength(1));
      final ended = _client(
        _Server(401, {'success': false, 'code': 'TOKEN_EXPIRED'}),
        signedIn: true,
      );
      await _fails(
        () =>
            AccountRemoteDataSource(ended.client)
                .changePassword(current: 'a', next: 'b'),
      );
      expect(ended.told, isEmpty);
    });

    test('reads, background writes and maintenance never', () async {
      final c = _client(_Server(400, _says));
      final booking = BookingRemoteDataSource(c.client);
      await _fails(() => booking.detail('b1'));
      await _fails(() => booking.estimate(const {}));
      await _fails(
        () => AuthRemoteDataSource(c.client).registerDevice('token'),
      );
      await _fails(() => AuthRemoteDataSource(c.client).logout('r'));
      await _fails(() => InboxRemoteDataSource(c.client).read('n1'));
      await _fails(() => InboxRemoteDataSource(c.client).updatesSeen());
      await _fails(() => ShopRemoteDataSource(c.client).quote(const {}));
      expect(c.told, isEmpty);
      final notice = _client(
        _Server(400, {'success': false, 'code': 'MAINTENANCE'}),
      );
      await _fails(
        () => AuthRemoteDataSource(notice.client).forgotPassword(_mobile),
      );
      expect(notice.told, isEmpty);
    });
  });

  group('every write, by feature', () {
    Future<int> count(Future<void> Function(DioClient c) writes) async {
      final c = _client(_Server(400, _says));
      await writes(c.client);
      return c.told.length;
    }

    test('sign-in, sign-up, codes, forgot and reset password', () async {
      final n = await count((c) async {
        final a = AuthRemoteDataSource(c);
        await _fails(() => a.login(identifier: _mobile, password: 'x'));
        await _fails(
          () => a.register(name: 'M', identifier: _mobile, password: 'x'),
        );
        await _fails(
          () => a.verifyRegistration(identifier: _mobile, code: '123456'),
        );
        await _fails(() => a.sendLoginCode(_mobile));
        await _fails(
          () => a.verifyLoginCode(identifier: _mobile, code: '123456'),
        );
        await _fails(() => a.forgotPassword(_mobile));
        await _fails(
          () => a.resetPassword(
            identifier: _mobile,
            code: '123456',
            newPassword: 'x',
          ),
        );
      });
      expect(n, 7);
    });

    test('booking: create, photos, cancel, reschedule, quote, visit, '
        'rating', () async {
      final n = await count((c) async {
        final b = BookingRemoteDataSource(c);
        await _fails(() => b.create(const {}));
        await _fails(
          () => b.uploadFiles('b1', [MultipartFile.fromString('x')]),
        );
        await _fails(() => b.cancelRequest('b1', reason: 'plans'));
        await _fails(
          () => b.reschedule('b1', date: '2026-11-20', window: 'morning'),
        );
        await _fails(() => b.acceptQuote('b1'));
        await _fails(() => b.declineQuote('b1', 'price'));
        await _fails(() => b.approveVisit('b1'));
        await _fails(() => b.declineVisit('b1', 'price'));
        await _fails(() => b.review('b1', rating: 5));
      });
      expect(n, 9);
    });

    test('Shop: cart, checkout, cancel, buy again', () async {
      final n = await count((c) async {
        final s = ShopRemoteDataSource(c);
        await _fails(() => s.setQty('p1', 2));
        await _fails(() => s.place(const {}, idempotencyKey: 'k'));
        await _fails(() => s.cancel('o1'));
        await _fails(() => s.buyAgain('o1'));
      });
      expect(n, 4);
    });

    test('profile, password, contacts, notification settings, delete '
        'account, addresses', () async {
      final n = await count((c) async {
        final a = AccountRemoteDataSource(c);
        await _fails(() => AuthRemoteDataSource(c).updateName('Mona'));
        await _fails(() => a.changePassword(current: 'a', next: 'b'));
        await _fails(
          () => a.requestContactChange(email: true, value: 'a@b.qa'),
        );
        await _fails(
          () => a.confirmContactChange(email: true, value: 'a@b.qa', code: '1'),
        );
        await _fails(() => a.resendEmailConfirmation());
        await _fails(() => a.confirmAccountEmail('123456'));
        await _fails(() => a.setNotificationSetting('offers', false));
        await _fails(() => a.deleteAccount(password: 'x'));
        final ad = AddressRemoteDataSource(c);
        await _fails(() => ad.create(const {}));
        await _fails(() => ad.update('a1', const {}));
        await _fails(() => ad.delete('a1'));
      });
      expect(n, 11);
    });

    test('support request, reply, feedback, terms, read all', () async {
      final n = await count((c) async {
        final s = SupportRequestsRemoteDataSource(c);
        await _fails(() => s.create(type: 'late', description: 'Late'));
        await _fails(() => s.message('t1', 'Thanks'));
        await _fails(
          () =>
              HelpRemoteDataSource(c)
                  .sendFeedback(type: 'idea', message: 'Nice app'),
        );
        await _fails(() => LegalRemoteDataSource(c).accept('terms', 2));
        await _fails(() => InboxRemoteDataSource(c).readAll());
      });
      expect(n, 5);
    });
  });
}
