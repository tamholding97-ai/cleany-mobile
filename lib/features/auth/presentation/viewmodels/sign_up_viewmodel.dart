import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/riverpod/async_action_mixin.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../providers/auth_providers.dart';

/// Create account, then confirm the code. Failures come back through
/// `onFailure`: the page shows them in the form, not as a toast.
class SignUpViewModel extends AsyncNotifier<UserEntity?>
    with AsyncActionMixin<UserEntity?> {
  @override
  FutureOr<UserEntity?> build() => null;

  /// [onCodeNeeded] opens the code screen, with where the code went, when
  /// the account isn't verified yet; otherwise the member is signed in.
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? profilePhotoPath,
    LegalAccepted? acceptedLegal,
    required void Function(String sentTo) onCodeNeeded,
    void Function(AppException exception)? onFailure,
  }) async {
    final fcmToken = await _pushToken();
    await runAction(
      () => ref
          .read(createAccountUseCaseProvider)
          .call(
            name: name.trim(),
            email: email.trim(),
            password: password,
            phone: phone.trim(),
            fcmToken: fcmToken,
            profilePhotoPath: profilePhotoPath,
            acceptedLegal: acceptedLegal,
          ),
      showErrorToast: false,
      onSuccess: (user) {
        if (user == null) return;
        if (user.isEmailVerified) {
          ref.read(authSessionProvider.notifier).markLoggedIn();
        } else {
          final bySms = ref.read(authRepositoryProvider).sendsCodesBySms;
          onCodeNeeded(bySms ? (user.phone ?? user.email) : user.email);
        }
      },
      onFailure: onFailure,
    );
  }

  /// [identifier] is the email or mobile the code went to.
  Future<void> verifyEmail({
    required String identifier,
    required String otp,
    void Function()? onDone,
    void Function(AppException exception)? onFailure,
  }) => runAction(
    () => ref
        .read(verifyEmailUseCaseProvider)
        .call(identifier: identifier.trim(), otp: otp.trim()),
    showErrorToast: false,
    onSuccess: (_) {
      onDone?.call();
      ref.read(authSessionProvider.notifier).markLoggedIn();
    },
    onFailure: onFailure,
  );

  /// Best effort: an account can be created without one.
  Future<String?> _pushToken() async {
    try {
      return await ref.read(pushNotificationServiceProvider).getToken();
    } catch (_) {
      return null;
    }
  }
}

final signUpViewModelProvider =
    AsyncNotifierProvider<SignUpViewModel, UserEntity?>(SignUpViewModel.new);
