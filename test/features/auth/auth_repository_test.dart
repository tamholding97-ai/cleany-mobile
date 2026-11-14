import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/storage/secure_storage_service.dart';
import 'package:cleany/core/storage/storage_manager.dart';
import 'package:cleany/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cleany/features/auth/data/models/user_model.dart';
import 'package:cleany/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements AuthRemoteDataSource {}

class _Storage extends Mock implements StorageManager {}

class _Secure extends Mock implements SecureStorageService {}

const _member = UserModel(
  id: '5b0f5c1e',
  name: 'A',
  email: 'a@b.qa',
  isEmailVerified: true,
);
const AuthSession _session = (token: 'tok', refreshToken: 'ref', user: _member);
const AuthIdentifier _email = (email: 'a@b.qa', phone: null);

/// Sign-up sends the mobile and the email together (guide §3.1)...
const AuthIdentifier _signUpBoth = (email: 'a@b.qa', phone: '+974 5512 3456');

/// ...and the code goes to the mobile, by SMS.
const AuthIdentifier _signUpPhone = (email: null, phone: '+974 5512 3456');

void main() {
  setUpAll(() {
    registerFallbackValue((terms: 0, privacy: 0));
  });

  late _Remote remote;
  late _Storage storage;
  late _Secure secure;
  late AuthRepositoryImpl repo;

  setUpAll(() => registerFallbackValue(_email));

  Future<void> create() => repo.createAccount(
    name: 'A',
    email: 'a@b.qa',
    password: 'Secret123!',
    phone: '5512 3456',
  );

  setUp(() {
    remote = _Remote();
    storage = _Storage();
    secure = _Secure();
    repo = AuthRepositoryImpl(remote, storage, secure);
    when(
      () => storage.saveSession(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.saveProfile(any())).thenAnswer((_) async {});
    when(() => storage.clearSession()).thenAnswer((_) async {});
    when(
      () => remote.register(
        name: any(named: 'name'),
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
        acceptedLegal: any(named: 'acceptedLegal'),
      ),
    ).thenAnswer((_) async {});
  });

  test('an email signs in by email, and both tokens are stored', () async {
    when(() => remote.login(identifier: _email, password: 'p'))
        .thenAnswer((_) async => _session);

    final result = await repo.login(identifier: ' a@b.qa ', password: 'p');

    expect(result.isSuccess, isTrue);
    verify(
      () => storage.saveSession(
        accessToken: 'tok',
        refreshToken: 'ref',
        userId: '5b0f5c1e',
      ),
    ).called(1);
  });

  test('a Qatar mobile signs in by phone, with +974', () {
    expect(AuthRepositoryImpl.identifierOf('5512 3456'), (
      email: null,
      phone: '+974 5512 3456',
    ));
  });

  test('a wrong password reads as bad_credentials, message kept', () async {
    when(() => remote.login(identifier: _email, password: 'p')).thenThrow(
      const BadRequestException('Invalid', errorCode: 'INVALID_CREDENTIALS'),
    );

    final result = await repo.login(identifier: 'a@b.qa', password: 'p');

    final e = (result as dynamic).exception as AppException;
    expect(e.errorCode, 'bad_credentials');
    expect(e.message, 'Invalid');
  });

  test(
    'sign up sends the mobile and the email together, stores no session',
    () async {
      await create();
      verify(
        () => remote.register(
          name: 'A',
          identifier: _signUpBoth,
          password: 'Secret123!',
        ),
      ).called(1);
      verifyNever(
        () => storage.saveSession(
          accessToken: any(named: 'accessToken'),
          refreshToken: any(named: 'refreshToken'),
          userId: any(named: 'userId'),
        ),
      );
    },
  );

  test('sign up sends the Terms / Privacy versions it showed', () async {
    await repo.createAccount(
      name: 'A',
      email: 'a@b.qa',
      password: 'Secret123!',
      phone: '5512 3456',
      acceptedLegal: (terms: 2, privacy: 3),
    );
    await repo.sendOtp(identifier: '+974 5512 3456');
    verify(
      () => remote.register(
        name: 'A',
        identifier: _signUpBoth,
        password: 'Secret123!',
        acceptedLegal: (terms: 2, privacy: 3),
      ),
    ).called(2);
  });

  test('a taken email is a field error on email', () async {
    when(
      () => remote.register(
        name: any(named: 'name'),
        identifier: any(named: 'identifier'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      const BadRequestException('Taken', errorCode: 'EMAIL_ALREADY_EXISTS'),
    );

    final result = await repo.createAccount(
      name: 'A',
      email: 'a@b.qa',
      password: 'Secret123!',
      phone: '',
    );

    final e = (result as dynamic).exception;
    expect(e, isA<ValidationException>());
    expect((e as ValidationException).fieldErrors['email'], ['Taken']);
  });

  test('the sign-up code creates the account and signs in', () async {
    when(
      () => remote.verifyRegistration(identifier: _signUpPhone, code: '123456'),
    ).thenAnswer((_) async => _session);
    await create();

    final result = await repo.verifyEmail(
      identifier: '+974 5512 3456',
      otp: '123456',
    );

    expect(result.dataOrNull, _member);
    verifyNever(
      () => remote.verifyLoginCode(
        identifier: any(named: 'identifier'),
        code: any(named: 'code'),
      ),
    );
  });

  test('resending during sign up registers again', () async {
    await create();
    await repo.sendOtp(identifier: '+974 5512 3456');
    verify(
      () => remote.register(
        name: 'A',
        identifier: _signUpBoth,
        password: 'Secret123!',
      ),
    ).called(2);
    verifyNever(() => remote.forgotPassword(any()));
  });

  test('without a sign-up, a code is a sign-in code', () async {
    when(() => remote.verifyLoginCode(identifier: _email, code: '1'))
        .thenAnswer((_) async => _session);

    final result = await repo.verifyEmail(identifier: 'a@b.qa', otp: '1');

    expect(result.isSuccess, isTrue);
  });

  test('a wrong code reads as bad_code and stores nothing', () async {
    when(
      () => remote.verifyLoginCode(identifier: _email, code: '0'),
    ).thenThrow(const BadRequestException('Wrong', errorCode: 'OTP_INVALID'));

    final result = await repo.verifyEmail(identifier: 'a@b.qa', otp: '0');

    expect((result as dynamic).exception.errorCode, 'bad_code');
    verifyNever(
      () => storage.saveSession(
        accessToken: any(named: 'accessToken'),
        refreshToken: any(named: 'refreshToken'),
        userId: any(named: 'userId'),
      ),
    );
  });

  test('a sign-in code for an unknown account reads as no_account', () async {
    when(() => remote.sendLoginCode(_email)).thenThrow(
      const BadRequestException('No', errorCode: 'INVALID_CREDENTIALS'),
    );

    final result = await repo.requestLoginCode(identifier: 'a@b.qa');

    expect((result as dynamic).exception.errorCode, 'no_account');
  });

  test('reset sets the password with the code, then signs in', () async {
    when(
      () => remote.resetPassword(
        identifier: _email,
        code: '123456',
        newPassword: 'New123!x',
      ),
    ).thenAnswer((_) async {});
    when(() => remote.login(identifier: _email, password: 'New123!x'))
        .thenAnswer((_) async => _session);

    final result = await repo.resetPassword(
      identifier: 'a@b.qa',
      otp: '123456',
      password: 'New123!x',
    );

    expect(result.isSuccess, isTrue);
  });

  test('logout sends the refresh token and clears the session even when the '
      'API fails', () async {
    when(() => secure.getRefreshToken()).thenAnswer((_) async => 'ref');
    when(() => remote.logout('ref')).thenThrow(const NoInternetException());

    await repo.logout();

    verify(() => remote.logout('ref')).called(1);
    verify(() => storage.clearSession()).called(1);
  });

  test('offline, the saved profile is used', () async {
    when(() => remote.getProfile()).thenThrow(const NoInternetException());
    when(() => storage.readProfile()).thenAnswer((_) async => _member.toJson());

    final result = await repo.getCurrentUser();

    expect(result.dataOrNull, _member);
  });

  test('a rejected token is not hidden by the saved profile', () async {
    when(() => remote.getProfile()).thenThrow(const UnauthorizedException());

    final result = await repo.getCurrentUser();

    expect(result.isError, isTrue);
    verifyNever(() => storage.readProfile());
  });

  test('the API profile maps, a null email to empty', () {
    final u = UserModel.fromJson({
      'id': 'x',
      'name': 'Mona',
      'email': null,
      'phone': '+97455123456',
      'phoneVerified': true,
      'hasPassword': false,
      'legalPending': [
        {'kind': 'terms', 'version': 3},
      ],
    });
    expect(u.email, '');
    expect(u.isPhoneVerified, isTrue);
    expect(u.hasPassword, isFalse);
    expect(u.legalPending.single.version, 3);
    expect(UserModel.fromJson(u.toJson()), u);
  });
}
