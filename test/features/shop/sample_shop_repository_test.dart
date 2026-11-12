import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/shop/data/repositories/sample_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:flutter_test/flutter_test.dart';

T _ok<T>(ApiResult<T> r) => r.when(
  success: (v) => v,
  error: (e) => fail('expected success, got ${e.errorCode}'),
);

String? _code<T>(ApiResult<T> r) =>
    r.when(success: (_) => null, error: (AppException e) => e.errorCode);

// Monday 9 Nov 2026, 07:30 in Qatar.
final _monday = DateTime.utc(2026, 11, 9, 4, 30);

void main() {
  late DateTime now;
  late SampleShopRepository repo;

  SampleShopRepository makeRepo({ShopVisit? visit, ShopVisitLookup? lookup}) =>
      SampleShopRepository(
        clock: () => now,
        delay: (a, b) async {},
        nextVisit: () => visit,
        visitLookup: lookup,
      );

  setUp(() {
    now = _monday;
    repo = makeRepo();
  });

  Future<WindowChoice> firstWindow() async {
    final d = _ok(await repo.delivery());
    return WindowChoice(
      day: d.days.first.day,
      slot: d.days.first.firstOpen!.id,
    );
  }

  Future<PlaceOrderRequest> request({
    String idem = 'k1',
    String pay = ShopPay.cash,
    ShopCard? card,
    num? total,
  }) async {
    final cart = _ok(await repo.cart());
    return PlaceOrderRequest(
      idempotencyKey: idem,
      delivery: await firstWindow(),
      payMethod: pay,
      expectTotal: total ?? cart.total,
      address: shopSampleAddresses.first,
      card: card,
    );
  }

  group('cart totals', () {
    test('adds server prices with the delivery fee', () async {
      _ok(await repo.add('degreaser', 2)); // QAR 18
      _ok(await repo.add('diffuser', 1)); // QAR 65
      final c = _ok(await repo.cart());
      expect(c.count, 3);
      expect(c.subtotal, 101);
      expect(c.fee, 10);
      expect(c.total, 111);
      expect(c.toFree, 49);
    });

    test('delivery is free from 150 of products', () async {
      _ok(await repo.add('diffuser', 2)); // 130
      expect(_ok(await repo.cart()).fee, 10);
      _ok(await repo.add('cloths', 1)); // 155
      final c = _ok(await repo.cart());
      expect(c.fee, 0);
      expect(c.toFree, 0);
      expect(c.total, 155);
    });

    test('a visit is free, whatever the amount', () async {
      _ok(await repo.add('degreaser', 1));
      expect(_ok(await repo.quote(visit: true)).fee, 0);
      expect(_ok(await repo.quote(visit: false)).fee, 10);
    });

    test('quantity 0 takes the line out', () async {
      _ok(await repo.add('degreaser', 1));
      _ok(await repo.setQty('degreaser', 0));
      expect(_ok(await repo.cart()).lines, isEmpty);
    });
  });

  group('stock limits', () {
    test('at most 10 of one product', () async {
      expect(_code(await repo.setQty('degreaser', 11)), 'max_qty');
      expect(_code(await repo.setQty('degreaser', 10)), isNull);
    });

    test('the stock caps what can be added', () async {
      final r = await repo.setQty('disinfectant', 4); // 3 left
      expect(_code(r), 'out_of_stock');
      expect(_code(await repo.add('candle', 1)), 'out_of_stock');
      expect(_code(await repo.setQty('disinfectant', 3)), isNull);
    });

    test('stock states follow the catalogue', () async {
      final c = _ok(await repo.catalog());
      expect(c.productOf('degreaser')!.state, StockState.inStock);
      expect(c.productOf('disinfectant')!.state, StockState.low);
      expect(c.productOf('candle')!.state, StockState.out);
    });

    test('a guest cart joins the customer cart, capped', () async {
      _ok(await repo.add('degreaser', 4));
      _ok(await repo.sessionChanged('u_1'));
      _ok(await repo.add('degreaser', 1));
      final c = _ok(await repo.cart());
      expect(c.qtyOf('degreaser'), 5);
      _ok(await repo.sessionChanged(null));
      expect(_ok(await repo.cart()).count, 0);
    });
  });

  group('delivery windows', () {
    test('seven days, each window closes two hours before', () async {
      final days = _ok(await repo.delivery()).days;
      expect(days, hasLength(7));
      expect(days.first.slots.map((s) => s.open), [true, true, true]);

      now = DateTime.utc(2026, 11, 9, 6, 30); // 09:30: w10 under two hours
      final after = _ok(await repo.delivery()).days.first.slots;
      expect(after.first.open, isFalse);
      expect(after.first.why, SlotClosed.closed);
      expect(after[1].open, isTrue);
    });

    test('Fridays deliver from 2 PM only', () async {
      final days = _ok(await repo.delivery()).days;
      final friday = days.firstWhere((d) => d.day == '2026-11-13');
      expect(friday.slots.first.open, isFalse);
      expect(friday.slots.first.why, SlotClosed.friday);
      expect(friday.slots[1].open, isTrue);
    });

    test('a day with nothing left open is left out', () async {
      now = DateTime.utc(2026, 11, 9, 15); // 18:00, past the last cut-off
      final days = _ok(await repo.delivery()).days;
      expect(days.first.day, '2026-11-10');
    });

    test('next visit needs three hours and within a week', () async {
      final visit = ShopVisit(
        bookingId: 'b1',
        ref: 'CL-1',
        from: now.add(const Duration(hours: 2)),
        to: now.add(const Duration(hours: 5)),
        address: shopSampleAddresses.first,
      );
      repo = makeRepo(visit: visit);
      _ok(await repo.sessionChanged('u_1'));
      expect(_ok(await repo.delivery()).visit, isNull);

      now = now.subtract(const Duration(hours: 2));
      expect(_ok(await repo.delivery()).visit, isNotNull);
    });
  });

  group('placing', () {
    setUp(() async {
      _ok(await repo.sessionChanged('u_1'));
      _ok(await repo.add('degreaser', 1));
    });

    test('numbers orders CS-YYYY-NNNN from 0141', () async {
      final id = _ok(await repo.place(await request()));
      final o = _ok(await repo.order(id));
      expect(o.ref, 'CS-2026-0141');
      expect(o.status, ShopStatus.confirmed);
      expect(o.payment.status, 'due');
      expect(_ok(await repo.cart()).count, 0);
      expect(_ok(await repo.product('degreaser')).left, 39);
    });

    test('is idempotent per key', () async {
      final req = await request();
      final a = _ok(await repo.place(req));
      final b = _ok(await repo.place(req));
      expect(a, b);
      expect(_ok(await repo.orders()).where((o) => o.id == a), hasLength(1));
      expect(_ok(await repo.product('degreaser')).left, 39);
    });

    test('a guest cannot place', () async {
      final req = await request();
      _ok(await repo.sessionChanged(null));
      expect(_code(await repo.place(req)), 'signed_out');
    });

    test('rejects a changed total and an empty cart', () async {
      expect(_code(await repo.place(await request(total: 5))), 'price_changed');
      _ok(await repo.setQty('degreaser', 0));
      expect(_code(await repo.place(await request(total: 0))), 'cart_empty');
    });

    test('checks the window and the address', () async {
      final bad = PlaceOrderRequest(
        idempotencyKey: 'x',
        delivery: const WindowChoice(day: '2026-11-13', slot: 'w10'),
        payMethod: ShopPay.cash,
        expectTotal: 28,
        address: shopSampleAddresses.first,
      );
      expect(_code(await repo.place(bad)), 'window_closed');

      final none = PlaceOrderRequest(
        idempotencyKey: 'y',
        delivery: await firstWindow(),
        payMethod: ShopPay.cash,
        expectTotal: 28,
      );
      expect(_code(await repo.place(none)), 'no_address');
    });

    test('online: approved and declined cards', () async {
      final declined = await repo.place(
        await request(
          pay: ShopPay.online,
          card: const ShopCard(number: '4000000000000002'),
        ),
      );
      expect(_code(declined), 'card_declined');

      final id = _ok(
        await repo.place(
          await request(
            pay: ShopPay.online,
            card: const ShopCard(number: '4242424242424242'),
          ),
        ),
      );
      final o = _ok(await repo.order(id));
      expect(o.payment.status, 'paid');
      expect(o.payment.cardBrand, 'Visa');
      expect(o.payment.cardLast4, '4242');
      expect(o.payment.receiptNo, startsWith('RC-'));
    });
  });

  group('the order moves on', () {
    late String id;

    setUp(() async {
      _ok(await repo.sessionChanged('u_1'));
      _ok(await repo.add('degreaser', 1));
      id = _ok(await repo.place(await request()));
    });

    test('packed after 40 s, out at the window, delivered 80 min in', () async {
      now = now.add(const Duration(seconds: 41));
      expect(_ok(await repo.order(id)).status, ShopStatus.packed);

      now = DateTime.utc(2026, 11, 9, 7); // 10:00, the window starts
      expect(_ok(await repo.order(id)).status, ShopStatus.out);

      now = DateTime.utc(2026, 11, 9, 8, 21); // 11:21
      final o = _ok(await repo.order(id));
      expect(o.status, ShopStatus.delivered);
      expect(o.payment.status, 'collected');
      expect(o.timeOf(ShopStatus.packed), isNotNull);
    });

    test('tells the customer once per step reached', () async {
      final kinds = <String>[];
      repo.events.listen((e) => kinds.add(e.kind));
      now = DateTime.utc(2026, 11, 9, 8, 21);
      _ok(await repo.order(id));
      await Future<void>.delayed(Duration.zero);
      expect(kinds, ['shop_delivered']);
    });
  });

  group('cancelling', () {
    setUp(() async {
      _ok(await repo.sessionChanged('u_1'));
      _ok(await repo.add('degreaser', 1));
    });

    test('until packed; stock returns, cash voided', () async {
      final id = _ok(await repo.place(await request()));
      final o = _ok(await repo.cancel(id));
      expect(o.status, ShopStatus.cancelled);
      expect(o.payment.status, 'void');
      expect(_ok(await repo.product('degreaser')).left, 40);
      expect(_ok(await repo.cancel(id)).status, ShopStatus.cancelled);
    });

    test('an online payment is refunded', () async {
      final id = _ok(
        await repo.place(
          await request(
            pay: ShopPay.online,
            card: const ShopCard(number: '4242424242424242'),
          ),
        ),
      );
      expect(_ok(await repo.cancel(id)).payment.status, 'refunded');
    });

    test('too late once packed', () async {
      final id = _ok(await repo.place(await request()));
      now = now.add(const Duration(seconds: 41));
      expect(_code(await repo.cancel(id)), 'too_late');
    });
  });

  group('buy again and the seed', () {
    test('the demo customer has the delivered order 0140', () async {
      _ok(await repo.sessionChanged('u_1'));
      final o = _ok(await repo.orders()).single;
      expect(o.ref, 'CS-2026-0140');
      expect(o.status, ShopStatus.delivered);
      expect(o.total, 80);
    });

    test('puts the products back, what is in stock', () async {
      _ok(await repo.sessionChanged('u_1'));
      final o = _ok(await repo.orders()).single;
      final r = _ok(await repo.buyAgain(o.id));
      expect(r.added, 2);
      expect(_ok(await repo.cart()).qtyOf('detergent'), 1);
      expect(_ok(await repo.cart()).qtyOf('cloths'), 1);
    });
  });
}
