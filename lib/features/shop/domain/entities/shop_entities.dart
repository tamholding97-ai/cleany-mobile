import 'package:equatable/equatable.dart';

import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../../booking/domain/entities/booking_entities.dart' show RemoteFile;

/// The shop's rules: `SHOP_RULES` in `data/shopCatalog.js`. The sample
/// shop's only: against the API every one of them is the server's
/// (`GET /shop` `settings`, `GET /shop/cart`, `GET /shop/delivery`).
abstract final class ShopRules {
  static const num fee = 10;
  static const num freeOver = 150;
  static const int maxQty = 10;
  static const int lowStock = 5;
  static const int days = 7;
  static const int cutoffMin = 120;
  static const int visitCutoffMin = 180;
  static const int fridayFrom = 14 * 60;
}

/// `stockState`.
enum StockState { inStock, low, out }

/// One of the six categories. [tint1] and [tint2] are `0xAARRGGBB`.
class ShopCategory extends Equatable {
  const ShopCategory({
    required this.key,
    required this.name,
    required this.desc,
    required this.tint1,
    required this.tint2,
    this.photo,
  });

  final String key;
  final Bilingual name, desc;
  final int tint1, tint2;

  /// The category's picture (URL), when the shop sends one.
  final String? photo;

  @override
  List<Object?> get props => [key];
}

class ShopProduct extends Equatable {
  const ShopProduct({
    required this.id,
    required this.category,
    required this.art,
    required this.name,
    required this.size,
    required this.price,
    required this.left,
    required this.state,
    required this.rating,
    required this.reviews,
    required this.desc,
    required this.how,
    this.best = false,
    this.team = false,
    this.photo,
    this.wasPrice,
    this.offer,
  });

  final String id, category, art;

  /// The shop's offer on it (`offer {type, value, label}`): "15% OFF",
  /// "Buy 1 Get 1". The cart takes it off the line.
  final ProductOffer? offer;
  final Bilingual name, size, desc, how;
  final num price;
  final int left;
  final StockState state;

  /// 0 reviews: no rating to show (the API has none for products yet).
  final double rating;
  final int reviews;
  final bool best, team;

  /// The dashboard's photo URL, shown instead of [art] when there is one.
  final String? photo;

  /// The price before a discount (`wasPrice`), when the shop sends one
  /// above [price]: shown struck through with the saving.
  final num? wasPrice;

  /// Whole percent off [wasPrice], or null with no discount.
  int? get percentOff {
    final was = wasPrice;
    if (was == null || was <= price || was <= 0) return null;
    return ((was - price) / was * 100).round();
  }

  ShopProduct copyWith({Bilingual? desc, Bilingual? how}) => ShopProduct(
    id: id,
    category: category,
    art: art,
    name: name,
    size: size,
    price: price,
    left: left,
    state: state,
    rating: rating,
    reviews: reviews,
    desc: desc ?? this.desc,
    how: how ?? this.how,
    best: best,
    team: team,
    photo: photo,
    wasPrice: wasPrice,
    offer: offer,
  );

  @override
  List<Object?> get props => [
    id,
    price,
    wasPrice,
    offer,
    left,
    state,
    desc,
    how,
  ];
}

class ShopSettings extends Equatable {
  const ShopSettings({
    required this.fee,
    required this.freeOver,
    this.maxPerProduct,
  });

  /// Null when the server doesn't say: the text that would show it is
  /// left out.
  final num? fee, freeOver;

  /// How many of one product an order can have (`settings.maxPerProduct`);
  /// null: only the stock limits it (the server still answers `MAX_QTY`).
  final int? maxPerProduct;

  /// The most of one product a customer can have with [left] in stock.
  int cap(int left) {
    final max = maxPerProduct;
    return max == null || left < max ? left : max;
  }

  @override
  List<Object?> get props => [fee, freeOver, maxPerProduct];
}

/// `shop.catalog()`.
class ShopCatalog extends Equatable {
  const ShopCatalog({
    required this.categories,
    required this.products,
    required this.settings,
    required this.open,
  });

  final List<ShopCategory> categories;
  final List<ShopProduct> products;
  final ShopSettings settings;
  final bool open;

  ShopProduct? productOf(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  ShopCategory? categoryOf(String key) {
    for (final c in categories) {
      if (c.key == key) return c;
    }
    return null;
  }

  @override
  List<Object?> get props => [categories, products, settings, open];
}

class CartLine extends Equatable {
  const CartLine({
    required this.product,
    required this.qty,
    required this.price,
    required this.total,
    required this.left,
    this.discount = 0,
  });

