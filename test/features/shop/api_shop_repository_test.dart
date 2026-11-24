import 'dart:convert';
import 'dart:io';

import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements ShopRemoteDataSource {}

/// Real replies from app-api.cleany.qa (12 Nov 2026).
final Map<String, dynamic> _live = jsonDecode(
  File('test/fixtures/api/app_live_2026-11-12.json').readAsStringSync(),
) as Map<String, dynamic>;

Map<String, dynamic> _data(String k) =>
    (_live[k] as Map<String, dynamic>)['data'] as Map<String, dynamic>;

// The spec's examples (`docs/api/app-api.openapi.json`).
const _cart = {
  'lines': [
    {
      'id': 'p1',
      'category': 'kitchen_care',
      'name': 'All-Purpose Degreaser',
      'size': '750 ml',
      'price': 18,
      'stock': {'state': 'low', 'left': 3},
      'bestSeller': true,
      'photo': {'small': 's', 'medium': 'https://x/m.webp', 'large': 'l'},
      'qty': 2,
      'total': 36,
      'short': false,
    },
  ],
  'count': 2,
  'subtotal': 36,
  'fee': 10,
  'total': 46,
  'freeOver': 150,
  'freeAll': false,
  'toFree': 114,
};

const _order = {
  'id': 'o1',
  'ref': 'CS-2026-0141',
  'status': 'out_for_delivery',
  'delivery': {
    'type': 'window',
    'day': '2026-11-21',
    'slot': 'w14',
    'label': 'Sat 21 Nov, 2 PM–6 PM',
    'visit': null,
  },
  'address': {
    'street': 'Al Sadd St',
    'area': {'key': 'al_sadd', 'name': 'Al Sadd'},
  },
  'itemCount': 2,
  'subtotal': 36,
  'fee': 10,
  'total': 46,
  'payment': {'method': 'cash', 'status': 'due'},
  'driver': {'name': 'Rashid', 'phone': '+974 5550 1201', 'plate': '123456'},
  'tracking': {'phase': 'driving', 'progress': 0.5, 'etaMin': 30},
  'times': {
    'placed': '2026-11-20T08:00:00.000Z',
    'packed': '2026-11-21T09:00:00.000Z',
    'out': '2026-11-21T11:30:00.000Z',
    'delivered': null,
    'cancelled': null,
  },
  'can': {'cancel': false, 'buyAgain': false},
  'items': [
    {
      'productId': 'p1',
      'name': 'All-Purpose Degreaser',
      'size': '750 ml',
      'price': 18,
      'qty': 2,
      'total': 36,
      'photo': null,
    },
  ],
};

