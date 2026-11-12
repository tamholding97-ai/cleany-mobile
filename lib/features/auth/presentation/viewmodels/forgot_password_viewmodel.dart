import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/riverpod/async_action_mixin.dart';
import '../providers/auth_providers.dart';

/// Sends a code by SMS or email, then sets the new password with it. Also
/// resends the sign-up code and asks for a one-time sign-in code. Failures
/// come back through `onFailure`: the page shows them in the form.
class ForgotPasswordViewModel extends AsyncNotifier<void>
    with AsyncActionMixin<void> {
  @override
  FutureOr<void> build() {}

  Future<void> sendCode({
    required String identifier,
    void Function()? onSent,
    void Function(AppException exception)? onFailure,
  }) => runAction(
    () => ref.read(sendOtpUseCaseProvider).call(identifier: identifier.trim()),
    showErrorToast: false,
    onSuccess: (_) => onSent?.call(),
    onFailure: onFailure,
  );

  Future<void> requestLoginCode({
    required String identifier,
    void Function()? onSent,
    void Function(AppException exception)? onFailure,
  }) => runAction(
    () => ref
        .read(requestLoginCodeUseCaseProvider)
        .call(identifier: identifier.trim()),
    showErrorToast: false,
    onSuccess: (_) => onSent?.call(),
    onFailure: onFailure,
  );

  /// Signs in with the new password, as the prototype's `resetPassword`.
  Future<void> resetPassword({
    required String identifier,
    required String otp,
    required String password,
    void Function()? onDone,
    void Function(AppException exception)? onFailure,
  }) => runAction(
    () => ref
        .read(resetPasswordUseCaseProvider)
        .call(
          identifier: identifier.trim(),
          otp: otp.trim(),
          password: password,
        )
        .then((result) => result.map((_) {})),
    showErrorToast: false,
    onSuccess: (_) {
      onDone?.call();
      ref.read(authSessionProvider.notifier).markLoggedIn();
    },
    onFailure: onFailure,
  );
}

final forgotPasswordViewModelProvider =
    AsyncNotifierProvider<ForgotPasswordViewModel, void>(
      ForgotPasswordViewModel.new,
    );