  final ShopProduct product;
  final int qty;
  final num price, total;
  final int left;

  /// What the product's offer takes off this line (0: none).
  final num discount;

  /// The line after its offer.
  num get net => ((total - discount) * 100).round() / 100;

  String get id => product.id;

  @override
  List<Object?> get props => [product, qty, price, total, left, discount];
}

/// `shop.cart()` / `shop.quote()`: lines and the server's totals.
class ShopCart extends Equatable {
  const ShopCart({
    required this.lines,
    required this.count,
    required this.subtotal,
    required this.fee,
    required this.total,
    required this.freeOver,
    required this.baseFee,
    required this.toFree,
    this.store,
    this.minOrder,
    this.discount = 0,
    this.feeBefore,
    this.feeInfo,
    this.largeOrder,
  });

  static const empty = ShopCart(
    lines: [],
    count: 0,
    subtotal: 0,
    fee: 0,
    total: 0,
    freeOver: null,
    baseFee: null,
    toFree: 0,
  );

  final List<CartLine> lines;
  final int count;
  final num subtotal, fee, total, toFree;

  /// The free-delivery amount and the usual fee; null until the server
  /// has said (nothing is shown for them then).
  final num? freeOver, baseFee;

  /// The shop the lines are from (`store`), with several shops; null with
  /// one shop or an empty cart.
  final StoreRef? store;

  /// The shop's minimum order (`minOrder`), when it has one.
  final num? minOrder;

  /// What the offers take off (`discount`); [subtotal] is before it.
  final num discount;

  /// The usual delivery fee when [fee] is waived (`feeBefore`): shown
  /// struck through next to "Free".
  final num? feeBefore;

  /// The (?) sheet's words about the fee (`feeInfo`); null: no (?).
  final FeeInfo? feeInfo;

  /// A large order (`largeOrder.text`, after delivery 8): "20 items or
  /// more: 15 more minutes to get it ready"; null: not one.
  final String? largeOrder;

  /// How much more reaches [minOrder]; 0 when it's reached or none.
  num get toMin {
    final m = minOrder;
    if (m == null || lines.isEmpty || subtotal >= m) return 0;
    return ((m - subtotal) * 100).round() / 100;
  }

  int qtyOf(String id) {
    for (final l in lines) {
      if (l.id == id) return l.qty;
    }
    return 0;
  }

  @override
  List<Object?> get props => [
    lines,
    count,
    subtotal,
    fee,
    total,
    toFree,
    store,
    minOrder,
    discount,
    feeBefore,
    feeInfo,
    largeOrder,
  ];
}

/// Why a delivery window can't be chosen.
enum SlotClosed { friday, closed }

class DeliverySlot extends Equatable {
  const DeliverySlot({
    required this.id,
    required this.from,
    required this.to,
    required this.open,
    this.why,
  });

  /// `w10`, `w14` or `w18`.
  final String id;
  final DateTime from, to;
  final bool open;
  final SlotClosed? why;

  @override
  List<Object?> get props => [id, from, to, open, why];
}

class DeliveryDay extends Equatable {
  const DeliveryDay({required this.day, required this.slots});

  /// `yyyy-MM-dd`, in Qatar.
  final String day;
  final List<DeliverySlot> slots;

  DeliverySlot? slotOf(String? id) {
    for (final s in slots) {
      if (s.id == id && s.open) return s;
    }
    return null;
  }

  DeliverySlot? get firstOpen {
    for (final s in slots) {
      if (s.open) return s;
    }
    return null;
  }

  bool get anyOpen => firstOpen != null;

  @override
  List<Object?> get props => [day, slots];
}

/// A saved place, or the snapshot of one kept on an order.
class ShopAddress extends Equatable {
  const ShopAddress({
    required this.id,
    required this.kind,
    this.label = '',
    required this.propertyType,
    required this.area,
    this.zone = '',
    this.street = '',
    this.building = '',
    this.buildingName = '',
    this.unit = '',
    this.isDefault = false,
  });

  final String id;

  /// `home`, `work` or `other`.
  final String kind;
  final String label;

  /// `apartment`, `villa` or `office`.
  final String propertyType;

  /// An `AREAS` id: `pearl`, `lusail`...
  final String area;
  final String zone, street, building, buildingName, unit;
  final bool isDefault;

