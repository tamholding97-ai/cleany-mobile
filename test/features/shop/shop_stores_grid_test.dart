import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/core/widgets/fields.dart';
import 'package:cleany/core/widgets/pills.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/pages/shop_stores_grid_page.dart';
import 'package:cleany/features/shop/presentation/pages/shop_tab_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

Storefront _store(int i, {bool offer = false}) => Storefront(
  id: 's$i',
  name: Bilingual('Store $i', 'متجر $i'),
  open: true,
  etaMin: 20,
  etaMax: 30,
  deliveryFee: 5,
  offer: offer
      ? const ProductOffer(
          type: 'pct',
          value: 10,
          label: Bilingual('10% OFF', 'خصم 10%'),
        )
      : null,
);

/// A server with C176: pages of [size], `q`, `filter`; it records calls.
class _Paged extends SampleShopRepository {
  _Paged({this.filters = const []}) : super(delay: (_, _) async {});

  final List<StoreFilter> filters;
  final calls = <({List<String> filters, String? q, int page})>[];
  final all = [for (var i = 1; i <= 25; i++) _store(i, offer: i.isEven)];

  @override
  Future<ApiResult<ShopMart?>> mart({ShopAddress? address}) async =>
      ApiResult.success(
        ShopMart(stores: all.take(4).toList(), filters: filters),
      );

