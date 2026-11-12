import 'dart:async';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../../booking/domain/kit/booking_areas.dart' show areaToApp;
import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/shop_remote_data_source.dart';
import '../shop_catalog.dart' show shopCategories, shopWindows;

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

num _num(Object? v) => v is num ? v : num.tryParse('${v ?? ''}') ?? 0;

int? _int(Object? v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

DateTime? _time(Object? v) => DateTime.tryParse('${v ?? ''}');

/// The API answers in the request's language only: both sides carry it
/// (a language switch loads the Shop again).
Bilingual _bi(Object? s) => Bilingual('${s ?? ''}', '${s ?? ''}');

/// The API's category keys in the app's (their tints and still lifes).
const shopCategoryKeys = <String, String>{
  'cleaning_solutions': 'solutions',
  'laundry_care': 'laundry',
  'kitchen_care': 'kitchen',
  'cleaning_tools': 'tools',
  'home_fragrance': 'fragrance',
  'bathroom_care': 'bathroom',
};

String _cat(Object? key) => shopCategoryKeys['$key'] ?? '${key ?? ''}';

/// Back to the API's key for a request (`kitchen` → `kitchen_care`).
String _apiCat(String key) {
  for (final e in shopCategoryKeys.entries) {
    if (e.value == key) return e.key;
  }
  return key;
}

/// The drawing for a product the API sends no art for: from words in its
/// name (English or Arabic), else its category's typical product.
String shopArtOf(String name, String category) {
  final n = name.toLowerCase();
  const words = <(String, String)>[
    ('degreaser', 'degreaser'),
    ('دهون', 'degreaser'),
    ('oven', 'kitchen'),
    ('فرن', 'kitchen'),
    ('glass', 'glass'),
    ('window', 'glass'),
    ('زجاج', 'glass'),
    ('disinfect', 'disinfectant'),
    ('مطهر', 'disinfectant'),
    ('معقم', 'disinfectant'),
    ('softener', 'softener'),
    ('منعم', 'softener'),
    ('منعّم', 'softener'),
    ('stain', 'stain'),
    ('بقع', 'stain'),
    ('detergent', 'detergent'),
    ('مسحوق', 'detergent'),
    ('dish', 'dish'),
    ('صحون', 'dish'),
    ('أطباق', 'dish'),
    ('sponge', 'sponge'),
    ('اسفنج', 'sponge'),
    ('إسفنج', 'sponge'),
    ('cloth', 'cloths'),
    ('مايكروفايبر', 'cloths'),
    ('microfib', 'cloths'),
    ('مناشف', 'cloths'),
    ('brush', 'brush'),
    ('mop', 'brush'),
    ('فرش', 'brush'),
    ('ممسح', 'brush'),
    ('diffuser', 'diffuser'),
    ('أعواد', 'diffuser'),
    ('candle', 'candle'),
    ('شمع', 'candle'),
    ('oud', 'roomspray'),
    ('عود', 'roomspray'),
    ('room spray', 'roomspray'),
    ('freshener', 'roomspray'),
    ('toilet', 'toilet'),
    ('مرحاض', 'toilet'),
    ('wipe', 'wipes'),
    ('مناديل', 'wipes'),
    ('bathroom', 'bathroom'),
    ('حمام', 'bathroom'),
    ('حمّام', 'bathroom'),
    ('surface', 'surface'),
    ('purpose', 'surface'),
    ('أسطح', 'surface'),
  ];
  for (final (w, art) in words) {
    if (n.contains(w)) return art;
  }
  return switch (category) {
    'solutions' => 'surface',
    'laundry' => 'detergent',
    'kitchen' => 'kitchen',
    'tools' => 'sponge',
    'fragrance' => 'diffuser',
    'bathroom' => 'bathroom',
    _ => 'bag',
  };
}

String? _photo(Object? p) {
  final m = _map(p);
  return _str(m['medium']) ?? _str(m['large']) ?? _str(m['small']);
}

/// A product row (`/shop`, `/shop/products/{id}`, a cart line).
ShopProduct shopProductFromJson(Map<String, dynamic> j) {
  final category = _cat(j['category']);
  final name = '${j['name'] ?? ''}';
  final stock = _map(j['stock']);
  final state = switch ('${stock['state'] ?? 'in'}') {
    'out' => StockState.out,
    'low' => StockState.low,
    _ => StockState.inStock,
  };
  final best = j['bestSeller'] == true;
  return ShopProduct(
    id: '${j['id']}',
    category: category,
    art: shopArtOf(name, category),
    name: _bi(name),
    size: _bi(j['size']),
    price: _num(j['price']),
    // The API only counts what's left when it's low.
    left: state == StockState.out ? 0 : _int(stock['left']) ?? 999,
    state: state,
    rating: 0,
    reviews: 0,
    desc: _bi(j['description']),
    how: _bi(j['howToUse']),
    best: best,
    team: best,
    photo: _photo(j['photo']),
  );
}

/// `GET /shop`'s `data`.
ShopCatalog shopCatalogFromJson(Map<String, dynamic> j) {
  final settings = _map(j['settings']);
  return ShopCatalog(
    categories: [
      for (final c in _list(j['categories']))
        () {
          final m = _map(c);
          final key = _cat(m['key']);
          final known = shopCategories.where((x) => x.key == key).firstOrNull;
          return ShopCategory(
            key: key,
            name: _bi(m['name']),
            desc: _bi(m['description']),
            tint1: known?.tint1 ?? 0xFFF1ECE4,
            tint2: known?.tint2 ?? 0xFFE6DED2,
          );
        }(),
    ],
    products: [
      for (final p in _list(j['products'])) shopProductFromJson(_map(p)),
    ],
    settings: ShopSettings(
      fee: settings['freeAll'] == true ? 0 : _num(settings['fee'] ?? 10),
      freeOver: _num(settings['freeOver'] ?? 150),
    ),
    open: j['open'] != false,
  );
}

/// `GET /shop/cart` (and `buy-again`'s `cart`). [baseFee] is the
/// catalogue's fee: the cart only says what applies now.
ShopCart shopCartFromJson(Map<String, dynamic> j, {num baseFee = 10}) {
  final lines = [
    for (final l in _list(j['lines']))
      () {
        final m = _map(l);
        final p = shopProductFromJson(m);
        final qty = _int(m['qty']) ?? 0;
        return CartLine(
          product: p,
          qty: qty,
          price: p.price,
          total: _num(m['total'] ?? p.price * qty),
          left: p.left,
        );
      }(),
  ];
  return ShopCart(
    lines: lines,
    count: _int(j['count']) ?? lines.fold<int>(0, (s, l) => s + l.qty),
    subtotal: _num(j['subtotal']),
    fee: _num(j['fee']),
    total: _num(j['total']),
    freeOver: _num(j['freeOver'] ?? 150),
    baseFee: j['freeAll'] == true ? 0 : baseFee,
    toFree: _num(j['toFree']),
  );
}

/// `2026-11-14` and `14:00` in Qatar, as an instant.
DateTime? qatarAt(String? day, String? hhmm) {
  final d = DateTime.tryParse(day ?? '');
  final t = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(hhmm ?? '');
  if (d == null || t == null) return null;
  return DateTime.utc(
    d.year,
    d.month,
    d.day,
    int.parse(t[1]!) - 3,
    int.parse(t[2]!),
  );
}

/// The window's times on [day] (`w10`, `w14`, `w18`).
(DateTime, DateTime)? _windowOn(String? day, String? slot) {
  final w = shopWindows.where((x) => x.id == slot).firstOrNull;
  final d = DateTime.tryParse(day ?? '');
  if (w == null || d == null) return null;
  final base = DateTime.utc(d.year, d.month, d.day, -3);
  return (
    base.add(Duration(minutes: w.from)),
    base.add(Duration(minutes: w.to)),
  );
}

/// An address the API sends (a saved one, or an order's copy).
ShopAddress shopAddressFromJson(Map<String, dynamic> j) {
  final area = j['area'];
  final areaKey = area is Map ? '${area['key'] ?? ''}' : '${area ?? ''}';
  final label = '${j['label'] ?? ''}'.trim();
  final kind = switch (label.toLowerCase()) {
    'home' || '' => 'home',
    'work' || 'office' => 'work',
    _ => 'other',
  };
  return ShopAddress(
    id: '${j['id'] ?? ''}',
    kind: kind,
    label: kind == 'other' ? label : '',
    propertyType: '${j['propertyType'] ?? 'apartment'}',
    area: areaToApp(areaKey) ?? areaKey,
    zone: '${j['zone'] ?? ''}',
    street: '${j['street'] ?? ''}',
    building: '${j['building'] ?? ''}',
    buildingName: '${j['buildingName'] ?? ''}',
    unit: '${j['unit'] ?? ''}',
    isDefault: j['isDefault'] == true,
  );
}

/// `GET /shop/delivery`'s `data`. [known] is the app's own copy of the
/// visit (its address and end), when the bookings have it.
DeliveryOptions deliveryFromJson(
  Map<String, dynamic> j, {
  ShopVisit? Function(String bookingId)? known,
}) {
  final days = <DeliveryDay>[];
  for (final d in _list(j['days'])) {
    final m = _map(d);
    final day = '${m['day']}';
    final slots = <DeliverySlot>[];
    for (final s in _list(m['slots'])) {
      final x = _map(s);
      final from = qatarAt(day, _str(x['from']));
      final to = qatarAt(day, _str(x['to']));
      if (from == null || to == null) continue;
      final open = x['open'] == true;
      slots.add(
        DeliverySlot(
          id: '${x['id']}',
          from: from,
          to: to,
          open: open,
          why: open
              ? null
              : x['why'] == 'friday'
              ? SlotClosed.friday
              : SlotClosed.closed,
        ),
      );
    }
    // As the prototype: a day with nothing open isn't offered.
    if (slots.any((s) => s.open)) days.add(DeliveryDay(day: day, slots: slots));
  }
  ShopVisit? visit;
  final v = _map(j['visit']);
  final bookingId = _str(v['bookingId']);
  final start = _time(v['startAt']);
  if (bookingId != null && start != null) {
    final mine = known?.call(bookingId);
    visit =
        mine ??
        ShopVisit(
          bookingId: bookingId,
          ref: '${v['ref'] ?? ''}',
          from: start,
          to: _time(v['endAt']) ?? start.add(const Duration(hours: 3)),
          address: shopAddressFromJson(_map(v['address'])),
        );
  }
  return DeliveryOptions(days: days, visit: visit);
}

const _steps = {
  'placed': ShopStatus.confirmed,
  'packed': ShopStatus.packed,
  'out': ShopStatus.out,
  'delivered': ShopStatus.delivered,
  'cancelled': ShopStatus.cancelled,
};

/// An order row (`GET /shop/orders`), or one with its `items`
/// (`GET /shop/orders/{id}`).
ShopOrder shopOrderFromJson(Map<String, dynamic> j) {
  final times = _map(j['times']);
  final placedAt = _time(times['placed']) ?? _time(j['createdAt']);
  final d = _map(j['delivery']);
  final type = '${d['type'] ?? 'window'}';
  final visit = _map(d['visit']);
  final isVisit = type == 'visit';
  final window = _windowOn(_str(d['day']), _str(d['slot']));
  final vStart = _time(visit['startAt']);
  final from = isVisit ? vStart : window?.$1;
  final to = isVisit
      ? _time(visit['endAt']) ?? vStart?.add(const Duration(hours: 3))
      : window?.$2;
  final fallback = placedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  final total = _num(j['total']);
  final pay = _map(j['payment']);
  final status = '${j['status'] ?? ShopStatus.confirmed}';
  return ShopOrder(
    id: '${j['id']}',
    ref: '${j['ref'] ?? ''}',
    items: [
      for (final i in _list(j['items']))
        () {
          final m = _map(i);
          final name = '${m['name'] ?? ''}';
          final cat = _cat(m['category']);
          return OrderItem(
            id: '${m['productId'] ?? m['id'] ?? ''}',
            art: shopArtOf(name, cat),
            photo: _photo(m['photo']),
            name: _bi(name),
            size: _bi(m['size']),
            price: _num(m['price']),
            qty: _int(m['qty']) ?? 1,
            total: _num(m['total']),
          );
        }(),
    ],
    subtotal: _num(j['subtotal']),
    fee: _num(j['fee']),
    total: total,
    delivery: OrderDelivery(
      isVisit: isVisit,
      day: _str(d['day']),
      slot: _str(d['slot']),
      bookingId: _str(visit['bookingId']),
      bookingRef: _str(visit['ref']),
      from: from ?? fallback,
      to: to ?? from ?? fallback,
      fee: _num(j['fee']),
    ),
    address: shopAddressFromJson(_map(j['address'])),
    payment: OrderPayment(
      method: '${pay['method'] ?? ShopPay.cash}',
      status: '${pay['status'] ?? 'due'}',
      amount: _num(pay['amount'] ?? total),
      cardBrand: _str(pay['cardBrand']),
      cardLast4: _str(pay['cardLast4']),
      paidAt: _time(pay['paidAt']),
      refundedAt: _time(pay['refundedAt']),
      receiptNo: _str(pay['receiptNo']),
    ),
    status: status,
    history: [
      for (final e in _steps.entries)
        if (_time(times[e.key]) case final at?)
          OrderStep(status: e.value, at: at, by: 'system'),
    ],
    placedAt: fallback,
    deliveredAt: _time(times['delivered']),
    cancelledAt: _time(times['cancelled']),
  );
}

/// The API's error codes in the ones the Shop's screens branch on
/// (`out_of_stock`, `price_changed`...). The server's message stays.
String shopErrorCode(String code) => switch (code) {
  'OUT_OF_STOCK' => 'out_of_stock',
  'MAX_QTY' => 'max_qty',
  'PRODUCT_NOT_FOUND' || 'SHOP_ORDER_NOT_FOUND' => 'not_found',
  'SHOP_CLOSED' => 'shop_closed',
  'CART_EMPTY' => 'cart_empty',
  'WINDOW_CLOSED' || 'NO_DELIVERY_TIME' => 'window_closed',
  'VISIT_UNAVAILABLE' => 'visit_unavailable',
  'ADDRESS_REQUIRED' || 'ADDRESS_NOT_FOUND' => 'no_address',
  'AREA_NOT_FOUND' || 'AREA_NOT_SERVED' => 'outside_area',
  'PRICE_CHANGED' => 'price_changed',
  'TOO_LATE' => 'too_late',
  _ => code.toLowerCase(),
};

AppException _recode(AppException e) {
  final code = e.errorCode;
  if (code == null || code != code.toUpperCase()) return e;
  final c = shopErrorCode(code);
  return switch (e) {
    BadRequestException() => BadRequestException(e.message, errorCode: c),
    UnauthorizedException() => UnauthorizedException(e.message, c),
    ValidationException() => ValidationException(
      e.message,
      fieldErrors: e.fieldErrors,
      errorCode: c,
    ),
    TooManyRequestsException() => TooManyRequestsException(e.message, c),
    ServerException() => ServerException(e.message, e.statusCode, c),
    _ => UnknownException(e.message, c),
  };
}

const _signedOut = BadRequestException(
  't:err_signed_out',
  errorCode: 'signed_out',
);

/// Cleany Shop against the API (`/shop/*`).
///
/// The cart belongs to the customer, or to this install for a guest
/// (`X-Device-Id`); signing in joins the two on the server. The window
/// quote is the cart's own totals and a delivery with the next visit is
/// free, so no `POST /shop/quote` is needed on every refresh. The orders'
/// steps come from reading them again (every few seconds while one is on
/// its way, see `ShopStore`): a change fires [events]. No card gateway
/// yet ([supportsOnlinePayment] false).
class ApiShopRepository implements ShopRepository {
  ApiShopRepository(this._remote, {this.visitLookup});

  final ShopRemoteDataSource _remote;

  /// The app's own copy of a booking, for a delivery with a visit.
  final ShopVisit? Function(String bookingId)? visitLookup;

  final _events = StreamController<ShopOrderEvent>.broadcast();
  String? _customer;
  num _baseFee = 10;
  ShopCart _cart = ShopCart.empty;
  final _orders = <String, ShopOrder>{};

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      return ApiResult.error(_recode(e));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  void dispose() => _events.close();

  @override
  bool get supportsOnlinePayment => false;

  @override
  Stream<ShopOrderEvent> get events => _events.stream;

  void _emit(String kind, ShopOrder o) {
    if (!_events.isClosed) _events.add(ShopOrderEvent(kind: kind, order: o));
  }

  @override
  Future<ApiResult<void>> sessionChanged(String? customerId) async {
    if (customerId != _customer) _orders.clear();
    _customer = customerId;
    return const ApiResult.success(null);
  }

  @override
  Future<ApiResult<ShopCatalog>> catalog() => _guard(() async {
    final c = shopCatalogFromJson(await _remote.catalog());
    _baseFee = c.settings.fee;
    return c;
  });

  @override
  Future<ApiResult<List<ShopProduct>>> categoryProducts(String category) =>
      _guard(() async {
        final json = await _remote.categoryProducts(
          category: category == 'best' || category == 'all'
              ? null
              : _apiCat(category),
          bestSeller: category == 'best',
        );
        return shopCatalogFromJson(json).products;
      });

  @override
  Future<ApiResult<ShopProduct>> product(String id) =>
      _guard(() async => shopProductFromJson(await _remote.product(id)));

  ShopCart _keep(Map<String, dynamic> json) =>
      _cart = shopCartFromJson(json, baseFee: _baseFee);

  Future<ApiResult<ShopCart>>? _reading;

  /// One request for the cart and both quotes read together.
  @override
  Future<ApiResult<ShopCart>> cart() =>
      _reading ??= _guard(() async => _keep(await _remote.cart()))
          .whenComplete(() => _reading = null);

  @override
  Future<ApiResult<ShopCart>> setQty(String productId, int qty) =>
      _guard(() async => _keep(await _remote.setQty(productId, qty)));

  @override
  Future<ApiResult<ShopCart>> add(String productId, int n) =>
      setQty(productId, _cart.qtyOf(productId) + n);

  @override
  Future<ApiResult<DeliveryOptions>> delivery() => _guard(
    () async => deliveryFromJson(await _remote.delivery(), known: visitLookup),
  );

  /// The cart's totals: as they are for a window, without the fee for a
  /// visit (it's free).
  @override
  Future<ApiResult<ShopCart>> quote({required bool visit}) async {
    final r = await cart();
    if (!visit) return r;
    return r.map(
      (c) => ShopCart(
        lines: c.lines,
        count: c.count,
        subtotal: c.subtotal,
        fee: 0,
        total: c.subtotal,
        freeOver: c.freeOver,
        baseFee: c.baseFee,
        toFree: 0,
      ),
    );
  }

  /// `POST /shop/orders`'s body.
  static Map<String, dynamic> placeBody(PlaceOrderRequest r) => {
    'delivery': switch (r.delivery) {
      WindowChoice(:final day, :final slot) => {
        'type': 'window',
        'day': day,
        'slot': slot,
      },
      VisitChoice(:final bookingId) => {
        'type': 'visit',
        'bookingId': bookingId,
      },
    },
    if (r.delivery is WindowChoice && r.address != null)
      'addressId': r.address!.id,
    'payMethod': r.payMethod,
    'expectTotal': r.expectTotal,
  };

  @override
  Future<ApiResult<String>> place(PlaceOrderRequest request) async {
    if (_customer == null) return const ApiResult.error(_signedOut);
    return _guard(() async {
      final json = await _remote.place(
        placeBody(request),
        idempotencyKey: request.idempotencyKey,
      );
      final id = '${json['id']}';
      final o = shopOrderFromJson(json);
      _orders[id] = o;
      _emit('shop_placed', o);
      return id;
    });
  }

  static const _eventOf = {
    ShopStatus.packed: 'shop_packed',
    ShopStatus.out: 'shop_out',
    ShopStatus.delivered: 'shop_delivered',
    ShopStatus.cancelled: 'shop_cancelled',
  };

  /// The rows don't carry the items: each order is read once, and again
  /// while it's on its way.
  @override
  Future<ApiResult<List<ShopOrder>>> orders() async {
    if (_customer == null) return const ApiResult.success([]);
    return _guard(
      // `orders()`' 50 is [ShopRepository.ordersPageSize].
      () async => _ordersOf(await _remote.orders()),
    );
  }

  @override
  Future<ApiResult<Paged<ShopOrder>>> ordersPage(int page) async {
    if (_customer == null) {
      return ApiResult.success(
        Paged(items: const [], total: 0, page: page, hasMore: false),
      );
    }
    return _guard(() async {
      final p = await _remote.ordersPage(
        page: page,
        pageSize: ShopRepository.ordersPageSize,
      );
      return Paged(
        items: await _ordersOf(p.items),
        total: p.total,
        page: p.page,
        hasMore: p.hasMore,
      );
    });
  }

  Future<List<ShopOrder>> _ordersOf(List<Map<String, dynamic>> rows) async {
    final out = <ShopOrder>[];
    for (final row in rows) {
      final id = '${row['id']}';
      final before = _orders[id];
      final status = '${row['status']}';
      var o = before;
      if (o == null || o.status != status || o.isLive) {
        o = shopOrderFromJson(await _remote.order(id));
      }
      _orders[id] = o;
      if (before != null && before.status != o.status) {
        final kind = _eventOf[o.status];
        if (kind != null) _emit(kind, o);
      }
      out.add(o);
    }
    return out;
  }

  @override
  Future<ApiResult<ShopOrder>> order(String id) => _guard(() async {
    final o = shopOrderFromJson(await _remote.order(id));
    _orders[id] = o;
    return o;
  });

  @override
  Future<ApiResult<ShopOrder>> cancel(String id) => _guard(() async {
    await _remote.cancel(id);
    final o = shopOrderFromJson(await _remote.order(id));
    _orders[id] = o;
    _emit('shop_cancelled', o);
    return o;
  });

  @override
  Future<ApiResult<BuyAgainResult>> buyAgain(String id) => _guard(() async {
    final json = await _remote.buyAgain(id);
    if (json['cart'] is Map) _keep(_map(json['cart']));
    return BuyAgainResult(
      added: _list(json['added']).length,
      skipped: [
        for (final s in _list(json['skipped']))
          s is Map ? '${s['id'] ?? s['productId']}' : '$s',
      ],
    );
  });
}