  @override
  List<Object?> get props => [
    id,
    kind,
    label,
    propertyType,
    area,
    zone,
    street,
    building,
    buildingName,
    unit,
    isDefault,
  ];
}

/// The customer's next visit: what `shop.delivery().visit` reads from the
/// bookings. [status] uses the booking statuses (`confirmed`, `assigned`,
/// `in_progress`, `completed`, `cancelled`, `unable`).
class ShopVisit extends Equatable {
  const ShopVisit({
    required this.bookingId,
    required this.ref,
    required this.from,
    required this.to,
    required this.address,
    this.status = 'confirmed',
    this.startedAt,
    this.completedAt,
  });

  final String bookingId, ref;
  final DateTime from, to;
  final ShopAddress address;
  final String status;
  final DateTime? startedAt, completedAt;

  @override
  List<Object?> get props => [bookingId, ref, from, to, address, status];
}

class DeliveryOptions extends Equatable {
  const DeliveryOptions({required this.days, this.visit, this.now});

  final List<DeliveryDay> days;
  final ShopVisit? visit;

  /// Delivered as soon as possible (`now`): null when not offered.
  final NowDelivery? now;

  /// The first window still open, today or later.
  DeliverySlot? get firstOpen {
    for (final d in days) {
      final s = d.firstOpen;
      if (s != null) return s;
    }
    return null;
  }

  DeliveryDay? dayOf(String? day) {
    for (final d in days) {
      if (d.day == day) return d;
    }
    return null;
  }

  @override
  List<Object?> get props => [days, visit];
}

/// What the customer picked on Checkout.
sealed class DeliveryChoice {
  const DeliveryChoice();
}

class WindowChoice extends DeliveryChoice {
  const WindowChoice({required this.day, required this.slot});

  final String day, slot;
}

/// As soon as the shop can (several shops): `{type: asap}`.
class AsapChoice extends DeliveryChoice {
  const AsapChoice();
}

class VisitChoice extends DeliveryChoice {
  const VisitChoice({required this.bookingId});

  final String bookingId;
}

/// `online`, `card_on_delivery` or `cash`.
abstract final class ShopPay {
  static const online = 'online';
  static const cardOnDelivery = 'card_on_delivery';
  static const cash = 'cash';
  static const all = [online, cardOnDelivery, cash];
}

/// The card typed in the payment sheet. Goes to the provider, never kept.
class ShopCard {
  const ShopCard({required this.number});

  final String number;
}

class PlaceOrderRequest {
  const PlaceOrderRequest({
    required this.idempotencyKey,
    required this.delivery,
    required this.payMethod,
    required this.expectTotal,
    this.address,
    this.card,
  });

  final String idempotencyKey;
  final DeliveryChoice delivery;

  /// Null for a delivery with a visit.
  final ShopAddress? address;
  final String payMethod;
  final ShopCard? card;
  final num expectTotal;
}

class OrderItem extends Equatable {
  const OrderItem({
    required this.id,
    required this.art,
    required this.name,
    required this.size,
    required this.price,
    required this.qty,
    required this.total,
    this.returnable,
    this.photo,
    this.category,
  });

  final String id, art;
  final String? photo;

  /// The shop category (its tint behind the art); the API's `category`.
  final String? category;
  final Bilingual name, size;
  final num price;
  final int qty;
  final num total;

  /// How many can still be returned (`returnable`); null: not said.
  final int? returnable;

  @override
  List<Object?> get props => [id, price, qty];
}

class OrderDelivery extends Equatable {
  const OrderDelivery({
    required this.isVisit,
    this.day,
    this.slot,
    this.bookingId,
    this.bookingRef,
    required this.from,
    required this.to,
    required this.fee,
    this.movedFrom,
  });

  final bool isVisit;
  final String? day, slot, bookingId, bookingRef;
  final DateTime from, to;
  final num fee;

  /// The visit's ref, when a cancelled visit moved this delivery.
  final String? movedFrom;

  OrderDelivery copyWith({DateTime? from, DateTime? to}) => OrderDelivery(
    isVisit: isVisit,
    day: day,
    slot: slot,
    bookingId: bookingId,
    bookingRef: bookingRef,
    from: from ?? this.from,
    to: to ?? this.to,
    fee: fee,
    movedFrom: movedFrom,
  );

