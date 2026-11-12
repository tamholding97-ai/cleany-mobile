import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/core/riverpod/paginated_state.dart';
import 'package:cleany/core/riverpod/pagination_mixin.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

abstract class _PageFetcher {
  Future<ApiResult<Paged<int>>> fetchPage(int page);
}

/// Page [page] of [items]; the server says whether there's [more].
ApiResult<Paged<int>> _page(
  List<int> items, {
  int page = 1,
  bool more = false,
  int total = 0,
}) => ApiResult.success(
  Paged(items: items, total: total, page: page, hasMore: more),
);

class _MockPageFetcher extends Mock implements _PageFetcher {}

class _MockToastService extends Mock implements ToastService {}

final _pageFetcherProvider = Provider<_PageFetcher>(
  (ref) => throw UnimplementedError('override in tests'),
);

class _TestNotifier extends AsyncNotifier<PaginatedState<int>>
    with PaginationMixin<int> {
  @override
  Future<ApiResult<Paged<int>>> fetchPage(int page) =>
      ref.read(_pageFetcherProvider).fetchPage(page);
}

final _testProvider = AsyncNotifierProvider<_TestNotifier, PaginatedState<int>>(
  _TestNotifier.new,
);

void main() {
  late _MockPageFetcher pageFetcher;
  late _MockToastService toastService;
  late ProviderContainer container;

  setUp(() {
    pageFetcher = _MockPageFetcher();
    toastService = _MockToastService();
    container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        _pageFetcherProvider.overrideWithValue(pageFetcher),
        toastServiceProvider.overrideWithValue(toastService),
      ],
      retry: (retryCount, error) => null,
    );
    addTearDown(container.dispose);
  });

  test('build() loads page 1 with the server\'s hasMore and total', () async {
    when(() => pageFetcher.fetchPage(1))
        .thenAnswer((_) async => _page([1, 2, 3], more: true, total: 5));

    final state = await container.read(_testProvider.future);

    expect(state.items, [1, 2, 3]);
    expect(state.page, 1);
    expect(state.hasMore, isTrue);
    expect(state.total, 5);
    expect(state.isLoadingMore, isFalse);
  });

  test('hasMore comes from the server, not the page length', () async {
    when(() => pageFetcher.fetchPage(1))
        .thenAnswer((_) async => _page([1, 2, 3]));

    final state = await container.read(_testProvider.future);

    expect(state.hasMore, isFalse);
  });

  test('loadMore() appends the next page and advances page', () async {
    when(() => pageFetcher.fetchPage(1))
        .thenAnswer((_) async => _page([1, 2, 3], more: true));
    when(() => pageFetcher.fetchPage(2))
        .thenAnswer((_) async => _page([4, 5], page: 2));

    await container.read(_testProvider.future);
    await container.read(_testProvider.notifier).loadMore();

    final state = container.read(_testProvider).value!;
    expect(state.items, [1, 2, 3, 4, 5]);
    expect(state.page, 2);
    expect(state.hasMore, isFalse); // the server said page 2 is the last
    expect(state.isLoadingMore, isFalse);
  });

  test('loadMore() is a no-op once hasMore is false', () async {
    when(() => pageFetcher.fetchPage(1)).thenAnswer(
      (_) async => _page([1, 2]), // the server says there are no more
    );

    await container.read(_testProvider.future);
    await container.read(_testProvider.notifier).loadMore();

    verifyNever(() => pageFetcher.fetchPage(2));
  });

  test(
    'a failed loadMore() keeps existing items and toasts the error',
    () async {
      when(() => pageFetcher.fetchPage(1))
          .thenAnswer((_) async => _page([1, 2, 3], more: true));
      when(
        () => pageFetcher.fetchPage(2),
      ).thenAnswer((_) async => const ApiResult.error(ServerException('down')));

      await container.read(_testProvider.future);
      await container.read(_testProvider.notifier).loadMore();

      final state = container.read(_testProvider).value!;
      expect(state.items, [1, 2, 3]); // unchanged
      expect(state.page, 1); // did not advance
      expect(state.isLoadingMore, isFalse);
      verify(() => toastService.showError('down')).called(1);
    },
  );

  test('refreshList() reloads from page 1', () async {
    when(() => pageFetcher.fetchPage(1))
        .thenAnswer((_) async => _page([1, 2, 3], more: true));
    when(() => pageFetcher.fetchPage(2))
        .thenAnswer((_) async => _page([4, 5], page: 2));

    await container.read(_testProvider.future);
    await container.read(_testProvider.notifier).loadMore();
    await container.read(_testProvider.notifier).refreshList();

    final state = container.read(_testProvider).value!;
    expect(state.items, [1, 2, 3]); // back to just page 1
    expect(state.page, 1);
    verify(() => pageFetcher.fetchPage(1)).called(2); // initial + refresh
  });
}
