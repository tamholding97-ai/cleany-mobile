import '../../../../core/utils/i18n.dart';
import '../../domain/entities/account_entities.dart';

const _pearl = Bilingual('The Pearl', 'اللؤلؤة');
const _lusail = Bilingual('Lusail', 'لوسيل');

class _Svc {
  const _Svc(this.name, this.icon, this.img, this.pos);

  final Bilingual name;
  final String icon, img, pos;
}

const _services = {
  'regular': _Svc(
    Bilingual('Regular Home Cleaning', 'التنظيف المنزلي المنتظم'),
    'broom',
    'svc-regular',
    '42% 40%',
  ),
  'deep': _Svc(
    Bilingual('Deep Cleaning', 'التنظيف العميق'),
    'sparkle',
    'svc-deep',
    '50% 35%',
  ),
  'office': _Svc(
    Bilingual('Office Cleaning', 'تنظيف المكاتب'),
    'office',
    'svc-office',
    '50% 55%',
  ),
};

const _rates = {
  'cleany': {'regular': 40, 'deep': 55, 'office': 45},
  'lumen': {'regular': 38, 'deep': 52},
  'sidra': {'regular': 37, 'deep': 51, 'office': 43},
};

AccountTeamMember _m(String id, Bilingual name, Bilingual short, int tone) =>
    AccountTeamMember(id: id, name: name, short: short, tone: tone);

final _team = {
  'EMP-1024': _m(
    'EMP-1024',
    const Bilingual('Joy Dela Cruz', 'جوي ديلا كروز'),
    const Bilingual('Joy', 'جوي'),
    0xFFB98D4E,
  ),
  'EMP-1031': _m(
    'EMP-1031',
    const Bilingual('Priya Nair', 'بريا ناير'),
    const Bilingual('Priya', 'بريا'),
    0xFF7C8B6B,
  ),
  'EMP-1052': _m(
    'EMP-1052',
    const Bilingual('Ana Santos', 'آنا سانتوس'),
    const Bilingual('Ana', 'آنا'),
    0xFFA0716E,
  ),
  'EMP-1067': _m(
    'EMP-1067',
    const Bilingual('Fatima Zahra', 'فاطمة الزهراء'),
    const Bilingual('Fatima', 'فاطمة'),
    0xFF8A7A9E,
  ),
  'EMP-2011': _m(
    'EMP-2011',
    const Bilingual('Rosa Mendoza', 'روزا مندوزا'),
    const Bilingual('Rosa', 'روزا'),
    0xFF6F8B68,
  ),
  'EMP-2016': _m(
    'EMP-2016',
    const Bilingual('Leila Haddad', 'ليلى حداد'),
    const Bilingual('Leila', 'ليلى'),
    0xFF8E7B5B,
  ),
  'EMP-5003': _m(
    'EMP-5003',
    const Bilingual('Maricel Bautista', 'ماريسيل باوتيستا'),
    const Bilingual('Maricel', 'ماريسيل'),
    0xFF7B8A55,
  ),
};

double _round2(num v) => (v * 100).roundToDouble() / 100;

/// The prototype's `server/seed.js` for one returning customer, all placed
/// relative to [now] so the app always looks current. Shared by the sample
/// repositories of profile, support and updates.
class SampleAccountSeed {
  SampleAccountSeed(this.now) {
    _build();
  }

  final DateTime now;

  final bookings = <AccountBooking>[];
  final payments = <AccountPayment>[];

  /// The moments the seeded tickets and notifications hang off.
  late final DateTime b0End,
      b2CompletedAt,
      upConfirmedAt,
      upAssignedAt,
      upLumenAssignedAt;

  static const addresses = <SavedAddress>[
    SavedAddress(
      id: 'a_home',
      kind: 'home',
      propertyType: 'apartment',
      area: _pearl,
      zone: '66',
      street: '360',
      building: '12',
      buildingName: 'Porto Arabia, Tower 12',
      unit: '1504',
      isDefault: true,
    ),
    SavedAddress(
      id: 'a_office',
      kind: 'work',
      propertyType: 'office',
      area: _lusail,
      zone: '69',
      street: '301',
      building: '18',
      buildingName: 'Marina District, Tower 18',
      unit: '1802',
    ),
  ];

  static const _day = Duration(days: 1);
  static const _hour = Duration(hours: 1);
  int _receipt = 22140;

