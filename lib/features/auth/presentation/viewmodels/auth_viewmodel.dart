import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/riverpod/async_action_mixin.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/auth_providers.dart';

/// Sign in, sign out and account deletion. On success it flips
/// `authSessionProvider` (which `app_router.dart`'s redirect watches), so
/// a page doesn't need to navigate — the router reacts to the session.
class AuthViewModel extends AsyncNotifier<UserEntity?>
    with AsyncActionMixin<UserEntity?> {
  @override
  FutureOr<UserEntity?> build() => null;

  /// [identifier] is an email or a Qatar mobile. Failures come back
  /// through [onFailure]: the page shows them in the form, not as a toast.
  Future<void> login({
    required String identifier,
    required String password,
    void Function()? onDone,
    void Function(AppException exception)? onFailure,
  }) => runAction(
    () => ref
        .read(loginUseCaseProvider)
        .call(identifier: identifier.trim(), password: password),
    showErrorToast: false,
    onSuccess: (_) {
      onDone?.call();
      ref.read(authSessionProvider.notifier).markLoggedIn();
    },
    onFailure: onFailure,
  );

  /// Behind the full-screen loader, so nothing can be tapped while the
  /// session is being ended. Not a `runAction`: the member must end up
  /// signed out even if the API call fails.
  Future<void> logout() async {
    final loader = ref.read(screenLoaderServiceProvider)..show();
    try {
      await ref.read(logoutUseCaseProvider).call();
      await ref
          .read(authSessionProvider.notifier)
          .markLoggedOut(clearSession: false);
      state = const AsyncData(null);
    } finally {
      loader.hide();
    }
  }

  Future<void> deleteAccount() => runAction(
    () => ref
        .read(deleteAccountUseCaseProvider)
        .call()
        .then((result) => result.map((_) => null)),
    showScreenLoader: true,
    onSuccess: (_) => ref
        .read(authSessionProvider.notifier)
        .markLoggedOut(clearSession: false),
  );
}

final authViewModelProvider = AsyncNotifierProvider<AuthViewModel, UserEntity?>(
  AuthViewModel.new,
);
