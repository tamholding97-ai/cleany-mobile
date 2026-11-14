import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/buttons.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/presentation/pages/checkout_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:cleany/app/providers/payment_methods_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/sample_config.dart';

class _SignedIn extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _Noor extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => const UserEntity(
    id: '1',
    name: 'Noor',
    email: 'noor@example.com',
    phone: '+974 5512 3456',
    isEmailVerified: true,
  );
}

Future<void> _checkout(
  WidgetTester tester,
  SampleShopRepository repo, {
  bool cashOnly = false,
}) async {
  final router = GoRouter(
    initialLocation: AppRoutes.checkout,
    routes: [
      GoRoute(
        path: AppRoutes.shopTab,
        builder: (_, _) => const Text('shop tab'),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        pageBuilder: (_, s) =>
            AppPage(key: s.pageKey, child: const CheckoutPage()),
      ),
      GoRoute(
        path: AppRoutes.orderPlaced,
        pageBuilder: (_, s) => AppPage(
          key: s.pageKey,
          child: Text('placed ${s.pathParameters['id']}'),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sampleConfigOverride,
        if (cashOnly) cashOnlyProvider.overrideWithValue(true),
        shopRepositoryProvider.overrideWith((ref) => repo),
        authSessionProvider.overrideWith(_SignedIn.new),
        currentUserProvider.overrideWith(_Noor.new),
        shopCustomerIdProvider.overrideWith((ref) async => 'u_1'),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(isArabic: false),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _place(WidgetTester tester) async {
  await tester.tap(find.byType(AppButton).last);
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  SampleShopRepository newRepo() => SampleShopRepository(
    clock: () => DateTime.utc(2026, 11, 9, 4, 30),
    delay: (a, b) async {},
  );

  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(2400, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  testWidgets('placing an order reaches the placed page', (tester) async {
    bigScreen(tester);
    final repo = newRepo();
    await repo.sessionChanged('u_1');
    await repo.add('degreaser', 1);
    await _checkout(tester, repo);

    await tester.tap(find.text('Cash on delivery'));
    await tester.pump(const Duration(milliseconds: 300));
    await _place(tester);

    expect(find.textContaining('placed so_'), findsOneWidget);
    expect((await repo.orders()).dataOrNull!.first.ref, 'CS-2026-0141');
    expect((await repo.cart()).dataOrNull!.count, 0);
  });

  testWidgets('cash only: no card or online choice; a second order works', (
    tester,
  ) async {
    bigScreen(tester);
    final repo = newRepo();
    await repo.sessionChanged('u_1');
    final before = (await repo.orders()).dataOrNull!.length;
    await repo.add('degreaser', 1);
    await _checkout(tester, repo, cashOnly: true);

    expect(find.text('Card on delivery'), findsNothing);
    expect(find.text('Online payment'), findsNothing);
    expect(find.text('Cash on delivery'), findsOneWidget);
    await _place(tester);
    expect(find.textContaining('placed so_'), findsOneWidget);
    expect((await repo.cart()).dataOrNull!.count, 0);

    // Shop again: the emptied cart takes new items and checks out again.
    await repo.add('degreaser', 2);
    await _checkout(tester, repo, cashOnly: true);
    await _place(tester);
    expect(find.textContaining('placed so_'), findsOneWidget);
    expect((await repo.cart()).dataOrNull!.count, 0);
    final orders = (await repo.orders()).dataOrNull!;
    expect(orders.length, before + 2);
    expect(orders.first.payment.method, 'cash');
  });
}
