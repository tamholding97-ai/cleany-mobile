import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_error_mapper.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/pills.dart';
import 'package:cleany/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/pages/shop_home_page.dart';
import 'package:cleany/features/shop/presentation/pages/shop_stores_page.dart';
import 'package:cleany/features/shop/presentation/pages/shop_tab_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/features/shop/presentation/viewmodels/shop_store.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_parts.dart';
import 'package:cleany/features/shop/presentation/widgets/store_parts.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

class _Remote extends Mock implements ShopRemoteDataSource {}

SampleShopRepository _sample() =>
    SampleShopRepository(delay: (_, _) async {}, clock: () => _noon);

/// Noon in Qatar: the sample shops are open (they close at 23:00), whenever
/// the tests run.
final _noon = DateTime.utc(2026, 11, 20, 9);

/// The sample with one shop: as the API is today.
class _OneShop extends SampleShopRepository {
  _OneShop() : super(delay: (_, _) async {});

  @override
  Future<ApiResult<List<Storefront>>> stores({ShopAddress? address}) async =>
      const ApiResult.success([]);

  /// No Mart on the server either.
  @override
  Future<ApiResult<ShopMart?>> mart({ShopAddress? address}) async =>
      const ApiResult.success(null);
}

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  SampleShopRepository repo, {
  String initial = AppRoutes.shopTab,
}) async {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: AppRoutes.shopTab, builder: (_, _) => child),
      GoRoute(
        path: AppRoutes.shopStore,
        pageBuilder: (_, s) => AppPage(
          key: s.pageKey,
          child: Text('store ${s.pathParameters['id']}'),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        shopEnabledProvider.overrideWithValue(true),
        shopNowProvider.overrideWith((ref) => Stream.value(_noon)),
        shopRepositoryProvider.overrideWith((ref) => repo),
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
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('sample shops', () {
    test('the stores of the document; Family Food Centre is closed', () async {
      final r = (await _sample().stores()).dataOrNull!;
      expect(r.map((s) => s.id), [
        'lulu',
        'carrefour',
        'almeera',
        'monoprix',
        'cleanpro',
        'cleany',
        'familyfood',
      ]);
      final family = r.last;
      expect(family.open, isFalse);
      expect(family.opensAt, isNotNull);
      final lulu = r.first;
      expect(lulu.minOrder, 30);
      expect(lulu.freeDelivery, isTrue);
      expect(lulu.offer?.label.en, '20% OFF');
      expect(lulu.branch?.en, 'Al Gharrafa');
      expect(lulu.featured, isTrue);
    });

    test('the branch follows the delivery address', () async {
      const lusail = ShopAddress(
        id: 'a_office',
        kind: 'work',
        propertyType: 'office',
        area: 'lusail',
        zone: '69',
        street: '301',
        building: '18',
        buildingName: 'Marina',
        unit: '1802',
      );
      final ids = (await _sample().stores(address: lusail)).dataOrNull!
          .map((s) => s.id);
      expect(ids, contains('lulul'));
      expect(ids, isNot(contains('lulu')));
    });

    test(
      'offers come off the cart; free delivery keeps the usual fee',
      () async {
        final repo = _sample();
        await repo.add('lulu-ariel-powder', 1);
        final cart = (await repo.add('lulu-downy', 2)).dataOrNull!;
        expect(cart.subtotal, 77);
        expect(cart.discount, closeTo(6.3 + 17.5, 0.001));
        expect(cart.fee, 0);
        expect(cart.feeBefore, 9);
        expect(cart.total, closeTo(77 - 23.8, 0.001));
        expect(cart.feeInfo?.url, isNotNull);
      },
    );

    test('sort by price and offers', () async {
      final repo = _sample()..useStore('lulu');
      final asc = (await repo.categoryProducts(
        'laundry',
        sort: 'price_asc',
      )).dataOrNull!;
      for (var i = 1; i < asc.length; i++) {
        expect(asc[i].price, greaterThanOrEqualTo(asc[i - 1].price));
      }
      final best = (await repo.categoryProducts(
        'laundry',
        sort: 'best_sellers',
      )).dataOrNull!;
      if (best.any((p) => p.best)) expect(best.first.best, isTrue);
    });

    test('each shop has its own catalogue', () async {
      final repo = _sample()..useStore('almeera');
      final c = (await repo.catalog()).dataOrNull!;
      expect(c.categories.length, 8);
      expect(c.products.every((p) => p.id.startsWith('almeera-')), isTrue);
      expect(c.products.any((p) => p.offer != null), isTrue);
      expect(c.products.any((p) => p.state == StockState.out), isTrue);
    });

    test('one shop per basket: another shop asks, replace clears', () async {
      final repo = _sample();
      await repo.add('degreaser', 1);
      final clash = await repo.add('lulu-fairy', 1);
      expect(clash.errorOrNull?.errorCode, 'cart_other_store');
      expect((await repo.cart()).dataOrNull!.store?.id, 'cleany');
      final cart = (await repo.add('lulu-fairy', 1, replace: true)).dataOrNull!;
      expect(cart.store?.id, 'lulu');
      expect(cart.lines.map((l) => l.id), ['lulu-fairy']);
      expect(cart.toMin, greaterThan(0));
    });

    test('search spans the shops, each product with its shop', () async {
      final r = (await _sample().search('dish'))!.dataOrNull!;
      expect(r.products.map((x) => x.store?.id).toSet(), contains('lulu'));
      final mine = (await _sample().search('dish', store: 'lulu'))!.dataOrNull!;
      expect(mine.products.every((x) => x.store?.id == 'lulu'), isTrue);
    });
  });

  group('API', () {
    late _Remote remote;
    late ApiShopRepository repo;

    setUpAll(() => registerFallbackValue(<String, dynamic>{}));
    setUp(() {
      remote = _Remote();
      repo = ApiShopRepository(remote);
    });

    test('no /shop/stores (404, ROUTE_NOT_FOUND): one shop', () async {
      when(() => remote.stores()).thenThrow(const NotFoundException());
      expect((await repo.stores()).dataOrNull, isEmpty);
      when(
        () => remote.stores(),
      ).thenThrow(const BadRequestException('x', errorCode: 'ROUTE_NOT_FOUND'));
      expect((await repo.stores()).dataOrNull, isEmpty);
    });

    test('the shops as sent; what is missing stays null', () async {
      when(() => remote.stores()).thenAnswer(
        (_) async => [
          {
            'id': 's1',
            'name': 'Lulu',
            'logo': {'small': 's', 'medium': 'https://x/l.webp'},
            'eta': {'min': 25, 'max': 35},
            'deliveryFee': 10,
            'open': false,
            'opensAt': '2026-11-22T05:00:00Z',
            'tags': ['Groceries'],
            'brand': 'lulu',
            'branch': {'name': 'Al Gharrafa'},
            'distanceKm': 3.2,
            'offer': {'type': 'pct', 'value': 20, 'label': '20% OFF'},
            'featured': true,
          },
          {'id': 's2', 'name': 'Al Meera', 'open': true},
        ],
      );
      final s = (await repo.stores()).dataOrNull!;
      expect(s.first.logo, 'https://x/l.webp');
      expect(s.first.etaMax, 35);
      expect(s.first.open, isFalse);
      expect(s.first.opensAt, DateTime.utc(2026, 11, 22, 5));
      expect(s.last.deliveryFee, isNull);
      expect(s.last.minOrder, isNull);
      expect(s.first.branch?.en, 'Al Gharrafa');
      expect(s.first.offer?.isPct, isTrue);
      expect(s.first.featured, isTrue);
      expect(s.first.brand, 'lulu');
    });

    test('409 CART_OTHER_STORE, then replace: true', () async {
      when(() => remote.setQty('p2', 1)).thenThrow(
        NetworkErrorMapper.fromStatusCode(
          409,
          message: 'Basket has items from Cleany',
          errorCode: 'CART_OTHER_STORE',
        ),
      );
      when(() => remote.setQty('p2', 1, replace: true)).thenAnswer(
        (_) async => {
          'lines': [
            {'id': 'p2', 'name': 'Dish', 'price': 11, 'qty': 1, 'total': 11},
          ],
          'count': 1,
          'subtotal': 11,
          'fee': 12,
          'total': 23,
          'store': {'id': 'lulu', 'name': 'Lulu'},
          'minOrder': 40,
          'discount': 2,
          'feeBefore': 9,
          'feeInfo': {'heading': 'Delivery fee', 'text': 'Based on distance.'},
        },
      );
      final first = await repo.add('p2', 1);
      expect(first.errorOrNull?.errorCode, 'cart_other_store');
      final cart = (await repo.add('p2', 1, replace: true)).dataOrNull!;
      verify(() => remote.setQty('p2', 1, replace: true)).called(1);
      expect(cart.store?.id, 'lulu');
      expect(cart.toMin, 29);
      expect(cart.discount, 2);
      expect(cart.feeBefore, 9);
      expect(cart.feeInfo?.heading?.en, 'Delivery fee');
      expect(cart.feeInfo?.url, isNull);
    });

    test('no /shop/search: null, the caller searches the catalogue', () async {
      when(
        () => remote.search(
          any(),
          store: any(named: 'store'),
          category: any(named: 'category'),
        ),
      ).thenThrow(const NotFoundException());
      expect(await repo.search('dish'), isNull);
    });
  });

  group('Shop tab', () {
    testWidgets('several shops: the list, closed shop marked', (tester) async {
      // Tall enough for the whole page.
      tester.view.physicalSize = const Size(420, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, const ShopTabPage(), _sample());
      expect(find.text('Shops'), findsWidgets);
      expect(find.text('Lulu Hypermarket'), findsWidgets);
      // Big brands near you, then All stores.
      expect(find.text('Al Meera'), findsWidgets);
      expect(find.text('Cleany Shop'), findsWidgets);
      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('6 open now'), findsOneWidget);
      // Filters: Free delivery AND Under 30 mins.
      final free = find.widgetWithText(AppChip, 'Free delivery');
      await tester.ensureVisible(free);
      await tester.tap(free);
      await tester.tap(find.widgetWithText(AppChip, 'Under 30 mins'));
      await _settle(tester);
      expect(find.text('1 open now'), findsOneWidget);
      final meera = find.widgetWithText(StoreRow, 'Al Meera');
      await tester.ensureVisible(meera);
      await _settle(tester);
      await tester.tap(meera);
      await _settle(tester);
      expect(find.text('store almeera'), findsOneWidget);
    });

    testWidgets('one shop: no list, the shop as before', (tester) async {
      await _pump(tester, const ShopTabPage(), _OneShop());
      expect(find.text('Lulu Hypermarket'), findsNothing);
      expect(find.text('Al Meera'), findsNothing);
      expect(find.byType(ShopHomePage), findsOneWidget);
      expect(find.byType(ShopStoresPage), findsNothing);
    });
  });

  group('basket of another shop', () {
    Future<SampleShopRepository> withCleanyItem() async {
      final repo = _sample();
      await repo.add('degreaser', 1);
      return repo;
    }

    Widget adder() => Consumer(
      builder: (context, ref, _) {
        // The page under it has the basket loaded, as the Shop's pages do.
        ref.watch(shopStoreProvider);
        return Center(
          child: TextButton(
            onPressed: () async {
              final p =
                  (await ref.read(shopRepositoryProvider).product('lulu-fairy'))
                      .dataOrNull!;
              if (context.mounted) await addToCart(context, ref, p);
            },
            child: const Text('add lulu'),
          ),
        );
      },
    );

    testWidgets('keep my basket', (tester) async {
      final repo = await withCleanyItem();
      await _pump(tester, adder(), repo);
      await tester.tap(find.text('add lulu'));
      await _settle(tester);
      expect(find.text('Start a new basket?'), findsOneWidget);
      expect(find.textContaining('Cleany Shop'), findsOneWidget);
      await tester.tap(find.text('Keep my basket'));
      await _settle(tester);
      final cart = (await repo.cart()).dataOrNull!;
      expect(cart.store?.id, 'cleany');
      expect(cart.lines.single.id, 'degreaser');
    });

    testWidgets('clear basket and add', (tester) async {
      final repo = await withCleanyItem();
      await _pump(tester, adder(), repo);
      await tester.tap(find.text('add lulu'));
      await _settle(tester);
      await tester.tap(find.text('Clear basket and add'));
      await _settle(tester);
      final cart = (await repo.cart()).dataOrNull!;
      expect(cart.store?.id, 'lulu');
      expect(cart.lines.single.id, 'lulu-fairy');
      final container = ProviderScope.containerOf(
        tester.element(find.text('add lulu')),
      );
      expect(container.read(shopStoreProvider).value?.cart.store?.id, 'lulu');
    });
  });

  group('payment summary and the fee sheet', () {
    testWidgets('discount in green, Free with the usual fee struck through, '
        'the (?) opens the fee sheet', (tester) async {
      final repo = _sample();
      await repo.add('lulu-ariel-powder', 1);
      final cart = (await repo.cart()).dataOrNull!;
      await _pump(
        tester,
        Material(
          child: SingleChildScrollView(child: PaySummary(cart: cart)),
        ),
        repo,
      );
      expect(find.text('Cart total'), findsOneWidget);
      expect(find.text('Discount'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Total amount'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('About the delivery fee'));
      await _settle(tester);
      expect(find.text("We're changing how our fees work"), findsOneWidget);
      expect(find.text('Read about fees'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await _settle(tester);
      expect(find.text("We're changing how our fees work"), findsNothing);
    });
  });
}
