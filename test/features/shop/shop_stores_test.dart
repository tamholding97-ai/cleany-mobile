import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_error_mapper.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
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
    SampleShopRepository(delay: (_, _) async {}, clock: DateTime.now);

/// The sample with one shop: as the API is today.
class _OneShop extends SampleShopRepository {
  _OneShop() : super(delay: (_, _) async {});

  @override
  Future<ApiResult<List<Storefront>>> stores() async =>
      const ApiResult.success([]);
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
        shopRepositoryProvider.overrideWith((ref) => repo),
        shopCustomerIdProvider.overrideWith((ref) async => null),
        shopNextVisitProvider.overrideWith((ref) async => null),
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
    test('three shops; Al Meera is closed with when it opens', () async {
      final r = (await _sample().stores()).dataOrNull!;
      expect(r.map((s) => s.id), ['cleany', 'lulu', 'almeera']);
      final meera = r.last;
      expect(meera.open, isFalse);
      expect(meera.opensAt, isNotNull);
      expect(r[1].minOrder, 40);
      expect(r[1].tags, isNotEmpty);
    });

    test('each shop has its own catalogue', () async {
      final repo = _sample()..useStore('lulu');
      final c = (await repo.catalog()).dataOrNull!;
      expect(c.products.length, inInclusiveRange(8, 12));
      expect(c.products.every((p) => p.id.startsWith('lulu-')), isTrue);
      expect(c.products.any((p) => p.percentOff != null), isTrue);
      expect(c.products.any((p) => p.state == StockState.out), isTrue);
    });

    test('one shop per basket: another shop asks, replace clears', () async {
      final repo = _sample();
      await repo.add('degreaser', 1);
      final clash = await repo.add('lulu-dish', 1);
      expect(clash.errorOrNull?.errorCode, 'cart_other_store');
      expect((await repo.cart()).dataOrNull!.store?.id, 'cleany');
      final cart = (await repo.add('lulu-dish', 1, replace: true)).dataOrNull!;
      expect(cart.store?.id, 'lulu');
      expect(cart.lines.map((l) => l.id), ['lulu-dish']);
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
        },
      );
      final first = await repo.add('p2', 1);
      expect(first.errorOrNull?.errorCode, 'cart_other_store');
      final cart = (await repo.add('p2', 1, replace: true)).dataOrNull!;
      verify(() => remote.setQty('p2', 1, replace: true)).called(1);
      expect(cart.store?.id, 'lulu');
      expect(cart.toMin, 29);
    });

    test('no /shop/search: null, the caller searches the catalogue', () async {
      when(() => remote.search(any(), store: any(named: 'store')))
          .thenThrow(const NotFoundException());
      expect(await repo.search('dish'), isNull);
    });
  });

  group('Shop tab', () {
    testWidgets('several shops: the list, closed shop marked', (tester) async {
      await _pump(tester, const ShopTabPage(), _sample());
      expect(find.text('Shops'), findsWidgets);
      expect(find.text('Lulu Hypermarket'), findsWidgets);
      expect(find.text('Al Meera'), findsOneWidget);
      expect(find.textContaining('Closed'), findsOneWidget);
      await tester.ensureVisible(find.text('Al Meera'));
      await _settle(tester);
      await tester.tap(find.text('Al Meera'));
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
                  (await ref.read(shopRepositoryProvider).product('lulu-dish'))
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
      expect(cart.lines.single.id, 'lulu-dish');
      final container = ProviderScope.containerOf(
        tester.element(find.text('add lulu')),
      );
      expect(container.read(shopStoreProvider).value?.cart.store?.id, 'lulu');
    });
  });
}
