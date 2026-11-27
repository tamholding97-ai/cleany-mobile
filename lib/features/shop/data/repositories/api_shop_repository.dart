import 'dart:async';
import 'dart:convert';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../../booking/data/repositories/api_booking_repository.dart'
    show remoteFileFromJson;
import '../../../booking/domain/kit/booking_areas.dart' show areaToApp;
import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/shop_remote_data_source.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

num _num(Object? v) => v is num ? v : num.tryParse('${v ?? ''}') ?? 0;

/// A number the server may leave out: null then, never a default.
num? _numOr(Object? v) => v is num ? v : num.tryParse('${v ?? ''}');

int? _int(Object? v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

DateTime? _time(Object? v) => DateTime.tryParse('${v ?? ''}');

/// The API answers in the request's language only: both sides carry it
/// (a language switch loads the Shop again).
Bilingual _bi(Object? s) => Bilingual('${s ?? ''}', '${s ?? ''}');

/// The API's category keys in the app's own drawing families (the still
/// lifes drawn for each; styling only).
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
    // What's left (`stock.left` when low, `stock.count`); not counted: no
    // cap of the app's own.
    left: state == StockState.out
        ? 0
        : _int(stock['left']) ?? _int(stock['count']) ?? 1 << 30,
    state: state,
    rating: 0,
    reviews: 0,
    desc: _bi(j['description']),
    how: _bi(j['howToUse']),
    best: best,
    // "Used by our team": the server's own flag, not the best sellers.
    team: j['usedByTeam'] == true,
    photo: _photo(j['photo']),
    wasPrice: _numOr(j['wasPrice']),
    offer: shopOfferFromJson(j['offer']),
  );
}

/// `offer {type, value, label}` (a product's or a shop's); a plain
/// string is its label.
ProductOffer? shopOfferFromJson(Object? v) {
  if (v is String && v.isNotEmpty) {
    return ProductOffer(type: 'text', label: _bi(v));
  }
  final m = _map(v);
  final label = _str(m['label']);
  if (label == null) return null;
  return ProductOffer(
    // Buy X, get Y free (`{buy, get, until, label}`).
    type: _str(m['type']) ?? (m['buy'] != null ? 'bxgy' : 'text'),
    value: _numOr(m['value']),
    label: _bi(label),
  );
}

/// `feeInfo {title, heading, text, url}`: null without a text.
FeeInfo? feeInfoFromJson(Object? v) {
  final m = _map(v);
  final text = _str(m['text']);
  if (text == null) return null;
  final title = _str(m['title']);
  final heading = _str(m['heading']);
  return FeeInfo(
    title: title == null ? null : _bi(title),
    heading: heading == null ? null : _bi(heading),
    text: _bi(text),
    url: _str(m['url']),
  );
}

/// A name the API sends as a string or as `{name}`.
Bilingual? _nameOf(Object? v) {
  final s = v is Map ? _str(v['name']) : _str(v);
  return s == null ? null : _bi(s);
}

/// An image the API sends as a URL or as `{small, medium, large}`.
String? _image(Object? v) => v is Map ? _photo(v) : _str(v);

/// The driver's photo (after delivery 8): `{url, updatedAt}`, a private
/// file loaded with the customer's token (`url` carries `v`, so a new
/// photo isn't a cached old one); an older reply: sizes or a plain URL.
String? driverPhotoOf(Object? v) {
  final m = _map(v);
  return _str(m['url']) ?? _image(v);
}

/// `store {id, name, logo}` on a cart, an order or a search hit.
StoreRef? storeRefFromJson(Object? v) {
  final m = _map(v);
  final id = _str(m['id']);
  if (id == null) return null;
  return StoreRef(
    id: id,
    name: _bi(m['name']),
    logo: _image(m['logo']),
    branch: _nameOf(m['branch']),
  );
}

/// One shop of `GET /shop/stores` (C170). What isn't sent isn't shown.
Storefront storefrontFromJson(Map<String, dynamic> j) {
  final eta = _map(j['eta']);
  final rating = _numOr(j['rating']);
  final tagline = _str(j['tagline']);
  final promo = _str(j['promo']);
  return Storefront(
    id: '${j['id']}',
    name: _bi(j['name']),
    logo: _image(j['logo']),
    cover: _image(j['banner'] ?? j['cover']),
    tagline: tagline == null ? null : _bi(tagline),
    tags: [
      for (final t in _list(j['tags']))
        if (_str(t is Map ? t['name'] : t) case final x?) _bi(x),
    ],
    rating: rating?.toDouble(),
    ratingCount: _int(j['ratingCount']),
    etaMin: _int(eta['min']),
    etaMax: _int(eta['max']),
    // `freeDelivery` true: no fee, whatever else is sent.
    deliveryFee: j['freeDelivery'] == true ? 0 : _numOr(j['deliveryFee']),
    freeOver: _numOr(j['freeOver']),
    minOrder: _numOr(j['minOrder']),
    open: j['open'] != false,
    opensAt: _time(j['opensAt']),
    closesAt: _time(j['closesAt']),
    promo: promo == null ? null : _bi(promo),
    brand: j['brand'] is Map ? _str(j['brand']['id']) : _str(j['brand']),
    branch: _nameOf(j['branch']),
    distanceKm:
        _numOr(j['distanceKm']) ?? _numOr(_map(j['branch'])['distanceKm']),
    // `offerPct`: the most % off among its products ("20% OFF").
    offer:
        shopOfferFromJson(j['offer']) ??
        switch (_int(j['offerPct'])) {
          final n? when n > 0 => ProductOffer(
            type: 'pct',
            value: n,
            label: Bilingual('$n% OFF', 'خصم $n%'),
          ),
          _ => null,
        },
    featured: j['featured'] == true || j['bigBrand'] == true,
    deliversHere: j['deliversHere'] is bool ? j['deliversHere'] as bool : null,
  );
}

