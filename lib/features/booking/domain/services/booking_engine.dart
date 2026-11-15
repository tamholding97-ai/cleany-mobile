// Business rules: `server/engine.js`. Service hours, team capacity, windows,
// pricing, cancellation requests. Pure functions over the sample database,
// so the same logic can move to the real backend unchanged.
import '../../../catalog/data/sample/sample_kit_maps.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../entities/booking_entities.dart';
import '../kit/booking_kit.dart';

const kMin = 60000;
const kHour = 3600000;
const kDay = 86400000;
const _qa = 3 * kHour;

/// `CONFIG`'s booking rules.
abstract final class BookingConfig {
  static const hours = <int, List<String>>{
    0: ['08:00', '20:00'],
    1: ['08:00', '20:00'],
    2: ['08:00', '20:00'],
    3: ['08:00', '20:00'],
    4: ['08:00', '20:00'],
    5: ['13:00', '20:00'],
    6: ['08:00', '20:00'],
  };
  static const slotStepMin = 30;
  static const leadTimeMin = 120;
  static const bookingWindowDays = 30;
  static const travelBufferMin = 30;
  static const maxVisitHours = 10;
  static const maxCleaners = 3;
  static const suppliesRate = 10;
  static const taxRate = 0.0;
  static const freeCancelHours = 24;
  static const lateCancelFeePct = 50;
  static const cancelReplySec = 10;
  static const rescheduleMinHours = 24;
  static const firstPct = 15;
  static const morningPct = 10;
  static const morningDays = [0, 1, 2, 3];
  static const morningBeforeMin = 11 * 60;
}

const activeStatuses = ['pending', 'confirmed', 'assigned', 'in_progress'];
const requestedStatuses = [
  'received',
  'reviewing',
  ...siteVisitStatuses,
  'quote_sent',
  'quote_accepted',
];

/// A request priced by quotation on its way to the quotation (guide §5.3):
/// the visit to approve (older requests), approved, booked, then done.
const siteVisitStatuses = [
  'visit_approval',
  'visit_approved',
  'visit_scheduled',
  'inspected',
];
const upcomingStatuses = [...requestedStatuses, ...activeStatuses];
const pastStatuses = ['completed', 'cancelled', 'quote_declined', 'unable'];

const _buf = BookingConfig.travelBufferMin * kMin;

double round2(num v) => ((v + 2.220446049250313e-16) * 100).round() / 100;

bool overlaps(int a1, int a2, int b1, int b2) => a1 < b2 && b1 < a2;

// ---- Qatar time (lib/time.js) ----
({int y, int m, int d, int h, int mi, int dow}) _parts(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts + _qa, isUtc: true);
  return (
    y: d.year,
    m: d.month,
    d: d.day,
    h: d.hour,
    mi: d.minute,
    dow: d.weekday % 7,
  );
}

String _pad(int n) => n.toString().padLeft(2, '0');

String dayOf(int ts) {
  final p = _parts(ts);
  return '${p.y}-${_pad(p.m)}-${_pad(p.d)}';
}

int at(String day, [int minutes = 0]) {
  final b = day.split('-').map(int.parse).toList();
  return DateTime.utc(b[0], b[1], b[2]).millisecondsSinceEpoch -
      _qa +
      minutes * kMin;
}

int minOfDay(int ts) {
  final p = _parts(ts);
  return p.h * 60 + p.mi;
}

int dowOf(String day) => _parts(at(day, 12 * 60)).dow;

String addDaysTo(String day, int n) => dayOf(at(day, 12 * 60) + n * kDay);

int diffDays(String a, String b) => ((at(a, 720) - at(b, 720)) / kDay).round();

int hm(String s) {
  final b = s.split(':').map(int.parse).toList();
  return b[0] * 60 + b[1];
}

// ---- deterministic helpers (lib/util.js) ----
int _imul(int a, int b) {
  final x = a.toSigned(32);
  final y = b.toSigned(32);
  final ah = (x >> 16) & 0xffff;
  final al = x & 0xffff;
  final bh = (y >> 16) & 0xffff;
  final bl = y & 0xffff;
  return ((al * bl) + (((ah * bl + al * bh) << 16).toSigned(32))).toSigned(32);
}

