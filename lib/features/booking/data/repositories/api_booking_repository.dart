import 'package:flutter/foundation.dart' show visibleForTesting;

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' show DioMediaType, MultipartFile;

import '../../../../core/widgets/media.dart' show avatarTones;
import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/i18n.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/services/booking_engine.dart';
import '../datasources/booking_remote_data_source.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

double? _num(Object? v) => v is num ? v.toDouble() : double.tryParse('$v');

/// A count or size as it reads: `1`, not `1.0` (`2.5` stays).
num? _count(Object? v) {
  final d = _num(v);
  return d == null ? null : (d == d.roundToDouble() ? d.toInt() : d);
}

/// A measure that's only an answer above 0 (`size: 0` is "not asked").
num? _measure(Object? v) {
  final n = _count(v);
  return n == null || n <= 0 ? null : n;
}

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

int? _ms(Object? iso) =>
    DateTime.tryParse('${iso ?? ''}')?.millisecondsSinceEpoch;

/// The API's booking statuses (guide §6, one list for both apps) in the
/// app's vocabulary (`booking_engine`'s `requestedStatuses` /
/// `pastStatuses`). The site-visit steps keep their own names, so the
/// customer is told when the visit is booked and when it was done
/// (guide §5.3). A status the app doesn't know yet is `updated`: a neutral
/// "Updated" with the server's `statusLabel` when sent, never "Request
/// received" (A-10).
String appStatus(String? s) => switch (s) {
  'received' || 'new' || 'requested' => 'received',
  'reviewing' || 'under_review' => 'reviewing',
  'visit_approval' => 'visit_approval',
  'visit_approved' => 'visit_approved',
  'visit_scheduled' || 'site_visit' => 'visit_scheduled',
  'inspected' || 'visit_done' => 'inspected',
  'quote_sent' || 'initial_quote_sent' || 'final_quote_sent' => 'quote_sent',
  'quote_accepted' => 'quote_accepted',
  'quote_declined' || 'visit_declined' => 'quote_declined',
  'pending' => 'pending',
  'confirmed' || 'accepted' || 'scheduled' => 'confirmed',
  'assigned' || 'on_the_way' || 'on_way' || 'en_route' => 'assigned',
  'in_progress' || 'started' || 'arrived' => 'in_progress',
  'completed' || 'done' => 'completed',
  'cancelled' || 'canceled' => 'cancelled',
  'declined' || 'rejected' || 'expired' || 'unable' || 'no_show' => 'unable',
  null || '' => 'received',
  _ => 'updated',
};

/// The API's error codes in the ones the pages branch on (`slot_taken`,
/// `quote_expired`...). The server's message (in the app's language) stays.
String appErrorCode(String code, {String? action}) => switch (code) {
  'SLOT_TAKEN' => 'slot_taken',
  'NO_TIME_FREE' => 'no_times',
  'SERVICE_NOT_OFFERED' || 'SERVICE_NOT_FOUND' => 'not_offered',
  'AREA_NOT_FOUND' || 'AREA_NOT_SERVED' => 'outside_area',
  'DATE_OUT_OF_RANGE' => action == 'reschedule' ? 'window_closed' : 'far',
  'ALT_DATE_INVALID' => 'same',
  'TOO_MANY_SERVICES' => 'too_many',
  'QUOTE_EXPIRED' => 'quote_expired',
  'CANCEL_PENDING' =>
    action == 'cancel' ? 'already_requested' : 'cancel_pending',
  'TOO_LATE_TO_MOVE' => 'too_late',
  'CANNOT_CANCEL' => 'cannot_cancel',
  'BOOKING_NOT_FOUND' => 'not_found',
  'ALREADY_REVIEWED' => 'already_reviewed',
  'CANNOT_REVIEW' => 'not_completed',
  'NO_RECEIPT_YET' => 'no_receipt',
  'VALIDATION_ERROR' => 'validation',
  _ => code.toLowerCase(),
};

AppException _recode(AppException e, {String? action}) {
  final code = e.errorCode;
  if (code == null || code != code.toUpperCase()) return e;
  final c = appErrorCode(code, action: action);
  return switch (e) {
    BadRequestException() => BadRequestException(e.message, errorCode: c),
    // The fields the server named ("Size: …") stay with it.
    ValidationException() => ValidationException(
      e.message,
      fieldErrors: e.fieldErrors,
      errorCode: c,
    ),
    UnauthorizedException() => UnauthorizedException(e.message, c),
    TooManyRequestsException() => TooManyRequestsException(e.message, c),
    ServerException() => ServerException(e.message, e.statusCode, c),
    _ => UnknownException(e.message, c),
  };
}

const _unavailable = BadRequestException(
  't:err_generic',
  errorCode: 'unavailable',
);

/// The booking form, bookings and their decisions against the Cleany API.
///
/// [BookingRepository]'s reads are synchronous (the form re-prices and
/// re-reads the free times on every tap), the API's are not: this keeps
/// caches — the bookings, each booking's detail and policy, prices from
/// `POST /estimate` and free times from `GET /availability` — answers from
/// them, fetches what's missing, and fires [changes] when it lands. Until a
/// price arrives the kit's own estimate (the same rules) stands in.
///
/// Ratings (`POST /bookings/{id}/review`, the detail's `review`) and the
/// payments behind receipts (`GET /payments`, the receipt's number from
/// `GET /bookings/{id}/receipt`) are the API's. No card gateway, checklist
/// or live team yet: those answer `unavailable` or nothing, and
/// [supportsOnlinePayment] tells the screens to hide them.
class ApiBookingRepository implements BookingRepository {
  ApiBookingRepository({
    required this._remote,
    required Catalog catalog,
    required this._customerId,
    int Function()? now,
    this.language,
  }) : _catalog = catalog,
       _nowFn = now ?? (() => DateTime.now().millisecondsSinceEpoch),
       _db = BookingDb(catalog: catalog, employees: const []);

  final BookingRemoteDataSource _remote;
  final Catalog _catalog;
  final String? Function() _customerId;
  final int Function() _nowFn;

  /// The app's language (the requests' `Accept-Language`): the policies
  /// kept are worded in it, so they're read again after a switch (QA A6).
  final String Function()? language;
  String? _policiesLanguage;

  /// Only for the interim estimate (no bookings in it).
  final BookingDb _db;
  final _changes = StreamController<void>.broadcast();

  /// Whose these caches are: they go when the customer changes.
  String? _owner;
  List<Booking>? _bookings;
  var _loadedAt = 0;
  Future<void>? _loading;
  final _byId = <String, Booking>{};
  final _detailAt = <String, int>{};
  final _policies = <String, Map<String, dynamic>>{};
  final _estimates = <String, Map<String, dynamic>?>{};
  final _availability = <String, Map<String, dynamic>?>{};
  final _availabilityAt = <String, int>{};
  final _reviews = <String, BookingReview>{};
  var _payments = const <Payment>[];
  final _receiptAsked = <String>{};

  int get _now => _nowFn();

  @override
  int revision = 0;

  void _changed() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void dispose() => _changes.close();

  /// Drops the previous customer's bookings when someone else signs in.
  void _checkOwner() {
    final me = _customerId();
    if (me == _owner) return;
    _owner = me;
    revision++;
    _bookings = null;
    _loadedAt = 0;
    _loading = null;
    _byId.clear();
    _detailAt.clear();
    _policies.clear();
    _estimates.clear();
    _reviews.clear();
    _payments = const [];
    _receiptAsked.clear();
    _counts = null;
    _detailErrors.clear();
  }

  Future<ApiResult<T>> _guard<T>(
    Future<T> Function() call, {
    String? action,
  }) async {
    try {
      return ApiResult.success(await call());
    } on AppException catch (e) {
      return ApiResult.error(_recode(e, action: action));
    } catch (e) {
      return ApiResult.error(UnknownException(e.toString()));
    }
  }

  // ------------------------------------------------------ capabilities
  @override
  Stream<void> get changes => _changes.stream;

  @override
  bool get supportsOnlinePayment => false;

  @override
  bool get supportsReviews => true;