  @override
  List<Object?> get props => [isVisit, day, slot, bookingId, from, to, fee];
}

class OrderPayment extends Equatable {
  const OrderPayment({
    required this.method,
    required this.status,
    required this.amount,
    this.txn,
    this.cardBrand,
    this.cardLast4,
    this.paidAt,
    this.refundedAt,
    this.receiptNo,
  });

  /// [ShopPay].
  final String method;

  /// `paid`, `refunded`, `due`, `collected` or `void`.
  final String status;
  final num amount;
  final String? txn, cardBrand, cardLast4;
  final DateTime? paidAt, refundedAt;
  final String? receiptNo;

  bool get hasCard => cardBrand != null;

  OrderPayment copyWith({
    String? status,
    DateTime? paidAt,
    DateTime? refundedAt,
    String? receiptNo,
  }) => OrderPayment(
    method: method,
    status: status ?? this.status,
    amount: amount,
    txn: txn,
    cardBrand: cardBrand,
    cardLast4: cardLast4,
    paidAt: paidAt ?? this.paidAt,
    refundedAt: refundedAt ?? this.refundedAt,
    receiptNo: receiptNo ?? this.receiptNo,
  );

  @override
  List<Object?> get props => [method, status, amount, receiptNo];
}

class OrderStep extends Equatable {
  const OrderStep({required this.status, required this.at, required this.by});

  final String status;
  final DateTime at;
  final String by;

  @override
  List<Object?> get props => [status, at, by];
}

/// `confirmed` → `packed` → `out_for_delivery` → `delivered`, or `cancelled`.
abstract final class ShopStatus {
  /// The server's first status: received, not yet confirmed.
  static const placed = 'placed';
  static const confirmed = 'confirmed';
  static const packed = 'packed';
  static const out = 'out_for_delivery';
  static const delivered = 'delivered';
  static const cancelled = 'cancelled';
  static const steps = [placed, confirmed, packed, out, delivered];

  static const _progress = {
    placed: 0.08,
    confirmed: 0.18,
    packed: 0.46,
    out: 0.76,
    delivered: 1.0,
    cancelled: 1.0,
  };

  static bool isKnown(String s) => _progress.containsKey(s);

  /// The tracking bar's fill; a status the app doesn't know yet shows at
  /// the start (never a crash).
  static double progressOf(String s) => _progress[s] ?? _progress[placed]!;
}

class ShopOrder extends Equatable {
  const ShopOrder({
    required this.id,
    required this.ref,
    required this.items,
    required this.subtotal,
    required this.fee,
    required this.total,
    required this.delivery,
    required this.address,
    required this.payment,
    required this.status,
    required this.history,
    required this.placedAt,
    this.deliveredAt,
    this.cancelledAt,
    this.statusLabel,
    this.cancellable,
    this.driverName,
    this.etaMin,
    this.etaAt,
    this.late = false,
    this.deliveryPhotos = const [],
    this.cancelReason,
    this.cancelledBy,
    this.store,
    this.stage,
    this.stageLabel,
    this.driverPhone,
    this.canReturn = false,
    this.returnWhy,
    this.returnUntil,
  });

  final String id, ref;

  /// The server's delivery stage (`stage`: accepted · ready ·
  /// driver_assigned · picked_up · on_the_way · arrived · delivered ·
  /// failed…) and its words.
  final String? stage, stageLabel;

  /// The driver's number, only while it's under way.
  final String? driverPhone;

  /// Items can be returned now (`returns.canAsk`), until [returnUntil];
  /// [returnWhy]: why not, in words.
  final bool canReturn;
  final String? returnWhy;
  final DateTime? returnUntil;

  /// The shop the order is from (`store`), with several shops.
  final StoreRef? store;

  /// The driver's name (`driver.name`), sent once one is assigned.
  final String? driverName;

  /// Minutes until arrival (`tracking.etaMin`), while on the way.
  final int? etaMin;

  /// When the driver should arrive (`tracking.eta`). Past it, [etaMin] is
  /// stale (QA B #12: "about 5 min" hours later).
  final DateTime? etaAt;

  /// `tracking.late`: the delivery time has ended and it isn't delivered
  /// (C146); the server then moves `eta` 15 minutes ahead each read.
  final bool late;

  /// Minutes until arrival now: from [etaAt] when sent (null once it has
  /// passed), else [etaMin].
  int? etaMinutesAt(DateTime now) {
    // Late: the server's moving estimate isn't a promise (C146).
    if (late) return null;
    final at = etaAt;
    if (at == null) return etaMin;
    if (!at.isAfter(now)) return null;
    return (at.difference(now).inSeconds / 60).ceil();
  }