int hashStr(String s) {
  var h = 2166136261;
  for (final c in s.codeUnits) {
    h ^= c;
    h = _imul(h, 16777619);
  }
  return h.toUnsigned(32);
}

double Function() prng(int seed) {
  var a = seed.toUnsigned(32).toSigned(32);
  return () {
    a = a.toSigned(32);
    a = (a + 0x6d2b79f5).toSigned(32);
    final u = a.toUnsigned(32);
    var t = _imul(u ^ (u >>> 15), 1 | a);
    final tu = t.toUnsigned(32);
    t = (_imul(tu ^ (tu >>> 7), 61 | t) + t).toSigned(32) ^ t;
    final r = t.toUnsigned(32);
    return (r ^ (r >>> 14)).toUnsigned(32) / 4294967296;
  };
}

/// Everything the rules look at.
class BookingDb {
  BookingDb({required this.catalog, required this.employees});

  final Catalog catalog;
  final List<TeamMember> employees;
  final bookings = <Booking>[];
  final payments = <Payment>[];
  final reviews = <BookingReview>[];
  final generated = <String>{};
}

/// The trained service a form type needs.
String kitSvcOf(String k) {
  // Against the API a line's service is its form type itself.
  if (BK.serverRules) return k;
  final known = sampleKitSvc[k];
  if (known != null) return known;
  final fam = BK.typeOf(k)?.cat['family'];
  return fam == 'facility'
      ? 'survey'
      : fam == 'other'
      ? 'support'
      : 'tech';
}

bool isTechSvc(String s) => s == 'tech' || s == 'survey' || s == 'support';

const _hourlyServices = ['regular', 'deep', 'move', 'postfinish', 'office'];

Iterable<String> _skillsOf(BookingDb db, TeamMember e) =>
    e.skills ?? db.catalog.companyById(e.providerId).services.keys;

/// A booking's or an hour-based request's tab.
String bookingTab(Booking b, int t) {
  final st = b.status;
  if (pastStatuses.contains(st)) return 'past';
  if (st == 'in_progress') return 'active';
  if (st == 'assigned' &&
      b.timeSet != false &&
      dayOf(b.start) == dayOf(t) &&
      b.end > t) {
    return 'active';
  }
  if (upcomingStatuses.contains(st) && b.end > t) return 'upcoming';
  // A status the app doesn't know yet (`updated`, A-10): by its time.
  if (st == 'updated' && b.end > t) return 'upcoming';
  return 'past';
}

List<int>? serviceHours(String day) {
  final h = BookingConfig.hours[dowOf(day)];
  return h == null ? null : [hm(h[0]), hm(h[1])];
}

List<int>? shiftFor(TeamMember e, String day) {
  final s = dowOf(day) == 5 ? e.fri : e.shift;
  return s == null ? null : [hm(s[0]), hm(s[1])];
}

bool empBusy(BookingDb db, String empId, int from, int to, String? excludeId) =>
    db.bookings.any(
      (b) =>
          b.id != excludeId &&
          b.staff.contains(empId) &&
          b.status != 'cancelled' &&
          b.status != 'unable' &&
          overlaps(from, to, b.start, b.end),
    );

bool hasTeamFor(BookingDb db, String providerId, List<String> ids) =>
    db.employees.any(
      (e) =>
          e.providerId == providerId &&
          ids.every(_skillsOf(db, e).toList().contains),
    );

List<TeamMember> freeStaff(
  BookingDb db,
  List<String> ids,
  int start,
  int end,
  String? excludeId,
  String providerId,
  int now,
) {
  final day = dayOf(start);
  ensureDay(db, day, now);
  final s0 = minOfDay(start);
  final e0 = s0 + ((end - start) / kMin).round();
  return db.employees.where((e) {
    if (e.providerId != providerId) return false;
    final skills = _skillsOf(db, e).toList();
    if (!ids.every(skills.contains)) return false;
    final sh = shiftFor(e, day);
    if (sh == null || s0 < sh[0] || e0 > sh[1]) return false;
    return !empBusy(db, e.id, start - _buf, end + _buf, excludeId);
  }).toList();
}

