import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/profile/presentation/widgets/pending_email.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

/// The sign-up email isn't a blocking step: it's kept per account until
/// it's confirmed, and Personal details shows it as not verified.
class _Member extends CurrentUserViewModel {
  _Member(this.user);
  final UserEntity user;

  @override
  Future<UserEntity?> build() async => user;

  @override
  Future<AppException?> refreshQuietly() async => null;
}

ProviderContainer _container(UserEntity user, MemoryHiveService hive) {
  final c = ProviderContainer(
    overrides: [
      sampleConfigOverride,
      hiveServiceProvider.overrideWithValue(hive),
      currentUserProvider.overrideWith(() => _Member(user)),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('a member without a confirmed email sees the one kept for them', () async {
    final hive = MemoryHiveService();
    await UnverifiedEmailStore.save(hive, 'u1', 'noor@example.com');
    final c = _container(
      const UserEntity(id: 'u1', name: 'Noor', email: ''),
      hive,
    );
    expect(await c.read(unverifiedEmailProvider.future), 'noor@example.com');
  });

  test('it belongs to that account only', () async {
    final hive = MemoryHiveService();
    await UnverifiedEmailStore.save(hive, 'u1', 'noor@example.com');
    final c = _container(
      const UserEntity(id: 'u2', name: 'Other', email: ''),
      hive,
    );
    expect(await c.read(unverifiedEmailProvider.future), isNull);
  });

  test('a confirmed email hides it', () async {
    final hive = MemoryHiveService();
    await UnverifiedEmailStore.save(hive, 'u1', 'noor@example.com');
    final c = _container(
      const UserEntity(
        id: 'u1',
        name: 'Noor',
        email: 'noor@example.com',
        isEmailVerified: true,
      ),
      hive,
    );
    expect(await c.read(unverifiedEmailProvider.future), isNull);
  });

  test('removing it after confirmation forgets it', () async {
    final hive = MemoryHiveService();
    await UnverifiedEmailStore.save(hive, 'u1', 'noor@example.com');
    await UnverifiedEmailStore.remove(hive, 'u1');
    expect(await UnverifiedEmailStore.read(hive, 'u1'), isNull);
  });
}
