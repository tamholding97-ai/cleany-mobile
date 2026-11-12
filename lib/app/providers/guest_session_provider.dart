import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_storage_keys.dart';
import 'app_providers.dart';
import 'auth_session_provider.dart';

/// Browsing without an account: the whole app, with anything that needs
/// one asking to sign in first. Persisted, so a guest reopens at Home.
/// Signing in ends it.
class GuestSessionController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    ref.listen(authSessionProvider, (_, next) {
      if (next.value == true && state.value == true) unawaited(_write(false));
    });
    final hive = ref.read(hiveServiceProvider);
    final saved =
        await hive.read<bool>(SettingsKeys.box, SettingsKeys.guest) ?? false;
    if (!saved) return false;
    // Signed in since: a member isn't a guest, and signing out goes to
    // Welcome.
    if (await ref.read(authSessionProvider.future)) {
      await hive.write(SettingsKeys.box, SettingsKeys.guest, false);
      return false;
    }
    return true;
  }

  /// `auth.continueAsGuest()`.
  Future<void> continueAsGuest() => _write(true);

  /// `auth.leaveGuest()`.
  Future<void> leave() => _write(false);

  Future<void> _write(bool value) async {
    state = AsyncData(value);
    await ref
        .read(hiveServiceProvider)
        .write(SettingsKeys.box, SettingsKeys.guest, value);
  }
}

final guestSessionProvider =
    AsyncNotifierProvider<GuestSessionController, bool>(
      GuestSessionController.new,
    );