int floating(
  BookingDb db,
  int start,
  int end,
  String? excludeId,
  String providerId,
) {
  var n = 0;
  for (final b in db.bookings) {
    if (b.id == excludeId || b.external || b.providerId != providerId) {
      continue;
    }
    if ((b.status == 'pending' || b.status == 'confirmed') &&
        b.staff.isEmpty &&
        overlaps(start - _buf, end + _buf, b.start, b.end)) {
      n += b.cleaners;
    }
  }
  return n;
}

Booking? ownOverlap(
  BookingDb db,
  String userId,
  int start,
  int end,
  String? excludeId,
) {
  for (final b in db.bookings) {
    if (b.userId == userId &&
        b.id != excludeId &&
        activeStatuses.contains(b.status) &&
        overlaps(start, end, b.start, b.end)) {
      return b;
    }
  }
  return null;
}

String? promoFor(String day, int minute) =>
    BookingConfig.morningDays.contains(dowOf(day)) &&
        minute < BookingConfig.morningBeforeMin
    ? 'morning'
    : null;

bool inWindow(String day, int now) {
  final d = diffDays(day, dayOf(now));
  return d >= 0 && d <= BookingConfig.bookingWindowDays;
}

/// What a visit is, for availability.
class VisitArgs {
  const VisitArgs({
    required this.lines,
    required this.cleaners,
    required this.providerId,
    this.userId,
    this.excludeId,
  });

  final List<BookingLine> lines;
  final int cleaners;
  final String providerId;
  final String? userId, excludeId;
}

List<VisitSlot> slotsFor(BookingDb db, VisitArgs a, String day, int now) {
  final hours = a.lines.fold<double>(0, (s, l) => s + l.hours);
  final company = db.catalog.companyById(a.providerId);
  final sh = serviceHours(day);
  if (sh == null ||
      !inWindow(day, now) ||
      a.lines.isEmpty ||
      company.id != a.providerId ||
      !a.lines.every(
        (l) =>
            company.services.containsKey(l.serviceId) || isTechSvc(l.serviceId),
      )) {
    return const [];
  }
  if (!(hours > 0) || hours > BookingConfig.maxVisitHours) return const [];
  final ids = [for (final l in a.lines) l.serviceId];
  final team = hasTeamFor(db, a.providerId, ids);
  final out = <VisitSlot>[];
  for (var m = sh[0]; m + hours * 60 <= sh[1]; m += BookingConfig.slotStepMin) {
    final start = at(day, m);
    final end = start + (hours * kHour).round();
    String? reason;
    if (start < now + BookingConfig.leadTimeMin * kMin) {
      reason = 'past';
    } else if (a.userId != null &&
        ownOverlap(db, a.userId!, start, end, a.excludeId) != null) {
      reason = 'own';
    } else if (team) {
      final free =
          freeStaff(
            db,
            ids,
            start,
            end,
            a.excludeId,
            a.providerId,
            now,
          ).length -
          floating(db, start, end, a.excludeId, a.providerId);
      if (free < a.cleaners) reason = 'full';
    }
    out.add(
      VisitSlot(
        start: start,
        end: end,
        reason: reason,
        promo: promoFor(day, m),
      ),
    );
  }
  return out;
}

bool promoWindow(String day, String w) =>
    w == 'morning' && BookingConfig.morningDays.contains(dowOf(day));

/// `windowsFor`.
List<WindowInfo> windowsFor(BookingDb db, VisitArgs a, String day, int now) {
  final sl = slotsFor(db, a, day, now);
  return [
    for (final w in BK.opts('window'))
      () {
        final k = w['k'] as String;
        final sp = BK.windowSpan(day, k);
        final open = BK.windowOpen(day, k, now);
        final inside = sp == null
            ? const <VisitSlot>[]
            : sl
                  .where(
                    (s) =>
                        minOfDay(s.start) >= sp[0] && minOfDay(s.start) < sp[1],
                  )
                  .toList();
        VisitSlot? first;
        for (final s in inside) {
          if (s.ok) {
            first = s;
            break;
          }
        }
        final reason = sp == null
            ? 'closed'
            : !open
            ? 'past'
            : first != null
            ? null
            : inside.any((s) => s.reason == 'own')
            ? 'own'
            : 'full';
        return WindowInfo(
          k: k,
          span: sp,
          ok: open && first != null,
          reason: reason,
          start: open && first != null ? first.start : null,
          promo: (first?.promo != null) || promoWindow(day, k),
        );
      }(),
  ];
}

