import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/loaded_providers.dart';
import 'package:cleany/app/providers/offline_recovery.dart';
import 'package:cleany/app/providers/session_reset_provider.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Partner app bug (16 Nov), checked in the customer app: customer A's
/// screens failed offline; A signs out and B signs in without closing the
/// app; a reconnect or a pull retried A's failed reads, with A's ids, and
/// their 401 ended B's session. After the switch only B's data is read.

class _Session extends AuthSessionController {
  @override
  Future<bool> build() async => true;

  void set(bool v) => state = AsyncData(v);
}

/// Who is signed in, as the API sees the token.
var member = 'A';
var online = false;
final requests = <String>[];

/// A's booking page: a read that names A's booking.
final _detail = FutureProvider.family<String, String>((ref, id) async {
  requests.add('$member:$id');
  if (!online) throw const NoInternetException();
  if (!id.startsWith(member)) throw const UnauthorizedException('Unauthorized');
  return id;
});

/// The member's own list (whoever is signed in now).
final _mine = FutureProvider<String>((ref) async {
  requests.add('$member:list');
  if (!online) throw const NoInternetException();
  return 'list of $member';
});

void main() {
  test('A\'s failed reads aren\'t retried for B (reconnect or pull)', () async {
    member = 'A';
    online = false;
    requests.clear();
    final c = ProviderContainer(
      observers: [LoadedProviders.instance],
      retry: noAutoRetry,
      overrides: [authSessionProvider.overrideWith(_Session.new)],
    );
    addTearDown(c.dispose);
    c.listen(sessionResetProvider, (_, _) {});
    await c.read(authSessionProvider.future);

    // A, offline: the booking page and the list fail.
    final page = c.listen(_detail('A-b1'), (_, _) {});
    final list = c.listen(_mine, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    expect(c.read(_detail('A-b1')).hasError, isTrue);

    // A's booking page closes; A signs out; B signs in; back online.
    page.close();
    final session = c.read(authSessionProvider.notifier) as _Session;
    session.set(false);
    await Future<void>.delayed(Duration.zero);
    member = 'B';
    session.set(true);
    await Future<void>.delayed(Duration.zero);
    online = true;
    requests.clear();

    // Reconnect / pull.
    retryFailed(c);
    await Future<void>.delayed(Duration.zero);
    expect(anyFailed(c), isFalse);

    expect(
      requests.where((r) => r.contains('A-')),
      isEmpty,
      reason: '$requests',
    );
    expect(c.read(_mine).value, 'list of B');
    expect(c.read(authSessionProvider).value, isTrue);
    list.close();
  });
}
