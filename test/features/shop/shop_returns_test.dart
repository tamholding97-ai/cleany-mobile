import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/theme/app_icons.dart';
import 'package:cleany/core/widgets/controls.dart';
import 'package:cleany/core/widgets/icons.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_parts.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/presentation/pages/shop_returns_pages.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('return form: needs items and a reason, then the return page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = SampleShopRepository(delay: (_, _) async {});
    final router = GoRouter(
      initialLocation: AppRoutes.shopReturnNewOf('so_seed1'),
      routes: [
        GoRoute(
          path: AppRoutes.shopReturnNew,
          pageBuilder: (_, s) => AppPage(
            key: s.pageKey,
            child: ShopReturnFormPage(orderId: s.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: AppRoutes.shopReturn,
          pageBuilder: (_, s) => AppPage(
            key: s.pageKey,
            child: ShopReturnPage(id: s.pathParameters['id']!),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sampleConfigOverride,
          hiveServiceProvider.overrideWithValue(MemoryHiveService()),
          shopEnabledProvider.overrideWithValue(true),
          shopRepositoryProvider.overrideWith((ref) => repo),
          shopCustomerIdProvider.overrideWith((ref) async => 'u_1'),
          shopNextVisitProvider.overrideWith((ref) async => null),
          shopAddressesProvider.overrideWith((ref) async => const []),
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
    await _settle(tester);
    expect(find.text('Which items?'), findsOneWidget);
    expect(find.text('Damaged'), findsOneWidget);
    // Nothing chosen.
    await tester.tap(find.text('Send return request'));
    await _settle(tester);
    expect(find.text('Choose at least one item.'), findsOneWidget);
    // One item, no reason.
    await tester.tap(
      find.descendant(
        of: find.byType(QtyStep).first,
        matching: find.byWidgetPredicate(
          (w) => w is Ic && w.name == AppIcon.plus,
        ),
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Send return request'));
    await _settle(tester);
    expect(find.text('Choose a reason.'), findsOneWidget);
    // Live check 24 Nov: an error goes once it's fixed (here it names
    // the next thing missing).
    await tester.tap(find.widgetWithText(RadioCard, 'Missing item'));
    await _settle(tester);
    expect(find.text('Choose a reason.'), findsNothing);
    // A damaged item needs a photo.
    await tester.tap(find.widgetWithText(RadioCard, 'Damaged'));
    await tester.tap(find.text('Send return request'));
    await _settle(tester);
    expect(find.text('Add at least one photo.'), findsOneWidget);
    // A missing item needs none: the error goes at once; sent, then its
    // page.
    await tester.tap(find.widgetWithText(RadioCard, 'Missing item'));
    await _settle(tester);
    expect(find.text('Add at least one photo.'), findsNothing);
    await tester.tap(find.text('Send return request'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Return RT-'), findsWidgets);
    expect(find.text('Cancel return'), findsOneWidget);
    expect(find.text('Requested'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });
}
