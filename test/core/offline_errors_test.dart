import 'package:cleany/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/riverpod/reload_mixin.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/app_error.dart';
import 'package:cleany/l10n/app_localizations.dart';

import '../test_utils/sample_config.dart';

class _Toasts extends Mock implements ToastService {}

var _online = true;

class _Counter extends AsyncNotifier<int> with ReloadMixin<int> {
  @override
  Future<ApiResult<int>> load() async => _online
      ? const ApiResult.success(7)
      : const ApiResult.error(NoInternetException());
}

final _counter = AsyncNotifierProvider<_Counter, int>(_Counter.new);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(isArabic: false),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('offline: "No internet connection" with its icon, '
      'never the raw exception', (tester) async {
    await pump(
      tester,
      AppError(error: const NoInternetException(), onRetry: () {}),
    );
    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.byIcon(AppIcon.alert.data!), findsOneWidget);
    expect(find.textContaining('NoInternetException'), findsNothing);
  });

  testWidgets("a server error shows its message; anything else, a general "
      'one', (tester) async {
    await pump(
      tester,
      const AppError(error: BadRequestException('Offer ended')),
    );
    expect(find.text('Offer ended'), findsOneWidget);
    await pump(tester, AppError(error: StateError('x')));
    expect(find.text('Something went wrong'), findsOneWidget);
  });

  test('a quiet reload offline keeps the data, returns the failure and '
      "doesn't toast", () async {
    final toasts = _Toasts();
    final container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        toastServiceProvider.overrideWithValue(toasts),
      ],
    );
    addTearDown(container.dispose);
    _online = true;
    expect(await container.read(_counter.future), 7);

    _online = false;
    final failure = await container.read(_counter.notifier).reload(quiet: true);
    expect(failure, isA<NoInternetException>());
    expect(container.read(_counter).value, 7);
    verifyNever(() => toasts.showError(any()));
  });
}