int? windowStart(BookingDb db, VisitArgs a, String day, String w, int now) {
  for (final x in windowsFor(db, a, day, now)) {
    if (x.k == w && x.ok) return x.start;
  }
  return null;
}

EarliestWindowInfo? earliestWindow(
  BookingDb db,
  VisitArgs a,
  int now, [
  int days = 14,
]) {
  var day = dayOf(now);
  for (var i = 0; i < days; i++) {
    for (final w in windowsFor(db, a, day, now)) {
      if (w.ok) {
        return EarliestWindowInfo(day: day, window: w.k, start: w.start);
      }
    }
    day = addDaysTo(day, 1);
  }
  return null;
}

/// A technical visit is planned for 2 hours until the quotation sets it.
const techVisitHours = 2;

List<BookingLine> formLines(BookingDb db, BookingPayload p, String providerId) {
  final types = BK.typesIn(p);
  final fam = BK.family(BK.get(p, 'category'));
  if (fam == 'cleaning') {
    final est = BK.estimate(p, db.catalog.coRates(providerId));
    return [
      for (final k in types)
        () {
          EstimateLine? l;
          for (final x in est.lines) {
            if (x.k == k) l = x;
          }
          final min =
              (BK.typeOf(k)?.type['est'] as Map?)?['min_h'] as num? ?? 2;
          return BookingLine(
            serviceId: kitSvcOf(k),
            kitType: k,
            hours: l?.h ?? min.toDouble(),
          );
        }(),
    ];
  }
  final n = types.isEmpty ? 1 : types.length;
  final each = (techVisitHours / n).round().clamp(1, techVisitHours);
  return [
    for (final k in types)
      BookingLine(serviceId: kitSvcOf(k), kitType: k, hours: each.toDouble()),
  ];
}

int formTeam(BookingDb db, BookingPayload p, String providerId) {
  final w = '${BK.get(p, 'workers') ?? 'auto'}';
  if (RegExp(r'^[1-5]$').hasMatch(w)) {
    final n = int.parse(w);
    final cap = BookingConfig.maxCleaners + 2;
    return n < cap ? n : cap;
  }
  if (BK.family(BK.get(p, 'category')) == 'cleaning') {
    final x = BK.estimate(p, db.catalog.coRates(providerId)).workers;
    return x == 0 ? 1 : x;
  }
  return 1;
}

bool isFirstBooking(BookingDb db, String userId, String? excludeId) =>
    !db.bookings.any(
      (b) => b.userId == userId && b.id != excludeId && b.status != 'cancelled',
    );

PriceDiscount? _bestDiscount(
  List<({String kind, int pct, double base, String? providerId})> cands,
) {
  PriceDiscount? best;
  for (final c in cands) {
    final amount = round2(c.base * c.pct / 100);
    if (best == null || amount > best.amount) {
      best = PriceDiscount(
        kind: c.kind,
        pct: c.pct,
        amount: amount,
        providerId: c.providerId,
      );
    }
  }
  return best;
}

/// `formPrice`: the kit's estimate, then the one largest offer.
BookingPrice formPrice(
  BookingDb db, {
  required BookingPayload p,
  required String providerId,
  String? userId,
  String? excludeId,
  String? day,
  String? window,
}) {
  final est = BK.estimate(p, db.catalog.coRates(providerId));
  final lines = [
    for (final l in est.lines)
      PriceLine(
        serviceId: kitSvcOf(l.k),
        kitType: l.k,
        hours: l.h,
        rate: l.rate,
        billable: l.h * l.n,
        subtotal: l.amount,
      ),
  ];
  final subtotal = round2(lines.fold<double>(0, (s, l) => s + l.subtotal));
  final cands = <({String kind, int pct, double base, String? providerId})>[];
  if (userId != null && isFirstBooking(db, userId, excludeId)) {
    cands.add((
      kind: 'first',
      pct: BookingConfig.firstPct,
      base: subtotal,
      providerId: null,
    ));
  }
  if (day != null && window != null && promoWindow(day, window)) {
    cands.add((
      kind: 'morning',
      pct: BookingConfig.morningPct,
      base: subtotal,
      providerId: null,
    ));
  }
  final promoT = db.catalog.promoTypes(providerId);
  final pp = db.catalog.companyById(providerId).promo;
  if (pp != null) {
    final base = round2(
      lines
          .where((l) => promoT.contains(l.kitType))
          .fold<double>(0, (s, l) => s + l.subtotal),
    );
    if (base > 0) {
      cands.add((
        kind: 'provider',
        pct: pp.pct,
        base: base,
        providerId: providerId,
      ));
    }
  }
  final discount = _bestDiscount(cands);
  final pre = round2(subtotal + est.materials - (discount?.amount ?? 0));
  final tax = round2(pre * BookingConfig.taxRate);
  return BookingPrice(
    providerId: providerId,
    kind: 'estimate',
    lines: lines,
    rate: lines.length == 1 ? lines[0].rate : null,
    hours: est.hours,
    cleaners: est.workers,
    billable: est.hours * est.workers,
    subtotal: subtotal,
    suppliesRate: BookingConfig.suppliesRate,
    supplies: est.materials,
    discount: discount,
    tax: tax,
    total: round2(pre + tax),
  );
}

