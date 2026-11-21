import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/session_reset_provider.dart';
import 'package:cleany/app/router/pending_link.dart';
import 'package:cleany/core/storage/storage_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _Storage extends Mock implements StorageManager {}

/// Owner, 21 Nov: after a logout and a new sign-in the app opens on Home,
/// never on the page the last member had open (it was Profile).
void main() {
  test('signing out forgets the page to reopen after sign-in', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final storage = _Storage();
    when(() => storage.hasActiveSession()).thenAnswer((_) async => true);
    final c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        storageManagerProvider.overrideWithValue(storage),
      ],
    );
    addTearDown(c.dispose);
    await c.read(authSessionProvider.future);
    c.read(sessionResetProvider);
    c.read(pendingLinkProvider.notifier).keep('/profile');

    await c
        .read(authSessionProvider.notifier)
        .markLoggedOut(clearSession: false);

    expect(c.read(pendingLinkProvider), isNull);
  });
}
