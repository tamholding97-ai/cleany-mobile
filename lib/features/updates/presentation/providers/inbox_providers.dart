import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../app/providers/auth_session_provider.dart';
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

  @override
  FutureOr<InboxState> build() async {
    // Listened to here, not in a page, so an order placed before the bell
    // is opened still lands in the inbox.
    ref.listen(shopOrderEventsProvider, (_, next) {
      if (next.value case final event?) _onShopEvent(event);
    });
    final signedIn = await ref.watch(authSessionProvider.future);
    final r = await ref.read(inboxRepositoryProvider).load(signedIn: signedIn);
    return r.when(success: (s) => s, error: (e) => throw e);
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
    if (s == null) return;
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
