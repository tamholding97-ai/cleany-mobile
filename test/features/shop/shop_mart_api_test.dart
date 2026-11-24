import 'dart:async';

import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/features/shop/data/live/shop_live_client.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:flutter_test/flutter_test.dart';

/// A live reply of `GET /shop/mart` (24 Nov, guest): Cleany only.
const _liveMart = {
  'title': 'Cleany Mart',
  'intro':
      'Cleaning products, tools and equipment from Cleany and trusted stores.',
  'featured': {
    'id': 'cleany',
    'name': 'Cleany Shop',
    'logo': null,
    'eta': null,
    'deliveryFee': 10,
    'open': true,
    'tagline': 'Cleaning products our teams use',
    'cover': null,
    'tags': [],
    'freeOver': 150,
    'minOrder': null,
    'offerPct': null,
    'freeDelivery': false,
    'deliversHere': null,
    'branch': null,
    'bigBrand': false,
  },
  'brands': [],
  'stores': [],
  'openCount': 0,
  'shopOn': true,
};

/// A store as the spec's example sends it.
const _store = {
  'id': 'lulu',
  'name': 'Lulu Hypermarket',
  'logo': {'small': 's', 'medium': 'https://x/l.webp', 'large': 'l'},
  'eta': {'min': 25, 'max': 35},
  'deliveryFee': 0,
  'open': true,
  'distanceKm': 3.2,
  'tagline': 'Household essentials',
  'cover': null,
  'tags': ['Groceries'],
  'freeOver': 100,
  'minOrder': 30,
  'opensAt': null,
  'closesAt': '2026-11-24T20:00:00Z',
  'promo': 'Weekend deals',
  'offerPct': 20,
  'freeDelivery': true,
  'deliversHere': false,
  'branch': {
    'id': 'b1',
    'name': 'Al Gharrafa',
    'distanceKm': 3.2,
    'openNow': true,
  },
  'bigBrand': true,
};

class _FakeSocket implements LiveSocket {
  _FakeSocket(this.auth);

  final void Function(void Function(Map<String, dynamic>) send) auth;
  final handlers = <String, void Function(dynamic)>{};
  final sent = <String>[];
  bool connected = false;

  @override
  void on(String event, void Function(dynamic data) handler) =>
      handlers[event] = handler;

  @override
  void connect() {
    connected = true;
    auth((m) => sent.add('${m['ticket']}'));
  }

  /// The socket reconnects: it asks for auth again.
  void reconnect() => auth((m) => sent.add('${m['ticket']}'));

  void emit(String event, Object data) => handlers[event]!(data);

  @override
  void dispose() => connected = false;
}

/// Tickets t1, t2…; or none (`LIVE_OFF`).
class _Tickets extends SampleShopRepository {
  _Tickets({this.off = false}) : super(delay: (_, _) async {});

  final bool off;
  int n = 0;

  @override
  Future<ApiResult<ShopLiveTicket?>> liveTicket() async => ApiResult.success(
    off
        ? null
        : ShopLiveTicket(
            url: 'https://live.example',
            path: '/live',
            ticket: 't${++n}',
          ),
  );
}