  /// The driver's arrival time has passed and it isn't delivered.
  bool etaPassed(DateTime now) =>
      status == ShopStatus.out && etaAt != null && !etaAt!.isAfter(now);

  /// The driver's photos at the door (`deliveryPhotos`), private files.
  final List<RemoteFile> deliveryPhotos;

  /// Why it was cancelled (`cancel.reason`), when sent.
  final String? cancelReason;

  /// Who cancelled it (`cancel.by`): `you` or `cleany` (C144).
  final String? cancelledBy;

  /// The server's own name for the status (`statusLabel`), when sent.
  final String? statusLabel;

  /// The server's `can.cancel`, when sent.
  final bool? cancellable;
  final List<OrderItem> items;
  final num subtotal, fee, total;
  final OrderDelivery delivery;
  final ShopAddress address;
  final OrderPayment payment;
  final String status;
  final List<OrderStep> history;
  final DateTime placedAt;
  final DateTime? deliveredAt, cancelledAt;

  bool get isVisit => delivery.isVisit;
  bool get isLive =>
      status != ShopStatus.delivered && status != ShopStatus.cancelled;

  /// The server's `can.cancel`; without it, until it's packed.
  bool get canCancel =>
      cancellable ??
      (status == ShopStatus.placed || status == ShopStatus.confirmed);

  int get itemCount => items.fold(0, (s, x) => s + x.qty);

  /// How many different products (lines), not units: 4 of one product is
  /// one product.
  int get productCount => items.length;

  DateTime? timeOf(String s) {
    for (final h in history) {
      if (h.status == s) return h.at;
    }
    return null;
  }

  ShopOrder copyWith({
    OrderDelivery? delivery,
    OrderPayment? payment,
    String? status,
    List<OrderStep>? history,
    DateTime? deliveredAt,
    DateTime? cancelledAt,
    bool? canReturn,
  }) => ShopOrder(
    id: id,
    ref: ref,
    items: items,
    subtotal: subtotal,
    fee: fee,
    total: total,
    delivery: delivery ?? this.delivery,
    address: address,
    payment: payment ?? this.payment,
    status: status ?? this.status,
    history: history ?? this.history,
    placedAt: placedAt,
    deliveredAt: deliveredAt ?? this.deliveredAt,
    cancelledAt: cancelledAt ?? this.cancelledAt,
    statusLabel: status == null ? statusLabel : null,
    cancellable: status == null ? cancellable : null,
    driverName: driverName,
    etaMin: status == null ? etaMin : null,
    etaAt: status == null ? etaAt : null,
    late: status == null && late,
    deliveryPhotos: deliveryPhotos,
    cancelReason: cancelReason,
    cancelledBy: cancelledBy,
    store: store,
    stage: status == null ? stage : null,
    stageLabel: status == null ? stageLabel : null,
    driverPhone: driverPhone,
    canReturn: canReturn ?? this.canReturn,
    returnWhy: returnWhy,
    returnUntil: returnUntil,
  );

  @override
  List<Object?> get props => [
    id,
    store,
    status,
    stage,
    canReturn,
    delivery,
    payment,
    driverName,
    etaMin,
    etaAt,
    late,
    deliveryPhotos.length,
    cancelReason,
    cancelledBy,
  ];
}

class BuyAgainResult extends Equatable {
  const BuyAgainResult({required this.added, required this.skipped});

  final int added;
  final List<String> skipped;

  @override
  List<Object?> get props => [added, skipped];
}

/// An order reached a new step, for the push banner and the bell:
/// `kind` is `shop_placed`, `shop_packed`, `shop_out`, `shop_delivered`,
/// `shop_cancelled` or `shop_moved`.
class ShopOrderEvent extends Equatable {
  const ShopOrderEvent({required this.kind, required this.order});

  final String kind;
  final ShopOrder order;

  @override
  List<Object?> get props => [kind, order.id, order.status];
}

/// The loaded categories' tints, for a product's art behind it (styling):
/// the shop's own (`GET /shop` categories' `tint`), registered by the
/// repository that read them.
/// A shop as a cart or an order names it: `store {id, name, logo}`.
class StoreRef extends Equatable {
  const StoreRef({
    required this.id,
    required this.name,
    this.logo,
    this.branch,
  });

  final String id;
  final Bilingual name;

  /// The branch's name ("Al Gharrafa"), when the brand has branches.
  final Bilingual? branch;

