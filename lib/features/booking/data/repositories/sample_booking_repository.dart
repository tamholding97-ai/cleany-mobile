import 'dart:async';
import 'dart:math';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/sample/sample_support.dart';
import '../../../../core/utils/i18n.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../../domain/repositories/address_repository.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/services/booking_engine.dart';
import '../sample/sample_team.dart';
import 'sample_address_repository.dart';

class _Job {
  const _Job(
    this.at,
    this.kind, {
    this.bookingId,
    this.requestId,
    this.paymentId,
  });

  final int at;
  final String kind;
  final String? bookingId, requestId, paymentId;
}

class _Checkout {
  _Checkout(this.id, this.userId, this.price);

  final String id, userId;
  final BookingPrice price;
  String? paymentStatus, txn;
  PaymentCard? card;
}

const _afterVisit = ['cash', 'card_on_site', 'pay_link'];
const _payLater = ['card_on_site', 'pay_link'];

Never _fail(String code) => throw sampleError(code);

/// `server/api.js`'s `form`, `quotes`, `bookings`, `payments` and the
/// simulated operations, in memory.
class SampleBookingRepository implements BookingRepository {
  SampleBookingRepository({
    required Catalog catalog,
    required this._addresses,
    required this._customerId,
    int Function()? now,
    Future<void> Function(int minMs, int maxMs)? delay,
    this._simulate = true,
  }) : _nowFn = now ?? (() => DateTime.now().millisecondsSinceEpoch),
       _delay = delay ?? sampleDelay,
       _db = BookingDb(catalog: catalog, employees: sampleEmployees) {
    _seed(_nowFn());
    _arm();
  }

  final AddressRepository _addresses;
  final String? Function() _customerId;
  final int Function() _nowFn;
  final Future<void> Function(int, int) _delay;
  final bool _simulate;
  final BookingDb _db;
  final _changes = StreamController<void>.broadcast();
  final _queue = <_Job>[];
  final _checkouts = <String, _Checkout>{};
  final _random = Random();
  Timer? _timer;

  var _refSeq = 40231;
  var _receiptSeq = 22140;
  var _uidSeq = 0;

  int get _now => _nowFn();

  String _uid(String prefix) =>
      '$prefix${_random.nextInt(1 << 30).toRadixString(36)}${++_uidSeq}';

  String _code(int length) => _random
      .nextInt(1 << 31)
      .toRadixString(36)
      .padLeft(length, '0')
      .toUpperCase()
      .substring(0, length);

  String _nextReceipt() => 'RC-${_receiptSeq++}';

  /// Every change: the sample's tabs are one page each, cheap to read.
  @override
  int revision = 0;

  void _changed() {
    revision++;
    if (!_changes.isClosed) _changes.add(null);
    _arm();
  }

  void dispose() {
    _timer?.cancel();
    _changes.close();
  }

  Future<ApiResult<T>> _commit<T>(int a, int b, T Function() body) async {
    await _delay(a, b);
    try {
      final r = body();
      _changed();
      return ApiResult<T>.success(r);
    } on AppException catch (e) {
      return ApiResult<T>.error(e);
    }
  }

  String _requireUser() => _customerId() ?? _fail('signed_out');

  Booking _own(String user, String id) {
    for (final b in _db.bookings) {
      if (b.id == id && b.userId == user) return b;
    }
    _fail('not_found');
  }

  void _hist(Booking b, String status, {String? note}) {
    b.history.add(HistoryEntry(status, _now, note: note));
    b.status = status;
  }

  // ------------------------------------------------------ reading
  @override
  Stream<void> get changes => _changes.stream;

  @override
  bool get supportsOnlinePayment => true;

  @override
  bool get supportsReviews => true;

  @override
  Future<void> refresh() async {}

  /// The prototype has no initial quotation or site-visit step.
  @override
  Future<ApiResult<void>> approveVisit(String id) =>
      _commit<void>(200, 400, () => _fail('wrong_step'));

  @override
  Future<ApiResult<void>> declineVisit(String id, String reason) =>
      _commit<void>(200, 400, () => _fail('wrong_step'));

  @override
  bool get loaded => true;

  @override
  bool reading(String id) => false;

  @override
  bool availabilityPending(BookingPayload p, String providerId) => false;

  @override
  bool visitTooLong(BookingPayload p, String providerId) => false;

  @override
  bool bookingAvailabilityPending(String id) => false;

  @override
  List<Booking> list() {
    final me = _customerId();
    if (me == null) return const [];
    return _db.bookings.where((b) => b.userId == me && !b.external).toList();
  }

