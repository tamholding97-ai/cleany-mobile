import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/network/paged.dart';
import 'package:cleany/core/riverpod/paginated_state.dart';
import 'package:cleany/core/riverpod/pagination_mixin.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:cleany/core/widgets/app_paginated_list_view.dart';
import 'package:cleany/l10n/app_localizations.dart';

import '../../test_utils/sample_config.dart';

class _MockToast extends Mock implements ToastService {}

/// Page 1 has a next page; every later page fails (no internet).
class _Numbers extends AsyncNotifier<PaginatedState<int>>
    with PaginationMixin<int> {
  static final requested = <int>[];

  /// Back online: later pages load.
  static bool online = false;

  @override
  Future<ApiResult<Paged<int>>> fetchPage(int page) async {
    requested.add(page);
    if (page == 1) {
      return const ApiResult.success(
        Paged(items: [1, 2, 3], total: 6, page: 1, hasMore: true),
      );
    }
    if (online) {
      return const ApiResult.success(
        Paged(items: [4, 5, 6], total: 6, page: 2, hasMore: false),
      );
    }
    return const ApiResult.error(NoInternetException());
  }
}

final _numbers = AsyncNotifierProvider<_Numbers, PaginatedState<int>>(
  _Numbers.new,
);

void main() {
  setUp(() {
    _Numbers.requested.clear();
    _Numbers.online = false;
  });

  Future<_MockToast> pump(WidgetTester tester) async {
    final toast = _MockToast();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sampleConfigOverride,
          toastServiceProvider.overrideWithValue(toast),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => AppPaginatedListView<int>(
              state: ref.watch(_numbers),
              onLoadMore: () => ref.read(_numbers.notifier).loadMore(),
              itemBuilder: (_, n, _) => SizedBox(height: 40, child: Text('$n')),
            ),
          ),
        ),
      ),
    );
    // Every frame a rebuild could ask again.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    return toast;
  }

  testWidgets('a failed next page is asked for once, not over and over', (
    tester,
  ) async {
    final toast = await pump(tester);

    expect(_Numbers.requested.where((p) => p == 2).length, 1);
    verify(() => toast.showError(any())).called(1);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Retry asks again, and the rest of the list arrives', (
    tester,
  ) async {
    await pump(tester);
    _Numbers.online = true;

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(_Numbers.requested.where((p) => p == 2).length, 2);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