  late final DateTime _today = Fmt.qatarDay(now);

  /// `weekday(n)`: seeded jobs stay off Fridays.
  DateTime _weekday(int n) {
    final d = _today.add(Duration(days: n));
    if (d.weekday != DateTime.friday) return d;
    return d.add(Duration(days: n < 0 ? -1 : 1));
  }

  /// `at(day, minutes)`, in Qatar time.
  DateTime _at(DateTime day, int minutes) =>
      day.add(Duration(minutes: minutes - 180));

  /// `quote()`'s total.
  num _total({
    required String provider,
    required List<(String, int)> lines,
    required int cleaners,
    required bool supplies,
    required DateTime day,
    required int startMin,
    required bool noDiscount,
  }) {
    final rates = _rates[provider]!;
    final hours = lines.fold<int>(0, (a, l) => a + l.$2);
    final subtotal = _round2(
      lines.fold<num>(0, (a, l) => a + rates[l.$1]! * l.$2 * cleaners),
    );
    final suppliesAmt = supplies ? 10 * hours * cleaners : 0;
    if (noDiscount) return _round2(subtotal + suppliesAmt);
    // Sunday to Wednesday before 11:00, and a company's own offer: the
    // largest one applies.
    var discount = 0.0;
    final morning = const [
      DateTime.sunday,
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
    ].contains(day.weekday);
    if (morning && startMin < 11 * 60) discount = _round2(subtotal * .1);
    if (provider == 'lumen') {
      final base = lines
          .where((l) => l.$1 == 'deep')
          .fold<num>(0, (a, l) => a + rates[l.$1]! * l.$2 * cleaners);
      final own = _round2(base * .12);
      if (own > discount) discount = own;
    }
    return _round2(subtotal + suppliesAmt - discount);
  }

  ({DateTime start, DateTime end, DateTime created, DateTime? completedAt})
  _mk({
    required String id,
    required int ref,
    String provider = 'cleany',
    required List<(String, int)> lines,
    required DateTime day,
    required int startMin,
    required int cleaners,
    List<String> staff = const [],
    required String pay,
    required bool supplies,
    required String finalStatus,
    required Bilingual area,
    bool noDiscount = false,
    bool reviewed = false,
    DateTime? created,
  }) {
    final start = _at(day, startMin);
    final hours = lines.fold<int>(0, (a, l) => a + l.$2);
    final end = start.add(_hour * hours);
    final createdAt = created ?? start.subtract(_day * 4);
    final completedAt = finalStatus == 'completed'
        ? end.subtract(const Duration(minutes: 4))
        : null;
    final first = _services[lines.first.$1]!;
    bookings.add(
      AccountBooking(
        id: id,
        ref: 'CLN-$ref',
        providerId: provider,
        status: finalStatus,
        start: start,
        lines: [for (final l in lines) _services[l.$1]!.name],
        area: area,
        img: first.img,
        pos: first.pos,
        icon: first.icon,
        team: [for (final s in staff) _team[s]!],
        reviewed: reviewed,
      ),
    );
    final total = _total(
      provider: provider,
      lines: lines,
      cleaners: cleaners,
      supplies: supplies,
      day: day,
      startMin: startMin,
      noDiscount: noDiscount,
    );
    final prepaid = pay == 'online';
    final cancelled = finalStatus == 'cancelled';
    final collected = finalStatus == 'completed' && pay == 'cash';
    final hasReceipt = prepaid || collected;
    payments.add(
      AccountPayment(
        id: 'p_$id',
        bookingId: id,
        method: pay,
        amount: cancelled ? 0 : total,
        status: cancelled
            ? 'void'
            : prepaid
            ? 'paid'
            : collected
            ? 'collected'
            : 'due',
        createdAt: createdAt,
        paidAt: prepaid ? createdAt : null,
        collectedAt: collected ? completedAt : null,
        receiptNo: hasReceipt ? 'RC-${_receipt++}' : null,
      ),
    );
    return (
      start: start,
      end: end,
      created: createdAt,
      completedAt: completedAt,
    );
  }