/// `GET /shop/mart`'s `data`.
ShopMart shopMartFromJson(Map<String, dynamic> j) {
  final featured = _map(j['featured']);
  return ShopMart(
    title: _str(j['title']),
    intro: _str(j['intro']),
    featured: featured.isEmpty ? null : storefrontFromJson(featured),
    brands: [for (final s in _list(j['brands'])) storefrontFromJson(_map(s))],
    stores: [for (final s in _list(j['stores'])) storefrontFromJson(_map(s))],
    openCount: _int(j['openCount']),
    shopOn: j['shopOn'] != false,
    filters: storeFiltersFromJson(j['filters']),
  );
}

/// `filters: [{key, label, icon?}]` (C176); empty when not sent.
List<StoreFilter> storeFiltersFromJson(Object? v) => [
  for (final f in _list(v))
    if (_str(_map(f)['key']) case final key?)
      StoreFilter(
        key: key,
        label: _str(_map(f)['label']) ?? key,
        icon: _str(_map(f)['icon']),
      ),
];

/// `GET /shop/stores` with filters/search/paging (C176): a page `{items,
/// total, page, pageSize, pages, openCount, filters}`; a plain list (a
/// server without them) is filtered and searched here, as one page.
StoresPage storesPageFromJson(
  Object? data, {
  List<String> filters = const [],
  String? q,
  bool bigBrand = false,
  int page = 1,
}) {
  if (data is Map) {
    final j = _map(data);
    final items = [
      for (final s in _list(j['items'])) storefrontFromJson(_map(s)),
    ];
    final p = _int(j['page']) ?? page;
    final pages = _int(j['pages']) ?? p;
    return StoresPage(
      items: items,
      page: p,
      hasMore: p < pages,
      total: _int(j['total']) ?? items.length,
      openCount: _int(j['openCount']),
      filters: storeFiltersFromJson(j['filters']),
    );
  }
  final all = [for (final s in _list(data)) storefrontFromJson(_map(s))];
  final items = [
    for (final s in all)
      if ((!bigBrand || s.featured) &&
          filters.every((f) => storeMatches(s, f)) &&
          storeHas(s, q ?? ''))
        s,
  ];
  return StoresPage(
    items: page == 1 ? items : const [],
    page: page,
    hasMore: false,
    total: items.length,
    served: false,
  );
}

GeoPoint? _geo(Object? v) {
  final m = _map(v);
  final lat = _numOr(m['lat']);
  final lng = _numOr(m['lng']);
  if (lat == null || lng == null) return null;
  return GeoPoint(
    lat.toDouble(),
    lng.toDouble(),
    heading: _numOr(m['heading'])?.toDouble(),
    at: _time(m['at']),
  );
}

/// `GET /shop/orders/{id}/track`'s `data` (C171).
ShopTracking shopTrackingFromJson(Map<String, dynamic> j) {
  final eta = _map(j['eta']);
  final first = _map(j['etaOriginal']);
  final d = _map(j['driver']);
  final dest = _map(j['destination']);
  final store = _map(j['store']);
  final live = _map(j['live']);
  final tracking = _map(j['tracking']);
  final name = _str(d['name']);
  // `vehicle { key, name }` (25 Nov; a plain word before).
  final vehicle = d['vehicle'] is Map
      ? _str(_map(d['vehicle'])['name'])
      : _str(d['vehicle']);
  // `live.position`: where the driver is now (null: none in 10 min).
  final position = _geo(live['position']) ?? _geo(d['location']);
  // The arrival: the live one, else the tracking's estimate.
  final etaAt =
      _time(live['eta']) ?? _time(eta['min']) ?? _time(tracking['eta']);
  return ShopTracking(
    stage: trackStageOf(_str(j['stage']) ?? _str(j['status'])),
    stageLabel: _str(j['stageLabel']),
    etaFrom: etaAt,
    etaTo: _time(eta['max']),
    etaOriginalFrom: _time(first['min']),
    etaOriginalTo: _time(first['max']),
    driver: name == null
        ? null
        : TrackDriver(
            name: name,
            phone: _str(d['phone']),
            photo: driverPhotoOf(d['photo']),
            vehicle: vehicle == null ? null : _bi(vehicle),
            plate: _str(d['plate']),
            location: position,
          ),
    store: storeRefFromJson(store),
    // `branch { name, lat, lng }`: where it comes from (25 Nov, C172).
    storeLocation: _geo(store['location']) ?? _geo(j['branch']),
    destination: _geo(dest) ?? pointOfMapUrl(_str(j['mapUrl'])),
    destinationLabel: _str(dest['label']),
    destinationAddress: _str(dest['address']),
    polyline: _str(j['polyline']),
    km: _numOr(live['km']),
  );
}

