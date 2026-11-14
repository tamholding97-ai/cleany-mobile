import 'dart:async';
import 'dart:math';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../../core/utils/i18n.dart' show Fmt;
import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';
import '../sample/sample_shop_catalog.dart';

/// `addresses` for the demo customer: Noor's two saved places from
/// `server/seed.js`. Round 3 replaces them with the customer's saved list.
const shopSampleAddresses = <ShopAddress>[
  ShopAddress(
    id: 'a_home',
    kind: 'home',
    propertyType: 'apartment',
    area: 'pearl',
    zone: '66',
    street: '360',
    building: '12',
    buildingName: 'Porto Arabia, Tower 12',
    unit: '1504',
    isDefault: true,
  ),
  ShopAddress(
    id: 'a_office',
    kind: 'work',
    propertyType: 'office',
    area: 'lusail',
    zone: '69',
    street: '301',
    building: '18',
    buildingName: 'Marina District, Tower 18',
    unit: '1802',
  ),
];

/// Looks up a booking an order is coming with: null when it's gone.
typedef ShopVisitLookup = ShopVisit? Function(String bookingId);

const _packAfter = Duration(seconds: 40);
const _deliverAfter = Duration(minutes: 80);
const _demoCustomer = 'u_1';

num _r2(num v) => (v * 100).round() / 100;

class _Item {
  _Item(this.id, this.qty);

  final String id;
  int qty;
}

/// Mirrors the prototype's `server/shop.js`: the catalogue's prices and
/// stock, one cart per customer or guest device, the delivery windows,
/// placing once per Idempotency-Key, cancelling with a refund, and the
/// demo warehouse moving an order along. In memory.
class SampleShopRepository implements ShopRepository {
  SampleShopRepository({
    DateTime Function()? clock,
    Future<void> Function(int minMs, int maxMs)? delay,
    this.nextVisit,
    this.visitLookup,
  }) : _now = clock ?? DateTime.now,
       _delay = delay ?? sampleDelay {
    for (final p in shopProducts) {
      _stock[p.id] = p.stock;
    }
    _seedDemoOrder();
  }

  final DateTime Function() _now;
  final Future<void> Function(int, int) _delay;
  final ShopVisit? Function()? nextVisit;
  final ShopVisitLookup? visitLookup;

  final _random = Random();
  final _stock = <String, int>{};
  final _carts = <String, List<_Item>>{};
  final _orders = <_Order>[];
  final _events = StreamController<ShopOrderEvent>.broadcast();
  int _seq = 141;
  int _receipt = 22140;
  String? _customer;

  static const _settings = ShopSettings(
    fee: ShopRules.fee,
    freeOver: ShopRules.freeOver,
    maxPerProduct: ShopRules.maxQty,
  );

  @override
  Stream<ShopOrderEvent> get events => _events.stream;

  @override
  bool get supportsOnlinePayment => true;

