import 'dart:async';
import 'dart:math';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../../core/utils/i18n.dart' show Bilingual, Fmt;
import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';
import '../sample/sample_shop_catalog.dart';
import '../sample/sample_shop_stores.dart';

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
    for (final st in sampleStores) {
      for (final p in st.products) {
        _stock[p.id] = p.stock;
      }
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

  String _store = 'cleany';

  @override
  String? get storeId => _store;

  @override
  void useStore(String? id) => _store = id ?? 'cleany';

  static ShopSettings _settingsOf(String store) {
    final st = sampleStore(store);
    return ShopSettings(
      fee: st.fee,
      freeOver: st.freeOver,
      maxPerProduct: ShopRules.maxQty,
    );
  }

  ShopSettings get _settings => _settingsOf(_store);

  /// The cart's shop: its first line's, or null when empty.
  String? get _cartStore =>
      _cartItems.isEmpty ? null : sampleStoreOf(_cartItems.first.id);

  /// Open now, or when it opens next (Qatar time).
  ({bool open, DateTime? opensAt, DateTime? closesAt}) _hours(
    SampleStoreSeed st,
  ) {
    final t = _now();
    final today = _dayOf(t);
    final hour = st.closedUntilHour;
    if (hour == null) {
      return (open: true, opensAt: null, closesAt: _at(today, 23 * 60));
    }
    // Closed for the day: it opens tomorrow at [hour].
    final at = _at(_addDays(today, 1), hour * 60);
    return (open: false, opensAt: at, closesAt: null);
  }

  Storefront _front(SampleStoreSeed st) {
    final h = _hours(st);
    return Storefront(
      id: st.id,
      name: st.name,
      tagline: st.tagline,
      tags: st.tags,
      rating: st.rating,
      ratingCount: st.ratingCount,
      etaMin: st.eta.$1,
      etaMax: st.eta.$2,
      deliveryFee: st.fee,
      freeOver: st.freeOver,
      minOrder: st.minOrder > 0 ? st.minOrder : null,
      open: h.open,
      opensAt: h.opensAt,
      closesAt: h.closesAt,
      brand: st.brand,
      branch: st.branch,
      distanceKm: st.distanceKm,
      offer: st.offer,
      featured: st.featured,
    );
  }

  /// The delivery address's area the shops were last read for.
  String? _area;

  @override
  Future<ApiResult<List<Storefront>>> stores({ShopAddress? address}) async {
    await _delay(120, 260);
    _area = address?.area;
    return ApiResult.success([
      for (final st in sampleStoresFor(_area)) _front(st),
    ]);
  }

  static bool _hit(String q, List<String> texts) {
    final words = q.toLowerCase().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    final hay = texts.join(' ').toLowerCase();
    return words.isNotEmpty && words.every(hay.contains);
  }

  @override
  Future<ApiResult<ShopSearchResult>?> search(
    String q, {
    String? store,
    String? category,
  }) async {
    await _delay(120, 260);
    if (q.trim().length < 2) {
      return const ApiResult.success(ShopSearchResult.empty);
    }
    final shops = <Storefront>[];
    final products = <({ShopProduct product, StoreRef? store})>[];
    final open = sampleStoresFor(_area);
    for (final st in store == null ? open : [sampleStore(store)]) {
      final front = _front(st);
      if (store == null &&
          _hit(q, [
            st.name.en,
            st.name.ar,
            st.brand,
            for (final t in st.tags) '${t.en} ${t.ar}',
          ])) {
        shops.add(front);
      }
      // A store's name: its best items come with it.
      final named = store == null && shops.any((x) => x.id == st.id);
      for (final p in st.products) {
        if (category != null && p.category != category) continue;
        if (named && (p.best || p.offer != null)) {
          products.add((product: _toEntity(p), store: front.ref));
          continue;
        }
        final cat = st.categories.where((c) => c.key == p.category).firstOrNull;
        if (_hit(q, [
          p.name.en,
          p.name.ar,
          st.also[p.id] ?? '',
          cat?.name.en ?? '',
          cat?.name.ar ?? '',
        ])) {
          products.add((product: _toEntity(p), store: front.ref));
        }
      }
    }
    ShopTints.put([for (final st in sampleStores) ...st.categories]);
    return ApiResult.success(
      ShopSearchResult(shops: shops, products: products.take(60).toList()),
    );
  }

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
    final over = s.freeOver;
    if (over != null && subtotal >= over) return 0;
    return s.fee ?? ShopRules.fee;
  }

  ShopProduct? _view(String id) {
    for (final p in sampleStore(sampleStoreOf(id)).products) {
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
      wasPrice: p.wasPrice,
      offer: p.offer,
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
          discount: offerOff(p, x.qty),
        ),
  ];

  /// What [p]'s offer takes off [qty] of it: a percentage, or every
  /// second one free.
  static num offerOff(ShopProduct p, int qty) {
    final o = p.offer;
    if (o == null || qty <= 0) return 0;
    if (o.isPct) return _r2(p.price * qty * o.value! / 100);
    if (o.isBogo) return _r2((qty ~/ 2) * p.price);
    return 0;
  }

  ShopCart _totals(List<CartLine> lines, {bool visit = false}) {
    final storeId = _cartStore;
    final st = sampleStore(storeId ?? _store);
    final settings = _settingsOf(st.id);
    final subtotal = _r2(lines.fold<num>(0, (s, l) => s + l.total));
    final discount = _r2(lines.fold<num>(0, (s, l) => s + l.discount));
    final net = _r2(subtotal - discount);
    final fee = feeFor(settings, net, visit: visit);
    final over = st.freeOver;
    return ShopCart(
      lines: lines,
      count: lines.fold(0, (s, l) => s + l.qty),
      subtotal: subtotal,
      fee: fee,
      total: _r2(net + fee),
      discount: discount,
      feeBefore: lines.isEmpty || fee > 0 || visit
          ? null
          : st.feeBefore ?? (st.fee > 0 ? st.fee : null),
      feeInfo: storeId == null || storeId == 'cleany' ? null : sampleFeeInfo,
      freeOver: settings.freeOver,
      baseFee: settings.fee,
      toFree: over != null && net > 0 && net < over && st.fee > 0
          ? _r2(over - net)
          : 0,
      store: storeId == null ? null : _front(st).ref,
      minOrder: st.minOrder > 0 ? st.minOrder : null,
    );
  }

  /// `adoptGuestCart`: same products add up, capped by the stock.
  void _adoptGuestCart(String customer) {
    final guest = _carts['guest'];
    if (guest == null || guest.isEmpty) return;
    final mine = _carts['c:$customer'] ??= [];
    // One shop per basket: the guest's, the newest, wins.
    if (mine.isNotEmpty &&
        sampleStoreOf(mine.first.id) != sampleStoreOf(guest.first.id)) {
      mine.clear();
    }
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
  Future<ApiResult<List<ShopProduct>>> categoryProducts(
    String category, {
    String sort = 'recommended',
  }) async {
    await _delay(30, 80);
    final all = [for (final p in sampleStore(_store).products) _toEntity(p)];
    final list = [
      for (final p in all)
        if (category == 'all' ||
            (category == 'best' ? p.best : p.category == category))
          p,
    ];
    return ApiResult.success(sortProducts(list, sort));
  }

  /// `sort`: the shop's order, best sellers first, by price, by name, or
  /// the newest first (as the server's GET /shop `sort`).
  static List<ShopProduct> sortProducts(List<ShopProduct> list, String sort) {
    final order = {for (var i = 0; i < list.length; i++) list[i].id: i};
    int keep(ShopProduct a, ShopProduct b) =>
        order[a.id]!.compareTo(order[b.id]!);
    final out = [...list];
    switch (sort) {
      case 'price_asc':
        out.sort((a, b) {
          final c = a.price.compareTo(b.price);
          return c != 0 ? c : keep(a, b);
        });
      case 'price_desc':
        out.sort((a, b) {
          final c = b.price.compareTo(a.price);
          return c != 0 ? c : keep(a, b);
        });
      case 'name':
        out.sort(
          (a, b) => a.name.en.toLowerCase().compareTo(b.name.en.toLowerCase()),
        );
      case 'best_sellers':
        out.sort((a, b) {
          final c = (b.best ? 1 : 0).compareTo(a.best ? 1 : 0);
          return c != 0 ? c : keep(a, b);
        });
      case 'newest':
        // The sample has no dates: the last added first.
        out.sort((a, b) => keep(b, a));
    }
    return out;
  }

  @override
  Future<ApiResult<ShopCatalog>> catalog() async {
    await _delay(30, 80);
    _tick();
    final st = sampleStore(_store);
    ShopTints.put(st.categories);
    return ApiResult.success(
      ShopCatalog(
        categories: st.categories,
        products: [for (final p in st.products) _toEntity(p)],
        settings: _settings,
        open: _hours(st).open,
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
  Future<ApiResult<ShopCart>> add(
    String id,
    int n, {
    bool replace = false,
  }) async {
    await _delay(160, 360);
    if (replace) _carts[_cartKey] = [];
    final have = _cartItems.where((x) => x.id == id).firstOrNull?.qty ?? 0;
    return _setQty(id, have + n);
  }

  ApiResult<ShopCart> _setQty(String id, int n) {
    if (_view(id) == null) return ApiResult.error(sampleError('not_found'));
    final mine = _cartStore;
    if (n > 0 && mine != null && mine != sampleStoreOf(id)) {
      return ApiResult.error(
        sampleError('cart_other_store', {'store': sampleStore(mine).name.en}),
      );
    }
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
    // Mart shops deliver now; Cleany's own in day windows.
    final store = _cartStore ?? _store;
    final st = sampleStore(store);
    final open = _hours(st).open;
    return ApiResult.success(
      DeliveryOptions(
        days: windowsAt(t),
        visit: _visitAt(t),
        now: store == 'cleany'
            ? null
            : NowDelivery(
                offered: true,
                available: open,
                etaMin: st.eta.$1,
                etaMax: st.eta.$2,
                why: open ? null : 'closed',
              ),
      ),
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
    final st = sampleStore(_cartStore ?? _store);
    if (!_hours(st).open) return ApiResult.error(sampleError('shop_closed'));
    if (_totals(lines).toMin > 0) {
      return ApiResult.error(sampleError('min_order', {'min': st.minOrder}));
    }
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
      case AsapChoice():
        final a = r.address;
        if (a == null) return ApiResult.error(sampleError('no_address'));
        del = OrderDelivery(
          isVisit: false,
          from: t.add(Duration(minutes: st.eta.$1)),
          to: t.add(Duration(minutes: st.eta.$2)),
          fee: _totals(lines).fee,
        );
        addr = a;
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
          fee: _totals(lines).fee,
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
      store: _front(st).ref,
    );
    _orders.insert(0, _Order(idem: r.idempotencyKey, userId: me, value: order));
    // An "as soon as possible" delivery runs the live demo's timeline.
    if (!order.isVisit && r.delivery is AsapChoice) _trackStart[order.id] = t;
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

  // ---------------------------------------------------------- the Mart
  @override
  Future<ApiResult<ShopMart?>> mart({ShopAddress? address}) async {
    await _delay(120, 260);
    _area = address?.area;
    final all = [for (final st in sampleStoresFor(_area)) _front(st)];
    final featured = all.where((s) => s.id == 'cleany').firstOrNull;
    final stores = [
      for (final s in all)
        if (s.id != 'cleany') s,
    ];
    return ApiResult.success(
      ShopMart(
        title: 'Cleany Mart',
        featured: featured,
        brands: [
          for (final s in stores)
            if (s.featured && s.open) s,
        ],
        stores: stores,
        openCount: stores.where((s) => s.open).length,
      ),
    );
  }

  /// Filters, search and paging done here, as the server will (C176).
  @override
  Future<ApiResult<StoresPage>> storesPage({
    ShopAddress? address,
    List<String> filters = const [],
    String? q,
    bool bigBrand = false,
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay(120, 260);
    final all = [
      for (final st in sampleStoresFor(address?.area ?? _area)) _front(st),
    ];
    final items = [
      for (final s in all)
        if ((!bigBrand || s.featured) &&
            filters.every((f) => storeMatches(s, f)) &&
            storeHas(s, q ?? ''))
          s,
    ];
    final from = (page - 1) * pageSize;
    return ApiResult.success(
      StoresPage(
        items: items.skip(from).take(pageSize).toList(),
        page: page,
        hasMore: from + pageSize < items.length,
        total: items.length,
        openCount: items.where((s) => s.open).length,
      ),
    );
  }

  @override
  Future<ApiResult<ShopCart>> clearCart() async {
    await _delay(120, 260);
    _carts[_cartKey] = [];
    return ApiResult.success(_totals(_lines));
  }

  /// No live service in the sample: the page polls.
  @override
  Future<ApiResult<ShopLiveTicket?>> liveTicket() async =>
      const ApiResult.success(null);

  // ---------------------------------------------------------- returns
  final _returns = <ShopReturn>[];
  final _returnAt = <String, DateTime>{};
  int _returnSeq = 101;

  static const _reasons = ReturnReasons(
    reasons: [
      ReturnReason(key: 'damaged', label: 'Damaged', photoRequired: true),
      ReturnReason(key: 'wrong_item', label: 'Wrong item', photoRequired: true),
      ReturnReason(key: 'missing', label: 'Missing item'),
      ReturnReason(key: 'expired', label: 'Expired', photoRequired: true),
    ],
  );

  @override
  Future<ApiResult<ReturnReasons>> returnReasons() async {
    await _delay(60, 120);
    return const ApiResult.success(_reasons);
  }

  ShopReturn _copyReturn(
    ShopReturn r, {
    required String status,
    required String label,
    bool canCancel = false,
    bool canEscalate = false,
    DateTime? escalateUntil,
    bool? shopAccepted,
    String? shopReason,
    bool escalated = false,
    String? driverName,
    String? driverPhone,
  }) => ShopReturn(
    id: r.id,
    ref: r.ref,
    status: status,
    statusLabel: label,
    orderId: r.orderId,
    orderRef: r.orderRef,
    store: r.store,
    reason: r.reason,
    reasonLabel: r.reasonLabel,
    refundTotal: r.refundTotal,
    refundFee: r.refundFee,
    refundMethod: r.refundMethod,
    canCancel: canCancel,
    canEscalate: canEscalate,
    escalateUntil: escalateUntil,
    items: r.items,
    photos: r.photos,
    history: [...r.history, (label: label, at: _now())],
    shopAccepted: shopAccepted ?? r.shopAccepted,
    shopReason: shopReason ?? r.shopReason,
    escalated: escalated || r.escalated,
    driverName: driverName,
    driverPhone: driverPhone,
    createdAt: r.createdAt,
    itemCount: r.itemCount,
  );

  /// The demo shop answers after 15 s: an expired item is refused (to
  /// escalate), anything else is accepted and collected.
  ShopReturn _advance(ShopReturn r) {
    final at = _returnAt[r.id];
    if (r.status != 'requested' || at == null) return r;
    if (_now().difference(at).inSeconds < 15) return r;
    final rejected = r.reason == 'expired';
    final next = rejected
        ? _copyReturn(
            r,
            status: 'rejected',
            label: 'Refused by the shop',
            canEscalate: true,
            escalateUntil: _now().add(const Duration(days: 3)),
            shopAccepted: false,
            shopReason: "Opened products can't be returned.",
          )
        : _copyReturn(
            r,
            status: 'accepted',
            label: 'Accepted',
            canCancel: true,
            shopAccepted: true,
            driverName: 'Ahmed Khan',
            driverPhone: '+97455550123',
          );
    _returns[_returns.indexOf(r)] = next;
    return next;
  }

  @override
  Future<ApiResult<ShopReturn>> createReturn(
    String orderId, {
    required String reason,
    required List<({String productId, int qty})> items,
    List<String> photos = const [],
    String? note,
  }) async {
    await _delay(500, 900);
    final o = _mine(orderId);
    if (o == null) return ApiResult.error(sampleError('not_found'));
    if (o.value.status != ShopStatus.delivered) {
      return ApiResult.error(sampleError('return_not_delivered'));
    }
    if (_returns.any(
      (r) =>
          r.orderId == orderId &&
          !{'refunded', 'cancelled', 'rejected'}.contains(r.status),
    )) {
      return ApiResult.error(sampleError('return_open'));
    }
    final picked = [
      for (final x in items)
        if (o.value.items.where((i) => i.id == x.productId).firstOrNull
            case final i?)
          ReturnItem(
            productId: i.id,
            name: i.name.en,
            size: i.size.en,
            qty: x.qty,
            price: i.price,
            total: _r2(i.price * x.qty),
          ),
    ];
    if (picked.isEmpty) {
      return ApiResult.error(sampleValidation({'items': 'required'}));
    }
    final label = _reasons.reasons
        .where((r) => r.key == reason)
        .firstOrNull
        ?.label;
    final t = _now();
    final n = _returnSeq++;
    final id = 'rt_$n';
    final count = picked.fold<int>(0, (s, x) => s + x.qty);
    final whole = count == o.value.items.fold<int>(0, (s, x) => s + x.qty);
    final itemsBack = _r2(picked.fold<num>(0, (s, x) => s + (x.total ?? 0)));
    final r = ShopReturn(
      id: id,
      ref: 'RT-${Fmt.qatar(t).year}-0$n',
      status: 'requested',
      statusLabel: 'Requested',
      orderId: orderId,
      orderRef: o.value.ref,
      store: o.value.store,
      reason: reason,
      reasonLabel: label,
      refundTotal: _r2(itemsBack + (whole ? o.value.fee : 0)),
      refundFee: whole ? o.value.fee : 0,
      refundMethod: 'cash',
      canCancel: true,
      items: picked,
      history: [(label: 'Requested', at: t)],
      createdAt: t,
      itemCount: count,
    );
    _returns.insert(0, r);
    _returnAt[id] = t;
    return ApiResult.success(r);
  }

  @override
  Future<ApiResult<List<ShopReturn>>> returns({
    String? tab,
    String? orderId,
  }) async {
    await _delay(60, 120);
    const done = {'rejected', 'refunded', 'cancelled'};
    return ApiResult.success([
      for (final r in [..._returns].map(_advance))
        if ((orderId == null || r.orderId == orderId) &&
            (tab == null || (tab == 'done') == done.contains(r.status)))
          r,
    ]);
  }

  @override
  Future<ApiResult<ShopReturn>> returnOf(String id) async {
    await _delay(60, 120);
    final r = _returns.where((x) => x.id == id).firstOrNull;
    return r == null
        ? ApiResult.error(sampleError('not_found'))
        : ApiResult.success(_advance(r));
  }

  @override
  Future<ApiResult<ShopReturn>> escalateReturn(
    String id, {
    String? note,
  }) async {
    await _delay(300, 600);
    final r = _returns.where((x) => x.id == id).firstOrNull;
    if (r == null) return ApiResult.error(sampleError('not_found'));
    if (!r.canEscalate) return ApiResult.error(sampleError('return_step'));
    final next = _copyReturn(
      r,
      status: 'escalated',
      label: 'With Cleany',
      canCancel: true,
      escalated: true,
    );
    _returns[_returns.indexOf(r)] = next;
    return ApiResult.success(next);
  }

  @override
  Future<ApiResult<ShopReturn>> cancelReturn(String id) async {
    await _delay(300, 600);
    final r = _returns.where((x) => x.id == id).firstOrNull;
    if (r == null) return ApiResult.error(sampleError('not_found'));
    if (!r.canCancel) return ApiResult.error(sampleError('return_step'));
    final next = _copyReturn(r, status: 'cancelled', label: 'Cancelled');
    _returns[_returns.indexOf(r)] = next;
    return ApiResult.success(next);
  }

  // ---------------------------------------------------------- live tracking
  /// When each order's demo delivery started: placed in this session (its
  /// placing), else its first tracking read.
  final _trackStart = <String, DateTime>{};

  /// The demo delivery's seconds from placing: packing, set on the way by
  /// the courier (the map starts), delivered.
  static const trackPacking = 8, trackOnTheWay = 18, trackDelivered = 90;

  static GeoPoint _lerp(GeoPoint a, GeoPoint b, double t) =>
      GeoPoint(a.lat + (b.lat - a.lat) * t, a.lng + (b.lng - a.lng) * t);

  static double _bearing(GeoPoint a, GeoPoint b) {
    final y = b.lng - a.lng;
    final x = b.lat - a.lat;
    final deg = atan2(y, x) * 180 / pi;
    return (deg + 360) % 360;
  }

  /// Along [path] at [t] (0..1), with the heading of that leg.
  static GeoPoint _along(List<GeoPoint> path, double t, DateTime at) {
    final legs = path.length - 1;
    final x = (t.clamp(0, 1) * legs).toDouble();
    final i = min(x.floor(), legs - 1);
    final p = _lerp(path[i], path[i + 1], x - i);
    return GeoPoint(
      p.lat,
      p.lng,
      heading: _bearing(path[i], path[i + 1]),
      at: at,
    );
  }

  @override
  Future<ApiResult<ShopTracking?>> tracking(String id) async {
    await _delay(30, 80);
    _tick();
    final o = _mine(id);
    if (o == null) return ApiResult.error(sampleError('not_found'));
    final order = o.value;
    if (order.isVisit || order.status == ShopStatus.placed) {
      return const ApiResult.success(null);
    }
    final t = _now();
    final start = _trackStart[id] ??= t;
    final sec = t.difference(start).inMilliseconds / 1000;
    final stage = switch (order.status) {
      ShopStatus.packed => 'packing',
      ShopStatus.out => 'on_the_way',
      ShopStatus.delivered => 'delivered',
      ShopStatus.cancelled => 'cancelled',
      _ => 'accepted',
    };
    final storeId = order.store?.id ?? 'cleany';
    final st = sampleStore(storeId);
    final sp = sampleStoreLocations[storeId] ?? sampleStoreLocations['cleany']!;
    final hp = sampleAreaPoints[order.address.area] ?? (25.2854, 51.5310);
    final store = GeoPoint(sp.$1, sp.$2);
    final home = GeoPoint(hp.$1, hp.$2);
    // Courier → customer only: the courier sends a position once on the way.
    final route = [
      store,
      GeoPoint(store.lat + (home.lat - store.lat) * 0.3, store.lng),
      GeoPoint(
        store.lat + (home.lat - store.lat) * 0.55,
        store.lng + (home.lng - store.lng) * 0.6,
      ),
      GeoPoint(home.lat, store.lng + (home.lng - store.lng) * 0.85),
      home,
    ];
    final onTheWay = stage == 'on_the_way';
    final driverAt = onTheWay
        ? _along(
            route,
            (sec - trackOnTheWay) / (trackDelivered - trackOnTheWay),
            t,
          )
        : null;
    // The first promise from the order; once on the way, 4 min sooner.
    final firstFrom = start.add(Duration(minutes: st.eta.$1));
    final firstTo = start.add(Duration(minutes: st.eta.$2));
    final sooner = onTheWay ? const Duration(minutes: 4) : Duration.zero;
    return ApiResult.success(
      ShopTracking(
        stage: stage,
        etaFrom: firstFrom.subtract(sooner),
        etaTo: firstTo.subtract(sooner),
        etaOriginalFrom: firstFrom,
        etaOriginalTo: firstTo,
        driver: TrackDriver(
          name: 'Ahmed Khan',
          phone: '+97455550123',
          vehicle: const Bilingual('Motorcycle', 'دراجة نارية'),
          plate: '33103',
          location: driverAt,
        ),
        store: order.store ?? _front(st).ref,
        storeLocation: store,
        destination: home,
      ),
    );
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
  Future<ApiResult<BuyAgainResult>> buyAgain(
    String id, {
    bool replace = false,
  }) async {
    await _delay(200, 400);
    if (_customer == null) return ApiResult.error(sampleError('signed_out'));
    final o = _mine(id);
    if (o == null) return ApiResult.error(sampleError('not_found'));
    final mine = _cartStore;
    final theirs = o.value.items.isEmpty
        ? null
        : sampleStoreOf(o.value.items.first.id);
    if (replace) {
      _carts[_cartKey] = [];
    } else if (mine != null && theirs != null && mine != theirs) {
      return ApiResult.error(
        sampleError('cart_other_store', {'store': sampleStore(mine).name.en}),
      );
    }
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
    // An order placed in this session: the live demo's quick timeline.
    if (_trackStart[o.id] case final start?) {
      DateTime at(int sec) => start.add(Duration(seconds: sec));
      if (o.status == ShopStatus.confirmed && !t.isBefore(at(trackPacking))) {
        return (status: ShopStatus.packed, at: at(trackPacking));
      }
      if (o.status == ShopStatus.packed && !t.isBefore(at(trackOnTheWay))) {
        return (status: ShopStatus.out, at: at(trackOnTheWay));
      }
      if (o.status == ShopStatus.out && !t.isBefore(at(trackDelivered))) {
        return (status: ShopStatus.delivered, at: at(trackDelivered));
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
      canReturn: true,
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
    final fee = feeFor(_settingsOf('cleany'), subtotal, visit: false);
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
          store: _front(sampleStore('cleany')).ref,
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