/// A return (`/shop/returns`, `/shop/returns/{id}`).
ShopReturn shopReturnFromJson(Map<String, dynamic> j) {
  final refund = _map(j['refund']);
  final order = _map(j['order']);
  final shop = _map(j['shopDecision']);
  final cleany = _map(j['cleany']);
  final can = _map(j['can']);
  final driver = _map(j['driver']);
  return ShopReturn(
    id: '${j['id']}',
    ref: '${j['ref'] ?? ''}',
    status: '${j['status'] ?? 'requested'}',
    statusLabel: _str(j['statusLabel']),
    orderId: _str(order['id']),
    orderRef: _str(order['ref']),
    store: storeRefFromJson(j['store']),
    reason: _str(j['reason']),
    reasonLabel: _str(j['reasonLabel']),
    refundTotal: _numOr(refund['total']),
    refundFee: _numOr(refund['deliveryFee']),
    refundMethod: _str(refund['method']),
    canCancel: can['cancel'] == true,
    canEscalate: can['escalate'] == true,
    escalateUntil: _time(j['escalateUntil']),
    createdAt: _time(j['createdAt']),
    itemCount: _int(j['itemCount']),
    items: [
      for (final i in _list(j['items']))
        ReturnItem(
          productId: '${_map(i)['productId'] ?? ''}',
          name: '${_map(i)['name'] ?? ''}',
          size: _str(_map(i)['size']),
          qty: _int(_map(i)['qty']) ?? 1,
          price: _numOr(_map(i)['price']),
          total: _numOr(_map(i)['total']),
          photo: _photo(_map(i)['photo']),
        ),
    ],
    photos: [
      for (final f in _list(j['photos']))
        if (remoteFileFromJson(_map(f)) case final r?) r,
    ],
    history: [
      for (final h in _list(j['history']))
        if (_time(_map(h)['at']) case final at?)
          (label: '${_map(h)['label'] ?? _map(h)['step'] ?? ''}', at: at),
    ],
    shopAccepted: shop['accepted'] is bool ? shop['accepted'] as bool : null,
    shopReason: _str(shop['reason']),
    cleanyDecision: _str(
      cleany['decision'] is Map
          ? _map(cleany['decision'])['text'] ??
                _map(cleany['decision'])['decision']
          : cleany['decision'],
    ),
    escalated: cleany.isNotEmpty,
    driverName: _str(driver['name']),
    driverPhone: _str(driver['phone']),
  );
}

/// The server's delivery stages in the app's: `new` placed · `accepted`
/// · `ready`/`driver_assigned` packing · `picked_up` · `on_the_way`/
/// `arrived` on the way · `delivered` · `failed` · `rejected`/`cancelled`.
String trackStageOf(String? stage) => switch (stage) {
  'new' || 'placed' || null => 'placed',
  'accepted' || 'confirmed' => 'accepted',
  'ready' || 'driver_assigned' || 'packed' || 'packing' => 'packing',
  'picked_up' => 'picked_up',
  'on_the_way' ||
  'arrived' ||
  'out_for_delivery' ||
  'with_team' => 'on_the_way',
  'delivered' => 'delivered',
  'failed' => 'failed',
  'rejected' || 'cancelled' => 'cancelled',
  final s => s,
};

/// The point in a map link (`…?q=25.28,51.50`, `…@25.28,51.50,…`,
/// `…query=25.28%2C51.50`); null when it has none.
GeoPoint? pointOfMapUrl(String? url) {
  if (url == null) return null;
  final u = Uri.decodeFull(url);
  final m = RegExp(r'(-?\d{1,2}\.\d+)\s*,\s*(-?\d{1,3}\.\d+)').firstMatch(u);
  if (m == null) return null;
  final lat = double.tryParse(m[1]!), lng = double.tryParse(m[2]!);
  if (lat == null || lng == null) return null;
  return GeoPoint(lat, lng);
}

