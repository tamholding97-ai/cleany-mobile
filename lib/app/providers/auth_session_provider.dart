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

  /// A sign-in or sign-up just happened on a screen that says "By
  /// continuing you agree to the Terms and Privacy Policy": that is the
  /// acceptance, so pending legal versions are accepted without a sheet
  /// (`LegalPendingGate`). Not set by a session restored at start.
  bool justSignedIn = false;

  /// Signed in (or up) since the app started: Home's free-times pop-up
  /// waits for a later open.
  bool signedInThisRun = false;

  void markLoggedIn() {
    justSignedIn = true;
    signedInThisRun = true;
    state = const AsyncData(true);
  }

  Future<void> markLoggedOut({bool clearSession = true}) async {
    justSignedIn = false;
    if (clearSession) {
      await ref.read(storageManagerProvider).clearSession();
    }
    state = const AsyncData(false);
  }

  /// Called by `AuthInterceptor`'s `onSessionExpired` after it has already
  /// cleared the session — just flips the app-visible state.
  void handleSessionExpired() {
    justSignedIn = false;
    state = const AsyncData(false);
  }
}

final authSessionProvider = AsyncNotifierProvider<AuthSessionController, bool>(
  AuthSessionController.new,
);