  /// An image URL or asset; null: the placeholder.
  final String? logo;

  @override
  List<Object?> get props => [id, name.en, name.ar, logo, branch?.en];
}

/// An offer: a product's ("15% OFF", "Buy 1 Get 1") or a shop's badge.
/// [type] `pct` (with [value] percent), `bogo`, or `text`.
class ProductOffer extends Equatable {
  const ProductOffer({required this.type, required this.label, this.value});

  final String type;
  final Bilingual label;
  final num? value;

  bool get isPct => type == 'pct' && (value ?? 0) > 0;
  bool get isBogo => type == 'bogo';

  @override
  List<Object?> get props => [type, value, label.en, label.ar];
}

/// The delivery fee's (?) sheet (`feeInfo`): the server's words and its
/// fees page.
class FeeInfo extends Equatable {
  const FeeInfo({this.title, this.heading, this.text, this.url});

  final Bilingual? title, heading, text;
  final String? url;

  @override
  List<Object?> get props => [title?.en, heading?.en, text?.en, url];
}

/// One shop in the Shop tab (`GET /shop/stores`). Everything but [id],
/// [name] and [open] is optional: what isn't sent isn't shown.
class Storefront extends Equatable {
  const Storefront({
    required this.id,
    required this.name,
    required this.open,
    this.logo,
    this.cover,
    this.tagline,
    this.tags = const [],
    this.rating,
    this.ratingCount,
    this.etaMin,
    this.etaMax,
    this.deliveryFee,
    this.freeOver,
    this.minOrder,
    this.opensAt,
    this.closesAt,
    this.promo,
    this.brand,
    this.branch,
    this.distanceKm,
    this.offer,
    this.featured = false,
    this.deliversHere,
  });

  final String id;
  final Bilingual name;

  /// One of its branches delivers to the address (`deliversHere`); null
  /// without an address. False: listed last, can't be ordered from.
  final bool? deliversHere;

  /// The brand this branch belongs to (`brand`): a brand has one branch
  /// per area; the server sends the one that delivers to the address.
  final String? brand;

  /// The branch's name ("Al Gharrafa") and how far it is.
  final Bilingual? branch;
  final num? distanceKm;

  /// The shop's offer badge ("20% OFF", "Buy 1 Get 1").
  final ProductOffer? offer;

  /// Shown under "Big brands near you".
  final bool featured;

  /// The banner (`banner`, or `cover`).
  final String? logo, cover;
  final Bilingual? tagline, promo;
  final List<Bilingual> tags;
  final double? rating;
  final int? ratingCount;

  /// Delivery time in minutes (`eta {min, max}`).
  final int? etaMin, etaMax;
  final num? deliveryFee, freeOver, minOrder;
  final bool open;
  final DateTime? opensAt, closesAt;

  StoreRef get ref => StoreRef(id: id, name: name, logo: logo, branch: branch);

  /// Free delivery now.
  bool get freeDelivery => deliveryFee != null && deliveryFee! <= 0;

  @override
  List<Object?> get props => [
    id,
    name.en,
    name.ar,
    logo,
    cover,
    open,
    opensAt,
    rating,
    etaMin,
    etaMax,
    deliveryFee,
    freeOver,
    minOrder,
  ];
}

/// `GET /shop/search`: shops and products across the shops.
class ShopSearchResult extends Equatable {
  const ShopSearchResult({
    required this.shops,
    required this.products,
    this.others = const [],
  });

  /// "Other marts near you" when a shop's name was typed (the server's).
  final List<Storefront> others;

  static const empty = ShopSearchResult(shops: [], products: []);

  final List<Storefront> shops;

  /// Each with the shop it's sold in.
  final List<({ShopProduct product, StoreRef? store})> products;

  bool get isEmpty => shops.isEmpty && products.isEmpty;

  @override
  List<Object?> get props => [shops, products];
}

abstract final class ShopTints {
  static final _tints = <String, (int, int)>{};

  static void put(Iterable<ShopCategory> categories) {
    for (final c in categories) {
      _tints[c.key] = (c.tint1, c.tint2);
    }
  }

  /// `(light, deep)`, or null when the category isn't known.
  static (int, int)? of(String? category) =>
      category == null ? null : _tints[category];
}

/// A point on the map: `{lat, lng}` (and the driver's `heading`, `at`).
class GeoPoint extends Equatable {
  const GeoPoint(this.lat, this.lng, {this.heading, this.at});

  final double lat, lng;