/// `GET /shop/search`'s `data`: `groups` by shop (the shops whose name
/// matched first, `nameMatch`), or the `products` of one shop.
ShopSearchResult shopSearchFromJson(Map<String, dynamic> j) {
  final groups = [for (final g in _list(j['groups'])) _map(g)];
  return ShopSearchResult(
    shops: [
      for (final g in groups)
        if (g['nameMatch'] == true) storefrontFromJson(_map(g['store'])),
      if (groups.isEmpty)
        for (final s in _list(j['shops'])) storefrontFromJson(_map(s)),
    ],
    products: [
      for (final g in groups)
        for (final p in _list(g['products']))
          (
            product: shopProductFromJson(_map(p)),
            store:
                storeRefFromJson(_map(p)['store']) ??
                storeRefFromJson(g['store']),
          ),
      if (groups.isEmpty)
        for (final p in _list(j['products']))
          (
            product: shopProductFromJson(_map(p)),
            store: storeRefFromJson(_map(p)['store']),
          ),
    ],
    others: [for (final s in _list(j['others'])) storefrontFromJson(_map(s))],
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
          // The category's own tint (`tint`), lightened for the
          // gradient's light side; none: the paper's (styling).
          final tint = _hex(m['tint']);
          return ShopCategory(
            key: key,
            name: _bi(m['name']),
            desc: _bi(m['description']),
            tint1: tint == null ? 0xFFF1ECE4 : _mix(tint, 0.82),
            tint2: tint == null ? 0xFFE6DED2 : _mix(tint, 0.64),
            photo: _photo(m['photo']),
          );
        }(),
    ],
    products: [
      for (final p in _list(j['products'])) shopProductFromJson(_map(p)),
    ],
    // All three are the server's: a missing one isn't shown or applied.
    settings: ShopSettings(
      fee: settings['freeAll'] == true ? 0 : _numOr(settings['fee']),
      freeOver: settings['freeAll'] == true
          ? null
          : _numOr(settings['freeOver']),
      maxPerProduct: _int(settings['maxPerProduct']),
    ),
    open: j['open'] != false,
  );
}

