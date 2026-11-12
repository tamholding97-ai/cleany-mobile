import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/core/riverpod/paginated_state.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:cleany/features/updates/data/datasources/inbox_remote_data_source.dart';
import 'package:cleany/features/updates/domain/entities/inbox_entities.dart';
import 'package:cleany/features/updates/domain/repositories/inbox_repository.dart';
import 'package:cleany/features/updates/presentation/providers/inbox_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _Member extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _MockRepo extends Mock implements InboxRepository {}

class _MockToast extends Mock implements ToastService {}

AppNotification _n(int i) => AppNotification(
  id: 'n$i',
  kind: 'admin_message',
  at: DateTime.utc(2026, 11, 1).subtract(Duration(hours: i)),
);

void main() {
  late _MockRepo repo;
  late _MockToast toast;
  late ProviderContainer c;

  setUp(() {
    repo = _MockRepo();
    toast = _MockToast();
    when(() => repo.load(signedIn: true)).thenAnswer(
      (_) async => ApiResult.success(
        InboxState(
          items: [_n(0), _n(1)],
          feed: const [],
          feedSeenAt: DateTime.utc(2026),
          hasFeed: false,
          unreadTotal: 2,
          itemsPage: const PageCursor(hasMore: true),
        ),
      ),
    );
    c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        authSessionProvider.overrideWith(_Member.new),
        inboxRepositoryProvider.overrideWithValue(repo),
        toastServiceProvider.overrideWithValue(toast),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
  });

  ApiResult<Paged<AppNotification>> page(
    int page,
    List<int> ids, {
    bool more = false,
  }) => ApiResult.success(
    Paged(
      items: [for (final i in ids) _n(i)],
      total: 0,
      page: page,
      hasMore: more,
    ),
  );

  test('the next page of notifications appends, without doubles', () async {
    // A notification arrived since: page 2 starts with one already shown.
    when(() => repo.notifications(2))
        .thenAnswer((_) async => page(2, [1, 2, 3], more: true));
    when(() => repo.notifications(3)).thenAnswer((_) async => page(3, [4]));
    await c.read(inboxStoreProvider.future);
    final store = c.read(inboxStoreProvider.notifier);

    await store.loadMoreNotifs();
    var s = c.read(inboxStoreProvider).value!;
    expect([for (final n in s.items) n.id], ['n0', 'n1', 'n2', 'n3']);
    expect(s.itemsPage.page, 2);
    expect(s.itemsPage.hasMore, isTrue);
    // The badge stays the server's count.
    expect(s.unread, 2);

    await store.loadMoreNotifs();
    s = c.read(inboxStoreProvider).value!;
    expect(s.items, hasLength(5));
    expect(s.itemsPage.hasMore, isFalse);

    // The last page is in: nothing more is asked for.
    await store.loadMoreNotifs();
    verify(() => repo.notifications(2)).called(1);
    verify(() => repo.notifications(3)).called(1);
    verifyNever(() => repo.notifications(4));
  });

  test('a failed page keeps the inbox and waits for Retry', () async {
    when(() => repo.notifications(2))
        .thenAnswer((_) async => const ApiResult.error(NoInternetException()));
    await c.read(inboxStoreProvider.future);
    final store = c.read(inboxStoreProvider.notifier);
    await store.loadMoreNotifs();
    var s = c.read(inboxStoreProvider).value!;
    expect(s.items, hasLength(2));
    expect(s.itemsPage.loadMoreFailed, isTrue);
    expect(s.itemsPage.isLoadingMore, isFalse);
    verify(() => toast.showError(any())).called(1);

    when(() => repo.notifications(2)).thenAnswer((_) async => page(2, [2]));
    await store.loadMoreNotifs();
    s = c.read(inboxStoreProvider).value!;
    expect(s.items, hasLength(3));
    expect(s.itemsPage.loadMoreFailed, isFalse);
  });

  test('a read survives loading the next page', () async {
    when(() => repo.read(any())).thenAnswer((_) async {});
    when(() => repo.notifications(2)).thenAnswer((_) async => page(2, [2]));
    await c.read(inboxStoreProvider.future);
    final store = c.read(inboxStoreProvider.notifier);
    final more = store.loadMoreNotifs();
    store.read('n0');
    await more;
    final s = c.read(inboxStoreProvider).value!;
    expect(s.items.first.read, isTrue);
    expect(s.items, hasLength(3));
  });

  test('a page reply says whether there is more', () {
    expect(pageHasMore({'page': 1, 'pages': 3}), isTrue);
    expect(pageHasMore({'page': 3, 'pages': 3}), isFalse);
    // `/notifications` has no `pages`: from the total.
    expect(pageHasMore({'page': 1, 'pageSize': 20, 'total': 21}), isTrue);
    expect(pageHasMore({'page': 2, 'pageSize': 20, 'total': 40}), isFalse);
    expect(pageHasMore({'items': []}), isFalse);
  });
}