void main() {
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  test('the live catalogue maps onto the Shop\'s', () {
    final c = shopCatalogFromJson(_data('shop'));
    expect(c.open, isTrue);
    expect(c.categories.map((x) => x.key), [
      'solutions',
      'laundry',
      'kitchen',
      'tools',
      'fragrance',
      'bathroom',
    ]);
    expect(c.categories.first.name.en, 'Cleaning Solutions');
    // The category's own tint; none in this reply: the paper (styling),
    // not the sample's.
    expect(c.categories.first.tint1, 0xFFF1ECE4);
    expect(c.products.length, 18);
    expect(c.settings.fee, 10);
    expect(c.settings.freeOver, 150);
    final spray = c.productOf('aa69199e-cc65-458b-891a-159e3e69d217')!;
    expect(spray.category, 'solutions');
    expect(spray.state, StockState.low);
    expect(spray.left, 3);
    expect(spray.art, 'disinfectant');
    expect(spray.reviews, 0);
    final cleaner = c.productOf('c1266863-4dcc-4069-833a-952ac0469cb7')!;
    expect(cleaner.state, StockState.inStock);
    expect(cleaner.left, greaterThan(10));
    expect(cleaner.best, isTrue);
    expect(cleaner.photo, isNull);
  });

  test('in Arabic too: names as sent, every product has a drawing', () {
    final c = shopCatalogFromJson(_data('shop_ar'));
    expect(c.categories.first.name.ar, 'محاليل التنظيف');
    const arts = {
      'degreaser', 'surface', 'glass', 'disinfectant', 'detergent', //
      'softener', 'stain', 'dish', 'kitchen', 'cloths', 'brush', 'sponge',
      'roomspray', 'diffuser', 'candle', 'toilet', 'bathroom', 'wipes', 'bag',
    };
    final en = shopCatalogFromJson(_data('shop'));
    for (final p in c.products) {
      expect(arts, contains(p.art), reason: p.name.ar);
      // The same drawing whatever the language.
      expect(p.art, en.productOf(p.id)?.art, reason: p.name.ar);
    }
  });

  test('a product brings its description and how to use', () {
    final p = shopProductFromJson(_data('product'));
    expect(p.desc.en, 'Kills 99.9% of germs on hard surfaces.');
    expect(p.how.en, startsWith('Spray 20 cm away'));
  });

  test('delivery times are Qatar times; shut days are left out', () {
    final d = deliveryFromJson(_data('delivery'));
    // 12 Nov: every window past.
    expect(d.days.first.day, '2026-11-13');
    final fri = d.days.first;
    expect(fri.slots.first.open, isFalse);
    expect(fri.slots.first.why, SlotClosed.friday);
    expect(fri.firstOpen?.id, 'w14');
    expect(fri.firstOpen?.from, DateTime.utc(2026, 11, 13, 11));
    expect(fri.firstOpen?.to, DateTime.utc(2026, 11, 13, 15));
    expect(d.visit, isNull);
  });

  test('the next visit comes from the bookings when the app has it', () {
    final d = deliveryFromJson({
      'days': const [],
      'visit': {
        'bookingId': 'b1',
        'ref': 'CLN-40012',
        'startAt': '2026-11-15T05:00:00.000Z',
      },
    }, known: (_) => null);
    expect(d.visit?.bookingId, 'b1');
    expect(d.visit?.from, DateTime.utc(2026, 11, 15, 5));
    // No `endAt`: the start, not a length of the app's own.
    expect(d.visit?.to, DateTime.utc(2026, 11, 15, 5));
  });

  test('settings: the server\'s fee, free-over and limit, none made up', () {
    final c = shopCatalogFromJson({
      'settings': {'fee': 12, 'freeOver': 200, 'maxPerProduct': 6},
    });
    expect(c.settings.fee, 12);
    expect(c.settings.freeOver, 200);
    expect(c.settings.maxPerProduct, 6);
    expect(c.settings.cap(3), 3);
    expect(c.settings.cap(999), 6);

    final none = shopCatalogFromJson(const {});
    expect(none.settings.fee, isNull);
    expect(none.settings.freeOver, isNull);
    expect(none.settings.maxPerProduct, isNull);
    expect(none.settings.cap(8), 8);

    final cart = shopCartFromJson(const {'lines': [], 'subtotal': 0});
    expect(cart.freeOver, isNull);
    expect(cart.baseFee, isNull);
  });

  test('the cart and an order map from the spec\'s examples', () {
    final cart = shopCartFromJson(_cart);
    expect(cart.count, 2);
    expect(cart.lines.single.product.category, 'kitchen');
    expect(cart.lines.single.product.photo, 'https://x/m.webp');
    expect(cart.lines.single.total, 36);
    expect(cart.fee, 10);
    expect(cart.toFree, 114);

    final o = shopOrderFromJson(_order, slots: {'w14': ('14:00', '18:00')});
    expect(o.ref, 'CS-2026-0141');
    expect(o.status, ShopStatus.out);
    expect(o.isLive, isTrue);
    expect(o.canCancel, isFalse);
    expect(o.items.single.qty, 2);
    expect(o.itemCount, 2);
    expect(o.delivery.isVisit, isFalse);
    expect(o.delivery.from, DateTime.utc(2026, 11, 21, 11));
    expect(o.delivery.to, DateTime.utc(2026, 11, 21, 15));
    expect(o.address.area, 'sadd');
    expect(o.payment.method, ShopPay.cash);
    expect(o.payment.amount, 46);
    expect(o.history.map((h) => h.status), [
      ShopStatus.placed,
      ShopStatus.packed,
      ShopStatus.out,
    ]);
  });

  test('placing: the body has the delivery, address and total', () {
    const window = PlaceOrderRequest(
      idempotencyKey: 'k1',
      delivery: WindowChoice(day: '2026-11-21', slot: 'w14'),
      address: ShopAddress(
        id: 'a1',
        kind: 'home',
        propertyType: 'apartment',
        area: 'sadd',
      ),
      payMethod: ShopPay.cash,
      expectTotal: 46,
    );
    expect(ApiShopRepository.placeBody(window), {
      'delivery': {'type': 'window', 'day': '2026-11-21', 'slot': 'w14'},
      'addressId': 'a1',
      'payMethod': 'cash',
      'expectTotal': 46,
    });
    const visit = PlaceOrderRequest(
      idempotencyKey: 'k2',
      delivery: VisitChoice(bookingId: 'b1'),
      payMethod: ShopPay.cardOnDelivery,
      expectTotal: 36,
    );
    expect(ApiShopRepository.placeBody(visit), {
      'delivery': {'type': 'visit', 'bookingId': 'b1'},
      'payMethod': 'card_on_delivery',
      'expectTotal': 36,
    });
  });

  group('the repository', () {
    late _Remote remote;
    late ApiShopRepository repo;
    var language = 'en';

    setUp(() {
      language = 'en';
      remote = _Remote();
      repo = ApiShopRepository(remote, language: () => language);
    });

    tearDown(() => repo.dispose());

    test('a category asks the API with the API\'s own key', () async {
      when(
        () => remote.categoryProducts(
          category: any(named: 'category'),
          bestSeller: any(named: 'bestSeller'),
        ),
      ).thenAnswer((_) async => _data('shop'));
      final r = await repo.categoryProducts('kitchen');
      expect(r.isError, isFalse);
      verify(() => remote.categoryProducts(category: 'kitchen_care')).called(1);
      await repo.categoryProducts('best');
      verify(() => remote.categoryProducts(category: null, bestSeller: true))
          .called(1);
    });

    test('no card gateway; a guest has no orders', () async {
      expect(repo.supportsOnlinePayment, isFalse);
      final r = await repo.orders();
      expect(r.dataOrNull, isEmpty);
      verifyNever(() => remote.orders());
      final placed = await repo.place(
        const PlaceOrderRequest(
          idempotencyKey: 'k',
          delivery: VisitChoice(bookingId: 'b1'),
          payMethod: ShopPay.cash,
          expectTotal: 0,
        ),
      );
      expect(placed.isError, isTrue);
    });

    test(
      'a visit\'s quote is the server\'s; one read for the cart and times',
      () async {
        when(() => remote.cart()).thenAnswer((_) async => _cart);
        when(() => remote.delivery()).thenAnswer(
          (_) async => {
            'days': const [],
            'visit': {'bookingId': 'b1', 'startAt': '2026-11-15T05:00:00Z'},
          },
        );
        when(() => remote.quote({'type': 'visit', 'bookingId': 'b1'}))
            .thenAnswer((_) async => {..._cart, 'fee': 5, 'total': 41});
        final (cart, window, visit, _) = await (
          repo.cart(),
          repo.quote(visit: false),
          repo.quote(visit: true),
          repo.delivery(),
        ).wait;
        expect(cart.dataOrNull?.total, 46);
        expect(window.dataOrNull?.fee, 10);
        expect(visit.dataOrNull?.fee, 5);
        expect(visit.dataOrNull?.total, 41);
        verify(() => remote.cart()).called(1);
        verify(() => remote.delivery()).called(1);
      },
    );

    test('a visit quote that fails keeps the window\'s totals', () async {
      when(() => remote.cart()).thenAnswer((_) async => _cart);
      when(() => remote.delivery()).thenAnswer(
        (_) async => {
          'days': const [],
          'visit': {'bookingId': 'b1', 'startAt': '2026-11-15T05:00:00Z'},
        },
      );
      when(() => remote.quote(any())).thenThrow(
        const BadRequestException('x', errorCode: 'VISIT_UNAVAILABLE'),
      );
      final visit = await repo.quote(visit: true);
      expect(visit.dataOrNull?.fee, 10);
    });

    test('adding counts what is in the cart already', () async {
      when(() => remote.cart()).thenAnswer((_) async => _cart);
      when(() => remote.setQty('p1', 3)).thenAnswer((_) async => _cart);
      await repo.cart();
      await repo.add('p1', 1);
      verify(() => remote.setQty('p1', 3)).called(1);
    });

    test('after an order the cart starts again from empty', () async {
      when(() => remote.cart()).thenAnswer((_) async => _cart);
      when(
        () => remote.place(any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenAnswer((_) async => _order);
      when(() => remote.setQty('p1', 1)).thenAnswer((_) async => _cart);
      await repo.sessionChanged('u1');
      await repo.cart();
      final placed = await repo.place(
        const PlaceOrderRequest(
          idempotencyKey: 'k1',
          delivery: VisitChoice(bookingId: 'b1'),
          payMethod: ShopPay.cash,
          expectTotal: 0,
        ),
      );
      expect(placed.isError, isFalse);
      // Shopping again: one of p1 is one, not what the old cart held + 1.
      await repo.add('p1', 1);
      verify(() => remote.setQty('p1', 1)).called(1);
    });

    test('API codes become the Shop\'s, the message kept', () async {
      when(() => remote.setQty('p1', 5)).thenThrow(
        const BadRequestException('Only 3 left', errorCode: 'OUT_OF_STOCK'),
      );
      final r = await repo.setQty('p1', 5);
      r.when(
        success: (_) => fail('should fail'),
        error: (e) {
          expect(e.errorCode, 'out_of_stock');
          expect(e.message, 'Only 3 left');
        },
      );
      expect(shopErrorCode('PRICE_CHANGED'), 'price_changed');
      expect(shopErrorCode('WINDOW_CLOSED'), 'window_closed');
      expect(shopErrorCode('TOO_LATE'), 'too_late');
    });

    test('orders: read with their items; a new step fires an event', () async {
      await repo.sessionChanged('u_1');
      when(() => remote.delivery()).thenAnswer(
        (_) async => {
          'days': [
            {
              'day': '2026-11-21',
              'slots': [
                {'id': 'w14', 'from': '14:00', 'to': '18:00', 'open': true},
              ],
            },
          ],
        },
      );
      when(() => remote.orders()).thenAnswer(
        (_) async => [
          {..._order}..remove('items'),
        ],
      );
      when(() => remote.order('o1')).thenAnswer((_) async => _order);
      final first = await repo.orders();
      expect(first.dataOrNull?.single.items, hasLength(1));
      // The window's times are the server's (`GET /shop/delivery`).
      expect(
        first.dataOrNull?.single.delivery.to,
        DateTime.utc(2026, 11, 21, 15),
      );

      final delivered = {
        ..._order,
        'status': 'delivered',
        'times': {
          ...(_order['times']! as Map),
          'delivered': '2026-11-21T12:10:00.000Z',
        },
      };
      when(() => remote.orders()).thenAnswer(
        (_) async => [
          {...delivered}..remove('items'),
        ],
      );
      when(() => remote.order('o1')).thenAnswer((_) async => delivered);
      final events = <String>[];
      final sub = repo.events.listen((e) => events.add(e.kind));
      await repo.orders();
      await Future<void>.delayed(Duration.zero);
      expect(events, ['shop_delivered']);
      await sub.cancel();

      // Delivered and unchanged: not read again.
      clearInteractions(remote);
      await repo.orders();
      verifyNever(() => remote.order('o1'));

      // Live check 24 Nov: a return asked on the delivered order changes
      // its `returns`, not its status: read again (no "Return items"
      // after a return is under way).
      final returned = {
        ...delivered,
        'returns': {'canAsk': false, 'state': 'requested'},
      };
      when(() => remote.orders()).thenAnswer(
        (_) async => [
          {...returned}..remove('items'),
        ],
      );
      when(() => remote.order('o1')).thenAnswer((_) async => returned);
      await repo.orders();
      verify(() => remote.order('o1')).called(1);

      // QA D9: after switching language, read again (its names are in the
      // request's language), not the old language's copy.
      language = 'ar';
      await repo.orders();
      verify(() => remote.order('o1')).called(1);
    });

    test('buy again: added and skipped, the cart kept', () async {
      when(() => remote.buyAgain('o1')).thenAnswer(
        (_) async => {
          'added': ['p1'],
          'skipped': ['p2'],
          'cart': _cart,
        },
      );
      final r = await repo.buyAgain('o1');
      expect(r.dataOrNull?.added, 1);
      expect(r.dataOrNull?.skipped, ['p2']);
    });
  });

  group('order statuses (QA r4: placed crashed the tracking page)', () {
    test('placed is the first step; it can be cancelled', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'placed',
        'can': {'cancel': true, 'buyAgain': false},
      });
      expect(o.status, ShopStatus.placed);
      expect(ShopStatus.steps.first, ShopStatus.placed);
      expect(o.canCancel, isTrue);
      expect(ShopStatus.progressOf('placed'), greaterThan(0));
      expect(
        ShopStatus.progressOf('placed'),
        lessThan(ShopStatus.progressOf('confirmed')),
      );
    });

    test('an unknown status renders safely, with the server\'s label', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'on_hold',
        'statusLabel': 'On hold',
      });
      expect(ShopStatus.isKnown(o.status), isFalse);
      expect(ShopStatus.progressOf(o.status), greaterThan(0));
      expect(o.statusLabel, 'On hold');
    });

    test('the server\'s can.cancel decides', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'confirmed',
        'can': {'cancel': false},
      });
      expect(o.canCancel, isFalse);
    });
  });

  group('tracking (QA shop E2E: no driver, ETA or photos)', () {
    test('on its way: the driver and the minutes left', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'out_for_delivery',
        'driver': {'name': 'Ana Reyes', 'phone': null, 'plate': null},
        'tracking': {'phase': 'driving', 'etaMin': 14},
      });
      expect(o.driverName, 'Ana Reyes');
      expect(o.etaMin, 14);
    });

    test('delivered: the driver\'s photos, private files', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'delivered',
        'deliveryPhotos': [
          {
            'id': 'f1',
            'kind': 'image',
            'url': '/api/v1/shop/orders/o1/files/f1',
          },
          {'id': 'f2', 'url': '/api/v1/shop/orders/o1/files/f2'},
        ],
      });
      expect(o.deliveryPhotos.map((f) => f.url), [
        '/api/v1/shop/orders/o1/files/f1',
        '/api/v1/shop/orders/o1/files/f2',
      ]);
    });

    test('out for delivery: no minutes once tracking.eta has passed '
        '(QA B #12)', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'out_for_delivery',
        'driver': {'name': 'Ana Reyes'},
        'tracking': {
          'phase': 'out',
          'eta': '2026-11-15T12:00:00Z',
          'etaMin': 5,
        },
      });
      expect(o.etaAt, DateTime.utc(2026, 11, 15, 12));
      // 11 h later: stale, late.
      final later = DateTime.utc(2026, 11, 15, 23);
      expect(o.etaMinutesAt(later), isNull);
      expect(o.etaPassed(later), isTrue);
      // Before it: the minutes left.
      final before = DateTime.utc(2026, 11, 15, 11, 52);
      expect(o.etaMinutesAt(before), 8);
      expect(o.etaPassed(before), isFalse);
    });

    test('cancelled: the reason when sent; confirmed: times.accepted', () {
      final o = shopOrderFromJson({
        ..._order,
        'status': 'cancelled',
        'cancel': {'by': 'cleany', 'reason': 'Out of stock', 'at': null},
        'times': {
          ...(_order['times']! as Map),
          'accepted': '2026-11-20T09:00:00.000Z',
        },
      });
      expect(o.cancelReason, 'Out of stock');
      expect(o.timeOf(ShopStatus.confirmed), DateTime.utc(2026, 11, 20, 9));
      // C144: who cancelled it.
      expect(o.cancelledBy, 'cleany');
    });

    test('cancelled: the reason from the reply\'s history when there\'s no '
        'cancel object (A-8, CS-2026-0149 as the live reply has it)', () {
      Map<String, dynamic> cancelled(Map<String, dynamic> extra) => {
        ..._order,
        'status': 'cancelled',
        'statusLabel': 'Cancelled',
        'history': [
          {'kind': 'status', 'status': 'placed', 'at': '2026-11-15T11:53:30Z'},
          {
            'kind': 'status',
            'status': 'cancelled',
            'at': '2026-11-15T11:57:37Z',
            'by': 'you',
            ...extra,
          },
          {'kind': 'payment', 'status': 'void', 'at': '2026-11-15T11:57:37Z'},
        ],
      };
      // Today: no reason anywhere, none shown.
      expect(shopOrderFromJson(cancelled({})).cancelReason, isNull);
      expect(
        shopOrderFromJson(cancelled({'reason': 'Ordered by mistake'}))
            .cancelReason,
        'Ordered by mistake',
      );
      expect(
        shopOrderFromJson(cancelled({'note': 'Item out of stock'}))
            .cancelReason,
        'Item out of stock',
      );
    });
  });
}