/// `GET /shop/cart` (and `buy-again`'s `cart`). [baseFee] is the
/// catalogue's fee: the cart only says what applies now (null when the
/// catalogue hasn't been read or has none).
ShopCart shopCartFromJson(Map<String, dynamic> j, {num? baseFee}) {
  final lines = [
    for (final l in _list(j['lines']))
      () {
        final m = _map(l);
        final p = shopProductFromJson(m);
        final qty = _int(m['qty']) ?? 0;
        // The line's regular price (`wasPrice` when on offer); what it
        // comes to (`total`, free units and offers taken off).
        final net = _num(m['total'] ?? p.price * qty);
        final before = (p.wasPrice ?? p.price) * qty;
        final off = m['discount'] != null
            ? _num(m['discount'])
            : (before - net > 0.004 ? before - net : 0);
        return CartLine(
          product: p,
          qty: qty,
          price: p.price,
          total: net + off,
          left: p.left,
          discount: off,
        );
      }(),
  ];
  return ShopCart(
    lines: lines,
    count: _int(j['count']) ?? lines.fold<int>(0, (s, l) => s + l.qty),
    // "Cart total" is before the offers (`subtotalBefore`), the
    // discount on its own line.
    subtotal: _numOr(j['subtotalBefore']) ?? _num(j['subtotal']),
    fee: _num(j['fee']),
    total: _num(j['total']),
    freeOver: j['freeAll'] == true ? null : _numOr(j['freeOver']),
    baseFee: j['freeAll'] == true ? 0 : baseFee,
    toFree: _num(j['toFree']),
    store: lines.isEmpty ? null : storeRefFromJson(j['store']),
    minOrder: _numOr(j['minOrder']),
    discount: _num(j['discount']),
    feeBefore: _numOr(j['feeBefore']),
    feeInfo: feeInfoFromJson(j['feeInfo']),
    largeOrder: _str(_map(j['largeOrder'])['text']),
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

/// The window's times on [day], from the server's windows ([slots]: `w10`
/// → `10:00`–`14:00`, as `GET /shop/delivery` names them). Null when the
/// window isn't known: no times are made up.
(DateTime, DateTime)? _windowOn(
  String? day,
  String? slot,
  Map<String, (String, String)> slots,
) {
  final w = slots[slot];
  if (w == null) return null;
  final from = qatarAt(day, w.$1);
  final to = qatarAt(day, w.$2);
  return from == null || to == null ? null : (from, to);
}

/// An address the API sends (a saved one, or an order's copy).
ShopAddress shopAddressFromJson(Map<String, dynamic> j) {
  final area = j['area'];
  final areaKey = area is Map ? '${area['key'] ?? ''}' : '${area ?? ''}';
  final label = '${j['label'] ?? ''}'.trim();
  // The API's `kind`; older rows without one are read from the label.
  final kind = switch ('${j['kind'] ?? ''}') {
    final k when k == 'home' || k == 'work' || k == 'other' => k,
    _ => switch (label.toLowerCase()) {
      'home' || '' => 'home',
      'work' || 'office' => 'work',
      _ => 'other',
    },
  };
  return ShopAddress(
    id: '${j['id'] ?? ''}',
    kind: kind,
    label: kind == 'other' ? label : '',
    propertyType: '${j['propertyType'] ?? ''}',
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
          // api_rem C31: no `endAt` yet; the start, not a made-up length.
          to: _time(v['endAt']) ?? start,
          address: shopAddressFromJson(_map(v['address'])),
        );
  }
  final now = _map(j['now']);
  final nowEta = _map(now['eta']);
  return DeliveryOptions(
    days: days,
    visit: visit,
    now: now.isEmpty
        ? null
        : NowDelivery(
            offered: now['offered'] == true,
            available: now['available'] == true,
            etaMin: _int(nowEta['min']),
            etaMax: _int(nowEta['max']),
            why: _str(now['why']),
          ),
  );
}

const _steps = {
  'placed': ShopStatus.placed,
  'accepted': ShopStatus.confirmed,
  'confirmed': ShopStatus.confirmed,
  'packed': ShopStatus.packed,
  'out': ShopStatus.out,
  'delivered': ShopStatus.delivered,
  'cancelled': ShopStatus.cancelled,
};

/// An order row (`GET /shop/orders`), or one with its `items`
/// (`GET /shop/orders/{id}`). [slots] are the server's delivery windows
/// by id, for the times of a window delivery.
ShopOrder shopOrderFromJson(
  Map<String, dynamic> j, {
  Map<String, (String, String)> slots = const {},
}) {
  final times = {
    // `steps[]` (`{key, at}`) first, then `times`.
    for (final st in _list(j['steps']))
      if (_str(_map(st)['key']) case final k?) k: _map(st)['at'],
    for (final e in _map(j['times']).entries)
      if (e.value != null) e.key: e.value,
  };
  final placedAt = _time(times['placed']) ?? _time(j['createdAt']);
  final d = _map(j['delivery']);
  final type = '${d['type'] ?? 'window'}';
  final visit = _map(d['visit']);
  final isVisit = type == 'visit';
  final w = _map(d['window']);
  final window =
      _windowOn(_str(d['day']), _str(d['slot']), slots) ??
      switch ((_time(w['from']), _time(w['to']))) {
        (final a?, final b?) => (a, b),
        _ => null,
      };
  final vStart = _time(visit['startAt']);
  // As soon as possible: the arrival it was given, from when placed.
  final nowEta = _map(d['eta']);
  final asap = type == 'now' && placedAt != null && nowEta.isNotEmpty
      ? (
          placedAt.add(Duration(minutes: _int(nowEta['min']) ?? 0)),
          placedAt.add(Duration(minutes: _int(nowEta['max']) ?? 0)),
        )
      : null;
  final from = isVisit ? vStart : asap?.$1 ?? window?.$1;
  final to = isVisit ? _time(visit['endAt']) ?? vStart : asap?.$2 ?? window?.$2;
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
            category: cat.isEmpty ? null : cat,
            art: shopArtOf(name, cat),
            photo: _photo(m['photo']),
            name: _bi(name),
            size: _bi(m['size']),
            price: _num(m['price']),
            qty: _int(m['qty']) ?? 1,
            total: _num(m['total']),
            returnable: _int(m['returnable']),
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
        // `accepted` and `confirmed` are one step: the first one sent.
        if (_time(times[e.key]) case final at?)
          if (!(e.key == 'confirmed' && _time(times['accepted']) != null))
            OrderStep(status: e.value, at: at, by: 'system'),
    ],
    placedAt: fallback,
    deliveredAt: _time(times['delivered']),
    cancelledAt: _time(times['cancelled']),
    statusLabel: _str(j['statusLabel'] ?? j['statusName']),
    store: storeRefFromJson(j['store']),
    cancellable: _map(j['can'])['cancel'] is bool
        ? _map(j['can'])['cancel'] as bool
        : null,
    driverName: _str(_map(j['driver'])['name']),
    driverPhone: _str(_map(j['driver'])['phone']),
    stage: _str(j['stage']),
    stageLabel: _str(j['stageLabel']),
    canReturn:
        _map(j['returns'])['canAsk'] == true ||
        _map(j['can'])['return'] == true,
    returnWhy: _str(_map(j['returns'])['whyText']),
    returnUntil: _time(_map(j['returns'])['until']),
    etaMin: _int(_map(j['tracking'])['etaMin']),
    etaAt: _time(_map(j['tracking'])['eta']),
    late: _map(j['tracking'])['late'] == true,
    deliveryPhotos: [
      for (final f in _list(j['deliveryPhotos']))
        if (remoteFileFromJson(_map(f)) case final r?) r,
    ],
    cancelReason: _cancelReason(j),
    cancelledBy: _cancelledBy(j),
  );
}

/// `cancel.by` (`you` · `cleany`, C144), else the cancelled step's `by` in
/// `history`.
String? _cancelledBy(Map<String, dynamic> j) {
  final by =
      _str(_map(j['cancel'])['by']) ??
      [
        for (final e in _list(j['history']).reversed)
          if (_map(e)['status'] == 'cancelled') _str(_map(e)['by']),
      ].firstOrNull;
  return by == 'you' || by == 'cleany' ? by : null;
}

