import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../shop/domain/entities/shop_entities.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../data/datasources/inbox_remote_data_source.dart';
import '../../data/repositories/api_inbox_repository.dart';
import '../../data/repositories/sample_inbox_repository.dart';
import '../../domain/entities/inbox_entities.dart';
import '../../domain/repositories/inbox_repository.dart';

/// The API's inbox (`/notifications`), or the prototype's sample.
final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => ref.watch(useApiProvider)
      ? ApiInboxRepository(InboxRemoteDataSource(ref.watch(dioClientProvider)))
      : SampleInboxRepository(
          ref.watch(sampleAccountSeedProvider),
          isSampleCustomer: () async =>
              ref.mounted &&
              (await ref.read(currentUserProvider.future))?.id == '1',
        ),
);

/// The prototype's `inbox` and `feed` together: one state, so the bell and
/// the inbox always agree.
class InboxStore extends AsyncNotifier<InboxState> {
  InboxRepository get _repo => ref.read(inboxRepositoryProvider);

  /// Bumped by every load: a next page asked for before it is dropped.
  int _generation = 0;

  @override
  FutureOr<InboxState> build() async {
    _generation++;
    // Listened to here, not in a page, so an order placed before the bell
    // is opened still lands in the inbox.
    ref.listen(shopOrderEventsProvider, (_, next) {
      if (next.value case final event?) _onShopEvent(event);
    });
    final signedIn = await ref.watch(authSessionProvider.future);
    final r = await ref.read(inboxRepositoryProvider).load(signedIn: signedIn);
    return r.when(success: (s) => s, error: (e) => throw e);
  }

  /// The next page of notifications, when the inbox's end is in view.
  Future<void> loadMoreNotifs() => _more<AppNotification>(
    cursor: (s) => s.itemsPage,
    withCursor: (s, c) => s.copyWith(itemsPage: c),
    fetch: (page) => _repo.notifications(page),
    append: (s, rows) {
      // A notification that came in since shifts the pages: no doubles.
      final known = {for (final n in s.items) n.id};
      return s.copyWith(
        items: [
          ...s.items,
          for (final n in rows)
            if (!known.contains(n.id)) n,
        ],
      );
    },
  );

  /// The next page of offers, news and tips.
  Future<void> loadMoreFeed() => _more<({FeedItem item, DateTime at})>(
    cursor: (s) => s.feedPage,
    withCursor: (s, c) => s.copyWith(feedPage: c),
    fetch: (page) => _repo.feed(page),
    append: (s, rows) {
      final known = {for (final f in s.feed) f.item.id};
      return s.copyWith(
        feed: [
          ...s.feed,
          for (final f in rows)
            if (!known.contains(f.item.id)) f,
        ],
      );
    },
  );

  /// As `PaginationMixin.loadMore`: one page at a time, nothing while
  /// one is loading or after a failure (until Retry calls it again); a
  /// failure keeps what's shown and toasts.
  Future<void> _more<T>({
    required PageCursor Function(InboxState) cursor,
    required InboxState Function(InboxState, PageCursor) withCursor,
    required Future<ApiResult<Paged<T>>> Function(int page) fetch,
    required InboxState Function(InboxState, List<T>) append,
  }) async {
    final s = state.value;
    if (s == null) return;
    final c = cursor(s);
    if (!c.hasMore || c.isLoadingMore) return;
    state = AsyncData(
      withCursor(s, c.copyWith(isLoadingMore: true, loadMoreFailed: false)),
    );
    final generation = _generation;
    final next = c.page + 1;
    final r = await fetch(next);
    if (!ref.mounted || generation != _generation) return;
    final now = state.value ?? s;
    r.when(
      success: (p) => state = AsyncData(
        withCursor(
          append(now, p.items),
          PageCursor(page: next, hasMore: p.hasMore),
        ),
      ),
      error: (e) {
        state = AsyncData(
          withCursor(
            now,
            cursor(now).copyWith(isLoadingMore: false, loadMoreFailed: true),
          ),
        );
        ref.read(toastServiceProvider).showError(e.message);
      },
    );
  }

  void _onShopEvent(ShopOrderEvent e) {
    final o = e.order;
    notify(
      AppNotification(
        id: '',
        kind: e.kind,
        at: DateTime.now(),
        orderId: o.id,
        ref: o.ref,
        amount: e.kind == 'shop_cancelled' && o.payment.status == 'refunded'
            ? o.payment.amount
            : null,
        order: o,
      ),
    );
  }

  /// `notify`: a new event at the top.
  void notify(AppNotification draft) {
    final added = _repo.add(draft);
    final s = state.value;
    if (s == null || added == null) return;
    state = AsyncData(s.copyWith(items: [added, ...s.items]));
  }

  void read(String id) {
    final s = state.value;
    // Not loaded yet (a tapped push): the server's copy still.
    if (s == null) {
      unawaited(_repo.read(id));
      return;
    }
    final wasUnread = s.items.any((n) => n.id == id && !n.read);
    final total = s.unreadTotal;
    state = AsyncData(
      s.copyWith(
        items: [
          for (final n in s.items)
            if (n.id == id) n.markRead() else n,
        ],
        unreadTotal: () =>
            total == null ? null : (wasUnread && total > 0 ? total - 1 : total),
      ),
    );
    unawaited(_repo.read(id));
  }

  void readAll() {
    final s = state.value;
    if (s == null) return;
    state = AsyncData(
      s.copyWith(
        items: [for (final n in s.items) n.markRead()],
        unreadTotal: () => s.unreadTotal == null ? null : 0,
      ),
    );
    unawaited(_repo.readAll());
  }

  void markFeedSeen() {
    final s = state.value;
    if (s == null) return;
    final at = DateTime.now();
    state = AsyncData(s.copyWith(feedSeenAt: at));
    unawaited(_repo.markFeedSeen(at));
  }
}

final inboxStoreProvider = AsyncNotifierProvider<InboxStore, InboxState>(
  InboxStore.new,
);

/// `inbox.unread + feed.unseen`: the bell's badge on Home.
final bellCountProvider = Provider<int>((ref) {
  final s = ref.watch(inboxStoreProvider).value;
  return s == null ? 0 : s.unread + s.fresh;
});