  void _build() {
    _mk(
      id: 'b_seed5',
      ref: 40139,
      provider: 'lumen',
      lines: const [('regular', 3)],
      day: _weekday(-33),
      startMin: 9 * 60 + 30,
      cleaners: 1,
      staff: const ['EMP-2011'],
      pay: 'online',
      supplies: false,
      finalStatus: 'completed',
      area: _pearl,
      noDiscount: true,
      reviewed: true,
      created: _at(_weekday(-33), 9 * 60 + 30).subtract(_day * 3),
    );
    final b0 = _mk(
      id: 'b_seed0',
      ref: 40112,
      lines: const [('regular', 2)],
      day: _weekday(-41),
      startMin: 10 * 60,
      cleaners: 1,
      staff: const ['EMP-1031'],
      pay: 'cash',
      supplies: true,
      finalStatus: 'completed',
      area: _pearl,
      noDiscount: true,
      reviewed: true,
    );
    b0End = b0.end;
    _mk(
      id: 'b_seed1',
      ref: 40167,
      lines: const [('regular', 3)],
      day: _weekday(-23),
      startMin: 10 * 60,
      cleaners: 1,
      staff: const ['EMP-1024'],
      pay: 'cash',
      supplies: false,
      finalStatus: 'completed',
      area: _pearl,
      reviewed: true,
    );
    _mk(
      id: 'b_seed3',
      ref: 40188,
      lines: const [('office', 3)],
      day: _weekday(-16),
      startMin: 9 * 60,
      cleaners: 1,
      pay: 'cash',
      supplies: true,
      finalStatus: 'cancelled',
      area: _lusail,
    );
    final b2 = _mk(
      id: 'b_seed2',
      ref: 40204,
      lines: const [('deep', 4)],
      day: _weekday(-9),
      startMin: 13 * 60,
      cleaners: 2,
      staff: const ['EMP-1024', 'EMP-1067'],
      pay: 'online',
      supplies: true,
      finalStatus: 'completed',
      area: _pearl,
    );
    b2CompletedAt = b2.completedAt!;
    _mk(
      id: 'b_seed6',
      ref: 40215,
      lines: const [('deep', 3), ('office', 2)],
      day: _weekday(-12),
      startMin: 9 * 60,
      cleaners: 2,
      staff: const ['EMP-1031', 'EMP-1067'],
      pay: 'cash',
      supplies: true,
      finalStatus: 'completed',
      area: _lusail,
      noDiscount: true,
    );
    final upL = _mk(
      id: 'b_seed7',
      ref: 40229,
      provider: 'lumen',
      lines: const [('deep', 4)],
      day: _weekday(6),
      startMin: 10 * 60,
      cleaners: 2,
      staff: const ['EMP-2011', 'EMP-2016'],
      pay: 'online',
      supplies: true,
      finalStatus: 'assigned',
      area: _pearl,
      created: now.subtract(_day),
    );
    upLumenAssignedAt = upL.created.add(const Duration(minutes: 35));
    final up = _mk(
      id: 'b_seed4',
      ref: 40226,
      lines: const [('regular', 3)],
      day: _weekday(3),
      startMin: 15 * 60,
      cleaners: 1,
      staff: const ['EMP-1052'],
      pay: 'online',
      supplies: false,
      finalStatus: 'assigned',
      area: _pearl,
      created: now.subtract(_day * 2),
    );
    upConfirmedAt = up.created.add(const Duration(minutes: 12));
    upAssignedAt = up.created.add(const Duration(minutes: 35));
    // A request sent through the booking form, its quotation waiting.
    bookings.add(
      AccountBooking(
        id: 'b_seed8',
        ref: 'CLN-40230',
        providerId: 'cleany',
        status: 'quote_sent',
        start: _at(_weekday(2), 12 * 60),
        lines: const [
          Bilingual('AC not cooling / repair', 'المكيف لا يبرّد / إصلاح'),
        ],
        area: _pearl,
        img: 'mt-ac',
        pos: '50% 40%',
        icon: 'thermo',
        tint: 0xFF2F7480,
        family: 'maintenance',
        isQuote: true,
        window: const Bilingual('Afternoon', 'بعد الظهر'),
      ),
    );
    _mk(
      id: 'b_seed9',
      ref: 40176,
      provider: 'sidra',
      lines: const [('regular', 3)],
      day: _weekday(-19),
      startMin: 9 * 60,
      cleaners: 1,
      staff: const ['EMP-5003'],
      pay: 'cash',
      supplies: true,
      finalStatus: 'completed',
      area: _pearl,
      noDiscount: true,
    );
  }
}