/// Why the order was cancelled or rejected: `cancel.reason` (asked for in
/// C144/B-4); the order reply has no `cancel` object today, so also the
/// reason or note on its `history` entry for that status (A-8). Null: none
/// sent, nothing shown.
String? _cancelReason(Map<String, dynamic> j) {
  final direct =
      _str(_map(j['cancel'])['reason']) ??
      _str(_map(j['cancellation'])['reason']);
  if (direct != null) return direct;
  for (final e in _list(j['history']).reversed) {
    final m = _map(e);
    if (m['status'] == 'cancelled' || m['status'] == 'rejected') {
      return _str(m['reason']) ?? _str(m['note']);
    }
  }
  return null;
}

/// The API's error codes in the ones the Shop's screens branch on
/// (`out_of_stock`, `price_changed`...). The server's message stays.
String shopErrorCode(String code) => switch (code) {
  'OUT_OF_STOCK' => 'out_of_stock',
  'MAX_QTY' => 'max_qty',
  'PRODUCT_NOT_FOUND' || 'SHOP_ORDER_NOT_FOUND' => 'not_found',
  'SHOP_CLOSED' || 'STORE_CLOSED' => 'shop_closed',
  'CART_OTHER_STORE' => 'cart_other_store',
  'BELOW_MIN_ORDER' || 'MIN_ORDER' => 'min_order',
  'CART_EMPTY' => 'cart_empty',
  'WINDOW_CLOSED' || 'NO_DELIVERY_TIME' => 'window_closed',
  'VISIT_UNAVAILABLE' => 'visit_unavailable',
  'ADDRESS_REQUIRED' || 'ADDRESS_NOT_FOUND' => 'no_address',
  'AREA_NOT_FOUND' || 'AREA_NOT_SERVED' => 'outside_area',
  'PRICE_CHANGED' => 'price_changed',
  'TOO_LATE' => 'too_late',
  'ALREADY_CANCELLED' => 'already_cancelled',
  'CARD_PAYMENT_OFF' => 'card_off',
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
  ApiShopRepository(this._remote, {this.visitLookup, this.language});

  /// The app's language (the requests' `Accept-Language`): the orders kept
  /// are worded in it, so they're read again after a switch.
  final String Function()? language;
  String? _ordersLanguage;

  final ShopRemoteDataSource _remote;

  /// The app's own copy of a booking, for a delivery with a visit.
  final ShopVisit? Function(String bookingId)? visitLookup;

  final _events = StreamController<ShopOrderEvent>.broadcast();
  String? _customer;
  num? _baseFee;
  ShopCart _cart = ShopCart.empty;
  final _orders = <String, ShopOrder>{};

  /// What of each list row moves without its status (the step, the
  /// payment, a return, the driver, what can be done): read again when
  /// it changes.
  final _orderRows = <String, String>{};

  static String _rowKey(Map<String, dynamic> row) => jsonEncode([
    row['status'],
    row['stage'],
    row['payment'],
    row['returns'],
    row['driver'],
    row['can'],
  ]);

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

  /// No `/shop/stores` yet (404 or `ROUTE_NOT_FOUND`): one shop.
  static bool _missing(AppException e) =>
      e is NotFoundException ||
      e.statusCode == 404 ||
      e.errorCode == 'ROUTE_NOT_FOUND' ||
      e.errorCode == 'NOT_FOUND';

  @override
  Future<ApiResult<List<Storefront>>> stores({ShopAddress? address}) async {
    try {
      final id = address?.id;
      final rows = id == null || id.isEmpty
          ? await _remote.stores()
          : await _remote.stores(addressId: id);
      return ApiResult.success([for (final r in rows) storefrontFromJson(r)]);
    } on AppException catch (e) {
      if (_missing(e)) return const ApiResult.success([]);
      return ApiResult.error(e);
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  String? _store;

  @override
  String? get storeId => _store;

  @override
  void useStore(String? id) {
    _store = id;
    // Cleany's own shop is GET /shop with no `store`.
    _remote.store = id == _featuredId ? null : id;
  }

  /// Cleany's own shop on the Mart (`featured`).
  String? _featuredId;

  @override
  Future<ApiResult<ShopMart?>> mart({ShopAddress? address}) async {
    final id = address?.id;
    _remote.addressId = id == null || id.isEmpty ? null : id;
    try {
      final m = shopMartFromJson(await _remote.mart());
      _featuredId = m.featured?.id;
      return ApiResult.success(m);
    } on AppException catch (e) {
      if (_missing(e)) return const ApiResult.success(null);
      return ApiResult.error(_recode(e));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<StoresPage>> storesPage({
    ShopAddress? address,
    List<String> filters = const [],
    String? q,
    bool bigBrand = false,
    int page = 1,
    int pageSize = 20,
  }) => _guard(() async {
    final id = address?.id;
    final data = await _remote.storesPage(
      addressId: id == null || id.isEmpty ? null : id,
      filters: filters,
      q: q,
      bigBrand: bigBrand,
      page: page,
      pageSize: pageSize,
    );
    return storesPageFromJson(
      data,
      filters: filters,
      q: q,
      bigBrand: bigBrand,
      page: page,
    );
  });

  @override
  Future<ApiResult<ShopCart>> clearCart() =>
      _guard(() async => _keep(await _remote.clearCart()));

  @override
  Future<ApiResult<ShopLiveTicket?>> liveTicket() async {
    try {
      final j = await _remote.live();
      final url = _str(j['url']);
      final ticket = _str(j['ticket']);
      if (url == null || ticket == null) return const ApiResult.success(null);
      return ApiResult.success(
        ShopLiveTicket(
          url: url,
          path: _str(j['path']) ?? '/socket.io',
          ticket: ticket,
        ),
      );
    } on AppException catch (e) {
      // The live service isn't set up: poll instead.
      if (e.errorCode == 'LIVE_OFF' || _missing(e)) {
        return const ApiResult.success(null);
      }
      return ApiResult.error(_recode(e));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<ReturnReasons>> returnReasons() => _guard(() async {
    final j = await _remote.returnReasons();
    return ReturnReasons(
      reasons: [
        for (final r in _list(j['reasons']))
          ReturnReason(
            key: '${_map(r)['key']}',
            label: '${_map(r)['label'] ?? _map(r)['key']}',
            photoRequired: _map(r)['photoRequired'] == true,
          ),
      ],
      photosMax: _int(j['photosMax']) ?? 4,
    );
  });

  @override
  Future<ApiResult<ShopReturn>> createReturn(
    String orderId, {
    required String reason,
    required List<({String productId, int qty})> items,
    List<String> photos = const [],
    String? note,
  }) => _guard(
    () async => shopReturnFromJson(
      await _remote.createReturn(
        orderId,
        reason: reason,
        items: [
          for (final x in items) {'productId': x.productId, 'qty': x.qty},
        ],
        photos: photos,
        note: note,
      ),
    ),
  );

  @override
  Future<ApiResult<List<ShopReturn>>> returns({String? tab, String? orderId}) =>
      _guard(() async {
        final page = await _remote.returns(tab: tab, orderId: orderId);
        return [for (final r in page.items) shopReturnFromJson(r)];
      });

  @override
  Future<ApiResult<ShopReturn>> returnOf(String id) =>
      _guard(() async => shopReturnFromJson(await _remote.returnOf(id)));

  @override
  Future<ApiResult<ShopReturn>> escalateReturn(String id, {String? note}) =>
      _guard(() async {
        await _remote.escalateReturn(id, note: note);
        return shopReturnFromJson(await _remote.returnOf(id));
      });

  @override
  Future<ApiResult<ShopReturn>> cancelReturn(String id) => _guard(() async {
    await _remote.cancelReturn(id);
    return shopReturnFromJson(await _remote.returnOf(id));
  });

  @override
  Future<ApiResult<ShopSearchResult>?> search(
    String q, {
    String? store,
    String? category,
  }) async {
    try {
      return ApiResult.success(
        shopSearchFromJson(
          await _remote.search(
            q,
            store: store,
            category: category == null ? null : _apiCat(category),
          ),
        ),
      );
    } on AppException catch (e) {
      if (_missing(e)) return null;
      return ApiResult.error(e);
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<ShopCatalog>> catalog() => _guard(() async {
    final c = shopCatalogFromJson(await _remote.catalog());
    ShopTints.put(c.categories);
    _baseFee = c.settings.fee;
    return c;
  });

  @override
  Future<ApiResult<List<ShopProduct>>> categoryProducts(
    String category, {
    String sort = 'recommended',
  }) => _guard(() async {
    final json = await _remote.categoryProducts(
      category: category == 'best' || category == 'all'
          ? null
          : _apiCat(category),
      bestSeller: category == 'best',
      // The shop's own order is the default: nothing sent.
      sort: sort == 'recommended' ? null : sort,
    );
    return shopCatalogFromJson(json).products;
  });

  @override
  Future<ApiResult<ShopProduct>> product(String id) =>
      _guard(() async => shopProductFromJson(await _remote.product(id)));

  ShopCart _keep(Map<String, dynamic> json) {
    _cart = shopCartFromJson(json, baseFee: _baseFee);
    // Only with several shops: one shop sends no `store` anywhere.
    if (_store != null) _remote.cartStore = _cart.store?.id;
    return _cart;
  }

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
  Future<ApiResult<ShopCart>> add(
    String productId,
    int n, {
    bool replace = false,
  }) async {
    if (!replace) return setQty(productId, _cart.qtyOf(productId) + n);
    return _guard(
      () async => _keep(await _remote.setQty(productId, n, replace: true)),
    );
  }

  Future<Map<String, dynamic>>? _deliveryRead;

  /// One `GET /shop/delivery` for the times and the visit's quote read
  /// together.
  Future<Map<String, dynamic>> _deliveryJson() => _deliveryRead ??= _remote
      .delivery()
      .whenComplete(() => _deliveryRead = null);

  /// The windows' times by id (`w10` → 10:00–14:00), from the last
  /// `GET /shop/delivery`, for an order that only names its window.
  final _slotTimes = <String, (String, String)>{};

  @override
  Future<ApiResult<DeliveryOptions>> delivery() => _guard(() async {
    final json = await _deliveryJson();
    _learnSlots(json);
    return deliveryFromJson(json, known: visitLookup);
  });

  /// The windows' times, read once when no delivery times were read yet.
  Future<Map<String, (String, String)>> _slots() async {
    if (_slotTimes.isEmpty) {
      try {
        _learnSlots(await _deliveryJson());
      } on AppException {
        // The order's times stay unknown until the next read.
      }
    }
    return _slotTimes;
  }

  void _learnSlots(Map<String, dynamic> json) {
    for (final d in _list(json['days'])) {
      for (final s in _list(_map(d)['slots'])) {
        final x = _map(s);
        final id = _str(x['id']);
        final from = _str(x['from']);
        final to = _str(x['to']);
        if (id != null && from != null && to != null) {
          _slotTimes[id] = (from, to);
        }
      }
    }
  }

  /// The cart's totals for a window; for the next visit, the server's
  /// own quote (`POST /shop/quote` `{type: visit, bookingId}`). When that
  /// can't be read, the window's totals: the server checks the total
  /// again when the order is placed (`expectTotal`).
  @override
  Future<ApiResult<ShopCart>> quote({required bool visit}) async {
    final r = await cart();
    if (!visit || r.dataOrNull?.lines.isEmpty != false) return r;
    try {
      final v = _map((await _deliveryJson())['visit']);
      final bookingId = _str(v['bookingId']);
      if (bookingId == null) return r;
      final json = await _remote.quote({
        'type': 'visit',
        'bookingId': bookingId,
      });
      return ApiResult.success(shopCartFromJson(json, baseFee: _baseFee));
    } on AppException {
      return r;
    }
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
      // Cleany Mart: as soon as possible.
      AsapChoice() => {'type': 'now'},
    },
    if (r.delivery is! VisitChoice && r.address != null)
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
      final o = shopOrderFromJson(json, slots: _slotTimes);
      _orders[id] = o;
      // The server empties the cart with the order: so does this copy (a
      // read started before isn't reused), so the next items start from 0.
      _cart = ShopCart.empty;
      _reading = null;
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

  final Map<String, Future<Map<String, dynamic>>> _orderLoads = {};

  Future<List<ShopOrder>> _ordersOf(List<Map<String, dynamic>> rows) async {
    final lang = language?.call();
    if (lang != _ordersLanguage) {
      _orders.clear();
      _orderRows.clear();
      _ordersLanguage = lang;
    }
    final out = <ShopOrder>[];
    // The details (items, history) only for the first few, the ones the
    // Shop page shows; the rest from their list rows until opened.
    var detailed = 0;
    for (final row in rows) {
      final id = '${row['id']}';
      final before = _orders[id];
      final status = '${row['status']}';
      var o = before;
      // The details again only for a new order or one whose row moved
      // (status, step, payment, return): the list is polled while one is
      // on its way.
      final key = _rowKey(row);
      final moved = o != null && (o.status != status || _orderRows[id] != key);
      if (moved || (o == null && detailed < 5)) {
        // A fetch already under way for it (another load) is shared.
        final load = _orderLoads[id] ??= _remote
            .order(id)
            // A block: returning the removed future would make
            // whenComplete wait for itself (and hang).
            .whenComplete(() {
              _orderLoads.remove(id);
            });
        o = shopOrderFromJson(await load, slots: await _slots());
        detailed++;
      } else if (o == null) {
        o = shopOrderFromJson(row, slots: await _slots());
      }
      _orderRows[id] = key;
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
    final o = shopOrderFromJson(await _remote.order(id), slots: await _slots());
    _orders[id] = o;
    return o;
  });

  @override
  Future<ApiResult<ShopTracking?>> tracking(String id) async {
    try {
      return ApiResult.success(shopTrackingFromJson(await _remote.track(id)));
    } on AppException catch (e) {
      // No tracking for this order (yet): today's page, no map.
      if (_missing(e)) return const ApiResult.success(null);
      return ApiResult.error(_recode(e));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  @override
  Future<ApiResult<ShopOrder>> cancel(String id) => _guard(() async {
    await _remote.cancel(id);
    final o = shopOrderFromJson(await _remote.order(id), slots: await _slots());
    _orders[id] = o;
    _emit('shop_cancelled', o);
    return o;
  });

  @override
  Future<ApiResult<BuyAgainResult>> buyAgain(
    String id, {
    bool replace = false,
  }) => _guard(() async {
    final json = replace
        ? await _remote.buyAgain(id, replace: true)
        : await _remote.buyAgain(id);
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

/// `#3E7C6B` → ARGB, or null.
int? _hex(Object? v) {
  final s = '${v ?? ''}'.replaceFirst('#', '');
  if (s.length != 6) return null;
  final n = int.tryParse(s, radix: 16);
  return n == null ? null : 0xFF000000 | n;
}

/// [argb] mixed toward white by [t] (0–1): a gradient's soft side.
int _mix(int argb, double t) {
  int ch(int shift) {
    final c = (argb >> shift) & 0xFF;
    return (c + (255 - c) * t).round();
  }

  return 0xFF000000 | ch(16) << 16 | ch(8) << 8 | ch(0);
}