  // ---------------------------------------------------------- time
  static String _dayOf(DateTime t) {
    final d = Fmt.qatar(t);
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  static DateTime _at(String day, int minutes) {
    final p = day.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]).add(Duration(minutes: minutes - 180));
  }

  static String _addDays(String day, int n) {
    final p = day.split('-').map(int.parse).toList();
    final d = DateTime.utc(p[0], p[1], p[2] + n);
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  static int _weekday(String day) {
    final p = day.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]).weekday;
  }

  /// `windowsAt`: the next seven days' windows; each closes two hours
  /// before it starts; Fridays from 2 PM. A day with none open is left out.
  static List<DeliveryDay> windowsAt(DateTime t) {
    final today = _dayOf(t);
    final out = <DeliveryDay>[];
    for (var i = 0; i < ShopRules.days; i++) {
      final day = _addDays(today, i);
      final fri = _weekday(day) == DateTime.friday;
      final slots = [
        for (final w in shopWindows)
          _slot(day, w, t, fri && w.from < ShopRules.fridayFrom),
      ];
      if (slots.any((s) => s.open)) {
        out.add(DeliveryDay(day: day, slots: slots));
      }
    }
    return out;
  }

  static DeliverySlot _slot(
    String day,
    ({String id, int from, int to}) w,
    DateTime t,
    bool friday,
  ) {
    final from = _at(day, w.from);
    final open = !friday && from.difference(t).inMinutes >= ShopRules.cutoffMin;
    return DeliverySlot(
      id: w.id,
      from: from,
      to: _at(day, w.to),
      open: open,
      why: friday ? SlotClosed.friday : (open ? null : SlotClosed.closed),
    );
  }

  ({String day, DeliverySlot slot})? _firstOpen(DateTime t, [String? fromDay]) {
    for (final d in windowsAt(t)) {
      if (fromDay != null && d.day.compareTo(fromDay) < 0) continue;
      for (final s in d.slots) {
        if (s.open) return (day: d.day, slot: s);
      }
    }
    return null;
  }

  DeliverySlot? _findSlot(DateTime t, String day, String id) {
    for (final d in windowsAt(t)) {
      if (d.day == day) return d.slotOf(id);
    }
    return null;
  }

  /// `nextVisitOf`: confirmed, at least three hours away, within 7 days.
  ShopVisit? _visitAt(DateTime t) {
    if (_customer == null) return null;
    final v = nextVisit?.call();
    if (v == null || !const {'confirmed', 'assigned'}.contains(v.status)) {
      return null;
    }
    final away = v.from.difference(t);
    if (away.inMinutes < ShopRules.visitCutoffMin) return null;
    if (away > const Duration(days: ShopRules.days)) return null;
    return v;
  }

  // ---------------------------------------------------------- stock, carts
  int _leftOf(String id) => max(0, _stock[id] ?? 0);

  static StockState stockState(int left) => left <= 0
      ? StockState.out
      : left <= ShopRules.lowStock
      ? StockState.low
      : StockState.inStock;

  static num feeFor(ShopSettings s, num subtotal, {required bool visit}) {
    if (visit || subtotal <= 0) return 0;
    final over = s.freeOver ?? ShopRules.freeOver;
    return subtotal >= over ? 0 : s.fee ?? ShopRules.fee;
  }

  ShopProduct? _view(String id) {
    for (final p in shopProducts) {
      if (p.id == id) return _toEntity(p);
    }
    return null;
  }

  ShopProduct _toEntity(ShopSeedProduct p) {
    final left = _leftOf(p.id);
    return ShopProduct(
      id: p.id,
      category: p.category,
      art: p.art,
      name: p.name,
      size: p.size,
      price: p.price,
      left: left,
      state: stockState(left),
      rating: p.rating,
      reviews: p.reviews,
      desc: p.desc,
      how: p.how,
      best: p.best,
      team: p.team,
    );
  }

  String get _cartKey => _customer == null ? 'guest' : 'c:$_customer';
  List<_Item> get _cartItems => _carts[_cartKey] ?? const [];

  List<CartLine> get _lines => [
    for (final x in _cartItems)
      if (_view(x.id) case final p?)
        CartLine(
          product: p,
          qty: x.qty,
          price: p.price,
          total: _r2(p.price * x.qty),
          left: p.left,
        ),
  ];

  ShopCart _totals(List<CartLine> lines, {bool visit = false}) {
    final subtotal = _r2(lines.fold<num>(0, (s, l) => s + l.total));
    final fee = feeFor(_settings, subtotal, visit: visit);
    return ShopCart(
      lines: lines,
      count: lines.fold(0, (s, l) => s + l.qty),
      subtotal: subtotal,
      fee: fee,
      total: _r2(subtotal + fee),
      freeOver: _settings.freeOver,
      baseFee: _settings.fee,
      toFree: subtotal > 0 && subtotal < ShopRules.freeOver
          ? _r2(ShopRules.freeOver - subtotal)
          : 0,
    );
  }

  /// `adoptGuestCart`: same products add up, capped by the stock.
  void _adoptGuestCart(String customer) {
    final guest = _carts['guest'];
    if (guest == null || guest.isEmpty) return;
    final mine = _carts['c:$customer'] ??= [];
    for (final g in guest) {
      final cap = min(ShopRules.maxQty, max(_leftOf(g.id), 0));
      final x = mine.where((m) => m.id == g.id).firstOrNull;
      if (x != null) {
        x.qty = min(cap, x.qty + g.qty);
      } else if (cap > 0) {
        mine.add(_Item(g.id, min(cap, g.qty)));
      }
    }
    mine.removeWhere((x) => x.qty <= 0);
    _carts['guest'] = [];
  }

  // ---------------------------------------------------------- the API
  @override
  Future<ApiResult<void>> sessionChanged(String? customerId) async {
    if (customerId != null && customerId != _customer) {
      _adoptGuestCart(customerId);
    }
    _customer = customerId;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<List<ShopProduct>>> categoryProducts(String category) async {
    await _delay(30, 80);
    final all = [for (final p in shopProducts) _toEntity(p)];
    return ApiResult.success([
      for (final p in all)
        if (category == 'all' ||
            (category == 'best' ? p.best : p.category == category))
          p,
    ]);
  }

  @override
  Future<ApiResult<ShopCatalog>> catalog() async {
    await _delay(30, 80);
    _tick();
    ShopTints.put(shopCategories);
    return ApiResult.success(
      ShopCatalog(
        categories: shopCategories,
        products: [for (final p in shopProducts) _toEntity(p)],
        settings: _settings,
        open: true,
      ),
    );
  }

  @override
  Future<ApiResult<ShopProduct>> product(String id) async {
    await _delay(30, 80);
    final p = _view(id);
    return p == null
        ? ApiResult.error(sampleError('not_found'))
        : ApiResult.success(p);
  }

  @override
  Future<ApiResult<ShopCart>> cart() async {
    await _delay(30, 80);
    return ApiResult.success(_totals(_lines));
  }

  @override
  Future<ApiResult<ShopCart>> setQty(String id, int qty) async {
    await _delay(160, 360);
    return _setQty(id, qty);
  }

  @override
  Future<ApiResult<ShopCart>> add(String id, int n) async {
    await _delay(160, 360);
    final have = _cartItems.where((x) => x.id == id).firstOrNull?.qty ?? 0;
    return _setQty(id, have + n);
  }

  ApiResult<ShopCart> _setQty(String id, int n) {
    if (_view(id) == null) return ApiResult.error(sampleError('not_found'));
    if (n < 0 || n > ShopRules.maxQty) {
      return ApiResult.error(sampleError('max_qty', {'max': ShopRules.maxQty}));
    }
    final left = _leftOf(id);
    if (n > left) {
      return ApiResult.error(sampleError('out_of_stock', {'left': left}));
    }
    final cart = _carts[_cartKey] ??= [];
    cart.removeWhere((x) => x.id == id && n <= 0);
    final x = cart.where((l) => l.id == id).firstOrNull;
    if (n > 0) {
      if (x != null) {
        x.qty = n;
      } else {
        cart.add(_Item(id, n));
      }
    }
    return ApiResult.success(_totals(_lines));
  }

  @override
  Future<ApiResult<DeliveryOptions>> delivery() async {
    await _delay(30, 80);
    _tick();
    final t = _now();
    return ApiResult.success(
      DeliveryOptions(days: windowsAt(t), visit: _visitAt(t)),
    );
  }

  @override
  Future<ApiResult<ShopCart>> quote({required bool visit}) async {
    await _delay(30, 80);
    return ApiResult.success(_totals(_lines, visit: visit));
  }

  @override
  Future<ApiResult<String>> place(PlaceOrderRequest r) async {
    await _delay(700, 1100);
    final me = _customer;
    if (me == null) return ApiResult.error(sampleError('signed_out'));
    if (r.idempotencyKey.isEmpty) {
      return ApiResult.error(sampleValidation({'idem': 'required'}));
    }
    final dup = _orders
        .where((o) => o.idem == r.idempotencyKey && o.userId == me)
        .firstOrNull;
    if (dup != null) return ApiResult.success(dup.value.id);

    if (!ShopPay.all.contains(r.payMethod)) {
      return ApiResult.error(sampleValidation({'payMethod': 'invalid'}));
    }
    final t = _now();
    final lines = _lines;
    if (lines.isEmpty) return ApiResult.error(sampleError('cart_empty'));
    if (lines.any((l) => l.qty > l.left)) {
      return ApiResult.error(sampleError('out_of_stock'));
    }

    final OrderDelivery del;
    final ShopAddress addr;
    switch (r.delivery) {
      case VisitChoice(:final bookingId):
        final v = _visitAt(t);
        if (v == null || v.bookingId != bookingId) {
          return ApiResult.error(sampleError('visit_unavailable'));
        }
        del = OrderDelivery(
          isVisit: true,
          bookingId: v.bookingId,
          bookingRef: v.ref,
          from: v.from,
          to: v.to,
          fee: 0,
        );
        addr = v.address;
      case WindowChoice(:final day, :final slot):
        final s = _findSlot(t, day, slot);
        if (s == null) return ApiResult.error(sampleError('window_closed'));
        final a = r.address;
        if (a == null) return ApiResult.error(sampleError('no_address'));
        if (!shopAreas.containsKey(a.area)) {
          return ApiResult.error(sampleError('outside_area'));
        }
        del = OrderDelivery(
          isVisit: false,
          day: day,
          slot: s.id,
          from: s.from,
          to: s.to,
          fee: feeFor(_settings, _totals(lines).subtotal, visit: false),
        );
        addr = a;
    }

    final tot = _totals(lines, visit: del.isVisit);
    if ((r.expectTotal - tot.total).abs() > 0.004) {
      return ApiResult.error(
        sampleError('price_changed', {'total': tot.total}),
      );
    }

    var pay = OrderPayment(
      method: r.payMethod,
      status: 'due',
      amount: tot.total,
    );
    if (r.payMethod == ShopPay.online) {
      final digits = (r.card?.number ?? '').replaceAll(RegExp(r'\D'), '');
      if (digits.length < 15) {
        return ApiResult.error(sampleError('card_invalid'));
      }
      if (digits.endsWith('0002')) {
        return ApiResult.error(sampleError('card_declined'));
      }
      final brand = digits.startsWith('4')
          ? 'Visa'
          : digits.startsWith('5')
          ? 'Mastercard'
          : 'Card';
      pay = OrderPayment(
        method: r.payMethod,
        status: 'paid',
        amount: tot.total,
        txn: 'TXN-${_randomId(8).toUpperCase()}',
        cardBrand: brand,
        cardLast4: digits.substring(digits.length - 4),
        paidAt: t,
        receiptNo: 'RC-${_receipt++}',
      );
    }

    for (final l in lines) {
      _stock[l.id] = _leftOf(l.id) - l.qty;
    }
    final order = ShopOrder(
      id: 'so_${_randomId(6)}${t.millisecondsSinceEpoch.toRadixString(36).substring(4)}',
      ref: 'CS-${Fmt.qatar(t).year}-${'${_seq++}'.padLeft(4, '0')}',
      items: [
        for (final l in lines)
          OrderItem(
            id: l.id,
            category: l.product.category,
            art: l.product.art,
            name: l.product.name,
            size: l.product.size,
            price: l.price,
            qty: l.qty,
            total: l.total,
          ),
      ],
      subtotal: tot.subtotal,
      fee: tot.fee,
      total: tot.total,
      delivery: del,
      address: addr,
      payment: pay,
      status: ShopStatus.confirmed,
      history: [OrderStep(status: ShopStatus.confirmed, at: t, by: 'customer')],
      placedAt: t,
    );
    _orders.insert(0, _Order(idem: r.idempotencyKey, userId: me, value: order));
    _carts[_cartKey] = [];
    _events.add(ShopOrderEvent(kind: 'shop_placed', order: order));
    return ApiResult.success(order.id);
  }

  String _randomId(int n) {
    const chars = '0123456789abcdefghijklmnopqrstuvwxyz';
    return String.fromCharCodes(
      List.generate(n, (_) => chars.codeUnitAt(_random.nextInt(chars.length))),
    );
  }

  @override
  Future<ApiResult<List<ShopOrder>>> orders() async {
    await _delay(30, 80);
    _tick();
    final me = _customer;
    return ApiResult.success(
      me == null
          ? const []
          : [
              for (final o in _orders)
                if (o.userId == me) o.value,
            ],
    );
  }

  /// [orders] is every order: no further pages.
  @override
  Future<ApiResult<Paged<ShopOrder>>> ordersPage(int page) async {
    if (page == 1) {
      return (await orders()).map(
        (all) => Paged(items: all, total: all.length, page: 1, hasMore: false),
      );
    }
    return ApiResult.success(
      Paged(items: const [], total: 0, page: page, hasMore: false),
    );
  }

  _Order? _mine(String id) => _orders
      .where((o) => o.value.id == id && o.userId == _customer)
      .firstOrNull;

  @override
  Future<ApiResult<ShopOrder>> order(String id) async {
    await _delay(30, 80);
    _tick();
    final o = _mine(id);
    return o == null
        ? ApiResult.error(sampleError('not_found'))
        : ApiResult.success(o.value);
  }

  @override
  Future<ApiResult<ShopOrder>> cancel(String id) async {
    await _delay(400, 800);
    _tick();
    if (_customer == null) return ApiResult.error(sampleError('signed_out'));
    final o = _mine(id);
    if (o == null) return ApiResult.error(sampleError('not_found'));
    if (o.value.status == ShopStatus.cancelled) {
      return ApiResult.success(o.value);
    }
    if (o.value.status != ShopStatus.confirmed) {
      return ApiResult.error(sampleError('too_late'));
    }
    for (final x in o.value.items) {
      _stock[x.id] = _leftOf(x.id) + x.qty;
    }
    final t = _now();
    final paid = o.value.payment.status == 'paid';
    o.value = o.value.copyWith(
      status: ShopStatus.cancelled,
      cancelledAt: t,
      history: [
        ...o.value.history,
        OrderStep(status: ShopStatus.cancelled, at: t, by: 'customer'),
      ],
      payment: paid
          ? o.value.payment.copyWith(status: 'refunded', refundedAt: t)
          : o.value.payment.copyWith(status: 'void'),
    );
    _events.add(ShopOrderEvent(kind: 'shop_cancelled', order: o.value));
    return ApiResult.success(o.value);
  }

  @override
  Future<ApiResult<BuyAgainResult>> buyAgain(String id) async {
    await _delay(200, 400);
    if (_customer == null) return ApiResult.error(sampleError('signed_out'));
    final o = _mine(id);
    if (o == null) return ApiResult.error(sampleError('not_found'));
    final cart = _carts[_cartKey] ??= [];
    var added = 0;
    final skipped = <String>[];
    for (final x in o.value.items) {
      final have = cart.where((l) => l.id == x.id).firstOrNull;
      final cap = min(ShopRules.maxQty, _leftOf(x.id));
      final want = min(cap, (have?.qty ?? 0) + x.qty);
      if (want <= (have?.qty ?? 0)) {
        skipped.add(x.id);
        continue;
      }
      added += want - (have?.qty ?? 0);
      if (have != null) {
        have.qty = want;
      } else {
        cart.add(_Item(x.id, want));
      }
    }
    return ApiResult.success(BuyAgainResult(added: added, skipped: skipped));
  }

  // ---------------------------------------------------------- the order moves on
  /// The next automatic step: `nextAuto`. Status `moved` when its visit
  /// is gone, null when nothing is due.
  ({String status, DateTime at})? _nextAuto(ShopOrder o, DateTime t) {
    if (!o.isLive) return null;
    if (o.isVisit) {
      final lookup = visitLookup;
      final packAt = o.placedAt.add(_packAfter);
      if (lookup == null) {
        // No bookings wired yet: only the warehouse step is known.
        return o.status == ShopStatus.confirmed && !t.isBefore(packAt)
            ? (status: ShopStatus.packed, at: packAt)
            : null;
      }
      final b = lookup(o.delivery.bookingId ?? '');
      if (b == null || b.status == 'cancelled' || b.status == 'unable') {
        return (status: 'moved', at: t);
      }
      if (o.status == ShopStatus.confirmed && !t.isBefore(packAt)) {
        return (status: ShopStatus.packed, at: packAt);
      }
      if (o.status == ShopStatus.packed &&
          (b.status == 'in_progress' || b.status == 'completed')) {
        return (status: ShopStatus.out, at: b.startedAt ?? t);
      }
      if (o.status == ShopStatus.out && b.status == 'completed') {
        return (status: ShopStatus.delivered, at: b.completedAt ?? t);
      }
      return null;
    }
    final packAt = o.placedAt.add(_packAfter);
    if (o.status == ShopStatus.confirmed && !t.isBefore(packAt)) {
      return (status: ShopStatus.packed, at: t.isBefore(packAt) ? t : packAt);
    }
    if (o.status == ShopStatus.packed && !t.isBefore(o.delivery.from)) {
      return (status: ShopStatus.out, at: o.delivery.from);
    }
    final a = o.delivery.from.add(_deliverAfter);
    final b = o.delivery.to.subtract(const Duration(minutes: 10));
    final due = a.isBefore(b) ? a : b;
    if (o.status == ShopStatus.out && !t.isBefore(due)) {
      return (status: ShopStatus.delivered, at: due);
    }
    return null;
  }

  static const _notes = {
    ShopStatus.packed: 'shop_packed',
    ShopStatus.out: 'shop_out',
    ShopStatus.delivered: 'shop_delivered',
  };

  /// `tick`, run on every read so an order is always current.
  void _tick() {
    final t = _now();
    for (final o in _orders) {
      final v = o.value;
      final lookup = visitLookup;
      if (v.isVisit && v.isLive && lookup != null) {
        final b = lookup(v.delivery.bookingId ?? '');
        if (b != null &&
            const {'confirmed', 'assigned', 'in_progress'}.contains(b.status) &&
            (b.from != v.delivery.from || b.to != v.delivery.to)) {
          o.value = v.copyWith(
            delivery: v.delivery.copyWith(from: b.from, to: b.to),
          );
        }
      }
      ShopOrder? reached;
      String? kind;
      for (var i = 0; i < 4; i++) {
        final n = _nextAuto(o.value, t);
        if (n == null) break;
        if (n.status == 'moved') {
          final slot = _firstOpen(t, _addDays(_dayOf(t), 1)) ?? _firstOpen(t);
          if (slot == null) break;
          final was = o.value.delivery.bookingRef;
          o.value = o.value.copyWith(
            status: o.value.status == ShopStatus.out
                ? ShopStatus.packed
                : o.value.status,
            delivery: OrderDelivery(
              isVisit: false,
              day: _dayOf(slot.slot.from),
              slot: slot.slot.id,
              from: slot.slot.from,
              to: slot.slot.to,
              fee: 0,
              movedFrom: was,
            ),
          );
          _events.add(ShopOrderEvent(kind: 'shop_moved', order: o.value));
          reached = null;
          break;
        }
        final x = o.value;
        o.value = x.copyWith(
          status: n.status,
          history: [
            ...x.history,
            OrderStep(status: n.status, at: n.at, by: 'cleany'),
          ],
        );
        if (n.status == ShopStatus.delivered) _onDelivered(o, n.at);
        reached = o.value;
        kind = _notes[n.status];
      }
      if (reached != null && kind != null) {
        _events.add(ShopOrderEvent(kind: kind, order: reached));
      }
    }
  }

  void _onDelivered(_Order o, DateTime at) {
    final v = o.value;
    o.value = v.copyWith(
      deliveredAt: at,
      payment: v.payment.status == 'due'
          ? v.payment.copyWith(
              status: 'collected',
              paidAt: at,
              receiptNo: 'RC-${_receipt++}',
            )
          : v.payment,
    );
  }

  /// `seedShop`: one delivered order for the demo customer.
  void _seedDemoOrder() {
    final now = _now();
    final day = _addDays(_dayOf(now), -12);
    final placedAt = _at(day, 9 * 60 + 40);
    final from = _at(_addDays(day, 1), 10 * 60);
    OrderItem item(String id, int qty) {
      final p = shopProducts.firstWhere((x) => x.id == id);
      return OrderItem(
        id: id,
        category: p.category,
        art: p.art,
        name: p.name,
        size: p.size,
        price: p.price,
        qty: qty,
        total: _r2(p.price * qty),
      );
    }

    final items = [item('detergent', 1), item('cloths', 1)];
    final subtotal = _r2(items.fold<num>(0, (s, x) => s + x.total));
    final fee = feeFor(_settings, subtotal, visit: false);
    final doneAt = from.add(const Duration(minutes: 75));
    _orders.add(
      _Order(
        idem: 'seed-1',
        userId: _demoCustomer,
        value: ShopOrder(
          id: 'so_seed1',
          ref: 'CS-${Fmt.qatar(placedAt).year}-0140',
          items: items,
          subtotal: subtotal,
          fee: fee,
          total: _r2(subtotal + fee),
          delivery: OrderDelivery(
            isVisit: false,
            day: _addDays(day, 1),
            slot: 'w10',
            from: from,
            to: from.add(const Duration(hours: 4)),
            fee: fee,
          ),
          address: shopSampleAddresses.first,
          payment: OrderPayment(
            method: ShopPay.cash,
            status: 'collected',
            amount: _r2(subtotal + fee),
            paidAt: doneAt,
            receiptNo: 'RC-22108',
          ),
          status: ShopStatus.delivered,
          history: [
            OrderStep(
              status: ShopStatus.confirmed,
              at: placedAt,
              by: 'customer',
            ),
            OrderStep(
              status: ShopStatus.packed,
              at: placedAt.add(const Duration(hours: 3)),
              by: 'cleany',
            ),
            OrderStep(
              status: ShopStatus.out,
              at: from.add(const Duration(minutes: 5)),
              by: 'cleany',
            ),
            OrderStep(status: ShopStatus.delivered, at: doneAt, by: 'cleany'),
          ],
          placedAt: placedAt,
          deliveredAt: doneAt,
        ),
      ),
    );
  }
}

class _Order {
  _Order({required this.idem, required this.userId, required this.value});

  final String idem, userId;
  ShopOrder value;
}
