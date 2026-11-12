import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers/app_providers.dart';
import '../constants/app_constants.dart';
import '../network/api_result.dart';
import '../network/paged.dart';
import 'paginated_state.dart';

/// Riverpod-native pagination: implement [fetchPage], get `state` (a
/// `PaginatedState<T>` — `items`/`page`/`hasMore`/`total`/
/// `isLoadingMore`) and [loadMore] for free. Whether there's another page
/// is the server's `hasMore` — a ViewModel using this never hand-rolls
/// the "am I already loading, is there another page, append vs replace"
/// bookkeeping.
///
/// ```dart
/// class PostsViewModel extends AsyncNotifier<PaginatedState<PostEntity>>
///     with PaginationMixin<PostEntity> {
///   @override
///   Future<ApiResult<Paged<PostEntity>>> fetchPage(int page) => ref
///       .read(getPostsUseCaseProvider)
///       .call(page: page, pageSize: pageSize);
/// }
/// ```
///
/// Pair with `AppPaginatedSliver` / `AppPaginatedListView`
/// (`core/widgets/app_paginated_list_view.dart`) on the UI side — they
/// only render `state`/call `loadMore()`.
mixin PaginationMixin<T> on AsyncNotifier<PaginatedState<T>> {
  /// Fetch one page (1-based) of [pageSize]. Called by `build()` for page
  /// 1 and by [loadMore] for the next — never call this directly.
  Future<ApiResult<Paged<T>>> fetchPage(int page);

  /// Items per page to ask for.
  int get pageSize => AppConstants.defaultPageSize;

  /// Bumped by every first page: a next page asked for before it (a
  /// refresh, a rebuild) is dropped rather than appended to the new list.
  int _generation = 0;

  @override
  Future<PaginatedState<T>> build() => firstPage();

  /// Page 1 as the state — `build()` by default; call it from an
  /// overridden `build()` after any setup.
  Future<PaginatedState<T>> firstPage() async {
    _generation++;
    final result = await fetchPage(1);
    return result.when(success: _first, error: (exception) => throw exception);
  }

  /// No-ops if already loading more, or there's no next page. Failures
  /// keep the already-loaded items on screen (losing them over a
  /// load-more error would be worse UX than a transient toast) — just
  /// stop the "loading more" spinner, toast the error and mark
  /// `loadMoreFailed`, so lists wait for the member's retry (calling
  /// this again) instead of asking on every rebuild.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );
    final nextPage = current.page + 1;
    final generation = _generation;
    final result = await fetchPage(nextPage);
    if (!ref.mounted || generation != _generation) return;
    // Changed meanwhile (an item added, one marked read): append to that.
    final latest = state.value ?? current;

    result.when(
      success: (paged) {
        state = AsyncData(
          latest.copyWith(
            items: [...latest.items, ...paged.items],
            page: nextPage,
            hasMore: paged.hasMore,
            total: paged.total,
            isLoadingMore: false,
            // A retry that worked: scrolling loads the next page again.
            loadMoreFailed: false,
          ),
        );
      },
      error: (exception) {
        state = AsyncData(
          latest.copyWith(isLoadingMore: false, loadMoreFailed: true),
        );
        ref.read(toastServiceProvider).showError(exception.message);
      },
    );
  }

  static PaginatedState<T> _first<T>(Paged<T> paged) => PaginatedState<T>(
    items: paged.items,
    page: 1,
    hasMore: paged.hasMore,
    total: paged.total,
  );

  /// Pull-to-refresh: fetches page 1 in the background and replaces the
  /// list once — no loading state in between, so the list rebuilds once
  /// (or not at all when page 1 is unchanged), and later pages start
  /// over. A failure keeps the list shown and toasts the error.
  Future<void> refreshList() async {
    final generation = ++_generation;
    final result = await fetchPage(1);
    if (!ref.mounted || generation != _generation) return;
    result.when(
      success: (paged) => state = AsyncData(_first(paged)),
      error: (exception) {
        if (state.value case final shown?) {
          // A next page this refresh cut short won't land: stop its
          // spinner (the footer asks again when it's in view).
          if (shown.isLoadingMore) {
            state = AsyncData(shown.copyWith(isLoadingMore: false));
          }
          ref.read(toastServiceProvider).showError(exception.message);
        } else {
          state = AsyncError(exception, StackTrace.current);
        }
      },
    );
  }
}
