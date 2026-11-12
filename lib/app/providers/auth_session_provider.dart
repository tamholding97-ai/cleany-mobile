import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_providers.dart';

/// Tracks whether there's an active session (tokens present). This is
/// intentionally the *only* thing `dio_client_provider`'s
/// `AuthInterceptor` and `app_router.dart`'s redirect depend on — it
/// only reads `storageManagerProvider`, never the network layer, which
/// keeps `dioClientProvider → authSessionProvider` a one-way edge instead
/// of a cycle (the auth feature's repository/viewmodel depend on *both*
/// `dioClientProvider` and this, but this never depends back on them).
class AuthSessionController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.read(storageManagerProvider).hasActiveSession();
  }

  void markLoggedIn() => state = const AsyncData(true);

  Future<void> markLoggedOut({bool clearSession = true}) async {
    if (clearSession) {
      await ref.read(storageManagerProvider).clearSession();
    }
    state = const AsyncData(false);
  }

  /// Called by `AuthInterceptor`'s `onSessionExpired` after it has already
  /// cleared the session — just flips the app-visible state.
  void handleSessionExpired() => state = const AsyncData(false);
}

final authSessionProvider = AsyncNotifierProvider<AuthSessionController, bool>(
  AuthSessionController.new,
);
