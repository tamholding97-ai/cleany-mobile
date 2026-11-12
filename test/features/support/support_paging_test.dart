import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:cleany/features/support/domain/entities/support_entities.dart';
import 'package:cleany/features/support/domain/repositories/support_repository.dart';
import 'package:cleany/features/support/presentation/providers/support_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _Member extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _MockRepo extends Mock implements SupportRepository {}

class _MockToast extends Mock implements ToastService {}

Ticket _t(int i) => Ticket(
  id: 't$i',
  ref: 'SR-$i',
  type: 'other',
  description: 'Request number $i',
  status: 'open',
  createdAt: DateTime.utc(2026, 11, 1).subtract(Duration(hours: i)),
  history: const [],
);

ApiResult<Paged<Ticket>> _page(int page, {required bool more, int size = 3}) =>
    ApiResult.success(
      Paged(
        items: [for (var i = 0; i < size; i++) _t((page - 1) * size + i)],
        total: 9,
        page: page,
        hasMore: more,
      ),
    );

void main() {
  late _MockRepo repo;
  late _MockToast toast;
  late ProviderContainer c;

  setUp(() {
    repo = _MockRepo();
    toast = _MockToast();
    when(() => repo.reviewed).thenAnswer((_) => const Stream.empty());
    c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        authSessionProvider.overrideWith(_Member.new),
        supportRepositoryProvider.overrideWithValue(repo),
        toastServiceProvider.overrideWithValue(toast),
      ],
      retry: (_, _) => null,
    );
    addTearDown(c.dispose);
  });

  void answer(int page, ApiResult<Paged<Ticket>> r) => when(
    () => repo.page(
      page: page,
      pageSize: any(named: 'pageSize'),
    ),
  ).thenAnswer((_) async => r);

  test('loads the next page, then stops at the last one', () async {
    answer(1, _page(1, more: true));
    answer(2, _page(2, more: false));
    final first = await c.read(supportStoreProvider.future);
    expect(first.items, hasLength(3));
    expect(first.hasMore, isTrue);

    await c.read(supportStoreProvider.notifier).loadMore();
    final s = c.read(supportStoreProvider).value!;
    expect(
      [for (final t in s.items) t.id],
      [for (var i = 0; i < 6; i++) 't$i'],
    );
    expect(s.page, 2);
    expect(s.hasMore, isFalse);

    await c.read(supportStoreProvider.notifier).loadMore();
    verify(() => repo.page(page: 1, pageSize: 50)).called(1);
    verify(() => repo.page(page: 2, pageSize: 50)).called(1);
    verifyNever(() => repo.page(page: 3, pageSize: any(named: 'pageSize')));
  });

  test('a failed page keeps the items and waits for Retry', () async {
    answer(1, _page(1, more: true));
    answer(2, const ApiResult.error(NoInternetException()));
    await c.read(supportStoreProvider.future);
    await c.read(supportStoreProvider.notifier).loadMore();
    final s = c.read(supportStoreProvider).value!;
    expect(s.items, hasLength(3));
    expect(s.loadMoreFailed, isTrue);
    expect(s.isLoadingMore, isFalse);
    verify(() => toast.showError(any())).called(1);

    // Retry: the page arrives.
    answer(2, _page(2, more: false));
    await c.read(supportStoreProvider.notifier).loadMore();
    final after = c.read(supportStoreProvider).value!;
    expect(after.items, hasLength(6));
    expect(after.loadMoreFailed, isFalse);
  });

  test('two calls while a page loads ask for it once', () async {
    answer(1, _page(1, more: true));
    final gate = Completer<ApiResult<Paged<Ticket>>>();
    when(() => repo.page(page: 2, pageSize: any(named: 'pageSize')))
        .thenAnswer((_) => gate.future);
    await c.read(supportStoreProvider.future);
    final n = c.read(supportStoreProvider.notifier);
    final a = n.loadMore();
    final b = n.loadMore();
    expect(c.read(supportStoreProvider).value!.isLoadingMore, isTrue);
    gate.complete(_page(2, more: false));
    await (a, b).wait;
    verify(() => repo.page(page: 2, pageSize: any(named: 'pageSize')))
        .called(1);
    expect(c.read(supportStoreProvider).value!.items, hasLength(6));
  });

  test(
    'refresh starts again at page 1; a page asked before it is dropped',
    () async {
      answer(1, _page(1, more: true));
      final gate = Completer<ApiResult<Paged<Ticket>>>();
      when(() => repo.page(page: 2, pageSize: any(named: 'pageSize')))
          .thenAnswer((_) => gate.future);
      await c.read(supportStoreProvider.future);
      final n = c.read(supportStoreProvider.notifier);
      final more = n.loadMore();
      await n.refreshList();
      // The old page 2 lands after the refresh: not appended.
      gate.complete(_page(2, more: false));
      await more;
      final s = c.read(supportStoreProvider).value!;
      expect(s.page, 1);
      expect(s.items, hasLength(3));
      expect(s.hasMore, isTrue);
    },
  );

  test('a new request goes on top of the loaded pages', () async {
    answer(1, _page(1, more: true));
    await c.read(supportStoreProvider.future);
    when(
      () => repo.create(
        bookingId: any(named: 'bookingId'),
        type: any(named: 'type'),
        description: any(named: 'description'),
        photos: any(named: 'photos'),
        contactPhone: any(named: 'contactPhone'),
      ),
    ).thenAnswer((_) async => ApiResult.success(_t(99)));
    await c
        .read(supportStoreProvider.notifier)
        .create(
          type: 'other',
          description: 'Something new here',
          photos: const [],
          contactPhone: '55123456',
        );
    final s = c.read(supportStoreProvider).value!;
    expect(s.items.first.id, 't99');
    expect(s.items, hasLength(4));
    expect(s.hasMore, isTrue);
  });
}
