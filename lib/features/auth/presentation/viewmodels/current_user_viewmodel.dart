import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/riverpod/async_action_mixin.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/auth_providers.dart';

/// The signed-in member (`GET /auth/me`), or null when signed out.
/// Rebuilds whenever the session flips, so every screen shows whoever is
/// logged in now.
class CurrentUserViewModel extends AsyncNotifier<UserEntity?>
    with AsyncActionMixin<UserEntity?> {
  @override
  FutureOr<UserEntity?> build() async {
    // "Not yet known" isn't "signed out": wait for the session.
    final isLoggedIn = await ref.watch(authSessionProvider.future);
    if (!isLoggedIn) return null;
    final result = await ref.read(getCurrentUserUseCaseProvider).call();
    return result.when(success: (user) => user, error: (e) => throw e);
  }

  /// Fetches the profile again quietly (pull to refresh): the screen keeps
  /// what it shows and updates once; a failure is returned, not shown.
  Future<AppException?> refreshQuietly() async {
    if (state.value == null) return null;
    final result = await ref.read(getCurrentUserUseCaseProvider).call();
    if (!ref.mounted) return null;
    return result.when(
      success: (user) {
        state = AsyncData(user);
        return null;
      },
      error: (exception) => exception,
    );
  }

  Future<void> updateAccount({
    required String name,
    required String email,
    required String phone,
    String? password,
    String? profilePhotoPath,
    required String successMessage,
    void Function()? onSaved,
  }) async {
    final user = state.value;
    if (user == null) return;
    await runAction(
      () => ref
          .read(updateAccountUseCaseProvider)
          .call(
            name: name.trim(),
            email: email.trim(),
            phone: phone.trim(),
            password: password,
            profilePhotoPath: profilePhotoPath,
          ),
      showScreenLoader: true,
      showSuccessToast: true,
      successMessage: successMessage,
      onSuccess: (_) => onSaved?.call(),
      // Back to what it showed: the toast says why it failed.
      onFailure: (_) => state = AsyncData(user),
    );
  }
}

final currentUserProvider =
    AsyncNotifierProvider<CurrentUserViewModel, UserEntity?>(
      CurrentUserViewModel.new,
    );

/// False until it's settled who is here: a session still being read, or a
/// member whose profile hasn't arrived, mustn't look like a guest.
final visitorKnownProvider = Provider<bool>((ref) {
  final session = ref.watch(authSessionProvider);
  if (!session.hasValue) return session.hasError;
  if (session.value != true) return true;
  final user = ref.watch(currentUserProvider);
  // Just signed in: the old "nobody" stays the value while the profile
  // reloads, and mustn't flash the guest pill.
  if (user.isLoading && user.value == null) return false;
  return user.hasValue || user.hasError;
});
