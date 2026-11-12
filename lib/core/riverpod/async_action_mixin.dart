import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../network/api_result.dart';
import '../network/network_exception.dart';

/// Collapses the repeated `state = loading → call use case → state =
/// result` dance every imperative ViewModel action (login, signUp,
/// submit, ...) otherwise repeats by hand — the Riverpod-native
/// equivalent of a classic `BaseProvider.makeApiCall` helper, minus the
/// parts that don't belong in business logic. No `BuildContext` anywhere:
/// toasts go through `ToastService`, the optional full-screen loader
/// through `ScreenLoaderService` — both injected, both mockable in tests
/// exactly like `AppLogger`/`SecureStorageService` already are.
///
/// Usage:
/// ```dart
/// Future<void> login({required String username, required String password}) =>
///     runAction(
///       () => ref.read(loginUseCaseProvider).call(username: username, password: password),
///     );
/// ```
mixin AsyncActionMixin<T> on AsyncNotifier<T> {
  Future<void> runAction(
    Future<ApiResult<T>> Function() action, {

    /// Full-screen blocking loader. Off by default — prefer
    /// `AsyncValue.isLoading` feeding a button's `loading:` prop (already
    /// free, already scoped) where a button exists; opt into this only for
    /// actions with no natural loading target.
    bool showScreenLoader = false,

    /// On by default — most actions want the user to see why they failed.
    bool showErrorToast = true,

    /// Off by default — not every successful action needs a toast (e.g.
    /// login's "success" is the screen changing, not a message).
    bool showSuccessToast = false,
    String? successMessage,

    /// Extra side effect on success beyond setting `state` — e.g.
    /// `AuthViewModel.login` flipping `authSessionProvider`. The direct
    /// equivalent of `makeApiCall`'s `onSuccess` callback.
    void Function(T data)? onSuccess,
    void Function(AppException exception)? onFailure,
  }) async {
    if (showScreenLoader) ref.read(screenLoaderServiceProvider).show();
    state = const AsyncLoading();

    try {
      final result = await action();
      result.when(
        success: (data) {
          state = AsyncData(data);
          onSuccess?.call(data);
          if (showSuccessToast) {
            ref
                .read(toastServiceProvider)
                .showSuccess(successMessage ?? 'Success');
          }
        },
        error: (exception) {
          state = AsyncError(exception, StackTrace.current);
          onFailure?.call(exception);
          if (showErrorToast && exception.showsErrorToast) {
            ref.read(toastServiceProvider).showError(exception.message);
          }
        },
      );
    } finally {
      if (showScreenLoader) ref.read(screenLoaderServiceProvider).hide();
    }
  }
}