  @override
  Future<ApiResult<StoresPage>> storesPage({
    ShopAddress? address,
    List<String> filters = const [],
    String? q,
    bool bigBrand = false,
    int page = 1,
    int pageSize = 20,
  }) async {
    calls.add((filters: filters, q: q, page: page));
    final hit = [
      for (final s in all)
        if (filters.every((f) => storeMatches(s, f)) && storeHas(s, q ?? '')) s,
    ];
    final from = (page - 1) * pageSize;
    return ApiResult.success(
      StoresPage(
        items: hit.skip(from).take(pageSize).toList(),
        page: page,
        hasMore: from + pageSize < hit.length,
        total: hit.length,
      ),
    );
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget page,
  SampleShopRepository r, {
  double height = 2600,
}) async {
  tester.view.physicalSize = Size(420, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (_, s) => AppPage(key: s.pageKey, child: page),
      ),
      GoRoute(
        path: AppRoutes.shopStoresAllPath,
        pageBuilder: (_, s) => AppPage(
          key: s.pageKey,
          child: ShopStoresGridPage(
            bigBrand: s.uri.queryParameters['brands'] == '1',
          ),
        ),
      ),
      GoRoute(path: AppRoutes.shopStore, builder: (_, s) => const SizedBox()),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        shopEnabledProvider.overrideWithValue(true),
        shopRepositoryProvider.overrideWith((ref) => r),
        shopCustomerIdProvider.overrideWith((ref) async => null),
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
}

void main() {
  group('See all', () {
    testWidgets('a grid, a page at a time, then the next as it scrolls', (
      tester,
    ) async {
      final repo = _Paged();
      await _pump(tester, const ShopStoresGridPage(), repo, height: 800);
      expect(find.byType(StoreTile, skipOffstage: false), findsNWidgets(20));
      expect(repo.calls.single.page, 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await _settle(tester);
      expect(repo.calls.map((c) => c.page), [1, 2]);
      expect(find.byType(StoreTile, skipOffstage: false), findsNWidgets(25));
    });

    testWidgets('search asks the server', (tester) async {
      final repo = _Paged();
      await _pump(tester, const ShopStoresGridPage(), repo);
      await tester.enterText(find.byType(AppTextInput), 'Store 2');
      await tester.pump(const Duration(milliseconds: 400));
      await _settle(tester);
      expect(repo.calls.last.q, 'Store 2');
      // Store 2, 20–25.
      expect(find.byType(StoreTile), findsNWidgets(7));
      await tester.enterText(find.byType(AppTextInput), 'zzz');
      await tester.pump(const Duration(milliseconds: 400));
      await _settle(tester);
      expect(find.text('No results for “zzz”'), findsOneWidget);
    });

    test('a server without paging: one page, searched and filtered here', () {
      final list = [
        {
          'id': 'a',
          'name': 'Lulu',
          'open': true,
          'offerPct': 20,
          'bigBrand': true,
        },
        {'id': 'b', 'name': 'Carrefour', 'open': true, 'freeDelivery': true},
        {
          'id': 'c',
          'name': 'Al Meera',
          'open': true,
          'eta': {'min': 15, 'max': 25},
        },
      ];
      final searched = storesPageFromJson(list, q: 'car');
      expect(searched.served, isFalse);
      expect(searched.hasMore, isFalse);
      expect(searched.items.map((s) => s.id), ['b']);
      expect(
        storesPageFromJson(list, filters: ['offers']).items.single.id,
        'a',
      );
      expect(
        storesPageFromJson(list, filters: ['free_delivery']).items.single.id,
        'b',
      );
      expect(storesPageFromJson(list, filters: ['fast']).items.single.id, 'c');
      expect(storesPageFromJson(list, bigBrand: true).items.single.id, 'a');
      expect(storesPageFromJson(list, page: 2).items, isEmpty);
    });

    test('a paged server answer is taken as it is', () {
      final p = storesPageFromJson(
        {
          'items': [
            {'id': 'a', 'name': 'Lulu', 'open': true},
          ],
          'total': 41,
          'page': 1,
          'pageSize': 20,
          'pages': 3,
          'openCount': 30,
          'filters': [
            {'key': 'offers', 'label': 'Offers', 'icon': 'tag'},
          ],
        },
        filters: ['fast'],
      );
      expect(p.served, isTrue);
      expect(p.hasMore, isTrue);
      expect(p.total, 41);
      expect(p.openCount, 30);
      expect(p.filters.single.label, 'Offers');
      // Not filtered again here: the server did.
      expect(p.items.single.id, 'a');
    });
  });

  group('filters', () {
    testWidgets('the server\'s chips, and a tap asks the server', (
      tester,
    ) async {
      final repo = _Paged(
        filters: const [
          StoreFilter(key: 'offers', label: 'On offer now', icon: 'tag'),
          StoreFilter(key: 'fast', label: 'Quick', icon: 'lightning'),
        ],
      );
      await _pump(tester, const ShopTabPage(), repo);
      expect(find.widgetWithText(AppChip, 'On offer now'), findsOneWidget);
      expect(find.widgetWithText(AppChip, 'Quick'), findsOneWidget);
      // The app's own words aren't used while the server sends its own.
      expect(find.widgetWithText(AppChip, 'Free delivery'), findsNothing);
      await tester.tap(find.widgetWithText(AppChip, 'On offer now'));
      await _settle(tester);
      expect(repo.calls.last.filters, ['offers']);
      // The server's 12 stores with an offer (only 4 were on the Mart).
      expect(find.text('Store 24'), findsOneWidget);
      expect(find.text('Store 1'), findsNothing);
    });

    testWidgets('none from the server: the app\'s three', (tester) async {
      await _pump(tester, const ShopTabPage(), _Paged());
      expect(find.widgetWithText(AppChip, 'Offers'), findsOneWidget);
      expect(find.widgetWithText(AppChip, 'Free delivery'), findsOneWidget);
      expect(find.widgetWithText(AppChip, 'Under 30 mins'), findsOneWidget);
    });

    test('the Mart\'s filters', () {
      final m = shopMartFromJson({
        'stores': [],
        'filters': [
          {'key': 'free_delivery', 'label': 'توصيل مجاني', 'icon': 'truck'},
        ],
      });
      expect(m.filters.single.key, 'free_delivery');
      expect(m.filters.single.label, 'توصيل مجاني');
    });
  });
}
