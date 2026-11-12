import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/storage/storage_manager.dart';
import 'package:cleany/features/auth/data/repositories/sample_auth_repository.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/profile/data/repositories/sample_account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements StorageManager {}

void main() {
  late _Storage storage;
  late SampleAuthRepository repo;

  setUp(() {
    storage = _Storage();
    repo = SampleAuthRepository(storage);
    when(
      () => storage.saveSession(
        accessToken: any(named: 'accessToken'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((_) async {});
    when(() => storage.saveProfile(any())).thenAnswer((_) async {});
  });

  String? code(ApiResult<Object?> r) =>
      (r as ApiError<Object?>).exception.errorCode;

  test('a password changed in the account opens the next sign-in', () async {
    final account = SampleAccountRepository(
      delay: () async {},
      passwords: repo,
    );
    await account.changePassword(current: 'cleany123', next: 'newpass99');
    expect(
      code(
        await repo.login(identifier: 'noor@example.com', password: 'cleany123'),
      ),
      isNotNull,
    );
    final r = await repo.login(
      identifier: 'noor@example.com',
      password: 'newpass99',
    );
    expect(r.isSuccess, isTrue);
  });

  test('signs in with a Qatar mobile, in any shape', () async {
    for (final id in ['5512 3456', '+974 5512 3456', '٥٥١٢٣٤٥٦']) {
      final r = await repo.login(identifier: id, password: 'cleany123');
      expect(r.isSuccess, isTrue, reason: id);
    }
  });

  test('signs in with an email', () async {
    final r = await repo.login(
      identifier: 'NOOR@example.com',
      password: 'cleany123',
    );
    expect(r.dataOrNull?.name, 'Noor Al-Mansouri');
  });

  test('a wrong password says so, and five lock it for a while', () async {
    for (var i = 0; i < 5; i++) {
      final r = await repo.login(identifier: '55123456', password: 'nope');
      expect(code(r), 'bad_credentials');
    }
    final r = await repo.login(identifier: '55123456', password: 'cleany123');
    expect(code(r), 'too_many');
  });

  test('sign up, then the code opens the account', () async {
    ApiResult<UserEntity> r = await repo.createAccount(
      name: 'Sara',
      email: 'sara@example.com',
      password: 'longenough',
      phone: '6611 2233',
    );
    expect(r.dataOrNull?.isEmailVerified, isFalse);
    verifyNever(
      () => storage.saveSession(
        accessToken: any(named: 'accessToken'),
        userId: any(named: 'userId'),
      ),
    );
    expect(
      code(await repo.login(identifier: '66112233', password: 'longenough')),
      'not_verified',
    );
    r = await repo.verifyEmail(identifier: '66112233', otp: '0000');
    expect(code(r), 'bad_code');
    r = await repo.verifyEmail(identifier: 'sara@example.com', otp: '258025');
    expect(r.dataOrNull?.isEmailVerified, isTrue);
  });

  test('sign up checks every field and taken details', () async {
    final r = await repo.createAccount(
      name: 'S',
      email: 'noor@example.com',
      password: 'short',
      phone: '5512 3456',
    );
    final errors =
        ((r as ApiError<UserEntity>).exception as ValidationException)
            .fieldErrors;
    expect(errors['name'], ['t:err_name']);
    expect(errors['phone'], ['t:err_phone_taken']);
    expect(errors['email'], ['t:err_email_taken']);
    expect(errors['password'], ['t:err_password']);
  });
}