BookingPrice quotePrice(Booking b, Quotation q) => BookingPrice(
  providerId: b.providerId,
  kind: 'quote',
  lines: [
    for (final l in q.lines)
      PriceLine(
        serviceId: l.k == 'materials' ? null : kitSvcOf(l.k),
        kitType: l.k,
        subtotal: l.amount,
      ),
  ],
  hours: b.hours,
  cleaners: b.cleaners,
  subtotal: q.amount,
  total: q.amount,
);

const _quoteBase = <String, num>{
  'ac_maintenance': 180,
  'electrical_maintenance': 150,
  'plumbing': 160,
  'general_repairs': 240,
  'pest_control': 260,
  'other_services': 220,
  'com_facade': 1200,
  'com_hospital': 950,
  'deep_upholstery': 380,
};

/// What each kind of job typically costs, for the simulated quotation.
({List<QuoteLine> lines, double amount}) demoQuote(
  BookingPayload p,
  KitEstimate? est,
) {
  final category = BK.get(p, 'category');
  final fam = BK.family(category);
  final types = BK.typesIn(p);
  final List<QuoteLine> lines;
  if (fam == 'facility') {
    final totalArea = BK.num_(BK.get(p, 'total_area'));
    final area = totalArea > 500 ? totalArea : 500.0;
    final contract = BK.get(p, 'contract') ?? 'one_time';
    final req = (BK.get(p, 'required_services') as List?)?.length ?? 0;
    final month = (area * 1.1 + 900 * (req == 0 ? 1 : req)).round();
    final amount = contract == 'yearly'
        ? month * 11
        : contract == 'monthly'
        ? month
        : (month * 0.6).round();
    lines = [QuoteLine(k: types[0], amount: amount.toDouble())];
  } else if (fam == 'cleaning') {
    lines = [
      for (final k in types)
        () {
          EstimateLine? l;
          for (final x in est?.lines ?? const <EstimateLine>[]) {
            if (x.k == k) l = x;
          }
          return QuoteLine(
            k: k,
            amount: l?.amount ?? (_quoteBase[k] ?? 400).toDouble(),
          );
        }(),
      if (est != null && est.materials != 0)
        QuoteLine(k: 'materials', amount: est.materials),
    ];
  } else {
    final u = BK.num_(BK.get(p, 'units')).floor();
    final units = u < 1 ? 1 : u;
    final base = _quoteBase[category] ?? 200;
    lines = [
      for (var i = 0; i < types.length; i++)
        QuoteLine(
          k: types[i],
          amount:
              (base *
                      (i == 0 ? 1 : 0.6) *
                      (i == 0 ? (units < 4 ? units : 4) : 1))
                  .round()
                  .toDouble(),
        ),
    ];
  }
  return (
    lines: lines,
    amount: round2(lines.fold<double>(0, (s, l) => s + l.amount)),
  );
}

