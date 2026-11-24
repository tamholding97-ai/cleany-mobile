import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/features/shop/data/live/shop_live_client.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/pages/shop_live_order.dart';
import 'package:cleany/features/shop/presentation/pages/shop_order_page.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:cleany/features/shop/presentation/viewmodels/shop_store.dart';
import 'package:cleany/features/shop/presentation/viewmodels/shop_tracking.dart';
import 'package:cleany/features/shop/presentation/widgets/track_map.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

class _Remote extends Mock implements ShopRemoteDataSource {}

/// The sample with no tracking: an API that hasn't any yet.
class _NoTrack extends SampleShopRepository {
  _NoTrack({super.clock}) : super(delay: (_, _) async {});

  @override
  Future<ApiResult<ShopTracking?>> tracking(String id) async =>
      const ApiResult.success(null);
}

DateTime _t0 = DateTime.utc(2026, 11, 23, 13);

Future<String> _order(SampleShopRepository repo) async {
  await repo.sessionChanged('u_1');
  await repo.add('lulu-fairy', 2);
  await repo.add('lulu-dettol', 1);
  final cart = (await repo.cart()).dataOrNull!;
  final r = await repo.place(
    PlaceOrderRequest(
      idempotencyKey: 'k1',
      delivery: const AsapChoice(),
      payMethod: ShopPay.cash,
      expectTotal: cart.total,
      address: shopSampleAddresses.first,
    ),
  );
  return r.dataOrNull!;
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(child);
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _app(SampleShopRepository repo, String id) {
  final router = GoRouter(
    initialLocation: AppRoutes.shopOrderOf(id),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox()),
      GoRoute(
        path: AppRoutes.shopOrder,
        pageBuilder: (_, s) => AppPage(
          key: s.pageKey,
          child: ShopOrderPage(
            id: s.pathParameters['id']!,
            details: s.uri.queryParameters['details'] == '1',
          ),
        ),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      sampleConfigOverride,
      hiveServiceProvider.overrideWithValue(MemoryHiveService()),
      shopEnabledProvider.overrideWithValue(true),
      shopLiveMapProvider.overrideWithValue(false),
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
  );
}

ShopTracking _t(
  String stage, {
  DateTime? from,
  DateTime? first,
  TrackDriver? driver,
}) => ShopTracking(
  stage: stage,
  etaFrom: from,
  etaTo: from?.add(const Duration(minutes: 10)),
  etaOriginalFrom: first,
  etaOriginalTo: first?.add(const Duration(minutes: 10)),
  driver: driver,
);

Widget _host(Widget child) => ProviderScope(
  overrides: [sampleConfigOverride],
  child: MaterialApp(
    theme: AppTheme.light(isArabic: false),
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Material(child: Center(child: child)),
  ),
);

void main() {
  group('stage → screen', () {
    test('steps and map', () {
      expect(_t('accepted').step, 0);
      expect(_t('packing').step, 1);
      expect(_t('picked_up').step, 2);
      expect(_t('on_the_way').step, 2);
      expect(_t('delivered').step, 3);
      expect(_t('on_the_way').pickedUp, isTrue);
      expect(_t('packing').pickedUp, isFalse);
      // No driver position: no map.
      expect(_t('on_the_way').hasMap, isFalse);
      const at = GeoPoint(25.3, 51.5);
      expect(
        _t(
          'on_the_way',
          driver: const TrackDriver(name: 'A', location: at),
        ).hasMap,
        isTrue,
      );
      // Only on the way: before that, no map even with a position.
      for (final stage in ['accepted', 'packing', 'picked_up', 'delivered']) {
        expect(
          _t(
            stage,
            driver: const TrackDriver(name: 'A', location: at),
          ).hasMap,
          isFalse,
          reason: stage,
        );
      }
      expect(_t('on_the_way').onTheWay, isTrue);
      expect(_t('picked_up').onTheWay, isFalse);
    });

    testWidgets('titles and bubble', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final now = DateTime.utc(2026, 11, 23, 13);
      expect(trackStageTitle(ctx, _t('accepted')), 'Order accepted');
      expect(trackStageTitle(ctx, _t('packing')), 'Packing your order');
      expect(trackStageTitle(ctx, _t('on_the_way')), 'Heading to you');
      // No "Heading to store": the map starts on the way.
      expect(trackBubble(ctx, _t('on_the_way'), now), 'Heading to you');
      expect(
        trackBubble(
          ctx,
          _t('on_the_way', from: now.add(const Duration(minutes: 13))),
          now,
        ),
        'Heading to you · Arrives in 13 min',
      );
    });
  });

  group('arrival', () {
    final from = DateTime.utc(2026, 11, 23, 14, 18);
    testWidgets('estimated, as first promised', (tester) async {
      await tester.pumpWidget(
        _host(
          TrackHeader(
            order: _fakeOrder(),
            tracking: _t('on_the_way', from: from, first: from),
          ),
        ),
      );
      expect(find.textContaining('Estimated arrival'), findsOneWidget);
      expect(find.textContaining('Originally'), findsNothing);
      expect(
        find.textContaining('#CS-2026-0160 · Heading to you'),
        findsOneWidget,
      );
    });

    testWidgets('updated, with the original under it', (tester) async {
      await tester.pumpWidget(
        _host(
          TrackHeader(
            order: _fakeOrder(),
            tracking: _t(
              'on_the_way',
              from: from.subtract(const Duration(minutes: 4)),
              first: from,
            ),
          ),
        ),
      );
      expect(find.textContaining('Updated arrival'), findsOneWidget);
      expect(find.textContaining('Originally'), findsOneWidget);
    });
  });

  testWidgets('the courier: Call only, no chat', (tester) async {
    await tester.pumpWidget(
      _host(
        const SizedBox(
          width: 360,
          child: DriverRow(
            driver: TrackDriver(
              name: 'Ahmed Khan',
              phone: '+97455550123',
              vehicle: Bilingual('Motorcycle', 'دراجة نارية'),
              plate: '33103',
            ),
          ),
        ),
      ),
    );
    expect(find.text('Ahmed Khan'), findsOneWidget);
    expect(find.text('Motorcycle · 33103'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
    expect(find.textContaining('Chat'), findsNothing);
    expect(find.textContaining('Message'), findsNothing);
  });

  group('order page', () {
    testWidgets('no driver position yet: today\'s page, no map', (
      tester,
    ) async {
      final repo = _NoTrack(clock: () => _t0);
      final id = await _order(repo);
      await _pump(tester, _app(repo, id));
      expect(find.byType(LiveOrderView), findsNothing);
      expect(find.byType(TrackMap), findsNothing);
      expect(find.text('Help with this order'), findsWidgets);
    });

    testWidgets('accepted and packing: today\'s page and no /track poll; '
        'on the way: the live map and the poll; delivered: both go', (
      tester,
    ) async {
      var now = _t0;
      final repo = SampleShopRepository(
        delay: (_, _) async {},
        clock: () => now,
      );
      final id = await _order(repo);
      await _pump(tester, _app(repo, id));
      expect(find.byType(LiveOrderView), findsNothing);
      expect(find.byType(TrackMap), findsNothing);
      expect(find.text('Help with this order'), findsWidgets);
      // "Order placed" and "Order confirmed" at 4:00 PM (Qatar), when it
      // was placed; not the delivery window.
      expect(find.textContaining('4:00 PM'), findsNWidgets(2));
      final c = ProviderScope.containerOf(
        tester.element(find.byType(ShopOrderPage)),
      );
      Future<void> orderRefresh() async {
        await c.read(shopStoreProvider.notifier).refresh();
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      // Packing: still today's page.
      now = _t0.add(const Duration(seconds: 10));
      await orderRefresh();
      expect(find.byType(LiveOrderView), findsNothing);
      expect((await repo.tracking(id)).dataOrNull?.stage, 'packing');

      // The courier sets it on its way: the live page, heading to the home.
      now = _t0.add(const Duration(seconds: 30));
      await orderRefresh();
      expect(find.byType(LiveOrderView), findsOneWidget);
      expect(find.textContaining('Heading to you'), findsWidgets);
      expect(find.textContaining('Updated arrival'), findsOneWidget);
      expect(find.text('Call'), findsOneWidget);
      final n = c.read(shopTrackingProvider(id).notifier);
      expect(n.polling, isTrue);
      final t = (await repo.tracking(id)).dataOrNull!;
      expect(t.stage, 'on_the_way');
      expect(t.driver?.location, isNotNull);

      // Delivered: the poll stops, the map goes.
      now = _t0.add(const Duration(minutes: 3));
      await n.refresh();
      expect(n.polling, isFalse);
      await orderRefresh();
      expect((await repo.tracking(id)).dataOrNull?.stage, 'delivered');
      expect(find.byType(LiveOrderView), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('API', () {
    test('track: eta, original, courier, store, home', () {
      final t = shopTrackingFromJson({
        'stage': 'on_the_way',
        'eta': {'min': '2026-11-23T14:14:00Z', 'max': '2026-11-23T14:24:00Z'},
        'etaOriginal': {
          'min': '2026-11-23T14:18:00Z',
          'max': '2026-11-23T14:28:00Z',
        },
        'driver': {
          'name': 'Ahmed',
          'phone': '+97455550123',
          'vehicle': 'Motorcycle',
          'plate': '33103',
          'location': {
            'lat': 25.3,
            'lng': 51.5,
            'heading': 90,
            'at': '2026-11-23T14:00:00Z',
          },
        },
        'store': {
          'id': 'lulu-gharrafa',
          'name': 'Lulu',
          'branch': 'Al Gharrafa',
          'location': {'lat': 25.33, 'lng': 51.46},
        },
        'destination': {'lat': 25.28, 'lng': 51.5, 'label': 'Home'},
        'polyline': '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
      });
      expect(t.etaUpdated, isTrue);
      expect(t.driver?.location?.heading, 90);
      expect(t.store?.branch?.en, 'Al Gharrafa');
      expect(t.storeLocation?.lat, 25.33);
      expect(t.hasMap, isTrue);
      expect(decodePolyline(t.polyline!).length, 3);
    });

    test('no /track (404): null, the page as today', () async {
      final remote = _Remote();
      when(() => remote.track('o1')).thenThrow(const NotFoundException());
      final r = await ApiShopRepository(remote).tracking('o1');
      expect(r.isSuccess, isTrue);
      expect(r.dataOrNull, isNull);
    });
  });

  test('live updates move the driver; the poll slows down', () async {
    final socket = _Socket();
    final repo = _LiveRepo();
    final c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        shopRepositoryProvider.overrideWith((ref) => repo),
        authSessionProvider.overrideWith(_SignedIn.new),
        shopCustomerIdProvider.overrideWith((ref) async => 'u_1'),
        shopNextVisitProvider.overrideWith((ref) async => null),
        shopLiveClientProvider.overrideWith(
          (ref) => ShopLiveClient(
            repo,
            socket: ({required url, required path, required auth}) => socket,
          ),
        ),
      ],
    );
    addTearDown(c.dispose);
    await c.read(authSessionProvider.future);
    final sub = c.listen(shopTrackingProvider('o1'), (_, _) {});
    addTearDown(sub.close);
    await c.read(shopTrackingProvider('o1').future);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    final n = c.read(shopTrackingProvider('o1').notifier);
    expect(n.live, isTrue);
    socket.h['position']!({
      'lat': 25.29,
      'lng': 51.50,
      'heading': 45,
      'orders': [
        {'id': 'o1', 'km': 1.2, 'etaMin': 5, 'eta': '2026-11-24T14:05:00Z'},
      ],
    });
    await Future<void>.delayed(Duration.zero);
    final t = c.read(shopTrackingProvider('o1')).value!;
    expect(t.driver?.location?.lat, 25.29);
    expect(t.driver?.location?.heading, 45);
    expect(t.etaFrom, DateTime.utc(2026, 11, 24, 14, 5));
    expect(t.km, 1.2);
  });
}

ShopOrder _fakeOrder() => ShopOrder(
  id: 'o1',
  ref: 'CS-2026-0160',
  items: const [],
  subtotal: 0,
  fee: 0,
  total: 0,
  delivery: OrderDelivery(
    isVisit: false,
    from: DateTime.utc(2026),
    to: DateTime.utc(2026),
    fee: 0,
  ),
  address: shopSampleAddresses.first,
  payment: const OrderPayment(method: 'cash', status: 'due', amount: 0),
  status: ShopStatus.out,
  history: const [],
  placedAt: DateTime.utc(2026),
);

class _LiveRepo extends SampleShopRepository {
  _LiveRepo() : super(delay: (_, _) async {});

  @override
  Future<ApiResult<ShopTracking?>> tracking(String id) async =>
      const ApiResult.success(
        ShopTracking(
          stage: 'on_the_way',
          driver: TrackDriver(name: 'Ahmed', location: GeoPoint(25.30, 51.49)),
          destination: GeoPoint(25.28, 51.50),
        ),
      );

  @override
  Future<ApiResult<ShopLiveTicket?>> liveTicket() async =>
      const ApiResult.success(
        ShopLiveTicket(url: 'https://live.example', path: '/live', ticket: 't'),
      );
}

class _Socket implements LiveSocket {
  final h = <String, void Function(dynamic)>{};

  @override
  void on(String event, void Function(dynamic data) handler) =>
      h[event] = handler;

  @override
  void connect() {}

  @override
  void dispose() {}
}

class _SignedIn extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}