  /// Degrees from north, clockwise.
  final double? heading;
  final DateTime? at;

  @override
  List<Object?> get props => [lat, lng, heading, at];
}

/// Who brings the order (`driver`), as the live tracking sends it.
class TrackDriver extends Equatable {
  const TrackDriver({
    required this.name,
    this.phone,
    this.photo,
    this.vehicle,
    this.plate,
    this.location,
  });

  final String name;
  final String? phone, photo, plate;
  final Bilingual? vehicle;
  final GeoPoint? location;

  @override
  List<Object?> get props => [name, phone, photo, vehicle?.en, plate, location];
}

/// `GET /shop/orders/{id}/track`: the live order. The arrival times are
/// the server's (Google Routes on the backend), never worked out here.
class ShopTracking extends Equatable {
  const ShopTracking({
    required this.stage,
    this.etaFrom,
    this.etaTo,
    this.etaOriginalFrom,
    this.etaOriginalTo,
    this.driver,
    this.store,
    this.storeLocation,
    this.destination,
    this.destinationLabel,
    this.destinationAddress,
    this.polyline,
    this.stageLabel,
    this.km,
  });

  /// `placed`, `accepted`, `packing`, `picked_up`, `on_the_way`,
  /// `delivered`, `failed`, `cancelled`.
  final String stage;

  /// The stage in the server's words (`stageLabel`).
  final String? stageLabel;

  /// Kilometres left (`live.km`).
  final num? km;
  final DateTime? etaFrom, etaTo, etaOriginalFrom, etaOriginalTo;
  final TrackDriver? driver;
  final StoreRef? store;
  final GeoPoint? storeLocation, destination;
  final String? destinationLabel, destinationAddress;

  /// The route ahead, courier → customer, Google's encoded polyline;
  /// null: a straight line.
  final String? polyline;

  static const live = {'accepted', 'packing', 'picked_up', 'on_the_way'};

  bool get isLive => live.contains(stage);
  bool get isDone =>
      stage == 'delivered' || stage == 'cancelled' || stage == 'failed';

  /// The driver has the items: heading to the customer.
  bool get pickedUp => stage == 'picked_up' || stage == 'on_the_way';

  /// The courier has set the delivery on its way: the only stage with a
  /// live map and a /track poll (owner, 24 Nov).
  bool get onTheWay => stage == 'on_the_way';

  /// A map needs the order on its way and the driver's position.
  bool get hasMap => onTheWay && driver?.location != null;

  /// The arrival moved from the first promise.
  bool get etaUpdated =>
      etaOriginalFrom != null &&
      etaFrom != null &&
      (etaOriginalFrom != etaFrom || etaOriginalTo != etaTo);

  /// 0 accepted · 1 packing · 2 on the way · 3 delivered.
  int get step => switch (stage) {
    'packing' => 1,
    'picked_up' || 'on_the_way' => 2,
    'delivered' => 3,
    _ => 0,
  };

  @override
  List<Object?> get props => [
    stage,
    etaFrom,
    etaTo,
    etaOriginalFrom,
    etaOriginalTo,
    driver,
    store,
    storeLocation,
    destination,
    polyline,
  ];
}

/// Delivered as soon as possible (`GET /shop/delivery` `now`).
class NowDelivery extends Equatable {
  const NowDelivery({
    required this.offered,
    required this.available,
    this.etaMin,
    this.etaMax,
    this.why,
  });

  final bool offered, available;
  final int? etaMin, etaMax;

  /// not_offered · closed · not_delivered_here.
  final String? why;

  @override
  List<Object?> get props => [offered, available, etaMin, etaMax, why];
}

/// `GET /shop/mart`: the Shop page in one read.
class ShopMart extends Equatable {
  const ShopMart({
    required this.stores,
    this.title,
    this.intro,
    this.featured,
    this.brands = const [],
    this.openCount,
    this.shopOn = true,
    this.filters = const [],
  });

  /// The filter chips (`filters`); empty: the app's own three.
  final List<StoreFilter> filters;

  final String? title, intro;

  /// Cleany's own shop: the banner; it opens the shop with no `store`.
  final Storefront? featured;
  final List<Storefront> brands, stores;
  final int? openCount;
  final bool shopOn;

  @override
  List<Object?> get props => [
    title,
    featured,
    brands,
    stores,
    openCount,
    shopOn,
  ];
}

/// A ticket for the live updates (`GET /shop/live`).
class ShopLiveTicket extends Equatable {
  const ShopLiveTicket({
    required this.url,
    required this.path,
    required this.ticket,
  });

