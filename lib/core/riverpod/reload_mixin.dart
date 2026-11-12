import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../network/api_result.dart';
import '../network/network_exception.dart';

/// A one-request `AsyncNotifier` that pull-to-refresh can repeat
/// **silently**: [reload] fetches in the background and sets the state
/// once with the result — no loading state in between — so listeners
/// rebuild once when something changed, and not at all when the server
/// sent the same data (states compare with `==`; keep entities
/// `Equatable`). `ref.invalidate` / `ref.refresh` would instead emit
/// loading first, rebuilding twice.
///
/// ```dart
/// class CategoryViewModel extends AsyncNotifier<CategoryDetail>
///     with ReloadMixin<CategoryDetail> {
///   CategoryViewModel(this.id);
///   final String id;
///
///   @override
///   Future<ApiResult<CategoryDetail>> load() =>
///       ref.read(getCategoryUseCaseProvider).call(id);
/// }
/// ```
mixin ReloadMixin<T> on AsyncNotifier<T> {
  /// The request — for the first load and every [reload].
  Future<ApiResult<T>> load();

  @override
  Future<T> build() async =>
      (await load()).when(success: (value) => value, error: (e) => throw e);

  /// Fetches again and replaces the state once. A failure keeps what's
  /// shown (toasting the error, unless [quiet] — a screen refreshing many
  /// parts says it once) — or shows it, when nothing was loaded. Returns
  /// the failure, if any.
  Future<AppException?> reload({bool quiet = false}) async {
    final result = await load();
    if (!ref.mounted) return null;
    return result.when(
      success: (value) {
        state = AsyncData(value);
        return null;
      },
      error: (exception) {
        if (state.hasValue) {
          if (!quiet) {
            ref.read(toastServiceProvider).showError(exception.message);
          }
        } else {
          state = AsyncError(exception, StackTrace.current);
        }
        return exception;
      },
    );
  }
}