void main() {
  group('Cleany Mart', () {
    test('the live Mart: Cleany as the banner, no other shop yet', () {
      final m = shopMartFromJson(_liveMart);
      expect(m.title, 'Cleany Mart');
      expect(m.featured?.id, 'cleany');
      expect(m.featured?.etaMin, isNull);
      expect(m.featured?.deliveryFee, 10);
      expect(m.stores, isEmpty);
      expect(m.shopOn, isTrue);
    });

    test('a store: branch, offer %, big brand, delivers here', () {
      final s = storefrontFromJson(_store);
      expect(s.branch?.en, 'Al Gharrafa');
      expect(s.distanceKm, 3.2);
      expect(s.offer?.isPct, isTrue);
      expect(s.offer?.label.en, '20% OFF');
      expect(s.featured, isTrue);
      expect(s.deliversHere, isFalse);
      expect(s.freeDelivery, isTrue);
      expect(s.promo?.en, 'Weekend deals');
      expect(s.logo, 'https://x/l.webp');
    });

    test('shopOn false', () {
      expect(shopMartFromJson({..._liveMart, 'shopOn': false}).shopOn, isFalse);
    });
  });

  test('cart: the total before offers, the discount, the line struck', () {
    final c = shopCartFromJson({
      'lines': [
        {
          'id': 'p1',
          'name': 'Ariel',
          'price': 35.7,
          'wasPrice': 42,
          'qty': 1,
          'total': 35.7,
        },
      ],
      'count': 1,
      'subtotal': 35.7,
      'subtotalBefore': 42,
      'discount': 6.3,
      'fee': 0,
      'feeBefore': 9,
      'total': 35.7,
      'store': {'id': 'lulu', 'name': 'Lulu'},
    });
    expect(c.subtotal, 42);
    expect(c.discount, 6.3);
    expect(c.feeBefore, 9);
    expect(c.lines.single.discount, closeTo(6.3, 0.001));
    expect(c.lines.single.net, closeTo(35.7, 0.001));
  });

  test('delivery now: offered, its minutes and why not', () {
    final d = deliveryFromJson({
      'days': [],
      'now': {
        'offered': true,
        'available': false,
        'eta': {'min': 20, 'max': 40},
        'why': 'closed',
      },
    });
    expect(d.now?.offered, isTrue);
    expect(d.now?.available, isFalse);
    expect(d.now?.etaMax, 40);
    expect(d.now?.why, 'closed');
  });

  group('tracking', () {
    test('stages in the app\'s words', () {
      expect(trackStageOf('new'), 'placed');
      expect(trackStageOf('ready'), 'packing');
      expect(trackStageOf('driver_assigned'), 'packing');
      expect(trackStageOf('arrived'), 'on_the_way');
      expect(trackStageOf('failed'), 'failed');
      expect(trackStageOf('rejected'), 'cancelled');
    });

    test('live position, the home from mapUrl, the server\'s words', () {
      final t = shopTrackingFromJson({
        'stage': 'on_the_way',
        'stageLabel': 'On the way',
        'tracking': {'eta': '2026-11-24T14:30:00Z'},
        'live': {
          'position': {
            'lat': 25.30,
            'lng': 51.49,
            'heading': 120,
            'speedKmh': 32,
            'at': '2026-11-24T14:10:00Z',
          },
          'km': 2.4,
          'etaMin': 9,
          'eta': '2026-11-24T14:19:00Z',
        },
        'driver': {'name': 'Ahmed', 'phone': '+97455550123', 'plate': null},
        'mapUrl': 'https://www.google.com/maps?q=25.2836,51.5064',
      });
      expect(t.stage, 'on_the_way');
      expect(t.stageLabel, 'On the way');
      expect(t.driver?.location?.heading, 120);
      expect(t.etaFrom, DateTime.utc(2026, 11, 24, 14, 19));
      expect(t.destination?.lat, 25.2836);
      expect(t.km, 2.4);
      expect(t.hasMap, isTrue);
    });

    test('no position in 10 min: the tracking\'s estimate, no map', () {
      final t = shopTrackingFromJson({
        'stage': 'on_the_way',
        'tracking': {'eta': '2026-11-24T14:30:00Z'},
        'live': null,
        'driver': {'name': 'Ahmed'},
      });
      expect(t.etaFrom, DateTime.utc(2026, 11, 24, 14, 30));
      expect(t.hasMap, isFalse);
    });
  });

  test('search: groups by shop, the named shop first', () {
    final r = shopSearchFromJson({
      'shops': [],
      'groups': [
        {
          'store': _store,
          'products': [
            {'id': 'p1', 'name': 'Fairy', 'price': 14.75},
          ],
          'total': 1,
          'nameMatch': true,
        },
        {
          'store': {..._store, 'id': 'carrefour', 'name': 'Carrefour'},
          'products': [
            {'id': 'p2', 'name': 'Fairy', 'price': 15},
          ],
          'total': 1,
          'nameMatch': false,
        },
      ],
      'others': [
        {..._store, 'id': 'almeera', 'name': 'Al Meera'},
      ],
      'products': [],
    });
    expect(r.shops.map((s) => s.id), ['lulu']);
    expect(r.products.map((x) => x.store?.id), ['lulu', 'carrefour']);
    expect(r.others.single.id, 'almeera');
  });

  group('live updates (Socket.IO)', () {
    late _FakeSocket socket;
    ShopLiveClient client(SampleShopRepository repo) => ShopLiveClient(
      repo,
      socket: ({required url, required path, required auth}) {
        expect(url, 'https://live.example');
        expect(path, '/live');
        return socket = _FakeSocket(auth);
      },
    );

    test(
      'order and position events; a new ticket on each reconnection',
      () async {
        final repo = _Tickets();
        final c = client(repo);
        expect(await c.start(), isTrue);
        expect(socket.connected, isTrue);
        expect(socket.sent, ['t1']);
        final orders = <LiveOrderEvent>[];
        final positions = <LivePosition>[];
        c.orders.listen(orders.add);
        c.positions.listen(positions.add);
        socket
          ..emit('order', {'id': 'o1', 'ref': 'CS-1', 'status': 'packed'})
          ..emit('position', {
            'lat': 25.3,
            'lng': 51.5,
            'heading': 90,
            'speedKmh': 30,
            'at': '2026-11-24T14:00:00Z',
            'orders': [
              {'id': 'o1', 'km': 2, 'etaMin': 8, 'eta': '2026-11-24T14:08:00Z'},
            ],
          });
        await Future<void>.delayed(Duration.zero);
        expect(orders.single.id, 'o1');
        expect(positions.single.at.heading, 90);
        expect(positions.single.orders.single.etaMin, 8);
        socket.reconnect();
        await Future<void>.delayed(Duration.zero);
        expect(socket.sent, ['t1', 't2']);
        c.dispose();
        expect(socket.connected, isFalse);
      },
    );

    test('LIVE_OFF: no socket, the caller polls', () async {
      final c = ShopLiveClient(
        _Tickets(off: true),
        socket: ({required url, required path, required auth}) =>
            throw StateError('no socket expected'),
      );
      expect(await c.start(), isFalse);
      expect(c.off, isTrue);
      expect(c.connected, isFalse);
    });
  });

  group('returns (sample)', () {
    DateTime now = DateTime.utc(2026, 11, 24, 10);
    SampleShopRepository repo0() =>
        SampleShopRepository(delay: (_, _) async {}, clock: () => now);

    test('ask, the shop accepts, cancel', () async {
      final repo = repo0();
      await repo.sessionChanged('u_1');
      final r = (await repo.createReturn(
        'so_seed1',
        reason: 'damaged',
        items: [(productId: 'cloths', qty: 1)],
      )).dataOrNull!;
      expect(r.status, 'requested');
      expect(r.canCancel, isTrue);
      expect(r.refundTotal, greaterThan(0));
      // A second one while it's open: refused.
      final again = await repo.createReturn(
        'so_seed1',
        reason: 'missing',
        items: [(productId: 'detergent', qty: 1)],
      );
      expect(again.errorOrNull?.errorCode, 'return_open');
      now = now.add(const Duration(seconds: 20));
      final accepted = (await repo.returnOf(r.id)).dataOrNull!;
      expect(accepted.status, 'accepted');
      expect(accepted.driverName, isNotNull);
      final cancelled = (await repo.cancelReturn(r.id)).dataOrNull!;
      expect(cancelled.status, 'cancelled');
    });

    test('refused by the shop, escalated to Cleany', () async {
      now = DateTime.utc(2026, 11, 24, 10);
      final repo = repo0();
      await repo.sessionChanged('u_1');
      final r = (await repo.createReturn(
        'so_seed1',
        reason: 'expired',
        items: [(productId: 'detergent', qty: 1)],
      )).dataOrNull!;
      now = now.add(const Duration(seconds: 20));
      final rejected = (await repo.returnOf(r.id)).dataOrNull!;
      expect(rejected.status, 'rejected');
      expect(rejected.canEscalate, isTrue);
      expect(rejected.shopReason, isNotNull);
      final esc = (await repo.escalateReturn(r.id, note: 'Sealed')).dataOrNull!;
      expect(esc.status, 'escalated');
      expect(esc.escalated, isTrue);
      expect((await repo.returns(tab: 'open')).dataOrNull, hasLength(1));
    });
  });
}