/// `quote`: a visit priced line by line (seeded, older visits).
BookingPrice hourlyQuote(
  BookingDb db, {
  required List<BookingLine> lines,
  required int cleaners,
  required bool supplies,
  required int start,
  required String providerId,
  String? userId,
  String? excludeId,
}) {
  final company = db.catalog.companyById(providerId);
  final priced = [
    for (final l in lines)
      () {
        final rate =
            company.services[l.serviceId] ??
            db.catalog.serviceById(l.serviceId)?.rate ??
            0;
        final billable = l.hours * cleaners;
        return PriceLine(
          serviceId: l.serviceId,
          hours: l.hours,
          rate: rate,
          billable: billable,
          subtotal: round2(rate * billable),
        );
      }(),
  ];
  final hours = lines.fold<double>(0, (s, l) => s + l.hours);
  final billable = hours * cleaners;
  final subtotal = round2(priced.fold<double>(0, (s, l) => s + l.subtotal));
  final suppliesAmt = supplies
      ? round2(BookingConfig.suppliesRate * billable)
      : 0.0;
  final cands = <({String kind, int pct, double base, String? providerId})>[];
  if (userId != null && isFirstBooking(db, userId, excludeId)) {
    cands.add((
      kind: 'first',
      pct: BookingConfig.firstPct,
      base: subtotal,
      providerId: null,
    ));
  }
  if (promoFor(dayOf(start), minOfDay(start)) != null) {
    cands.add((
      kind: 'morning',
      pct: BookingConfig.morningPct,
      base: subtotal,
      providerId: null,
    ));
  }
  final pp = company.promo;
  if (pp != null) {
    final base = round2(
      priced
          .where((l) => pp.services.contains(l.serviceId))
          .fold<double>(0, (s, l) => s + l.subtotal),
    );
    if (base > 0) {
      cands.add((
        kind: 'provider',
        pct: pp.pct,
        base: base,
        providerId: providerId,
      ));
    }
  }
  final discount = _bestDiscount(cands);
  final pre = round2(subtotal + suppliesAmt - (discount?.amount ?? 0));
  final tax = round2(pre * BookingConfig.taxRate);
  return BookingPrice(
    providerId: providerId,
    kind: 'hourly',
    lines: priced,
    rate: priced.length == 1 ? priced[0].rate : null,
    hours: hours,
    cleaners: cleaners,
    billable: billable,
    subtotal: subtotal,
    suppliesRate: BookingConfig.suppliesRate,
    supplies: suppliesAmt,
    discount: discount,
    tax: tax,
    total: round2(pre + tax),
  );
}

/// Customers never cancel directly: Cleany's services are rescheduled, a
/// partner's are cancelled by a request. The fee is fixed when it's sent.
CancelQuote cancelQuoteRule(Booking b, int now) {
  if (Catalog.isCleany(b.providerId)) {
    return const CancelQuote(allowed: false, reason: 'cleany');
  }
  if (b.cancelRequest?.status == 'pending') {
    return const CancelQuote(allowed: false, reason: 'requested');
  }
  if (b.status == 'quote_sent') {
    return const CancelQuote(allowed: false, reason: 'quote');
  }
  if (const [
    'received',
    'reviewing',
    ...siteVisitStatuses,
    'quote_accepted',
  ].contains(b.status)) {
    final paid = b.payMethod == 'online' && b.price != null
        ? b.price!.total
        : 0.0;
    return CancelQuote(allowed: true, free: true, refund: paid);
  }
  if (!const ['pending', 'confirmed', 'assigned'].contains(b.status)) {
    return CancelQuote(
      allowed: false,
      reason: b.status == 'in_progress' ? 'started' : 'closed',
    );
  }
  if (now >= b.start) {
    return const CancelQuote(allowed: false, reason: 'started');
  }
  final free = b.start - now >= BookingConfig.freeCancelHours * kHour;
  final total = b.price?.total ?? 0;
  final fee = free ? 0.0 : round2(total * BookingConfig.lateCancelFeePct / 100);
  return CancelQuote(
    allowed: true,
    free: free,
    fee: fee,
    refund: b.payMethod == 'online' ? round2(total - fee) : 0,
    deadline: b.start - BookingConfig.freeCancelHours * kHour,
    feePct: BookingConfig.lateCancelFeePct,
  );
}

