import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../app/providers/auth_session_provider.dart';
import 'providers/auth_providers.dart';

/// Keeps the backend's push target up to date: sends this install's FCM
/// token after every sign-in, and again whenever Firebase rotates it while
/// signed in. Best effort: push is a bonus, and sign-in must not depend on
/// it. Started once from `bootstrap.dart`.
final deviceRegistrationProvider = Provider<void>((ref) {
  final push = ref.watch(pushNotificationServiceProvider);
  final logger = ref.watch(appLoggerProvider);

  // At launch the same token arrives twice, so repeats are skipped.
  // Cleared on sign-out: the next sign-in must register again.
  String? registeredToken;

  Future<void> register([String? token]) async {
    try {
      final fcmToken = token ?? await push.getToken();
      if (fcmToken == null || fcmToken == registeredToken) return;
      registeredToken = fcmToken;
      final result = await ref
          .read(updateFcmTokenUseCaseProvider)
          .call(fcmToken);
      if (result.isError && registeredToken == fcmToken) registeredToken = null;
    } catch (e) {
      registeredToken = null;
      logger.warning('Device registration skipped: $e');
    }
  }

  ref.listen(authSessionProvider, (previous, next) {
    final wasIn = previous?.value ?? false;
    final isIn = next.value ?? false;
    if (isIn && !wasIn) unawaited(register());
    if (!isIn) registeredToken = null;
  }, fireImmediately: true);

  final subscription = push.onTokenRefresh.listen((token) {
    if (ref.read(authSessionProvider).value ?? false) {
      unawaited(register(token));
    }
  });
  ref.onDispose(subscription.cancel);
});