  // ------------------------------------------------------ the bookings
  @override
  Future<void> refresh() {
    _checkOwner();
    if (_customerId() == null) return Future.value();
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  /// What Home and the prompts read: page 1 of each tab (`GET /bookings
  /// ?tab=`, in parallel, newest past first), never every page; the
  /// Bookings tab reads its further pages itself ([tabPage]).
  Future<void> _load() async {
    final owner = _owner;
    try {
      final pages = await Future.wait([
        for (final tab in const ['active', 'upcoming', 'past'])
          _remote.page(
            page: 1,
            pageSize: 20,
            tab: tab,
            sort: tab == 'past' ? 'newest' : 'date',
          ),
      ]);
      if (owner != _owner) return;
      for (final p in pages) {
        if (p is BookingsPaged && p.counts.isNotEmpty) _counts = p.counts;
      }
      const tabs = ['active', 'upcoming', 'past'];
      final list = [
        for (final (i, p) in pages.indexed)
          for (final j in p.items) _row(j, tab: tabs[i]),
      ];
      _bookings = list;
      _loadedAt = _now;
      _changed();
      unawaited(_loadPayments());
      // The rows carry the services, times, team size and address. Only the
      // newest visit done and not rated is read in full, for the server's
      // `can.review` (Home's "rate your visit" shows that one).
      final rate = list.where(_needsDetail).toList()
        ..sort((x, y) => y.start.compareTo(x.start));
      if (rate.isNotEmpty) await _loadDetail(rate.first.id);
    } on AppException {
      // Tried: not again on every read (the next minute will).
      _loadedAt = _now;
      _bookings ??= const [];
      _changed();
    }
  }

  bool _needsDetail(Booking b) =>
      !_detailAt.containsKey(b.id) &&
      b.status == 'completed' &&
      b.reviewId == null;

  /// The server's counts per tab (`GET /bookings` `counts`), from the
  /// last page read.
  Map<String, int>? _counts;

  @override
  Map<String, int>? get tabCounts {
    _checkOwner();
    return _counts;
  }

  /// A row of `GET /bookings`, kept in [_byId]. A detail already read
  /// knows more than the row: only its status (and the row's flags) is
  /// taken. [tab]: the server's tab it was listed under.
  Booking _row(Map<String, dynamic> j, {String? tab}) {
    final id = '${j['id']}';
    final known = _byId[id];
    final Booking b;
    if (known != null && _detailAt.containsKey(id)) {
      b = known;
      final status = appStatus(_str(j['status']));
      if (status != b.status) {
        b.serverTab = null;
        _policies.remove(id);
      }
      b.status = status;
      if (j['reviewed'] == true) b.reviewId ??= 'reviewed';
      final was = b.cancelRequest;
      final row = cancelRequestFromJson(j['cancelRequest']);
      // A row's `cancelRequest` is often only `{status}`: the detail's
      // times and note stay (QA A3: "accepted at 3:00 AM", time 0).
      if (row != null && was != null && (row.id.isEmpty || row.id == was.id)) {
        if (row.status != was.status) {
          was.status = row.status;
          was.decidedAt = row.decidedAt ?? was.decidedAt;
          was.answer = row.answer ?? was.answer;
          // The answer changes what's allowed: the detail and the policy
          // are read again (QA A1).
          _detailAt.remove(id);
          _policies.remove(id);
        }
      } else if (row != null) {
        b.cancelRequest = row;
      }
    } else {
      b = _fromJson(j, known);
    }
    if (tab != null) b.serverTab = tab;
    _byId[id] = b;
    return b;
  }

  /// `GET /bookings?tab=`: one page, in the server's order (upcoming and
  /// active by the visit's day, soonest first; past newest first). Rows
  /// whose detail hasn't been read are read once in the background, as
  /// [list] does.
  @override
  Future<ApiResult<Paged<Booking>>> tabPage(
    String tab, {
    int page = 1,
    int pageSize = 20,
  }) async {
    _checkOwner();
    if (_customerId() == null) {
      return const ApiResult.success(
        Paged(items: [], total: 0, page: 1, hasMore: false),
      );
    }
    final owner = _owner;
    return _guard(() async {
      final p = await _remote.page(
        page: page,
        pageSize: pageSize,
        tab: tab,
        sort: tab == 'past' ? 'newest' : 'date',
      );
      if (owner != _owner) {
        return Paged<Booking>(
          items: const [],
          total: 0,
          page: page,
          hasMore: false,
        );
      }
      if (p is BookingsPaged && p.counts.isNotEmpty) _counts = p.counts;
      final rows = [for (final j in p.items) _row(j, tab: tab)];
      for (final b in rows) {
        if (_needsDetail(b)) unawaited(_loadDetail(b.id));
      }
      _changed();
      return Paged(
        items: rows,
        total: p.total,
        page: p.page,
        hasMore: p.hasMore,
      );
    });
  }

  @override
  Booking? peek(String id) {
    _checkOwner();
    return _byId[id];
  }

  /// `GET /payments?page=`: one page, newest first, as [payment] reads
  /// them (a refund folded into its charge when both are on the page).
  @override
  Future<ApiResult<Paged<Payment>>> paymentsPage({
    int page = 1,
    int pageSize = 20,
  }) async {
    _checkOwner();
    if (_customerId() == null) {
      return const ApiResult.success(
        Paged(items: [], total: 0, page: 1, hasMore: false),
      );
    }
    final owner = _owner;
    return _guard(() async {
      final p = await _remote.payments(page: page, pageSize: pageSize);
      final items = owner == _owner
          ? paymentsFromJson(p.items, userId: owner ?? '')
          : const <Payment>[];
      return Paged(
        items: items,
        total: p.total,
        page: p.page,
        hasMore: owner == _owner && p.hasMore,
      );
    });
  }

  /// `GET /payments`, every page (a few at most).
  Future<void> _loadPayments() async {
    final owner = _owner;
    try {
      final rows = <Map<String, dynamic>>[];
      for (var page = 1; page <= 10; page++) {
        final p = await _remote.payments(page: page);
        rows.addAll(p.items);
        if (!p.hasMore) break;
      }
      if (owner != _owner) return;
      _payments = paymentsFromJson(rows, userId: owner ?? '');
      _changed();
    } on AppException {
      // No payments shown; the next load asks again.
    }
  }

  /// The receipt's own number, once per payment shown with one.
  void _askReceipt(Payment p) {
    if (!_receiptAsked.add(p.bookingId)) return;
    final owner = _owner;
    unawaited(() async {
      try {
        final r = await _remote.receipt(p.bookingId);
        if (owner != _owner) return;
        final number = _str(r['number']);
        final co = _map(r['company']);
        p
          ..sellerName =
              _str(co['nameEn']) != null || _str(co['nameAr']) != null
              ? Bilingual(
                  _str(co['nameEn']) ?? _str(co['nameAr'])!,
                  _str(co['nameAr']) ?? _str(co['nameEn'])!,
                )
              : null
          ..sellerAddress = _str(co['address'])
          ..sellerPhone = _str(co['phone']);
        if (number != null) p.receiptNo = number;
        p.receiptRead = true;
        _changed();
      } on AppException {
        p.receiptRead = true;
        _changed();
        // Not yet (`NO_RECEIPT_YET`): the booking's ref stands in.
      }
    }());
  }

  /// The last failed read of a booking that isn't known (see
  /// [detailError]).
  final _detailErrors = <String, AppException>{};

  @override
  AppException? detailError(String id) =>
      _byId.containsKey(id) ? null : _detailErrors[id];

  @override
  Future<void> reload(String id) {
    _checkOwner();
    if (_customerId() == null) return Future.value();
    _policies.remove(id);
    // Retrying: the skeleton while it's read, not the old error.
    if (_detailErrors.remove(id) != null) _changed();
    return _loadDetail(id);
  }

  Future<void> _loadDetail(String id) async {
    final owner = _owner;
    _detailAt[id] = _now;
    try {
      final d = await _remote.detail(id);
      if (owner != _owner) return;
      _detailErrors.remove(id);
      final before = _byId[id];
      final beforeStatus = before?.status;
      final beforeTab = before == null ? null : tabOf(before);
      final beforeCancel = before?.cancelRequest?.status;
      final b = _fromDetail(d, before);
      // Its status or the answer to a cancellation moved on: what's
      // allowed now is the server's again (QA A1: Reschedule stayed off
      // after the company declined).
      if (before != null &&
          (before.status != b.status ||
              beforeCancel != b.cancelRequest?.status)) {
        _policies.remove(id);
      }
      if (before != null && before.status == b.status) {
        b.serverTab = before.serverTab;
      }
      // Moved to another tab (the visit started, finished, was cancelled).
      if (beforeStatus != null &&
          beforeStatus != b.status &&
          beforeTab != tabOf(b)) {
        revision++;
      }
      _byId[id] = b;
      final list = _bookings;
      if (list != null) {
        final i = list.indexWhere((x) => x.id == id);
        _bookings = i >= 0 ? ([...list]..[i] = b) : [b, ...list];
      }
      _changed();
    } on AppException catch (e) {
      _detailAt.remove(id);
      if (owner != _owner) return;
      _detailErrors[id] = _recode(e);
      _changed();
    }
  }

  /// [_loadDetail], for the tests (the page's 20-second re-read).
  @visibleForTesting
  Future<void> loadDetailForTest(String id) => _loadDetail(id);

  Future<void> _loadPolicy(String id) async {
    final owner = _owner;
    _policies[id] = const {'loading': true};
    try {
      final p = await _remote.policy(id);
      if (owner != _owner) return;
      _policies[id] = p;
      _changed();
    } on AppException {
      _policies.remove(id);
    }
  }

  @override
  bool get loaded {
    _checkOwner();
    return _customerId() == null || _bookings != null;
  }

  @override
  bool reading(String id) {
    _checkOwner();
    if (_customerId() == null || _byId.containsKey(id)) return false;
    return _bookings == null || _loading != null || _detailAt.containsKey(id);
  }

  @override
  bool availabilityPending(BookingPayload p, String providerId) {
    if (BK.typesIn(p).isEmpty) return false;
    if (visitTooLong(p, providerId)) return false;
    // The estimate that sizes the visit isn't in yet: pending too.
    final v = _visit(p, providerId);
    if (v == null) return true;
    return _pending(
      providerId,
      v.types,
      v.hours,
      v.team,
      bookingType: _bookingTypeOf(p),
    );
  }

  @override
  bool visitTooLong(BookingPayload raw, String providerId) {
    final p = BK.prune(raw);
    if (BK.family(BK.get(p, 'category')) != 'cleaning') return false;
    if (BK.typesIn(p).isEmpty || BK.pricing(p) == 'quote') return false;
    final e = _estimates[jsonEncode([_owner, _estimateBody(p, providerId)])];
    if (e == null) return false;
    if (e['pricing'] == 'quote' && e['quote'] == 'big') return true;
    final hours = _num(e['hours']);
    final most = _catalog.policy.maxVisitHours;
    return hours != null && most != null && hours > most;
  }

  /// `immediate` for an Immediate booking (`/availability` then offers no
  /// morning promo, C127: 115 shown, 125 saved); null for a Scheduled one.
  static String? _bookingTypeOf(BookingPayload p) =>
      BK.family(BK.get(p, 'category')) != 'facility' &&
          BK.get(p, 'booking_type') == 'immediate'
      ? 'immediate'
      : null;

  @override
  bool bookingAvailabilityPending(String id) {
    final b = _byId[id];
    if (b == null) return false;
    return _pending(b.providerId, b.types, b.hours, b.cleaners);
  }

  /// Asked for ([_daysOf] has started the read) and not in yet.
  bool _pending(
    String providerId,
    List<String> types,
    double hours,
    int team, {
    String? bookingType,
  }) {
    final key = jsonEncode([providerId, types, hours, team, bookingType]);
    return _availabilityAt.containsKey(key) && !_availability.containsKey(key);
  }

  @override
  List<Booking> list() {
    _checkOwner();
    if (_customerId() == null) return const [];
    // Read again when older than a minute (statuses move on the server).
    if (_bookings == null || _now - _loadedAt > 60000) unawaited(refresh());
    return _bookings ?? const [];
  }

  @override
  Booking? get(String id) {
    _checkOwner();
    if (_customerId() == null) return null;
    final b = _byId[id];
    final at = _detailAt[id];
    // The detail is read again at most every 20 seconds while it's shown;
    // after a failure only Retry or pull to refresh read it again.
    if ((at == null && !_detailErrors.containsKey(id)) ||
        (at != null && _now - at > 20000)) {
      unawaited(_loadDetail(id));
    }
    final lang = language?.call();
    if (lang != _policiesLanguage) {
      _policies.clear();
      _policiesLanguage = lang;
    }
    if (b != null &&
        upcomingStatuses.contains(b.status) &&
        !_policies.containsKey(id)) {
      unawaited(_loadPolicy(id));
    }
    if (b == null && _bookings == null) unawaited(refresh());
    return b;
  }

  // No live team tracking or amounts due in the app yet.
  @override
  Payment? payment(Booking b) {
    final p = _payments.where((x) => x.bookingId == b.id).firstOrNull;
    if (p != null && p.receiptNo != null) _askReceipt(p);
    return p;
  }

  @override
  Payment? paymentById(String id) {
    final p = _payments.where((x) => x.id == id).firstOrNull;
    if (p != null) {
      _askReceipt(p);
      if (!_byId.containsKey(p.bookingId)) unawaited(_loadDetail(p.bookingId));
    }
    return p;
  }

  @override
  /// The booking with its detail (read when not yet): the receipt opened
  /// from Payments is the same as from the booking (QA r5: no lines).
  Booking? bookingOfPayment(Payment p) => get(p.bookingId);

  /// What is still owed (`due`): paid to the team, as no card gateway is
  /// there yet (the detail shows it without an online payment).
  @override
  Payment? dueFor(Booking b) {
    final d = b.due;
    if (d == null || d.amount <= 0) return null;
    return Payment(
      id: 'due-${b.id}',
      bookingId: b.id,
      userId: _owner ?? '',
      method: _payMethod(b.money?.paymentMethod ?? b.payMethod),
      amount: d.amount,
      status: 'due',
      createdAt: b.createdAt,
    );
  }

  @override
  BookingReview? reviewOf(Booking b) => _reviews[b.id];

  @override
  List<TeamMember> teamOf(Booking b) => b.team.isNotEmpty
      ? b.team
      : [
          for (final id in b.staff)
            TeamMember(
              id: id,
              providerId: b.providerId,
              name: Bilingual(id, id),
              short: Bilingual(id.split(' ').first, id.split(' ').first),
              shift: const [],
              // A colour of the avatars' palette (QA r5: an index used
              // as a colour was transparent).
              tone: avatarTones[id.hashCode.abs() % avatarTones.length]
                  .toARGB32(),
            ),
        ];

  @override
  bool appTeam(Booking b) => false;

  @override
  CancelQuote cancelQuote(Booking b) {
    final c = _map(_policies[b.id]?['cancel']);
    if (c.isEmpty) {
      // Until `/policy` is read: only what the status says; anything
      // depending on hours or a fee waits for the server.
      final rule = cancelQuoteRule(b, _now);
      // Never "can't be cancelled" from the company kind: only the
      // server says so.
      return rule.deadline == null && rule.fee == 0 && rule.reason != 'cleany'
          ? rule
          : const CancelQuote(allowed: false, reason: 'loading');
    }
    final allowed = c['allowed'] == true;
    final fee = _num(c['fee']) ?? 0;
    final pct = _num(c['feePct'])?.round();
    final reason = _str(c['reason']);
    return CancelQuote(
      allowed: allowed,
      reason: allowed
          ? null
          : switch (reason) {
              // The server's own reason (not the company kind).
              final r? when r.contains('cleany') => 'cleany',
              final r? when r.contains('pending') || r.contains('request') =>
                'requested',
              final r? when r.contains('quote') => 'quote',
              final r? when r.contains('start') => 'started',
              _ => 'closed',
            },
      free: fee == 0,
      fee: fee,
      deadline: _ms(c['freeUntil']),
      feePct: pct != null && pct > 0 ? pct : null,
    );
  }

  @override
  RescheduleRule rescheduleRule(Booking b) {
    final r = _map(_policies[b.id]?['reschedule']);
    if (r.isEmpty) {
      // Until `/policy` is read: the status only, never the app's hours.
      final rule = rescheduleRuleOf(b, _now);
      return rule.deadline == null && rule.reason != 'late'
          ? rule
          : const RescheduleRule(allowed: false, reason: 'loading');
    }
    final allowed = r['allowed'] == true;
    final reason = _str(r['reason']);
    return RescheduleRule(
      allowed: allowed,
      reason: allowed
          ? null
          : switch (reason) {
              final x? when x.contains('cancel') => 'cancel_pending',
              final x? when x.contains('late') || x.contains('24') => 'late',
              _ => 'closed',
            },
      deadline: _ms(r['until']),
      tentative: requestedStatuses.contains(b.status),
      // From the server's deadline: the hours between it and the start.
      minHours: switch (_ms(r['until'])) {
        final until? when b.start > until =>
          ((b.start - until) / kHour).round(),
        _ => null,
      },
    );
  }

  /// The server decides the tab (guide §6): the one it was listed under,
  /// until its status moves; the app's own rule only before that.
  @override
  String tabOf(Booking b) => b.serverTab ?? bookingTab(b, _now);

  // ------------------------------------------------------ the form
  String? _companyParam(String providerId) =>
      Catalog.isCleany(providerId) ? null : providerId;

  /// `POST /estimate`'s body for the form's answers.
  /// [_estimateBody], for the tests.
  @visibleForTesting
  Map<String, dynamic> estimateBodyForTest(
    BookingPayload p,
    String providerId, {
    String? day,
    String? window,
  }) => _estimateBody(p, providerId, day: day, window: window);

  Map<String, dynamic> _estimateBody(
    BookingPayload raw,
    String providerId, {
    String? day,
    String? window,
  }) {
    final p = BK.prune(raw);
    final hours = _map(_map(p['schedule'])['hours']);
    final immediate =
        BK.family(BK.get(p, 'category')) != 'facility' &&
        BK.get(p, 'booking_type') == 'immediate';
    return {
      'companyId': ?_companyParam(providerId),
      'category': BK.get(p, 'category'),
      'types': BK.typesIn(p),
      'rooms': BK.num_(BK.get(p, 'rooms')).floor(),
      'bathrooms': BK.num_(BK.get(p, 'bathrooms')).floor(),
      'size': BK.num_(BK.get(p, 'size')),
      'workers': _workers(p),
      'hours': {
        for (final e in hours.entries)
          if (BK.num_(e.value) > 0) e.key: BK.num_(e.value),
      },
      'materials': BK.get(p, 'materials') == 'customer'
          ? 'customer'
          : 'company',
      // Immediate: no date or window, as POST /bookings sends it, so no
      // morning offer the booking won't get (QA r3: 115 shown, 125 saved).
      if (!immediate) ...{'date': ?day, 'window': ?window},
      'wantsQuote': BK.get(p, 'pricing') == 'quote',
    };
  }

  /// A team the customer chose (up to the server's `maxWorkers`), else
  /// `auto`.
  static Object _workers(BookingPayload p) {
    final w = int.tryParse('${BK.get(p, 'workers') ?? ''}');
    final most = BK.maxWorkers;
    return w != null && w >= 1 && (most == null || w <= most) ? w : 'auto';
  }

  BookingPrice _priceOf(Map<String, dynamic> e, String providerId) {
    final lines = [
      for (final x in _list(e['lines']))
        () {
          final l = _map(x);
          final k = '${l['k']}';
          final h = _num(l['h']);
          final n = _num(l['n']) ?? 1;
          return PriceLine(
            serviceId: kitSvcOf(k),
            kitType: k,
            hours: h,
            rate: _num(l['rate']) ?? _num(l['fixed']),
            billable: h == null ? null : h * n,
            subtotal: _num(l['amount']) ?? 0,
          );
        }(),
    ];
    final d = _map(e['discount']);
    final workers = (_num(e['workers']) ?? 1).round();
    final hours = _num(e['hours']) ?? 0;
    final materials = _num(e['materials']) ?? 0;
    return BookingPrice(
      providerId: providerId,
      kind: 'estimate',
      lines: lines,
      rate: lines.length == 1 ? lines.first.rate : null,
      hours: hours,
      cleaners: workers,
      billable: hours * workers,
      subtotal: _num(e['services']) ?? 0,
      suppliesRate: hours * workers > 0
          ? round2(materials / (hours * workers))
          : 0,
      supplies: materials,
      discount: d.isEmpty
          ? null
          : PriceDiscount(
              kind: switch ('${d['kind']}') {
                'firstBooking' || 'first_booking' || 'first' => 'first',
                'morning' => 'morning',
                _ => 'provider',
              },
              pct: (_num(d['pct']) ?? 0).round(),
              amount: _num(d['amount']) ?? 0,
              providerId: d['kind'] == 'provider' ? providerId : null,
            ),
      tax: _num(e['vat']) ?? 0,
      total: _num(e['total']) ?? 0,
      maxCleaners: _num(e['maxWorkers'])?.round(),
    );
  }

  Map<String, dynamic>? _estimate(Map<String, dynamic> body) {
    final key = jsonEncode([_owner, body]);
    if (_estimates.containsKey(key)) return _estimates[key];
    _estimates[key] = null;
    unawaited(() async {
      try {
        final e = await _remote.estimate(body);
        _estimates[key] = e;
        _changed();
      } on AppException catch (e) {
        // Not "•••" for ever: the reason shows, and an answer that
        // changes asks again (another body, another key).
        _estimateErrors[key] = e.message;
        _changed();
      }
    }());
    return null;
  }

  /// Why `POST /estimate` failed, per body (the server's message).
  final _estimateErrors = <String, String>{};

  @override
  FormPrice price(
    BookingPayload p,
    String providerId, {
    String? day,
    String? window,
  }) {
    _checkOwner();
    final est = BK.estimate(p, _catalog.coRates(providerId));
    if (est.quote != null) {
      return FormPrice(pricing: 'quote', reason: est.quote);
    }
    final pricing = BK.pricing(p);
    final body = _estimateBody(p, providerId, day: day, window: window);
    final e = _estimate(body);
    final failed = _estimateErrors[jsonEncode([_owner, body])];
    if (e == null && failed != null && pricing == 'estimate') {
      return FormPrice(pricing: pricing, error: failed);
    }
    if (e != null && e['pricing'] == 'quote') {
      return FormPrice(pricing: 'quote', reason: _str(e['quote']) ?? 'chosen');
    }
    // Only the server's money (`POST /estimate`): while it's being read
    // nothing is shown, never the app's own rates and offers.
    return FormPrice(
      pricing: pricing,
      reason: pricing == 'quote' ? 'chosen' : null,
      price: e != null ? _priceOf(e, providerId) : null,
      pending: e == null && pricing == 'estimate',
    );
  }

  /// The visit's length and team for `GET /availability`: the ones the
  /// server prices, from `POST /estimate` (its `hours` and `workers`, within
  /// the company's `maxWorkers`); null while that is being read. The kit's
  /// own team asked Cleany (one worker per type) for 2 × 4 h and every day
  /// read "No team" while the server priced 1 × 6 h with free times (A-1).
  /// A quoted repair or maintenance visit is the site visit
  /// (`booking.policy.siteVisitMinutes`).
  ({List<String> types, double hours, int team})? _visit(
    BookingPayload raw,
    String providerId, {
    bool fetch = true,
  }) {
    final p = BK.prune(raw);
    final types = BK.typesIn(p);
    if (BK.family(BK.get(p, 'category')) != 'cleaning') {
      return (
        types: types,
        hours: _siteVisitHours,
        team: formTeam(_db, p, providerId),
      );
    }
    if (BK.pricing(p) == 'quote') return _kitVisit(p, providerId);
    final body = _estimateBody(p, providerId);
    // [fetch] false: only an estimate already read (no new request).
    final e = fetch ? _estimate(body) : _estimates[jsonEncode([_owner, body])];
    if (e == null) {
      if (!fetch) return null;
      // The estimate failed: the form says why; the times still show.
      return _estimateErrors.containsKey(jsonEncode([_owner, body]))
          ? _kitVisit(p, providerId)
          : null;
    }
    final hours = _num(e['hours']);
    if (e['pricing'] == 'quote' || hours == null || hours <= 0) {
      return _kitVisit(p, providerId);
    }
    final workers = (_num(e['workers']) ?? 1).round();
    return (
      types: types,
      hours: hours.toDouble(),
      team: workers < 1 ? 1 : workers,
    );
  }

  /// The visit as the form's own answers size it: only when the server's
  /// estimate can't say (a quote, or `/estimate` failed).
  ({List<String> types, double hours, int team}) _kitVisit(
    BookingPayload p,
    String providerId,
  ) {
    final lines = formLines(_db, p, providerId);
    final hours = lines.fold<double>(0, (s, l) => s + l.hours);
    return (
      types: BK.typesIn(p),
      hours: hours > 0 ? hours : _siteVisitHours,
      team: formTeam(_db, p, providerId),
    );
  }

  /// A site visit's length: `booking.policy.siteVisitMinutes` (A-7), the
  /// engine's planning value only when the server didn't say.
  double get _siteVisitHours => switch (_catalog.policy.siteVisitMinutes) {
    final m? when m > 0 => m / 60,
    _ => techVisitHours.toDouble(),
  };

  /// The free times for a visit, day by day: from the cache, fetched when
  /// missing or older than a minute.
  Map<String, Map<String, dynamic>> _daysOf({
    required String providerId,
    required List<String> types,
    required double hours,
    required int team,
    String? bookingType,
  }) {
    final key = jsonEncode([providerId, types, hours, team, bookingType]);
    final at = _availabilityAt[key];
    if (at == null || _now - at > 60000) {
      _availabilityAt[key] = _now;
      unawaited(() async {
        try {
          final days = (_catalog.hours.daysAhead + 1).clamp(1, 31);
          _availability[key] = await _remote.availability(
            companyId: _companyParam(providerId),
            types: types,
            hours: hours,
            teamSize: team,
            days: days,
            bookingType: bookingType,
          );
          _changed();
        } on AppException {
          _availabilityAt.remove(key);
        }
      }());
    }
    return {
      for (final d in _list(_availability[key]?['days']))
        '${_map(d)['day']}': _map(d),
    };
  }

  List<WindowInfo> _windowsFrom(Map<String, dynamic>? day, String dayKey) {
    final byK = {
      for (final w in _list(day?['windows'])) '${_map(w)['k']}': _map(w),
    };
    return [
      for (final w in _catalog.windows)
        () {
          final x = byK[w.k];
          final ok = x?['ok'] == true;
          return WindowInfo(
            k: w.k,
            span: [BK.mins(w.from), BK.mins(w.to)],
            ok: ok,
            // Not read yet: shown as taken until it arrives.
            reason: ok ? null : _str(x?['reason']) ?? 'full',
            start: _ms(x?['start']),
            // The server's own offer on this time (`promo`, null: none).
            promo: x == null
                ? _promo(dayKey, w.k)
                : x['promo'] != null && x['promo'] != false,
          );
        }(),
    ];
  }

  bool _promo(String day, String window) =>
      _catalog.policy.morningOn(dowOf(day), window);

  @override
  List<WindowInfo> windows(BookingPayload p, String day, String providerId) {
    if (BK.typesIn(p).isEmpty) {
      return [
        for (final w in BK.opts('window'))
          WindowInfo(
            k: w['k'] as String,
            ok: BK.windowOpen(day, w['k'], _now),
            reason: BK.windowOpen(day, w['k'], _now) ? null : 'past',
            promo: _bookingTypeOf(p) == null && _promo(day, w['k'] as String),
          ),
      ];
    }
    if (visitTooLong(p, providerId)) return const [];
    final v = _visit(p, providerId);
    if (v == null) return const [];
    final days = _daysOf(
      providerId: providerId,
      types: v.types,
      hours: v.hours,
      team: v.team,
      bookingType: _bookingTypeOf(p),
    );
    return _windowsFrom(days[day], day);
  }

  List<DayInfo> _dayInfos(List<WindowInfo> Function(String day) of) => [
    for (final day in BK.days(_now))
      () {
        final ws = of(day);
        return dayInfoOf(day, ws);
      }(),
  ];

  @override
  List<DayInfo> days(BookingPayload p, String providerId) =>
      _dayInfos((day) => windows(p, day, providerId));

  @override
  EarliestWindowInfo? earliest(BookingPayload p, String providerId) {
    if (BK.typesIn(p).isEmpty) return null;
    for (final d in days(p, providerId)) {
      if (!d.any) continue;
      for (final w in windows(p, d.day, providerId)) {
        if (w.ok) {
          return EarliestWindowInfo(day: d.day, window: w.k, start: w.start);
        }
      }
    }
    return null;
  }

  @override
  List<WindowInfo> bookingWindows(String id, String day) {
    final b = _byId[id];
    if (b == null) return const [];
    final days = _daysOf(
      providerId: b.providerId,
      types: b.types,
      hours: b.hours,
      team: b.cleaners,
    );
    return _windowsFrom(days[day], day);
  }

  @override
  List<DayInfo> bookingDays(String id) =>
      _dayInfos((day) => bookingWindows(id, day));

  // No card gateway in the API yet ("online comes with the card gateway").
  @override
  Future<ApiResult<FormCheckout>> checkout(
    BookingPayload p,
    String providerId,
  ) async => const ApiResult.error(_unavailable);

  @override
  Future<ApiResult<void>> payOnline(
    String checkoutId,
    CardDetails card,
  ) async => const ApiResult.error(_unavailable);

  @override
  Future<ApiResult<void>> verifyPayment(String checkoutId) async =>
      const ApiResult.error(_unavailable);

  @override
  Future<ApiResult<void>> payDue(String id, CardDetails card) async =>
      const ApiResult.error(_unavailable);

  @override
  Future<ApiResult<void>> submitReview(
    String id, {
    required int rating,
    List<String> tags = const [],
    String comment = '',
  }) => _guard(() async {
    final r = await _remote.review(
      id,
      rating: rating,
      tags: tags,
      comment: comment,
    );
    final review = reviewFromJson(_map(r['review']), id, now: _now);
    if (review != null) _reviews[id] = review;
    _detailAt.remove(id);
    _changed();
    await _loadDetail(id);
  });

  /// `POST /bookings`'s body for the form's answers (guide §4.2): the
  /// estimate's inputs, `schedule`, `contact` (`business`, `vat`), the
  /// address with its pin, building name, floor and property type (or
  /// `addressId` for a saved one), and every answer of the form as its own
  /// top-level field. `instructions` is only the customer's notes.
  Map<String, dynamic> submitBody(BookingPayload raw, SubmitOptions o) {
    // Only the answers that apply now (QA r3).
    final p = BK.prune(raw);
    final loc = _map(p['location']);
    final customer = _map(p['customer']);
    final immediate =
        BK.family(BK.get(p, 'category')) != 'facility' &&
        BK.get(p, 'booking_type') == 'immediate';
    final business = customer['type'] == 'business';
    final taxNumber = _str(BK.get(p, 'tax_number'))?.trim();
    final propertyType = _str(BK.get(p, 'property_type'));
    final pin = _pinOf('${loc['map'] ?? ''}');
    String? text(String k) {
      final v = _str(BK.get(p, k))?.trim();
      return v == null || v.isEmpty ? null : v;
    }

    num? number(String k) {
      final v = BK.get(p, k);
      if (v == null || '$v'.trim().isEmpty) return null;
      final n = BK.num_(v);
      return n == n.roundToDouble() ? n.round() : n;
    }

    // Counts the API takes as integers.
    int? whole(String k) => number(k)?.round();

    final where = [for (final x in _list(BK.get(p, 'problem_location'))) '$x'];
    final services = [
      for (final x in _list(BK.get(p, 'required_services'))) '$x',
    ];
    return {
      ..._estimateBody(p, o.providerId)..remove('wantsQuote'),
      'wantsQuote': BK.pricing(p) == 'quote',
      'schedule': immediate
          ? {'type': 'immediate'}
          : {
              'type': 'scheduled',
              'date': BK.get(p, 'date'),
              'window': BK.get(p, 'window'),
              'altDate': ?_str(BK.get(p, 'alt_date')),
            },
      'contact': {
        'type': business ? 'business' : 'individual',
        'name': '${customer['name'] ?? ''}'.trim(),
        'phone': BK.fmtPhone(customer['mobile']),
        'email': ?_str('${customer['email'] ?? ''}'.trim()),
        if (business) 'business': ?_str('${customer['company'] ?? ''}'.trim()),
        if (business && taxNumber != null && taxNumber.isNotEmpty)
          'vat': taxNumber,
      },
      if (o.addressId != null)
        'addressId': o.addressId
      else
        'address': {
          'area': areaToKit('${loc['area'] ?? ''}') ?? loc['area'],
          'zone': '${loc['zone'] ?? ''}'.trim(),
          'street': '${loc['street'] ?? ''}'.trim(),
          'building': '${loc['building_number'] ?? ''}'.trim(),
          'buildingName': '${loc['building_name'] ?? ''}'.trim(),
          'unit': '${loc['unit'] ?? ''}'.trim(),
          'floor': ?_str('${loc['floor'] ?? ''}'.trim()),
          if (pin != null) ...{'lat': pin.lat, 'lng': pin.lng},
          'propertyType': ?propertyType,
          'notes': '${BK.get(p, 'access') ?? ''}'.trim(),
        },
      // A saved address (`addressId`) has no field for this visit's own
      // access notes: they go to the team with the instructions, within
      // the server's 1000 (the review step stops longer notes first).
      'instructions': () {
        final notes = visitNotes(
          p,
          savedAddress: o.addressId != null,
          savedNotes: o.savedAccessNotes,
        );
        final max = BK.limit('instructions');
        return max != null && notes.length > max
            ? notes.substring(0, max)
            : notes;
      }(),
      // The form's own answers, each as the API names it.
      'propertyType': ?propertyType,
      // Kept as the customer's wish: repeat visits aren't booked yet.
      'frequency': ?text('frequency'),
      'equipment': ?text('equipment'),
      // Several places: the API takes one (C103), so the first goes there
      // and every place the customer picked is written in the description,
      // never folded into "whole".
      'description': ?(where.length > 1
          ? [
              ?text('description'),
              '${BK.fieldLabel('problem_location', 'en', 'maintenance')}: '
                  '${[for (final x in where) BK.optLabel('problem_location', x, 'en')].join(', ')}',
            ].join('\n\n')
          : text('description')),
      'started': ?text('started'),
      'urgency': ?text('urgency'),
      if (where.isNotEmpty) 'problemLocation': where.first,
      if (services.isNotEmpty) 'requiredServices': services,
      'contract': ?text('contract'),
      'facilityType': ?text('facility_type'),
      'totalArea': ?number('total_area'),
      'floors': ?whole('floors'),
      'facilityUnits': ?whole('facility_units'),
      'units': ?whole('units'),
      if (taxNumber != null && taxNumber.isNotEmpty) 'taxNumber': taxNumber,
      'termsVersion': ?o.termsVersion,
      // Cash only for now (the owner's decision, 15 November); the API
      // also takes card_on_site, kept for when cards are offered again.
      'payment': 'cash',
      'idempotencyKey': ?o.idem,
    };
  }

  /// The pin the address map placed (`lat,lng` in the form's `map`), or
  /// null for a Maps link or nothing.
  static ({double lat, double lng})? _pinOf(String map) {
    final m = RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*$')
        .firstMatch(map);
    if (m == null) return null;
    final lat = double.parse(m[1]!), lng = double.parse(m[2]!);
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return (lat: lat, lng: lng);
  }

  @override
  Future<ApiResult<String>> submit(BookingPayload p, SubmitOptions o) =>
      _guard(() async {
        _checkOwner();
        final r = await _remote.create(submitBody(p, o));
        final b = _fromPayload(r, p, o);
        _byId[b.id] = b;
        _bookings = [b, ...?_bookings?.where((x) => x.id != b.id)];
        revision++;
        _changed();
        // The photos and videos of step 5, right after (guide §4.3).
        await uploadAttachments(b.id, o.attachments, onUpload: o.onUpload);
        unawaited(_loadDetail(b.id));
        return b.id;
      });

  /// The files of each booking that didn't go up, until sent again.
  final _failedUploads = <String, List<FailedUpload>>{};

  @override
  List<FailedUpload> failedUploads(String id) => _failedUploads[id] ?? const [];

  @override
  Future<ApiResult<int>> retryUploads(
    String id, {
    void Function(int index, int count, double progress)? onUpload,
  }) => _guard(() async {
    final files = [
      for (final f in failedUploads(id))
        if (f.retryable) f.file,
    ];
    final keep = [
      for (final f in failedUploads(id))
        if (!f.retryable) f,
    ];
    final failed = await uploadAttachments(id, files, onUpload: onUpload);
    _failedUploads[id] = [...keep, ...failed];
    if (_failedUploads[id]!.isEmpty) _failedUploads.remove(id);
    _detailAt.remove(id);
    _changed();
    await _loadDetail(id);
    return failed.length;
  });

  /// `POST /bookings/{id}/files`, one request per file so each has its
  /// own progress (a failed file saves nothing of its request).
  /// [onUpload] gets (index, count, 0..1); a failed file reports -1 and
  /// the others still go. Answers the files that failed, each with the
  /// server's reason, and keeps them for [retryUploads].
  Future<List<FailedUpload>> uploadAttachments(
    String id,
    List<BookingAttachment> files, {
    void Function(int index, int count, double progress)? onUpload,
  }) async {
    final list = [
      for (final f in files)
        if (f.path != null) f,
    ];
    final failed = <FailedUpload>[];
    for (final (i, f) in list.indexed) {
      onUpload?.call(i, list.length, 0);
      try {
        await _remote.uploadFiles(
          id,
          [await uploadPart(f)],
          onProgress: (sent, total) {
            if (total > 0) onUpload?.call(i, list.length, sent / total);
          },
        );
        onUpload?.call(i, list.length, 1);
      } on AppException catch (e) {
        failed.add(FailedUpload(file: f, reason: uploadReason(e.errorCode)));
        onUpload?.call(i, list.length, -1);
      } catch (_) {
        failed.add(FailedUpload(file: f, reason: 'failed'));
        onUpload?.call(i, list.length, -1);
      }
    }
    if (failed.isNotEmpty) {
      _failedUploads[id] = failed;
    } else {
      _failedUploads.remove(id);
    }
    return failed;
  }

  Future<ApiResult<void>> _act(
    String id,
    Future<Map<String, dynamic>> Function() call, {
    String? action,
  }) => _guard(() async {
    final r = await call();
    final b = _byId[id];
    final st = _str(_map(r['booking'])['status']);
    if (b != null && st != null) b.status = appStatus(st);
    _policies.remove(id);
    _detailAt.remove(id);
    revision++;
    _changed();
    await _loadDetail(id);
  }, action: action);

  @override
  Future<ApiResult<void>> approveVisit(String id) =>
      _act(id, () => _remote.approveVisit(id));

  @override
  Future<ApiResult<void>> declineVisit(String id, String reason) =>
      _act(id, () => _remote.declineVisit(id, reason));

  @override
  Future<ApiResult<void>> acceptQuote(String id, {CardDetails? card}) =>
      card != null
      ? Future.value(const ApiResult.error(_unavailable))
      : _act(id, () => _remote.acceptQuote(id));

  @override
  Future<ApiResult<void>> declineQuote(String id, String reason) =>
      _act(id, () => _remote.declineQuote(id, reason));

  @override
  Future<ApiResult<void>> requestCancel(
    String id,
    String reason,
    String note,
  ) => _act(
    id,
    () => _remote.cancelRequest(id, reason: reason, note: note),
    action: 'cancel',
  );

  @override
  Future<ApiResult<void>> rescheduleWindow(
    String id, {
    required String date,
    required String window,
  }) => _act(
    id,
    () => _remote.reschedule(id, date: date, window: window),
    action: 'reschedule',
  );

  // ------------------------------------------------------ mapping
  /// The company: `company { id, kind: cleany · partner, nameEn, nameAr }`
  /// (an object since 14 November; a plain name before).
  String _providerOf(Object? company, Object? companyId) {
    final c = _map(company);
    final id = _str(companyId) ?? _str(c['id']);
    if (c['kind'] == 'cleany') return 'cleany';
    if (id != null && _catalog.companies.any((x) => x.id == id)) return id;
    final names = {
      ?_str(c['name']),
      ?_str(c['nameEn']),
      ?_str(c['nameAr']),
      if (company is String) company,
    };
    for (final x in _catalog.companies) {
      if (names.contains(x.name.en) || names.contains(x.name.ar)) return x.id;
    }
    // Unknown: the booking's own id (or none), never Cleany.
    return id ?? '';
  }

  /// A window's start on a day, Qatar time.
  int _windowStart(String? day, String? window) {
    if (day == null) return _now;
    // The window's own start; unknown: the day's first window (the
    // server's), else the day itself. Only for ordering.
    final ws = _catalog.windows;
    final w = ws.where((x) => x.k == window).firstOrNull ?? ws.firstOrNull;
    return BK.dayTs(day, w == null ? 0 : BK.mins(w.from));
  }

  List<String> _types(Object? raw) => [
    for (final t in _list(raw))
      t is Map ? '${t['key'] ?? t['typeKey'] ?? t['k']}' : '$t',
  ];

  /// A row of `GET /bookings`, or a detail's `booking` (with the detail's
  /// `company`, `lines` and `files` folded in by [_fromDetail]).
  Booking _fromJson(Map<String, dynamic> j, [Booking? was]) {
    final category =
        _str(j['categoryKey']) ??
        _str(_map(j['category'])['key']) ??
        _str(j['category']) ??
        was?.category;
    final rawTypes = [
      ..._types(j['types']),
      if (_list(j['types']).isEmpty) ..._types(j['services']),
      if (_list(j['types']).isEmpty && _list(j['services']).isEmpty)
        ..._types(j['lines']),
    ];
    final types = rawTypes.isNotEmpty
        ? rawTypes
        : was?.types ?? const <String>[];
    final fam = category == null ? 'cleaning' : BK.family(category);
    final date = _str(j['preferredDate']) ?? was?.when?.date;
    final window = _str(j['timeWindow']) ?? was?.when?.window;
    final startAt = _ms(j['startAt']);
    final answers = _map(j['answers']);
    final workers =
        (_num(j['workers']) ??
                _num(j['teamSize']) ??
                (answers['workers'] is num ? _num(answers['workers']) : null) ??
                was?.cleaners ??
                1)
            .round();
    final lineRows = [for (final l in _list(j['lines'])) _map(l)];
    final lineHours = lineRows.fold<double>(
      0,
      (s, l) => s + (_num(l['hours']) ?? 0),
    );
    final sentHours =
        _num(j['hours']) ??
        _num(_map(j['duration'])['value']) ??
        (lineHours > 0 ? lineHours : null);
    final hours = sentHours ?? was?.hours ?? techVisitHours.toDouble();
    final start = startAt ?? _windowStart(date, window);
    final end = _ms(j['endAt']) ?? start + (hours * kHour).round();
    final money = _map(j['money']);
    final total = _num(money['total']) ?? _num(j['total']);
    final pricing = _str(j['pricing']) ?? was?.pricing ?? 'estimate';
    // No company in this reply (a detail): the row's, never Cleany.
    final found = _providerOf(j['company'], j['companyId']);
    final providerId = found.isEmpty ? (was?.providerId ?? '') : found;
    final addr = _map(j['address']);
    final contact = _map(j['contact']);
    final status = appStatus(_str(j['status']));
    final n = types.isEmpty ? 1 : types.length;
    final files = [
      for (final f in _list(j['files'])) ?remoteFileFromJson(_map(f)),
    ];
    final materials = _str(answers['materials']) ?? _str(j['materials']);
    // The services' own names from the API (`services[]`, `lines[]`).
    final names = <String, Bilingual>{
      for (final x in [..._list(j['services']), ...lineRows])
        if (x is Map && _str(x['typeKey']) != null)
          '${x['typeKey']}': ?_bilingual(x.cast<String, dynamic>()),
    };
    final b = Booking(
      id: '${j['id'] ?? was?.id}',
      ref: _str(j['ref']) ?? was?.ref ?? '',
      providerId: providerId,
      companyName:
          _str(j['companyName']) ??
          _str(_map(j['company'])['name']) ??
          (j['company'] is String ? j['company'] as String : null) ??
          was?.companyName,
      userId: _owner,
      source: 'form',
      // Every answer of the form comes back (`booking.answers`): the
      // Answers card reads them as the form's own.
      form: answers.isNotEmpty
          ? formFromAnswers(j, answers, category: category, types: types)
          : was?.form,
      attachments: files.isNotEmpty
          ? [
              for (final f in files)
                BookingAttachment(
                  kind: f.kind,
                  name: f.name,
                  size: f.sizeBytes,
                ),
            ]
          : was?.attachments ?? const [],
      family: fam,
      category: category,
      types: types,
      serviceId: types.isEmpty ? 'tech' : kitSvcOf(types.first),
      lines: lineRows.isNotEmpty
          ? [
              for (final l in lineRows)
                BookingLine(
                  serviceId: kitSvcOf('${l['typeKey'] ?? ''}'),
                  kitType: _str(l['typeKey']),
                  hours: _num(l['hours']) ?? hours / lineRows.length,
                  name: _bilingual(l) ?? names[_str(l['typeKey'])],
                ),
            ]
          : [
              for (final k in types)
                BookingLine(
                  serviceId: kitSvcOf(k),
                  kitType: k,
                  hours: hours / n,
                  name: names[k] ?? _lineName(was, k),
                ),
            ],
      hours: hours,
      cleaners: workers,
      start: start,
      end: end,
      // An exact arrival time once the company has set one.
      timeSet:
          startAt != null && !requestedStatuses.contains(status) ||
          status == 'in_progress' ||
          status == 'completed',
      when: date == null
          ? null
          : BookingWhen(
              date: date,
              // Not said: none (no window of the app's own).
              window: window ?? '',
              alt: _str(j['altDate']),
            ),
      address: addr.isEmpty && was != null
          ? was.address
          : SavedAddress(
              // The API's kind and label; none: the address is named by
              // its building or type (not "Other").
              kind: _str(addr['kind']) ?? '',
              label: _str(addr['label']) ?? '',
              propertyType:
                  _str(addr['propertyType']) ??
                  _str(answers['propertyType']) ??
                  // Not said: no type of the app's own.
                  '',
              area: () {
                final key = _areaKey(addr['area']) ?? _areaKey(j['area']);
                return areaToApp(key) ?? key ?? '';
              }(),
              zone: '${addr['zone'] ?? ''}',
              street: '${addr['street'] ?? ''}',
              building: '${addr['building'] ?? ''}',
              buildingName: '${addr['buildingName'] ?? ''}',
              unit: '${addr['unit'] ?? ''}',
              floor: '${addr['floor'] ?? ''}',
              map: '${addr['mapLink'] ?? ''}',
              lat: _num(addr['lat']),
              lng: _num(addr['lng']),
            ),
      notes: BookingNotes(
        access: '${addr['notes'] ?? was?.notes.access ?? ''}',
        special: '${j['instructions'] ?? was?.notes.special ?? ''}',
      ),
      contactPhone: _str(contact['phone']) ?? was?.contactPhone ?? '',
      customer: contact.isEmpty
          ? was?.customer
          : BookingCustomer(
              name: '${contact['name'] ?? ''}',
              type: '${contact['type'] ?? 'individual'}',
              company: '${contact['business'] ?? contact['company'] ?? ''}',
              email: '${contact['email'] ?? ''}',
              taxNumber:
                  '${contact['vat'] ?? answers['taxNumber'] ?? j['taxNumber'] ?? ''}',
            ),
      supplies: fam == 'cleaning' && materials != 'customer',
      pricing: pricing,
      hoursSent:
          sentHours != null || (pricing != 'quote' && (was?.hoursSent ?? true)),
      price: total == null
          ? was?.price
          : BookingPrice(
              providerId: providerId,
              kind: pricing == 'quote' ? 'quote' : 'estimate',
              lines: const [],
              hours: hours,
              cleaners: workers,
              subtotal: _num(money['subtotal']) ?? total,
              tax: _num(money['vat']) ?? 0,
              total: total,
            ),
      payMethod:
          _str(money['paymentMethod']) ??
          _str(j['payment']) ??
          was?.payMethod ??
          'cash',
      status: status,
      // Oldest first, whatever order the API sends (newest first today):
      // the timeline's last step is the latest event.
      history: [
        for (final h in _list(j['events'] ?? j['timeline'] ?? j['history']))
          if (_ms(_map(h)['createdAt'] ?? _map(h)['at']) case final at?)
            if (_str(_map(h)['status']) case final st?)
              HistoryEntry(appStatus(st), at, note: _str(_map(h)['note'])),
      ]..sort((a, b) => a.at.compareTo(b.at)),
      staff: [
        for (final t in _list(j['team']))
          ?(t is Map ? _str(t['name']) : _str(t)),
      ],
      checklist: [],
      createdAt: _ms(j['createdAt']) ?? was?.createdAt ?? start,
    );
    if (b.history.isEmpty) {
      b.history.addAll(was?.history ?? [HistoryEntry(status, b.createdAt)]);
    }
    b
      ..arrivedAt = _ms(j['arrivedAt']) ?? was?.arrivedAt
      ..startedAt = _ms(j['startedAt']) ?? was?.startedAt
      ..completedAt = _ms(j['completedAt']) ?? was?.completedAt
      ..onWayAt = _ms(j['onTheWayAt']) ?? was?.onWayAt
      ..timeConfirmedAt = _ms(j['timeConfirmedAt']) ?? was?.timeConfirmedAt
      ..cancelledAt = _ms(j['cancelledAt']) ?? was?.cancelledAt
      ..rescheduled = (_num(j['rescheduled']) ?? was?.rescheduled ?? 0).round()
      ..statusLabel = _str(j['statusLabel'] ?? j['statusName'])
      ..cancelReason = _str(j['cancelReason']) ?? was?.cancelReason
      ..cancelRequest =
          cancelRequestFromJson(j['cancelRequest'] ?? j['cancellation']) ??
          was?.cancelRequest
      ..files = files.isNotEmpty ? files : was?.files ?? const []
      ..companyNames = _bilingual(_map(j['company'])) ?? was?.companyNames
      ..money = money.isNotEmpty ? bookingMoneyFromJson(money) : was?.money
      ..reviewId = j['reviewed'] == true
          ? (was?.reviewId ?? 'reviewed')
          : was?.reviewId;
    if (was != null) {
      b
        ..quote = was.quote
        ..initialQuote = was.initialQuote
        ..siteVisit = was.siteVisit
        ..canApproveVisit = was.canApproveVisit
        ..canDeclineVisit = was.canDeclineVisit
        ..canReview = was.canReview
        ..canAcceptQuote = was.canAcceptQuote
        ..canReceipt = was.canReceipt
        ..canDeclineQuote = was.canDeclineQuote
        ..finishPhotos = was.finishPhotos
        ..due = was.due
        ..events = was.events
        ..team = was.team
        ..reviewUntil = was.reviewUntil;
    }
    return b;
  }

  /// `GET /bookings/{id}`: `booking`, `lines`, `company`, `team`, `quotes`,
  /// `siteVisit`, `cancellation`, `files`, `finishPhotos`, `due`, `events`,
  /// `can`, `review`, `reviewUntil`.
  /// [_fromDetail], for the tests.
  @visibleForTesting
  Booking detailForTest(Map<String, dynamic> d) => _fromDetail(d, null);

  Booking _fromDetail(Map<String, dynamic> d, Booking? was) {
    final booking = _map(d['booking']);
    final b = _fromJson({
      ...booking,
      if (d['company'] is Map && booking['company'] == null)
        'company': d['company'],
      if (d['lines'] is List) 'lines': d['lines'],
      if (d['files'] is List) 'files': d['files'],
      if (d['team'] is List) 'team': d['team'],
      if (d['events'] is List) 'events': d['events'],
      if (d['cancellation'] != null) 'cancellation': d['cancellation'],
    }, was);
    // C160: the inspection's fee (0: free), on a quotation booking.
    final fee = _map(d['policy'])['siteVisitFee'];
    b.siteVisitFee = fee is num ? fee : was?.siteVisitFee;
    final review = reviewFromJson(
      _map(d['review'] ?? booking['review']),
      b.id,
      now: _now,
    );
    if (review != null) {
      _reviews[b.id] = review;
      b.reviewId = review.id;
    }
    final quotes = _map(d['quotes']);
    final can = _map(d['can']);
    final initial = _map(quotes['initial']);
    final fin = _map(quotes['final']);
    final lines = [for (final l in _list(d['lines'])) _map(l)];
    b
      ..canApproveVisit = can['approveVisit'] == true
      ..canDeclineVisit = can['declineVisit'] == true
      // The server's review window, not the app's.
      ..canReview = can['review'] == true
      ..canAcceptQuote = can.containsKey('acceptFinal')
          ? can['acceptFinal'] == true
          : null
      ..canDeclineQuote = can.containsKey('declineFinal')
          ? can['declineFinal'] == true
          : null
      ..canReceipt = can.containsKey('receipt') ? can['receipt'] == true : null
      ..reviewUntil = _ms(d['reviewUntil'])
      ..due = dueFromJson(d['due'])
      ..finishPhotos = [
        for (final f in _list(d['finishPhotos'])) ?remoteFileFromJson(_map(f)),
      ]
      ..events = [
        for (final e in _list(d['events']))
          if (_ms(_map(e)['createdAt']) case final at?)
            BookingEvent(
              kind: '${_map(e)['kind'] ?? 'status'}',
              status: _str(_map(e)['status']),
              note: _str(_map(e)['note']),
              at: at,
            ),
      ]
      ..team = [
        for (final (i, t) in _list(d['team']).indexed)
          if (_str(_map(t)['name']) case final name?)
            TeamMember(
              id: _str(_map(t)['id']) ?? name,
              providerId: b.providerId,
              name: Bilingual(name, _str(_map(t)['nameAr']) ?? name),
              short: Bilingual(
                name.split(' ').first,
                (_str(_map(t)['nameAr']) ?? name).split(' ').first,
              ),
              shift: const [],
              tone: avatarTones[i % avatarTones.length].toARGB32(),
              jobTitle: _str(_map(t)['jobTitle']),
            ),
      ]
      ..initialQuote = initial.isEmpty
          ? null
          : InitialQuote(
              amount: _num(initial['amount']) ?? 0,
              min: _num(initial['min']),
              max: _num(initial['max']),
              status: '${initial['status'] ?? ''}',
            );
    // The team's checklist: each service's `state` (done · skipped · todo)
    // and `skipReason` (older answers: `done`).
    b.checklist
      ..clear()
      ..addAll([
        for (final (i, l) in lines.indexed)
          ChecklistItem(
            id: _str(l['id']) ?? '${l['typeKey'] ?? i}',
            label:
                _bilingual(l) ??
                Bilingual('${l['typeKey'] ?? ''}', '${l['typeKey'] ?? ''}'),
            state: switch (_str(l['state'])) {
              'done' || 'skipped' || 'todo' => l['state'] as String,
              _ => l['done'] == true ? 'done' : 'todo',
            },
            reason: _str(l['skipReason']),
          ),
      ]);
    // The money as the server breaks it down, with each service's line.
    final money = b.money;
    if (money != null && money.total != null) {
      final d0 = money.discount ?? 0;
      // Every money line the server sends: the services' and the cleaning
      // materials (the subtotal's rest when it doesn't name them; QA r3:
      // 111 + 265 shown, 96 of materials left out).
      final linesSum = lines.fold<double>(
        0,
        (s, l) => s + (_num(_map(l)['amount']) ?? 0),
      );
      final rest = (money.subtotal ?? money.total!) - linesSum;
      // Derived only for a priced visit whose every line has its amount: a
      // quotation (lines without amounts) has no materials of its own
      // (QA r5: CLN-40010 showed 130 of "supplies").
      final allPriced =
          lines.isNotEmpty &&
          lines.every((l) => _num(_map(l)['amount']) != null);
      // The server's own split (`money.services` / `money.materials`)
      // first; derived only without it.
      final fromServices = money.services != null && money.subtotal != null
          ? round2(money.subtotal! - money.services!)
          : null;
      final materialsAmount =
          money.materials ??
          fromServices ??
          (b.pricing != 'quote' && allPriced && rest > 0.005
              ? round2(rest)
              : 0.0);
      b.price = BookingPrice(
        providerId: b.providerId,
        kind: b.pricing == 'quote' ? 'quote' : 'estimate',
        lines: [
          for (final l in lines)
            PriceLine(
              serviceId: kitSvcOf('${l['typeKey'] ?? ''}'),
              kitType: _str(l['typeKey']),
              hours: _num(l['hours']),
              rate: _num(l['rate']),
              billable: _num(l['hours']),
              subtotal: _num(l['amount']) ?? 0,
              amountSent: _num(l['amount']) != null,
            ),
        ],
        hours: b.hours,
        cleaners: b.cleaners,
        supplies: materialsAmount,
        subtotal: money.subtotal ?? money.total!,
        discount: d0 > 0
            ? PriceDiscount(
                kind: switch (money.discountKind) {
                  'first' || 'firstBooking' || 'first_booking' => 'first',
                  'morning' => 'morning',
                  _ => 'provider',
                },
                pct: 0,
                amount: d0,
              )
            : null,
        tax: money.vat ?? 0,
        total: money.total!,
      );
    }
    final visit = _map(d['siteVisit']);
    b.siteVisit = visit.isEmpty
        ? null
        : SiteVisit(
            start: DateTime.tryParse('${visit['start'] ?? ''}'),
            end: DateTime.tryParse('${visit['end'] ?? ''}'),
            status: '${visit['status'] ?? ''}',
            technician: '${visit['technician'] ?? ''}',
            // The team member of that name's Arabic one (live: the visit
            // names only the English).
            technicianAr:
                _str(visit['technicianAr']) ??
                [
                  for (final t in _list(d['team']))
                    if (_map(t)['name'] == visit['technician'])
                      ?_str(_map(t)['nameAr']),
                ].firstOrNull,
            issue: '${visit['issue'] ?? ''}',
            findings: '${visit['findings'] ?? ''}',
            photos: [
              for (final f in _list(visit['photos']))
                ?remoteFileFromJson(_map(f)),
            ],
          );
    b.quote = fin.isEmpty ? null : finalQuoteFromJson(fin, b, now: _now);
    if (b.quote?.status == 'accepted' && money == null) {
      final amount = b.quote!.amount;
      b.price = BookingPrice(
        providerId: b.providerId,
        kind: 'quote',
        lines: const [],
        hours: b.hours,
        cleaners: b.cleaners,
        subtotal: amount,
        total: amount,
      );
    }
    return b;
  }

  /// The booking just sent, until its detail is read.
  Booking _fromPayload(
    Map<String, dynamic> r,
    BookingPayload p,
    SubmitOptions o,
  ) {
    final loc = _map(p['location']);
    final customer = _map(p['customer']);
    final v =
        _visit(p, o.providerId, fetch: false) ??
        _kitVisit(BK.prune(p), o.providerId);
    final b = _fromJson({
      ...r,
      'categoryKey': BK.get(p, 'category'),
      'types': v.types,
      'hours': v.hours,
      'workers': v.team,
      'companyId': o.providerId,
      'payment': BK.get(p, 'payment') == 'card' ? 'card_on_site' : 'cash',
      'instructions': BK.get(p, 'instructions'),
      'createdAt': DateTime.fromMillisecondsSinceEpoch(_now).toIso8601String(),
    });
    final area = '${loc['area'] ?? ''}';
    return Booking(
      id: b.id,
      ref: b.ref,
      providerId: Catalog.isCleany(o.providerId) ? 'cleany' : o.providerId,
      userId: _owner,
      source: 'form',
      form: p,
      family: b.family,
      category: b.category,
      types: b.types,
      serviceId: b.serviceId,
      lines: b.lines,
      hours: b.hours,
      cleaners: b.cleaners,
      start: b.start,
      end: b.end,
      timeSet: false,
      when: b.when,
      address: SavedAddress(
        kind: '',
        label: '${loc['building_name'] ?? ''}',
        propertyType: '${BK.get(p, 'property_type') ?? ''}',
        area: areaToApp(area) ?? area,
        zone: '${loc['zone'] ?? ''}',
        street: '${loc['street'] ?? ''}',
        building: '${loc['building_number'] ?? ''}',
        buildingName: '${loc['building_name'] ?? ''}',
        unit: '${loc['unit'] ?? ''}',
        map: '${loc['map'] ?? ''}',
      ),
      notes: b.notes,
      contactPhone: BK.fmtPhone(customer['mobile']),
      customer: BookingCustomer(
        name: '${customer['name'] ?? ''}',
        type: '${customer['type'] ?? 'individual'}',
        company: '${customer['company'] ?? ''}',
        email: '${customer['email'] ?? ''}',
      ),
      supplies: b.supplies,
      pricing: b.pricing,
      hoursSent: b.hoursSent,
      price: b.price,
      payMethod: b.payMethod,
      status: b.status,
      history: b.history,
      staff: const [],
      checklist: [],
      createdAt: _now,
      idem: o.idem,
    );
  }
}

/// A booking's `review`, or null when there's none.
BookingReview? reviewFromJson(
  Map<String, dynamic> r,
  String bookingId, {
  required int now,
}) {
  final rating = _num(r['rating'])?.round();
  if (rating == null || rating < 1) return null;
  return BookingReview(
    id: '${r['id'] ?? bookingId}',
    bookingId: bookingId,
    rating: rating.clamp(1, 5),
    comment: '${r['comment'] ?? ''}',
    // The API's `pending` (a comment with a link) is the app's moderation.
    status: switch ('${r['status'] ?? 'published'}') {
      'pending' || 'pending_moderation' || 'moderation' => 'pending_moderation',
      final x => x,
    },
    at: _ms(r['createdAt']) ?? now,
    tags: [for (final t in _list(r['tags'])) '$t'],
  );
}

/// The API's payment methods in the app's (`cash`, `card_on_site`,
/// `online`, `pay_link`).
String _payMethod(String? m) => switch (m) {
  'card' ||
  'card_on_site' ||
  'card_on_delivery' ||
  'terminal' => 'card_on_site',
  'online' || 'card_online' => 'online',
  'pay_link' || 'link' => 'pay_link',
  _ => 'cash',
};

/// `GET /payments`' rows as the app's: one payment per booking (its
/// charge), refunds attached to it.
List<Payment> paymentsFromJson(
  List<Map<String, dynamic>> rows, {
  required String userId,
}) {
  final out = <Payment>[];
  final byBooking = <String, Payment>{};
  final refunds = <Map<String, dynamic>>[];
  for (final r in rows) {
    final kind = '${r['kind'] ?? 'charge'}';
    if (kind == 'refund') {
      refunds.add(r);
      continue;
    }
    final bookingId = '${r['bookingId'] ?? ''}';
    final shopOrderId = _str(r['shopOrderId']);
    // A Shop order's payment is its own row (QA A9: left out).
    final key = shopOrderId != null ? 'shop:$shopOrderId' : bookingId;
    // One entry per booking: every collected charge adds up (QA r5: three
    // cash collections of 100, 20 and 30 showed only the last, 30).
    if (byBooking[key] case final first?) {
      const doneSt = {'succeeded', 'paid', 'captured', 'collected'};
      if (doneSt.contains(r['status'])) {
        final more = _num(r['amount']) ?? 0;
        final merged = Payment(
          id: first.id,
          bookingId: first.bookingId,
          userId: first.userId,
          method: first.method,
          amount: first.status == 'collected' || first.status == 'paid'
              ? first.amount + more
              : more,
          status: first.status == 'due' || first.status == 'void'
              ? (first.method == 'online' ? 'paid' : 'collected')
              : first.status,
          receiptNo: first.receiptNo ?? _str(r['ref']),
          paidAt: first.paidAt ?? _ms(r['createdAt']),
          createdAt: first.createdAt,
          shopOrderId: first.shopOrderId,
          ref: first.ref,
          // Each collection, oldest first, for the receipt (QA A9).
          parts: [
            ...first.parts.isEmpty
                ? [
                    PaymentPart(
                      at: first.paidAt ?? first.createdAt,
                      amount: first.amount,
                    ),
                  ]
                : first.parts,
            PaymentPart(at: _ms(r['createdAt']) ?? 0, amount: more),
          ]..sort((a, b) => a.at.compareTo(b.at)),
        );
        byBooking[key] = merged;
        out[out.indexOf(first)] = merged;
      }
      continue;
    }
    final method = _payMethod(_str(r['method']));
    final at = _ms(r['createdAt']) ?? 0;
    final done = const {
      'succeeded',
      'paid',
      'captured',
      'collected',
    }.contains(r['status']);
    final status = switch ('${r['status'] ?? ''}') {
      _ when done => method == 'online' ? 'paid' : 'collected',
      'refunded' => 'refunded',
      'partially_refunded' => 'partially_refunded',
      'failed' || 'void' || 'cancelled' || 'canceled' => 'void',
      _ => 'due',
    };
    final p = Payment(
      id: '${r['id']}',
      bookingId: bookingId,
      userId: userId,
      method: method,
      amount: _num(r['amount']) ?? 0,
      status: status,
      receiptNo: done || status.contains('refund') ? _str(r['ref']) : null,
      paidAt: done ? at : null,
      createdAt: at,
      shopOrderId: shopOrderId,
      ref: _str(r['ref']),
    );
    byBooking[key] = p;
    out.add(p);
  }
  for (final r in refunds) {
    final p =
        byBooking[switch (_str(r['shopOrderId'])) {
          final shop? => 'shop:$shop',
          null => '${r['bookingId'] ?? ''}',
        }];
    if (p == null) continue;
    final at = _ms(r['createdAt']) ?? 0;
    final done = r['status'] == 'succeeded' || r['status'] == 'done';
    p.refunds.add(
      Refund(
        amount: (_num(r['amount']) ?? 0).abs(),
        at: at,
        ref: '${r['ref'] ?? ''}',
        status: done ? 'done' : 'pending',
      )..doneAt = done ? at : null,
    );
  }
  return out;
}

/// An area as the API sends it: `{key, nameEn, nameAr}` or the key.
String? _areaKey(Object? v) => v is Map ? _str(v['key']) : _str(v);

/// A file of `files[]`, `siteVisit.photos` or `finishPhotos`; null
/// without a `url`.
RemoteFile? remoteFileFromJson(Map<String, dynamic> f) {
  final url = _str(f['url']);
  if (url == null) return null;
  final mime = '${f['mimeType'] ?? ''}';
  return RemoteFile(
    id: '${f['id'] ?? url}',
    kind: switch (_str(f['kind'])) {
      final k? => k,
      _ => mime.startsWith('video') ? 'video' : 'image',
    },
    name: '${f['name'] ?? ''}',
    url: url,
    mimeType: mime,
    sizeBytes: (_num(f['sizeBytes']) ?? 0).round(),
    width: _num(f['width'])?.round(),
    height: _num(f['height'])?.round(),
  );
}

/// The customer's cancellation request: a row's `cancelRequest` or the
/// detail's `cancellation` (`reason`, `note`, `fee`, `feePct`, `status`,
/// `createdAt`, `decidedAt`); `fee: 0` means free.
CancelRequest? cancelRequestFromJson(Object? raw) {
  if (raw is! Map) return null;
  final c = raw.cast<String, dynamic>();
  final fee = _num(c['fee']) ?? 0;
  return CancelRequest(
      id: '${c['id'] ?? ''}',
      reason: '${c['reason'] ?? 'other'}',
      note: '${c['note'] ?? ''}',
      at: _ms(c['createdAt']) ?? 0,
      fee: fee,
      refund: _num(c['refund']) ?? 0,
      free: c['free'] is bool ? c['free'] as bool : fee == 0,
    )
    ..status = switch ('${c['status'] ?? 'pending'}') {
      'accepted' || 'approved' => 'accepted',
      'declined' || 'rejected' => 'declined',
      _ => 'pending',
    }
    ..decidedAt = _ms(c['decidedAt'])
    // The company's own words (`companyNote`, live 15 Nov).
    ..answer = _str(c['companyNote'] ?? c['answer'] ?? c['decisionNote']);
}

/// `booking.money`.
BookingMoney bookingMoneyFromJson(Map<String, dynamic> m) => BookingMoney(
  subtotal: _num(m['subtotal']),
  discountKind: _str(m['discountKind']),
  discount: _num(m['discount']),
  vat: _num(m['vat']),
  total: _num(m['total']),
  paymentMethod: _str(m['paymentMethod']),
  paymentStatus: _str(m['paymentStatus']),
  collected: _num(m['collected']),
  balance: _num(m['balance']),
  materials: _num(m['materials'] ?? m['materialsAmount'] ?? m['supplies']),
  services: _num(m['services']),
);

/// `due { amount, reason: outstanding · late_fee, expiresAt }`, or null.
BookingDue? dueFromJson(Object? raw) {
  if (raw is! Map) return null;
  final amount = _num(raw['amount']);
  if (amount == null || amount <= 0) return null;
  return BookingDue(
    amount: amount,
    reason: '${raw['reason'] ?? 'outstanding'}',
    expiresAt: _ms(raw['expiresAt']),
  );
}

List<QuoteItem> _quoteItems(Object? raw) => [
  for (final x in _list(raw))
    if (x is Map)
      () {
        final qty = _num(x['qty']) ?? 1;
        final price = _num(x['price']) ?? 0;
        return QuoteItem(
          name: '${x['name'] ?? ''}',
          nameAr: _str(x['nameAr']),
          qty: qty == qty.roundToDouble() ? qty.round() : qty,
          price: price,
          amount: _num(x['amount']) ?? price * qty,
        );
      }()
    else if (_str(x) case final name?)
      QuoteItem(name: name, qty: 1, price: 0, amount: 0),
];

/// `quotes.final`: the issue, the work, materials (qty × price), parts,
/// labour, duration, the amount (VAT in it), until when, `expired`,
/// `status`, `sentAt`, `decidedAt`, `declineReason`.
Quotation finalQuoteFromJson(
  Map<String, dynamic> fin,
  Booking b, {
  required int now,
}) {
  final materials = _quoteItems(fin['materials']);
  final parts = _quoteItems(fin['parts']);
  // `parts` as a number is the materials' total when they're listed
  // (live: 145 next to materials 120 + 25), not something more (C106).
  final partsSum = fin['parts'] is num
      ? (materials.isNotEmpty ? 0.0 : _num(fin['parts'])!)
      : parts.fold<double>(0, (s, x) => s + x.amount);
  final materialsSum = materials.fold<double>(0, (s, x) => s + x.amount);
  final amount = _num(fin['amount']) ?? 0;
  final labour = _num(fin['labour']);
  final net = materialsSum + partsSum + (labour ?? 0);
  final vat =
      _num(fin['vat']) ??
      (labour != null && amount - net > 0.005 ? round2(amount - net) : null);
  final first = b.types.isEmpty ? 'labour' : b.types.first;
  final status = switch ('${fin['status']}') {
    'accepted' || 'approved' => 'accepted',
    'declined' || 'rejected' => 'declined',
    _ => 'sent',
  };
  final duration = _map(fin['duration']);
  return Quotation(
      id: '${b.id}-final',
      lines: [
        QuoteLine(k: first, amount: labour ?? amount - materialsSum - partsSum),
        if (materialsSum > 0) QuoteLine(k: 'materials', amount: materialsSum),
        if (partsSum > 0) QuoteLine(k: 'parts', amount: partsSum),
      ],
      amount: amount,
      status: status,
      sentAt: _ms(fin['sentAt']) ?? b.createdAt,
      // Without a date the server's `expired` alone says it's over.
      validUntil: _ms(fin['validUntil']) ?? (1 << 52),
      // `basis`: priced after the site visit, or from the request alone.
      note: fin['basis'] == 'review' ? 'review' : 'inspection',
    )
    ..decidedAt = _ms(fin['decidedAt'])
    ..reason = _str(fin['declineReason'])
    ..reasonKey = _str(fin['declineReasonKey'])
    ..expired = fin['expired'] == true
    ..detail = QuoteDetail(
      issue: '${fin['issue'] ?? ''}',
      work: [
        for (final w in _list(fin['work']))
          ?(w is Map ? _str(w['name'] ?? w['text']) : _str(w)),
      ],
      materials: materials,
      parts: parts,
      labour: labour,
      durationValue: _num(duration['value']),
      durationUnit: _str(duration['unit']),
      vat: vat,
    );
}

/// `booking.answers` (every answer of the form, as `POST /bookings` takes
/// them) back in the form's own shape, so the Answers card and the visit's
/// texts read them as the form's. [j] is the booking (contact, address,
/// schedule, instructions).
BookingPayload formFromAnswers(
  Map<String, dynamic> j,
  Map<String, dynamic> a, {
  String? category,
  List<String> types = const [],
}) {
  Object? v(String camel, [String? snake]) =>
      a[camel] ?? (snake != null ? a[snake] : null) ?? j[camel];
  final contact = _map(j['contact']);
  final addr = _map(j['address']);
  final hours = _map(a['hours']);
  final loc = _list(v('problemLocation', 'problem_location'));
  final schedule = _map(j['schedule']);
  return {
    'customer': <String, dynamic>{
      'type': contact['type'] ?? 'individual',
      'name': contact['name'] ?? '',
      'mobile': contact['phone'] ?? '',
      'email': contact['email'] ?? '',
      'company': contact['business'] ?? '',
    },
    'service': <String, dynamic>{
      'category': ?category,
      'types': [...types],
      'description': ?_str(v('description')),
      'started': ?_str(v('started')),
      'urgency': ?_str(v('urgency')),
      'problem_location': loc.isNotEmpty
          ? [for (final x in loc) '$x']
          : [?_str(v('problemLocation', 'problem_location'))],
      'required_services': [
        for (final x in _list(v('requiredServices', 'required_services'))) '$x',
      ],
      'contract': ?_str(v('contract')),
    },
    'property': <String, dynamic>{
      'property_type':
          ?_str(v('propertyType', 'property_type')) ??
          _str(addr['propertyType']),
      'size': ?_measure(v('size')),
      'rooms': ?_count(v('rooms')),
      'bathrooms': ?_count(v('bathrooms')),
      'frequency': ?_str(v('frequency')),
      'units': ?_measure(v('units')),
      'facility_type': ?_str(v('facilityType', 'facility_type')),
      'total_area': ?_measure(v('totalArea', 'total_area')),
      'floors': ?_measure(v('floors')),
      'facility_units': ?_measure(v('facilityUnits', 'facility_units')),
    },
    'location': <String, dynamic>{
      'area': ?(() {
        final k = _areaKey(addr['area']);
        return k == null ? null : areaToApp(k) ?? k;
      })(),
      'zone': ?_str(addr['zone']),
      'street': ?_str(addr['street']),
      'building_number': ?_str(addr['building']),
      'building_name': ?_str(addr['buildingName']),
      'unit': ?_str(addr['unit']),
      'map': ?_str(addr['mapLink']),
      'access': ?_str(addr['notes']),
    },
    'schedule': <String, dynamic>{
      'booking_type': schedule['type'] == 'immediate'
          ? 'immediate'
          : 'scheduled',
      'date': ?_str(j['preferredDate']),
      'window': ?_str(j['timeWindow']),
      'alt_date': ?_str(j['altDate']),
      'hours': <String, dynamic>{
        for (final e in hours.entries) e.key: ?_num(e.value),
      },
    },
    'extras': <String, dynamic>{
      'instructions': ?_str(j['instructions']),
      'equipment': ?_str(v('equipment')),
      'materials': _str(v('materials')) == 'customer' ? 'customer' : 'cleany',
      'workers': '${v('workers') ?? 'auto'}',
    },
    'review': <String, dynamic>{
      'pricing': v('wantsQuote') == true || j['pricing'] == 'quote'
          ? 'quote'
          : 'estimate',
      'payment': switch (_str(_map(j['money'])['paymentMethod']) ??
          _str(j['payment'])) {
        'card_on_site' || 'card' => 'card',
        _ => 'cash',
      },
      'tax_number': ?_str(v('taxNumber', 'tax_number') ?? contact['vat']),
    },
  };
}

/// A file of the form as the upload's `files` part, typed by its
/// extension (the picker turns an iPhone's HEIC into PNG first).
Future<MultipartFile> uploadPart(BookingAttachment a) {
  final path = a.path!;
  final ext = path.split('.').last.toLowerCase();
  final type = switch (ext) {
    'jpg' || 'jpeg' => DioMediaType('image', 'jpeg'),
    'png' => DioMediaType('image', 'png'),
    'webp' => DioMediaType('image', 'webp'),
    'mp4' || 'm4v' => DioMediaType('video', 'mp4'),
    'mov' => DioMediaType('video', 'quicktime'),
    'webm' => DioMediaType('video', 'webm'),
    // Unknown: no type of ours; the server reads it from the content.
    _ => null,
  };
  final name = a.name.isNotEmpty ? a.name : path.split('/').last;
  return MultipartFile.fromFile(path, filename: name, contentType: type);
}

/// `{nameEn, nameAr}` as the app's [Bilingual]; null without a name.
Bilingual? _bilingual(Map<String, dynamic> m) {
  final en = _str(m['nameEn']) ?? _str(m['name']);
  final ar = _str(m['nameAr']);
  if (en == null && ar == null) return null;
  return Bilingual(en ?? ar!, ar ?? en!);
}

/// The name a booking read earlier had for [k].
Bilingual? _lineName(Booking? was, String k) {
  for (final l in was?.lines ?? const <BookingLine>[]) {
    if (l.kitType == k && l.name != null) return l.name;
  }
  return null;
}

/// `POST /bookings/{id}/files`' codes as the reasons the app words.
String uploadReason(String? code) => switch (code) {
  'TOO_MANY_FILES' => 'too_many',
  'FILE_TOO_LARGE' => 'photo_too_large',
  'VIDEO_TOO_LARGE' => 'video_too_large',
  'FILES_TOO_LARGE' => 'total_too_large',
  'MEDIA_NOT_ALLOWED' => 'not_allowed',
  'FILES_CLOSED' => 'closed',
  _ => 'failed',
};

/// A day from its windows: open when one is; "no team" when none is open
/// and the team is why for at least one (others may be full).
DayInfo dayInfoOf(String day, List<WindowInfo> ws) => DayInfo(
  day: day,
  any: ws.any((w) => w.ok),
  promo: ws.any((w) => w.ok && w.promo),
  noTeam: !ws.any((w) => w.ok) && ws.any((w) => w.reason == 'no_team'),
);