  /// The whole tab as one page: the sample keeps a handful.
  @override
  Future<ApiResult<Paged<Booking>>> tabPage(
    String tab, {
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay(150, 300);
    final rows = page == 1
        ? (list().where((b) => tabOf(b) == tab).toList()..sort(
            (a, b) => tab == 'past'
                ? b.start.compareTo(a.start)
                : a.start.compareTo(b.start),
          ))
        : const <Booking>[];
    return ApiResult.success(
      Paged(items: rows, total: rows.length, page: page, hasMore: false),
    );
  }

  @override
  Booking? peek(String id) => get(id);

  @override
  Future<void> reload(String id) async {}

  @override
  List<FailedUpload> failedUploads(String id) => const [];

  @override
  Future<ApiResult<int>> retryUploads(
    String id, {
    void Function(int index, int count, double progress)? onUpload,
  }) async => const ApiResult.success(0);

  @override
  AppException? detailError(String id) => null;

  @override
  Map<String, int>? get tabCounts {
    final out = {'upcoming': 0, 'active': 0, 'past': 0};
    for (final b in list()) {
      final t = tabOf(b);
      out[t] = (out[t] ?? 0) + 1;
    }
    return out;
  }

  /// Every payment of the customer's bookings, as one page.
  @override
  Future<ApiResult<Paged<Payment>>> paymentsPage({
    int page = 1,
    int pageSize = 20,
  }) async {
    await _delay(150, 300);
    final rows = page == 1
        ? (<Payment>[for (final b in list()) ?payment(b)]
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        : const <Payment>[];
    return ApiResult.success(
      Paged(items: rows, total: rows.length, page: page, hasMore: false),
    );
  }

  @override
  Booking? get(String id) {
    for (final b in _db.bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Payment? payment(Booking b) =>
      b.paymentId == null ? null : paymentById(b.paymentId!);

  @override
  Payment? paymentById(String id) {
    for (final p in _db.payments) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Booking? bookingOfPayment(Payment p) => get(p.bookingId);

  @override
  Payment? dueFor(Booking b) {
    final p = payment(b);
    if (p == null || !_afterVisit.contains(p.method) || !(p.amount > 0)) {
      return null;
    }
    if (p.status == 'outstanding') return p;
    if (p.status != 'due') return null;
    if (b.status == 'cancelled') return p;
    if (p.method == 'pay_link' && b.status == 'completed') return p;
    return null;
  }

  @override
  BookingReview? reviewOf(Booking b) {
    for (final r in _db.reviews) {
      if (r.bookingId == b.id) return r;
    }
    return null;
  }

  @override
  List<TeamMember> teamOf(Booking b) => [
    for (final id in b.staff)
      for (final e in _db.employees)
        if (e.id == id) e,
  ];

  @override
  bool appTeam(Booking b) =>
      hasTeamFor(_db, b.providerId, [for (final l in b.lines) l.serviceId]);

  @override
  CancelQuote cancelQuote(Booking b) => cancelQuoteRule(b, _now);

  @override
  RescheduleRule rescheduleRule(Booking b) => rescheduleRuleOf(b, _now);

  @override
  String tabOf(Booking b) => bookingTab(b, _now);

  // ------------------------------------------------------ the form
  VisitArgs _formArgs(
    BookingPayload p,
    String providerId,
    String? userId, [
    String? excludeId,
  ]) => VisitArgs(
    lines: formLines(_db, p, providerId),
    cleaners: formTeam(_db, p, providerId),
    providerId: providerId,
    userId: userId,
    excludeId: excludeId,
  );

  VisitArgs _bookingArgs(Booking b) => VisitArgs(
    lines: b.lines,
    cleaners: b.cleaners,
    providerId: b.providerId,
    userId: b.userId,
    excludeId: b.id,
  );

  @override
  FormPrice price(
    BookingPayload p,
    String providerId, {
    String? day,
    String? window,
  }) {
    final est = BK.estimate(p);
    if (est.quote != null) {
      return FormPrice(pricing: 'quote', reason: est.quote);
    }
    final pricing = BK.pricing(p);
    return FormPrice(
      pricing: pricing,
      reason: pricing == 'quote' ? 'chosen' : null,
      price: formPrice(
        _db,
        p: p,
        providerId: providerId,
        userId: _customerId(),
        day: day,
        window: window,
      ),
    );
  }

  @override
  List<WindowInfo> windows(BookingPayload p, String day, String providerId) {
    final now = _now;
    if (BK.typesIn(p).isEmpty) {
      return [
        for (final w in BK.opts('window'))
          WindowInfo(
            k: w['k'] as String,
            ok: BK.windowOpen(day, w['k'], now),
            reason: BK.windowOpen(day, w['k'], now) ? null : 'past',
            promo: promoWindow(day, w['k'] as String),
          ),
      ];
    }
    return windowsFor(_db, _formArgs(p, providerId, _customerId()), day, now);
  }

  List<DayInfo> _daysFrom(List<WindowInfo> Function(String day) of) => [
    for (final day in BK.days(_now))
      () {
        final ws = of(day);
        return DayInfo(
          day: day,
          any: ws.any((w) => w.ok),
          promo: ws.any((w) => w.ok && w.promo),
        );
      }(),
  ];

  @override
  List<DayInfo> days(BookingPayload p, String providerId) =>
      _daysFrom((day) => windows(p, day, providerId));

  @override
  EarliestWindowInfo? earliest(BookingPayload p, String providerId) {
    if (BK.typesIn(p).isEmpty) return null;
    return earliestWindow(_db, _formArgs(p, providerId, _customerId()), _now);
  }

  @override
  List<WindowInfo> bookingWindows(String id, String day) {
    final b = get(id);
    if (b == null) return const [];
    return windowsFor(_db, _bookingArgs(b), day, _now);
  }

  @override
  List<DayInfo> bookingDays(String id) =>
      _daysFrom((day) => bookingWindows(id, day));

  @override
  Future<ApiResult<FormCheckout>> checkout(
    BookingPayload p0,
    String providerId,
  ) => _commit(300, 600, () {
    final u = _requireUser();
    final p = BK.clean({...p0, 'source': 'app'});
    if (BK.pricing(p) != 'estimate') {
      throw sampleValidation({'pricing': 'quote'});
    }
    final immediate = BK.get(p, 'booking_type') == 'immediate';
    final e = immediate
        ? earliestWindow(_db, _formArgs(p, providerId, u), _now)
        : null;
    final price = formPrice(
      _db,
      p: p,
      providerId: providerId,
      userId: u,
      day: immediate ? e?.day : BK.get(p, 'date') as String?,
      window: immediate ? e?.window : BK.get(p, 'window') as String?,
    );
    final id = _uid('co_');
    _checkouts
      ..clear()
      ..[id] = _Checkout(id, u, price);
    return FormCheckout(id: id, price: price);
  });

  ({String digits, String brand, String last4}) _cardOf(CardDetails? card) {
    final digits = (card?.number ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length < 15) _fail('card_invalid');
    return (
      digits: digits,
      brand: digits.startsWith('4')
          ? 'Visa'
          : digits.startsWith('5')
          ? 'Mastercard'
          : 'Card',
      last4: digits.substring(digits.length - 4),
    );
  }

  @override
  Future<ApiResult<void>> payOnline(String checkoutId, CardDetails card) =>
      _commit<void>(900, 1300, () {
        final co = _checkouts[checkoutId] ?? _fail('expired');
        final k = _cardOf(card);
        if (k.digits.endsWith('0002')) _fail('card_declined');
        co
          ..paymentStatus = 'authorized'
          ..txn = 'TXN-${_code(8)}'
          ..card = PaymentCard(brand: k.brand, last4: k.last4);
      });

  @override
  Future<ApiResult<void>> verifyPayment(String checkoutId) =>
      _commit<void>(700, 1000, () {
        final co = _checkouts[checkoutId];
        if (co == null || co.paymentStatus == null) _fail('payment_required');
        co.paymentStatus = 'verified';
      });

  String _payMethodOf(BookingPayload p, String? payLater) {
    final pay = BK.get(p, 'payment');
    if (pay == 'card') {
      return _payLater.contains(payLater) ? payLater! : 'card_on_site';
    }
    return pay == 'online' ? 'online' : 'cash';
  }

  SavedAddress _addressFrom(String user, BookingPayload p, String? addressId) {
    final loc = (p['location'] as Map?) ?? const {};
    SavedAddress? saved;
    if (addressId != null) {
      saved = _addresses.get(addressId);
      if (saved == null || saved.userId != user) _fail('no_address');
    }
    final area = '${loc['area'] ?? ''}';
    final base =
        saved ??
        SavedAddress(
          kind: 'other',
          label: '${loc['building_name'] ?? ''}',
          propertyType: '${BK.get(p, 'property_type') ?? 'apartment'}',
          area: areaToApp(area) ?? area,
          zone: '${loc['zone'] ?? ''}',
          street: '${loc['street'] ?? ''}',
          building: '${loc['building_number'] ?? ''}',
          buildingName: '${loc['building_name'] ?? ''}',
          unit: '${loc['unit'] ?? ''}',
        );
    if (serviceAreaById(base.area) == null) _fail('outside_area');
    return base.copyWith(map: '${loc['map'] ?? ''}');
  }

  @override
  Future<ApiResult<String>> submit(BookingPayload p0, SubmitOptions o) =>
      _commit(350, 700, () {
        final u = _requireUser();
        final pid = o.providerId;
        for (final b in _db.bookings) {
          if (o.idem != null && b.idem == o.idem && b.userId == u) return b.id;
        }
        final p = BK.clean({...p0, 'source': 'app'});
        final now = _now;
        final errors = BK.validateAll(p, now);
        if (errors.isNotEmpty) {
          throw sampleValidation({for (final e in errors.values) ...e});
        }
        final offered = _db.catalog.coTypes(pid).toSet();
        final category = BK.get(p, 'category') as String;
        final types = BK.typesIn(p);
        if (!types.every(
          (k) => offered.contains(k) && BK.typeOf(k)?.cat['k'] == category,
        )) {
          _fail('not_offered');
        }
        final fam = BK.family(category);
        final pricing = BK.pricing(p);
        final payMethod = _payMethodOf(p, o.payLater);
        final args = _formArgs(p, pid, u);
        final hours = args.lines.fold<double>(0, (s, l) => s + l.hours);
        if (fam == 'cleaning' &&
            hours > BookingConfig.maxVisitHours &&
            pricing == 'estimate') {
          _fail('too_long');
        }
        final immediate =
            fam != 'facility' && BK.get(p, 'booking_type') == 'immediate';
        final BookingWhen when;
        final int start;
        if (immediate) {
          final e = earliestWindow(_db, args, now) ?? _fail('no_times');
          when = BookingWhen(date: e.day, window: e.window, immediate: true);
          start = e.start!;
        } else {
          final date = BK.get(p, 'date') as String;
          final window = BK.get(p, 'window') as String;
          WindowInfo? w;
          for (final x in windowsFor(_db, args, date, now)) {
            if (x.k == window) w = x;
          }
          if (w == null || !w.ok) _fail('slot_taken');
          when = BookingWhen(
            date: date,
            window: window,
            alt: BK.get(p, 'alt_date') as String?,
          );
          start = w.start!;
        }
        final addr = _addressFrom(u, p, o.addressId);
        BookingPrice? price;
        _Checkout? paid;
        if (pricing == 'estimate') {
          price = formPrice(
            _db,
            p: p,
            providerId: pid,
            userId: u,
            day: when.date,
            window: when.window,
          );
          if (payMethod == 'online') {
            final co = _checkouts[o.checkoutId];
            if (co == null ||
                co.userId != u ||
                co.paymentStatus != 'verified') {
              _fail('payment_required');
            }
            if ((co.price.total - price.total).abs() > 0.001) {
              _fail('price_changed');
            }
            paid = co;
          }
        }
        final customer = p['customer'] as Map;
        final limit = BK.limits['files'] as int;
        final b = Booking(
          id: _uid('b_'),
          ref: 'CLN-${_refSeq++}',
          providerId: pid,
          userId: u,
          source: 'form',
          form: p,
          family: fam,
          category: category,
          types: types,
          serviceId: args.lines.first.serviceId,
          lines: args.lines,
          hours: hours,
          cleaners: args.cleaners,
          start: start,
          end: start + (hours * kHour).round(),
          timeSet: false,
          when: when,
          addressId: addr.id,
          address: addr,
          notes: BookingNotes(
            access: '${BK.get(p, 'access') ?? ''}',
            special: '${BK.get(p, 'instructions') ?? ''}',
          ),
          contactPhone: BK.fmtPhone(customer['mobile']),
          customer: BookingCustomer(
            name: '${customer['name'] ?? ''}',
            type: '${customer['type'] ?? 'individual'}',
            company: '${customer['company'] ?? ''}',
            email: '${customer['email'] ?? ''}',
            taxNumber: '${BK.get(p, 'tax_number') ?? ''}',
          ),
          supplies: fam == 'cleaning' && BK.get(p, 'materials') != 'customer',
          equipment: BK.get(p, 'equipment') as String?,
          attachments: o.attachments.take(limit).toList(),
          pricing: pricing,
          price: price,
          payMethod: payMethod,
          status: 'received',
          history: [],
          staff: [],
          checklist: _checklistFor(args.lines),
          createdAt: now,
          idem: o.idem,
        );
        _hist(b, 'received');
        if (price != null) {
          final pay = Payment(
            id: _uid('p_'),
            bookingId: b.id,
            userId: u,
            method: payMethod,
            amount: price.total,
            status: paid != null ? 'paid' : 'due',
            card: paid?.card,
            txn: paid?.txn,
            receiptNo: paid != null ? _nextReceipt() : null,
            paidAt: paid != null ? now : null,
            createdAt: now,
          );
          _db.payments.add(pay);
          b.paymentId = pay.id;
          _checkouts.clear();
        }
        _db.bookings.add(b);
        if (pricing == 'estimate') {
          _queue.add(_Job(now + 5000, 'confirm_time', bookingId: b.id));
        } else {
          _queue
            ..add(_Job(now + 3000, 'review', bookingId: b.id))
            ..add(_Job(now + 8000, 'send_quote', bookingId: b.id));
        }
        return b.id;
      });

  List<ChecklistItem> _checklistFor(List<BookingLine> lines) {
    final seen = <String>{};
    final out = <ChecklistItem>[];
    for (final l in lines) {
      for (final (area, en, ar)
          in sampleChecklists[l.serviceId] ??
              const <(String, String, String)>[]) {
        if (seen.add('$area|$en')) {
          out.add(
            ChecklistItem(id: 'c${out.length}', label: Bilingual(en, ar)),
          );
        }
      }
    }
    return out;
  }

  // ------------------------------------------------------ quotations
  @override
  Future<ApiResult<void>> acceptQuote(String id, {CardDetails? card}) =>
      _commit<void>(card != null ? 900 : 300, card != null ? 1300 : 600, () {
        final u = _requireUser();
        final b = _own(u, id);
        final q = b.quote;
        if (b.status != 'quote_sent' || q == null || q.status != 'sent') {
          _fail('no_quote');
        }
        final now = _now;
        if (now > q.validUntil) _fail('quote_expired');
        ({String digits, String brand, String last4})? k;
        if (b.payMethod == 'online') {
          k = _cardOf(card);
          if (k.digits.endsWith('0002')) _fail('card_declined');
        }
        q
          ..status = 'accepted'
          ..decidedAt = now;
        b.price = quotePrice(b, q);
        final pay = Payment(
          id: _uid('p_'),
          bookingId: b.id,
          userId: u,
          method: b.payMethod,
          amount: q.amount,
          status: k != null ? 'paid' : 'due',
          card: k != null ? PaymentCard(brand: k.brand, last4: k.last4) : null,
          txn: k != null ? 'TXN-${_code(8)}' : null,
          receiptNo: k != null ? _nextReceipt() : null,
          paidAt: k != null ? now : null,
          createdAt: now,
        );
        _db.payments.add(pay);
        b.paymentId = pay.id;
        _hist(b, 'quote_accepted');
        _queue.add(_Job(now + 5000, 'confirm_time', bookingId: b.id));
      });

  @override
  Future<ApiResult<void>> declineQuote(String id, String reason) =>
      _commit<void>(200, 400, () {
        final b = _own(_requireUser(), id);
        final q = b.quote;
        if (b.status != 'quote_sent' || q == null || q.status != 'sent') {
          _fail('no_quote');
        }
        q
          ..status = 'declined'
          ..decidedAt = _now
          ..reason = reason.length > 300 ? reason.substring(0, 300) : reason;
        _hist(b, 'quote_declined');
      });

  // ------------------------------------------------------ a booking
  @override
  Future<ApiResult<void>> requestCancel(
    String id,
    String reason,
    String note,
  ) => _commit<void>(260, 640, () {
    final b = _own(_requireUser(), id);
    final q = cancelQuoteRule(b, _now);
    if (!q.allowed) {
      _fail(
        q.reason == 'cleany'
            ? 'cleany_no_cancel'
            : q.reason == 'requested'
            ? 'already_requested'
            : 'cannot_cancel',
      );
    }
    if (!cancelReasons.any((r) => r.id == reason)) {
      throw sampleValidation({'reason': 'reason'});
    }
    final trimmed = note.trim();
    final r = CancelRequest(
      id: _uid('cr_'),
      reason: reason,
      note: trimmed.length > 300 ? trimmed.substring(0, 300) : trimmed,
      at: _now,
      fee: q.fee,
      refund: q.refund,
      free: q.free,
    );
    b.cancelRequest = r;
    _queue.add(
      _Job(
        _now + BookingConfig.cancelReplySec * 1000,
        'cancel_reply',
        bookingId: b.id,
        requestId: r.id,
      ),
    );
  });

  @override
  Future<ApiResult<void>> rescheduleWindow(
    String id, {
    required String date,
    required String window,
  }) => _commit<void>(260, 640, () {
    final b = _own(_requireUser(), id);
    final rule = rescheduleRuleOf(b, _now);
    if (!rule.allowed) {
      _fail(
        rule.reason == 'cancel_pending'
            ? 'cancel_pending'
            : 'cannot_reschedule',
      );
    }
    if (!BK.windowOpen(date, window, _now)) _fail('window_closed');
    WindowInfo? w;
    for (final x in windowsFor(_db, _bookingArgs(b), date, _now)) {
      if (x.k == window) w = x;
    }
    if (w == null || !w.ok) _fail('slot_taken');
    b
      ..when = BookingWhen(date: date, window: window)
      ..start = w.start!
      ..end = w.start! + (b.hours * kHour).round()
      ..timeSet = false
      ..staff = []
      ..rescheduled += 1;
    if (!requestedStatuses.contains(b.status)) {
      _hist(b, 'received', note: 'rescheduled');
      _queue.add(_Job(_now + 5000, 'confirm_time', bookingId: b.id));
    }
  });

  @override
  Future<ApiResult<void>> payDue(String id, CardDetails card) =>
      _commit<void>(900, 1300, () {
        final b = _own(_requireUser(), id);
        final p = payment(b);
        if (p == null || dueFor(b) == null) _fail('nothing_due');
        final k = _cardOf(card);
        if (k.digits.endsWith('0002')) _fail('card_declined');
        p
          ..paidVia = 'card'
          ..card = PaymentCard(brand: k.brand, last4: k.last4)
          ..txn = 'TXN-${_code(8)}'
          ..status = 'paid'
          ..paidAt = _now
          ..receiptNo = p.receiptNo ?? _nextReceipt();
      });

  @override
  Future<ApiResult<void>> submitReview(
    String id, {
    required int rating,
    List<String> tags = const [],
    String comment = '',
  }) => _commit<void>(260, 640, () {
    final b = _own(_requireUser(), id);
    if (b.status != 'completed') _fail('not_completed');
    if (_db.reviews.any((r) => r.bookingId == b.id)) _fail('already_reviewed');
    if (rating < 1 || rating > 5) _fail('validation');
    var text = comment.trim();
    if (text.length > 600) text = text.substring(0, 600);
    final flagged = RegExp(
      r'https?:\/\/|www\.',
      caseSensitive: false,
    ).hasMatch(text);
    final r = BookingReview(
      id: _uid('r_'),
      bookingId: b.id,
      rating: rating,
      tags: tags,
      comment: text,
      status: flagged ? 'pending_moderation' : 'published',
      at: _now,
    );
    _db.reviews.add(r);
    b.reviewId = r.id;
  });

  // ------------------------------------------------------ simulated operations
  /// Runs whatever is due. Called by its own timer; tests call it directly.
  void tick() {
    final t = _now;
    final due = _queue.where((q) => q.at <= t).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final visits = _db.bookings.where((b) => _visitDue(b, t)).toList();
    if (due.isEmpty && visits.isEmpty) return;
    _queue.removeWhere((q) => q.at <= t);
    for (final j in due) {
      _runJob(j);
    }
    for (final b in visits) {
      _runVisit(b, t);
    }
    _changed();
  }

  void _arm() {
    _timer?.cancel();
    _timer = null;
    if (!_simulate || _changes.isClosed) return;
    final now = _now;
    int? next;
    void consider(int at) {
      if (next == null || at < next!) next = at;
    }

    for (final q in _queue) {
      consider(q.at);
    }
    for (final b in _db.bookings) {
      if (b.external || b.userId == null || b.timeSet == false) continue;
      if (b.status == 'assigned' && b.arrivedAt == null) {
        consider(b.start + 2 * kMin);
      }
      if ((b.status == 'assigned' || b.status == 'in_progress') &&
          b.staff.isNotEmpty) {
        consider(b.end);
      }
    }
    if (next == null) return;
    final wait = (next! - now).clamp(50, 5 * kMin);
    _timer = Timer(Duration(milliseconds: wait), () {
      tick();
      _arm();
    });
  }

  bool _visitDue(Booking b, int t) {
    if (b.external || b.userId == null || b.timeSet == false) return false;
    if (b.status == 'assigned' &&
        b.arrivedAt == null &&
        t >= b.start + 2 * kMin &&
        t < b.end) {
      return true;
    }
    return (b.status == 'assigned' || b.status == 'in_progress') &&
        t >= b.end &&
        b.staff.isNotEmpty;
  }

  void _runVisit(Booking b, int t) {
    if (b.staff.isEmpty) return;
    final byId = b.staff.first;
    if (b.status == 'assigned' && b.arrivedAt == null) {
      b
        ..arrivedAt = min(t, b.start - 4 * kMin)
        ..onWayAt = b.onWayAt ?? b.start - 35 * kMin
        ..startedAt = min(t, b.start + kMin);
      _hist(b, 'in_progress');
    }
    if (t >= b.end && b.status == 'in_progress') {
      for (final c in b.checklist) {
        if (c.state == 'todo') c.state = 'done';
      }
      _complete(b, byId);
    }
  }

  void _complete(Booking b, String byId) {
    final p = payment(b);
    final onSite = b.payMethod == 'cash' || b.payMethod == 'card_on_site';
    b.completedAt = _now;
    _hist(b, 'completed');
    if (onSite && p != null) {
      p
        ..status = 'collected'
        ..collectedAt = _now
        ..collectedBy = byId
        ..receiptNo = _nextReceipt();
      if (b.payMethod == 'card_on_site') {
        p
          ..card = const PaymentCard(brand: 'Card')
          ..txn = 'POS-${_code(8)}';
      }
    }
  }

  void _refundAll(Payment p) {
    p.refunds.add(Refund(amount: p.amount, at: _now, ref: 'RF-${_code(6)}'));
    p.status = 'refund_pending';
    _queue.add(_Job(_now + 6000, 'refund_done', paymentId: p.id));
  }

  void _runJob(_Job job) {
    final b = job.bookingId == null ? null : get(job.bookingId!);
    switch (job.kind) {
      case 'confirm':
        if (b == null || b.status != 'pending') return;
        _hist(b, 'confirmed');
      case 'review':
        if (b == null || b.status != 'received') return;
        _hist(b, 'reviewing');
      case 'send_quote':
        if (b == null || !const ['received', 'reviewing'].contains(b.status)) {
          return;
        }
        KitEstimate? est;
        if (b.family == 'cleaning') {
          final e = BK.estimate(b.form!, _db.catalog.coRates(b.providerId));
          if (!const ['family', 'type', 'empty'].contains(e.quote)) est = e;
        }
        final q = demoQuote(b.form!, est);
        b.quote = Quotation(
          id: _uid('q_'),
          lines: q.lines,
          amount: q.amount,
          status: 'sent',
          sentAt: _now,
          validUntil: _now + 3 * kDay,
          note: b.family == 'cleaning' ? 'review' : 'inspection',
        );
        _hist(b, 'quote_sent');
      case 'confirm_time':
        if (b != null) _confirmTime(b);
      case 'assign':
        if (b != null) _assign(b);
      case 'refund_done':
        final p = job.paymentId == null ? null : paymentById(job.paymentId!);
        if (p == null) return;
        Refund? r;
        for (final x in p.refunds) {
          if (x.status == 'pending') {
            r = x;
            break;
          }
        }
        if (r == null) return;
        r
          ..status = 'done'
          ..doneAt = _now;
        final refunded = p.refunds
            .where((x) => x.status == 'done')
            .fold<double>(0, (s, x) => s + x.amount);
        p.status = refunded >= p.amount - 0.001
            ? 'refunded'
            : 'partially_refunded';
      case 'cancel_reply':
        final r = b?.cancelRequest;
        if (b == null ||
            r == null ||
            r.id != job.requestId ||
            r.status != 'pending') {
          return;
        }
        _decideCancellation(b, r);
    }
  }

  void _confirmTime(Booking b) {
    if (!const ['received', 'quote_accepted'].contains(b.status) ||
        b.timeSet == true) {
      return;
    }
    final args = _bookingArgs(b);
    final now = _now;
    int? start;
    ConfirmedWhen? used;
    final when = b.when;
    if (when != null && when.immediate) {
      final e = earliestWindow(_db, args, now);
      if (e != null) {
        start = e.start;
        used = ConfirmedWhen(date: e.day, window: e.window);
      }
    } else if (when != null) {
      start = windowStart(_db, args, when.date, when.window, now);
      if (start != null) {
        used = ConfirmedWhen(date: when.date, window: when.window);
      } else if (when.alt != null) {
        final ws = windowsFor(_db, args, when.alt!, now);
        WindowInfo? w;
        for (final x in ws) {
          if (x.k == when.window && x.ok) w = x;
        }
        if (w == null) {
          for (final x in ws) {
            if (x.ok) {
              w = x;
              break;
            }
          }
        }
        if (w != null) {
          start = w.start;
          used = ConfirmedWhen(date: when.alt!, window: w.k, alt: true);
        }
      }
    }
    if (start == null) {
      _hist(b, 'unable', note: 'no_capacity');
      final p = payment(b);
      if (p != null && p.status == 'paid') {
        _refundAll(p);
      } else if (p != null) {
        p.status = 'void';
      }
      return;
    }
    b
      ..start = start
      ..end = start + (b.hours * kHour).round()
      ..timeSet = true
      ..confirmedWhen = used;
    _hist(b, 'confirmed', note: used?.alt == true ? 'alt_date' : '');
    _queue.add(_Job(now + 6000, 'assign', bookingId: b.id));
  }

  void _assign(Booking b) {
    if (!const ['pending', 'confirmed'].contains(b.status)) return;
    final ids = [for (final l in b.lines) l.serviceId];
    if (!hasTeamFor(_db, b.providerId, ids)) return;
    if (b.status == 'pending') _hist(b, 'confirmed');
    final free = freeStaff(_db, ids, b.start, b.end, b.id, b.providerId, _now);
    final ordered = [
      ...free.where((e) => e.id == 'EMP-1024'),
      ...free.where((e) => e.id != 'EMP-1024'),
    ];
    if (ordered.length < b.cleaners) {
      _hist(b, 'unable', note: 'no_capacity');
      final p = payment(b);
      if (p != null && p.method == 'online') {
        _refundAll(p);
      } else if (p != null) {
        p.status = 'void';
      }
      return;
    }
    b.staff = [for (final e in ordered.take(b.cleaners)) e.id];
    _hist(b, 'assigned', note: b.staff.join(', '));
  }

  void _decideCancellation(Booking b, CancelRequest r) {
    final startedNow =
        !const [
          'pending',
          'confirmed',
          'assigned',
          'received',
          'reviewing',
          'quote_accepted',
        ].contains(b.status) ||
        (b.timeSet != false && _now >= b.start);
    r.decidedAt = _now;
    if (startedNow) {
      r
        ..status = 'declined'
        ..answer = 'started';
      return;
    }
    r.status = 'accepted';
    _hist(b, 'cancelled', note: r.reason);
    b.cancel = BookingCancel(reason: r.reason, at: _now, fee: r.fee);
    final p = payment(b);
    if (p != null) {
      p.fee = r.fee;
      if (p.method == 'online') {
        final refund = round2(p.amount - r.fee);
        if (refund > 0) {
          p.refunds.add(
            Refund(amount: refund, at: _now, ref: 'RF-${_code(6)}'),
          );
          p.status = 'refund_pending';
          _queue.add(_Job(_now + 7000, 'refund_done', paymentId: p.id));
        }
      } else {
        p
          ..amount = r.fee
          ..status = r.fee > 0 ? 'due' : 'void';
      }
    }
    b.staff = [];
  }

  // ------------------------------------------------------ demo data
  void _seed(int now) {
    final home = _addresses.get('a_home')!;
    final office = _addresses.get('a_office')!;
    final today = dayOf(now);
    String weekday(int n) {
      var d = addDaysTo(today, n);
      if (dowOf(d) == 5) d = addDaysTo(d, n < 0 ? -1 : 1);
      return d;
    }

    Booking mk({
      required String id,
      required int ref,
      String providerId = 'cleany',
      String? serviceId,
      List<BookingLine>? lines,
      required String day,
      required int startMin,
      double? hours,
      required int cleaners,
      required List<String> staff,
      required String payMethod,
      required bool supplies,
      required String finalStatus,
      required SavedAddress address,
      BookingNotes notes = const BookingNotes(),
      bool noDiscount = false,
      int? created,
    }) {
      final ls = lines ?? [BookingLine(serviceId: serviceId!, hours: hours!)];
      final start = at(day, startMin);
      final total = ls.fold<double>(0, (a, l) => a + l.hours);
      final end = start + (total * kHour).round();
      final createdAt = created ?? start - 4 * kDay;
      var price = hourlyQuote(
        _db,
        lines: ls,
        cleaners: cleaners,
        supplies: supplies,
        start: start,
        providerId: providerId,
      );
      if (noDiscount) {
        price = BookingPrice(
          providerId: price.providerId,
          kind: price.kind,
          lines: price.lines,
          rate: price.rate,
          hours: price.hours,
          cleaners: price.cleaners,
          billable: price.billable,
          subtotal: price.subtotal,
          suppliesRate: price.suppliesRate,
          supplies: price.supplies,
          tax: price.tax,
          total: ((price.subtotal + price.supplies) * 100).round() / 100,
        );
      }
      final b = Booking(
        id: id,
        ref: 'CLN-$ref',
        providerId: providerId,
        userId: noorCustomerId,
        serviceId: ls.first.serviceId,
        lines: ls,
        hours: total,
        cleaners: cleaners,
        start: start,
        end: end,
        addressId: address.id,
        address: address,
        notes: notes,
        contactPhone: '+974 5512 3456',
        supplies: supplies,
        price: price,
        payMethod: payMethod,
        status: 'pending',
        history: [HistoryEntry('pending', createdAt)],
        staff: staff,
        checklist: _checklistFor(ls),
        createdAt: createdAt,
      );
      if (finalStatus != 'cancelled') {
        b.history
          ..add(HistoryEntry('confirmed', createdAt + 12 * kMin))
          ..add(HistoryEntry('assigned', createdAt + 35 * kMin));
      }
      if (finalStatus == 'completed') {
        b
          ..arrivedAt = start - 6 * kMin
          ..startedAt = start + 2 * kMin
          ..completedAt = end - 4 * kMin;
        b.history
          ..add(HistoryEntry('in_progress', b.startedAt!))
          ..add(HistoryEntry('completed', b.completedAt!));
        for (final c in b.checklist) {
          c.state = 'done';
        }
      }
      if (finalStatus == 'cancelled') {
        b.history.add(
          HistoryEntry('cancelled', createdAt + 2 * kDay, note: 'plans'),
        );
        b.cancel = BookingCancel(
          reason: 'plans',
          at: createdAt + 2 * kDay,
          fee: 0,
        );
      }
      b.status = b.history.last.status;
      final prepaid = payMethod == 'online';
      final p = Payment(
        id: 'p_$id',
        bookingId: b.id,
        userId: noorCustomerId,
        method: payMethod,
        amount: price.total,
        status: prepaid ? 'paid' : 'due',
        card: prepaid ? const PaymentCard(brand: 'Visa', last4: '4242') : null,
        txn: prepaid ? 'TXN-${ref}7A' : null,
        receiptNo: prepaid ? _nextReceipt() : null,
        paidAt: prepaid ? createdAt : null,
        createdAt: createdAt,
      );
      if (finalStatus == 'completed' && payMethod == 'cash') {
        p
          ..status = 'collected'
          ..collectedAt = b.completedAt
          ..collectedBy = staff.first
          ..receiptNo = _nextReceipt();
      }
      if (finalStatus == 'cancelled') {
        p
          ..status = 'void'
          ..amount = 0;
      }
      _db.payments.add(p);
      b.paymentId = p.id;
      _db.bookings.add(b);
      return b;
    }

    const concierge = 'Key with the concierge';
    const visitorParking = 'Visitor parking available';
    const security = 'Security will let you in';

    final b5 = mk(
      id: 'b_seed5',
      ref: 40139,
      providerId: 'lumen',
      serviceId: 'regular',
      day: weekday(-33),
      startMin: 9 * 60 + 30,
      hours: 3,
      cleaners: 1,
      staff: ['EMP-2011'],
      payMethod: 'online',
      supplies: false,
      finalStatus: 'completed',
      address: home,
      noDiscount: true,
      created: at(weekday(-33), 9 * 60 + 30) - 3 * kDay,
    );
    final b0 = mk(
      id: 'b_seed0',
      ref: 40112,
      serviceId: 'regular',
      day: weekday(-41),
      startMin: 10 * 60,
      hours: 2,
      cleaners: 1,
      staff: ['EMP-1031'],
      payMethod: 'cash',
      supplies: true,
      finalStatus: 'completed',
      address: home,
      noDiscount: true,
    );
    final b1 = mk(
      id: 'b_seed1',
      ref: 40167,
      serviceId: 'regular',
      day: weekday(-23),
      startMin: 10 * 60,
      hours: 3,
      cleaners: 1,
      staff: ['EMP-1024'],
      payMethod: 'cash',
      supplies: false,
      finalStatus: 'completed',
      address: home,
      notes: const BookingNotes(
        access: concierge,
        special: 'Focus on the kitchen',
      ),
    );
    mk(
      id: 'b_seed3',
      ref: 40188,
      serviceId: 'office',
      day: weekday(-16),
      startMin: 9 * 60,
      hours: 3,
      cleaners: 1,
      staff: [],
      payMethod: 'cash',
      supplies: true,
      finalStatus: 'cancelled',
      address: office,
    );
    mk(
      id: 'b_seed2',
      ref: 40204,
      serviceId: 'deep',
      day: weekday(-9),
      startMin: 13 * 60,
      hours: 4,
      cleaners: 2,
      staff: ['EMP-1024', 'EMP-1067'],
      payMethod: 'online',
      supplies: true,
      finalStatus: 'completed',
      address: home,
      notes: const BookingNotes(access: concierge, parking: visitorParking),
    );
    mk(
      id: 'b_seed6',
      ref: 40215,
      lines: const [
        BookingLine(serviceId: 'deep', hours: 3),
        BookingLine(serviceId: 'office', hours: 2),
      ],
      day: weekday(-12),
      startMin: 9 * 60,
      cleaners: 2,
      staff: ['EMP-1031', 'EMP-1067'],
      payMethod: 'cash',
      supplies: true,
      finalStatus: 'completed',
      address: office,
      noDiscount: true,
    );
    mk(
      id: 'b_seed7',
      ref: 40229,
      providerId: 'lumen',
      serviceId: 'deep',
      day: weekday(6),
      startMin: 10 * 60,
      hours: 4,
      cleaners: 2,
      staff: ['EMP-2011', 'EMP-2016'],
      payMethod: 'online',
      supplies: true,
      finalStatus: 'assigned',
      address: home,
      created: now - 1 * kDay,
    );
    mk(
      id: 'b_seed4',
      ref: 40226,
      serviceId: 'regular',
      day: weekday(3),
      startMin: 15 * 60,
      hours: 3,
      cleaners: 1,
      staff: ['EMP-1052'],
      payMethod: 'online',
      supplies: false,
      finalStatus: 'assigned',
      address: home,
      created: now - 2 * kDay,
      notes: const BookingNotes(access: security, parking: visitorParking),
    );

    // A request through the form: an AC repair with a quotation waiting.
    final acDay = weekday(2);
    final acStart = at(acDay, 12 * 60);
    final acLines = const [
      BookingLine(serviceId: 'tech', kitType: 'ac_repair', hours: 2),
    ];
    _db.bookings.add(
      Booking(
        id: 'b_seed8',
        ref: 'CLN-40230',
        providerId: 'cleany',
        userId: noorCustomerId,
        source: 'form',
        form: {
          'lang': 'en',
          'source': 'app',
          'customer': <String, dynamic>{
            'name': 'Noor Al-Mansouri',
            'mobile': '5512 3456',
            'email': 'noor@example.com',
            'type': 'individual',
          },
          'service': <String, dynamic>{
            'category': 'ac_maintenance',
            'types': <dynamic>['ac_repair'],
            'description': 'The bedroom AC runs but blows warm air, and water drips from the indoor unit.',
            'started': 'days',
            'urgency': 'soon',
          },
          'property': <String, dynamic>{
            'property_type': 'apartment',
            'size': 140,
            'units': 1,
          },
          'location': <String, dynamic>{
            'area': 'the_pearl',
            'street': '360',
            'zone': '66',
            'building_name': 'Porto Arabia, Tower 12',
            'building_number': '12',
            'unit': '1504',
            'access': security,
          },
          'schedule': <String, dynamic>{
            'booking_type': 'scheduled',
            'date': acDay,
            'window': 'afternoon',
            'duration': 'short',
          },
          'extras': <String, dynamic>{'equipment': 'cleany', 'workers': 'auto'},
          'review': <String, dynamic>{
            'pricing': 'quote',
            'payment': 'cash',
            'consent': true,
          },
        },
        family: 'maintenance',
        category: 'ac_maintenance',
        types: const ['ac_repair'],
        serviceId: 'tech',
        lines: acLines,
        hours: 2,
        cleaners: 1,
        start: acStart,
        end: acStart + 2 * kHour,
        timeSet: false,
        when: BookingWhen(date: acDay, window: 'afternoon'),
        addressId: home.id,
        address: home,
        notes: const BookingNotes(access: security),
        contactPhone: '+974 5512 3456',
        customer: const BookingCustomer(
          name: 'Noor Al-Mansouri',
          email: 'noor@example.com',
        ),
        supplies: false,
        equipment: 'cleany',
        pricing: 'quote',
        price: null,
        quote: Quotation(
          id: 'q_seed8',
          lines: const [QuoteLine(k: 'ac_repair', amount: 180)],
          amount: 180,
          status: 'sent',
          sentAt: now - 20 * kHour,
          validUntil: now + 2 * kDay,
          note: 'inspection',
        ),
        payMethod: 'cash',
        status: 'quote_sent',
        history: [
          HistoryEntry('received', now - 26 * kHour),
          HistoryEntry('reviewing', now - 25 * kHour),
          HistoryEntry('quote_sent', now - 20 * kHour),
        ],
        staff: [],
        checklist: _checklistFor(acLines),
        createdAt: now - 26 * kHour,
      ),
    );

    void review(Booking b, String id, int rating, String text, int after) {
      _db.reviews.add(
        BookingReview(
          id: id,
          bookingId: b.id,
          rating: rating,
          comment: text,
          status: 'published',
          at: b.end + after * kHour,
        ),
      );
      b.reviewId = id;
    }

    review(
      b0,
      'r_seed0',
      4,
      'Lovely work in the living room. The balcony glass was missed, but support sorted it quickly.',
      3,
    );
    review(
      b1,
      'r_seed1',
      5,
      'On time and very thorough. The kitchen has never looked better.',
      2,
    );
    review(
      b5,
      'r_seed5',
      5,
      'Rosa was careful with everything and the flat smelled lovely.',
      4,
    );

    mk(
      id: 'b_seed9',
      ref: 40176,
      providerId: 'sidra',
      serviceId: 'regular',
      day: weekday(-19),
      startMin: 9 * 60,
      hours: 3,
      cleaners: 1,
      staff: ['EMP-5003'],
      payMethod: 'cash',
      supplies: true,
      finalStatus: 'completed',
      address: home,
      noDiscount: true,
    );
  }
}