RescheduleRule rescheduleRuleOf(Booking b, int now) {
  if (b.cancelRequest?.status == 'pending') {
    return const RescheduleRule(allowed: false, reason: 'cancel_pending');
  }
  if (requestedStatuses.contains(b.status)) {
    return const RescheduleRule(allowed: true, tentative: true);
  }
  if (!const ['pending', 'confirmed', 'assigned'].contains(b.status)) {
    return const RescheduleRule(allowed: false, reason: 'closed');
  }
  if (b.start - now < BookingConfig.rescheduleMinHours * kHour) {
    return const RescheduleRule(
      allowed: false,
      reason: 'late',
      minHours: BookingConfig.rescheduleMinHours,
    );
  }
  return RescheduleRule(
    allowed: true,
    deadline: b.start - BookingConfig.rescheduleMinHours * kHour,
    minHours: BookingConfig.rescheduleMinHours,
  );
}

/// External jobs (other customers), generated per day from a fixed seed,
/// so the schedule looks like a working operation. Only the times and the
/// team matter to a customer's availability.
void ensureDay(BookingDb db, String day, int now) {
  if (db.generated.contains(day)) return;
  final d = diffDays(day, dayOf(now));
  if (d < -10 || d > BookingConfig.bookingWindowDays + 7) return;
  db.generated.add(day);
  final rnd = prng(hashStr('cleany:$day'));
  for (final emp in db.employees) {
    final tech =
        (emp.skills ?? const <String>[]).any(isTechSvc) &&
        !(emp.skills ?? const <String>[]).any(_hourlyServices.contains);
    final sh = shiftFor(emp, day);
    if (sh == null) continue;
    final isDemoLead = emp.id == 'EMP-1024';
    var cursor = sh[0] + (rnd() * 3).floor() * 30;
    final maxJobs = isDemoLead ? 1 : 2;
    for (var j = 0; j < maxJobs; j++) {
      if (rnd() > (isDemoLead ? 0.62 : 0.6)) {
        cursor += 120;
        continue;
      }
      final hours = 2 + (rnd() * 3).floor();
      final startM = cursor;
      final endM = startM + hours * 60;
      if (isDemoLead && startM >= 11 * 60) break;
      if (endM > sh[1]) break;
      final start = at(day, startM);
      final end = at(day, endM);
      if (!empBusy(db, emp.id, start - _buf, end + _buf, null)) {
        // The prototype draws these for the customer, service, payment,
        // price and address; drawing them keeps every later job the same.
        final draws = tech ? 9 : 10;
        for (var n = 0; n < draws; n++) {
          rnd();
        }
        db.bookings.add(
          Booking(
            id: 'x_${day.replaceAll('-', '')}_${emp.id.substring(4)}_$j',
            ref: 'CLN-3',
            external: true,
            providerId: emp.providerId,
            userId: null,
            serviceId: tech ? 'tech' : 'regular',
            lines: const [],
            hours: hours.toDouble(),
            cleaners: 1,
            start: start,
            end: end,
            address: const SavedAddress(),
            notes: const BookingNotes(),
            contactPhone: '',
            supplies: false,
            price: null,
            payMethod: 'cash',
            status: 'assigned',
            history: const [],
            staff: [emp.id],
            checklist: const [],
            createdAt: start,
          ),
        );
      }
      cursor = endM + 60 + (rnd() * 3).floor() * 30;
    }
  }
}

/// The notes the team gets with a request (`instructions`): the
/// customer's own, and with a saved address (no field there for this
/// visit's access notes) the access notes after them.
///
/// [savedNotes]: the saved address's own access notes, which the server
/// has already: not repeated.
String visitNotes(
  BookingPayload p, {
  required bool savedAddress,
  String? savedNotes,
}) {
  String text(String k) => '${BK.get(p, k) ?? ''}'.trim();
  final access = text('access');
  return [
    text('instructions'),
    if (savedAddress && access != (savedNotes ?? '').trim()) access,
  ].where((x) => x.isNotEmpty).join('\n\n');
}

/// Whether [visitNotes] is longer than the server takes (`instructions`,
/// 1000 characters with the API); false without a limit.
bool visitNotesTooLong(
  BookingPayload p, {
  required bool savedAddress,
  String? savedNotes,
}) {
  final max = BK.limit('instructions');
  return max != null &&
      visitNotes(p, savedAddress: savedAddress, savedNotes: savedNotes).length >
          max;
}