  final String url, path, ticket;

  @override
  List<Object?> get props => [url, path, ticket];
}

/// A return reason (`GET /shop/returns/reasons`).
class ReturnReason extends Equatable {
  const ReturnReason({
    required this.key,
    required this.label,
    this.photoRequired = false,
  });

  final String key, label;
  final bool photoRequired;

  @override
  List<Object?> get props => [key, label, photoRequired];
}

class ReturnReasons extends Equatable {
  const ReturnReasons({required this.reasons, this.photosMax = 4});

  final List<ReturnReason> reasons;
  final int photosMax;

  @override
  List<Object?> get props => [reasons, photosMax];
}

class ReturnItem extends Equatable {
  const ReturnItem({
    required this.productId,
    required this.name,
    required this.qty,
    this.size,
    this.price,
    this.total,
    this.photo,
  });

  final String productId, name;
  final String? size, photo;
  final int qty;
  final num? price, total;

  @override
  List<Object?> get props => [productId, qty];
}

/// A return of a Shop order (`/shop/returns`).
class ShopReturn extends Equatable {
  const ShopReturn({
    required this.id,
    required this.ref,
    required this.status,
    this.statusLabel,
    this.orderId,
    this.orderRef,
    this.store,
    this.reason,
    this.reasonLabel,
    this.refundTotal,
    this.refundFee,
    this.refundMethod,
    this.canCancel = false,
    this.canEscalate = false,
    this.escalateUntil,
    this.items = const [],
    this.photos = const [],
    this.history = const [],
    this.shopAccepted,
    this.shopReason,
    this.cleanyDecision,
    this.escalated = false,
    this.driverName,
    this.driverPhone,
    this.createdAt,
    this.itemCount,
  });

  /// requested · accepted · rejected · escalated · refunded · cancelled.
  final String id, ref, status;
  final String? statusLabel, orderId, orderRef, reason, reasonLabel;
  final StoreRef? store;
  final num? refundTotal, refundFee;
  final String? refundMethod;
  final bool canCancel, canEscalate;
  final DateTime? escalateUntil, createdAt;
  final List<ReturnItem> items;
  final List<RemoteFile> photos;
  final List<({String label, DateTime at})> history;
  final bool? shopAccepted;
  final String? shopReason;

  /// Cleany's decision, once taken (final).
  final String? cleanyDecision;
  final bool escalated;
  final String? driverName, driverPhone;
  final int? itemCount;

  @override
  List<Object?> get props => [
    id,
    status,
    canCancel,
    canEscalate,
    cleanyDecision,
  ];
}

/// A store filter chip (`filters[]`): `offers`, `free_delivery`, `fast`…
class StoreFilter extends Equatable {
  const StoreFilter({required this.key, required this.label, this.icon});

  final String key;

  /// In the request's language.
  final String label;
  final String? icon;

  @override
  List<Object?> get props => [key, label, icon];
}

/// Whether [s] passes the filter [key] on its own fields (when the server
/// doesn't filter): offers · free_delivery · fast (arrives in 30 min).
bool storeMatches(Storefront s, String key) => switch (key) {
  'offers' => s.offer != null,
  'free_delivery' || 'free' => s.freeDelivery,
  'fast' || 'under_30' => (s.etaMax ?? 999) <= 30,
  _ => true,
};

/// Whether [s]'s name or tags hold [q] (when the server doesn't search).
bool storeHas(Storefront s, String q) {
  final w = q.trim().toLowerCase();
  if (w.isEmpty) return true;
  return [
    s.name.en,
    s.name.ar,
    for (final t in s.tags) '${t.en} ${t.ar}',
  ].join(' ').toLowerCase().contains(w);
}

/// A page of `GET /shop/stores` (`{items, total, page, pageSize, pages,
/// openCount}`). [served]: the server paged and filtered it; false: it
/// answered a plain list, so the app filtered and searched it itself.
class StoresPage extends Equatable {
  const StoresPage({
    required this.items,
    required this.page,
    required this.hasMore,
    required this.total,
    this.openCount,
    this.served = true,
    this.filters = const [],
  });

  final List<Storefront> items;
  final int page, total;
  final bool hasMore, served;
  final int? openCount;
  final List<StoreFilter> filters;

  @override
  List<Object?> get props => [items, page, hasMore, total, openCount, served];
}
