import 'package:cleany/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cleany/features/profile/data/datasources/account_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_client.dart';
import '../../test_utils/fake_http_adapter.dart';

const _member = {
  'id': 'm1',
  'name': 'Mona',
  'email': 'mona@example.qa',
  'phone': '+97455123456',
  'emailVerified': false,
  'phoneVerified': true,
};

void main() {
  late FakeHttpAdapter adapter;
  late Map<String, Object?> sent;

  setUp(() {
    adapter = FakeHttpAdapter();
    sent = {};
  });

  FakeRouteHandler record(String path, Object? data) => (o, _) {
    sent[path] = o.data;
    return ok(data);
  };

  test(
    'sign-up sends the name, mobile, email, password and legal together',
    () async {
      adapter.on(
        '/auth/register',
        record('/auth/register', {'otpSent': true, 'channel': 'sms'}),
      );
      await AuthRemoteDataSource(fakeClient(adapter)).register(
        name: 'Mona',
        identifier: (email: 'mona@example.qa', phone: '+974 5512 3456'),
        password: 'Secret123!',
        acceptedLegal: (terms: 3, privacy: 2),
      );
      expect(sent['/auth/register'], {
        'name': 'Mona',
        'email': 'mona@example.qa',
        'phone': '+974 5512 3456',
        'password': 'Secret123!',
        'acceptedLegal': {'terms': 3, 'privacy': 2},
      });
    },
  );

  test('the code creates the account with the mobile only', () async {
    adapter.on(
      '/auth/register/verify',
      record('/auth/register/verify', {
        'accessToken': 'a',
        'refreshToken': 'r',
        'member': _member,
      }),
    );
    final s = await AuthRemoteDataSource(fakeClient(adapter))
        .verifyRegistration(
          identifier: (email: null, phone: '+974 5512 3456'),
          code: '123456',
        );
    expect(sent['/auth/register/verify'], {
      'phone': '+974 5512 3456',
      'code': '123456',
    });
    expect(s.user.isEmailVerified, isFalse);
    expect(s.user.email, 'mona@example.qa');
  });

  test(
    "the sign-up email's code goes alone to /profile/email/verify",
    () async {
      adapter.on(
        '/profile/email/verify',
        record('/profile/email/verify', {..._member, 'emailVerified': true}),
      );
      final u = await AccountRemoteDataSource(fakeClient(adapter))
          .confirmAccountEmail('482913');
      expect(sent['/profile/email/verify'], {'code': '482913'});
      expect(u.isEmailVerified, isTrue);
    },
  );

  test('send email again: sent, or how long to wait', () async {
    adapter.on(
      '/profile/email/resend',
      (o, n) => ok(
        n == 1
            ? {
                'emailSent': true,
                'destination': 'mo***@example.qa',
                'resendAfterSeconds': 60,
              }
            : {'emailSent': false, 'resendAfterSeconds': 42},
      ),
    );
    final remote = AccountRemoteDataSource(fakeClient(adapter));
    final first = await remote.resendEmailConfirmation();
    expect(first.sent, isTrue);
    expect(first.destination, 'mo***@example.qa');
    final again = await remote.resendEmailConfirmation();
    expect(again.sent, isFalse);
    expect(again.resendAfterSeconds, 42);
  });
}
