import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/riverpod/paginated_state.dart';
import 'package:cleany/core/widgets/app_paginated_list_view.dart';
import 'package:cleany/l10n/app_localizations.dart';

void main() {
  var loadMoreCalls = 0;
  var retries = 0;

  setUp(() {
    loadMoreCalls = 0;
    retries = 0;
  });

  Future<void> pump(
    WidgetTester tester,
    AsyncValue<PaginatedState<int>> state,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AppPaginatedListView<int>(
            state: state,
            onLoadMore: () => loadMoreCalls++,
            onRetry: () => retries++,
            header: const [SliverToBoxAdapter(child: Text('Header'))],
            loadingBuilder: (_) => const Text('Skeleton'),
            emptyBuilder: (_) => const Text('Nothing here'),
            loadingMoreBuilder: (_) => const Text('More…'),
            itemBuilder: (context, n, _) =>
                SizedBox(height: 50, child: Text('Item $n')),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  PaginatedState<int> page(
    List<int> items, {
    bool more = false,
    bool loadingMore = false,
  }) => PaginatedState(
    items: items,
    page: 1,
    hasMore: more,
    isLoadingMore: loadingMore,
  );

  testWidgets('first load shows the skeleton under the header', (tester) async {
    await pump(tester, const AsyncLoading());
    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Skeleton'), findsOneWidget);
  });

  testWidgets('an error shows the message and retries', (tester) async {
    await pump(
      tester,
      AsyncError(const ServerException('Server is down'), StackTrace.empty),
    );
    expect(find.text('Server is down'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('no items shows the empty state', (tester) async {
    await pump(tester, AsyncData(page(const [])));
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('builds only what is on screen, and asks for more at the '
      'last item while the server has more', (tester) async {
    final items = List.generate(100, (i) => i);
    await pump(tester, AsyncData(page(items, more: true)));

    expect(find.text('Item 0'), findsOneWidget);
    expect(find.text('Item 99'), findsNothing); // lazy
    expect(loadMoreCalls, 0);

    await tester.scrollUntilVisible(find.text('Item 99'), 500);
    await tester.pump();
    expect(loadMoreCalls, greaterThan(0));
  });

  testWidgets('no more pages: never asks for more', (tester) async {
    await pump(tester, AsyncData(page([1, 2, 3])));
    await tester.pump();
    expect(loadMoreCalls, 0);
  });

  testWidgets('shows the loading-more row after the items', (tester) async {
    await pump(tester, AsyncData(page([1, 2], more: true, loadingMore: true)));
    expect(find.text('Item 2'), findsOneWidget);
    expect(find.text('More…'), findsOneWidget);
    expect(loadMoreCalls, 0); // already loading
  });
}
