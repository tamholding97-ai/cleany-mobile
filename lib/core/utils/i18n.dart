import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../extensions/context_extensions.dart';

/// A catalogue field in both languages: the prototype's `{ en, ar }`.
class Bilingual {
  const Bilingual(this.en, this.ar);

  final String en;
  final String ar;
}

/// `lib/i18n.js`: all business time is Qatar time (UTC+3, no daylight
/// saving, whatever the phone's own zone), digits are 0–9 in both
/// languages, money is QAR. Build with `context.fmt`.
class Fmt {
  const Fmt(this.locale, {this.now});

  factory Fmt.of(BuildContext context) =>
      Fmt(Localizations.localeOf(context).languageCode);

  final String locale;

  /// The clock; tests pass a fixed one.
  final DateTime Function()? now;

  bool get isAr => locale == 'ar';

  DateTime get nowUtc => (now ?? DateTime.now)().toUtc();

  static const _qatar = Duration(hours: 3);

  /// The instant's wall clock in Doha, as a plain [DateTime] whose fields
  /// read in Qatar time. Only for formatting and day arithmetic.
  static DateTime qatar(DateTime t) => t.toUtc().add(_qatar);

  /// Qatar's calendar day of [t], as midnight UTC of that date, so two
  /// days compare and subtract simply.
  static DateTime qatarDay(DateTime t) {
    final q = qatar(t);
    return DateTime.utc(q.year, q.month, q.day);
  }

  DateFormat _f(String pattern, [String? locale]) =>
      DateFormat(pattern, locale ?? this.locale)..useNativeDigits = false;

  // ---- numbers & money ----
  static final _nf2 = NumberFormat('#,##0.00', 'en_US');
  static final _nf0 = NumberFormat('#,##0.##', 'en_US');

  static bool _isInt(num v) => v == v.roundToDouble();

  /// 1,250 or 1,250.50 (always Western digits).
  String num2(num v, {bool exact = false}) =>
      exact || !_isInt(v) ? _nf2.format(v) : _nf0.format(v);

  /// `QAR 1,250` / `1,250 ر.ق`.
  String money(num v, {bool exact = false}) {
    final n = num2(v, exact: exact);
    return isAr ? '$n ر.ق' : 'QAR $n';
  }

  String get currency => isAr ? 'ر.ق' : 'QAR';

  /// `L(o)`: the current language's side of a catalogue field.
  String l(Bilingual? o) => o == null ? '' : (isAr ? o.ar : o.en);

  // ---- plurals ----
  static const _hours = {
    'one': 'ساعة واحدة',
    'two': 'ساعتان',
    'few': '{n} ساعات',
    'many': '{n} ساعة',
    'other': '{n} ساعة',
  };
  static const _cleaners = {
    'one': 'عاملة واحدة',
    'two': 'عاملتان',
    'few': '{n} عاملات',
    'many': '{n} عاملة',
    'other': '{n} عاملة',
  };
  static const _technicians = {
    'one': 'فني واحد',
    'two': 'فنيان',
    'few': '{n} فنيين',
    'many': '{n} فنيًا',
    'other': '{n} فني',
  };

  /// Arabic plural category, as `Intl.PluralRules('ar')`.
  static String _arCat(int n) {
    if (n == 1) return 'one';
    if (n == 2) return 'two';
    final r = n % 100;
    if (r >= 3 && r <= 10) return 'few';
    if (r >= 11) return 'many';
    return 'other';
  }

  String _arForm(Map<String, String> f, int n) =>
      (f[_arCat(n)] ?? f['other']!).replaceAll('{n}', '$n');

  /// `countLabel`: 1 thing / N things, with the Arabic forms given.
  String countLabel(
    int n,
    String enOne,
    String enOther,
    Map<String, String> arForms,
  ) => isAr
      ? _arForm(arForms, n)
      : (n == 1 ? enOne : enOther).replaceAll('{n}', '$n');

  /// [genitive]: after a preposition such as "نحو" the Arabic dual is
  /// "ساعتين", not "ساعتان" (final QA #5).
  String hoursLabel(int n, {bool genitive = false}) => isAr
      ? (genitive && n == 2 ? 'ساعتين' : _arForm(_hours, n))
      : '$n ${n == 1 ? 'hour' : 'hours'}';

  String hoursShort(int n) => isAr ? '$n س' : '$n hr${n == 1 ? '' : 's'}';

  String cleanersLabel(int n) =>
      isAr ? _arForm(_cleaners, n) : '$n ${n == 1 ? 'cleaner' : 'cleaners'}';

  /// Maintenance, repairs and facility visits are done by technicians.
  String techLabel(int n) => isAr
      ? _arForm(_technicians, n)
      : '$n ${n == 1 ? 'technician' : 'technicians'}';

  // ---- dates (Qatar) ----
  String time(DateTime t) => _f('h:mm a').format(qatar(t));

  String timeRange(DateTime a, DateTime b) => '${time(a)} – ${time(b)}';

  /// `Tue 17 Nov, 3:30 PM`, with the Arabic comma in Arabic (final QA
  /// #5: "17 نوفمبر, 3:30 م").
  String dateTime(DateTime t) => '${date(t)}${isAr ? '، ' : ', '}${time(t)}';

  /// Thu 29 Oct · الخميس 29 أكتوبر.
  String date(DateTime t) => isAr
      ? _f('EEEE d MMMM').format(qatar(t))
      : _f('EEE d MMM').format(qatar(t));

  /// Thursday 29 October.
  String dateLong(DateTime t) =>
      isAr ? date(t) : _f('EEEE d MMMM').format(qatar(t));

  String dateYear(DateTime t) => _f('d MMM y').format(qatar(t));

  String dayMonth(DateTime t) => _f(isAr ? 'd MMMM' : 'd MMM').format(qatar(t));

  String monthYear(DateTime t) => _f('MMMM y').format(qatar(t));

  static const _arDays = [
    'الأحد',
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];
  static const _arTiny = [
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
  ];

  String weekdayTiny(DateTime t) =>
      isAr ? _arTiny[qatar(t).weekday % 7] : _f('EEE', 'en').format(qatar(t));

  String weekday(DateTime t) =>
      isAr ? _arDays[qatar(t).weekday % 7] : _f('EEEE', 'en').format(qatar(t));

  String dayNum(DateTime t) => '${qatar(t).day}';

  /// Whole days from today in Qatar: 0 today, 1 tomorrow.
  int daysFromToday(DateTime t) =>
      qatarDay(t).difference(qatarDay(nowUtc)).inDays;

  /// 7:05, for the status bar and running timers.
  String clock(DateTime t) {
    final q = qatar(t);
    final h = q.hour % 12 == 0 ? 12 : q.hour % 12;
    return '$h:${'${q.minute}'.padLeft(2, '0')}';
  }

  /// `h:mm` of a span.
  String duration(Duration d) {
    final m = d.isNegative ? 0 : d.inMinutes;
    return '${m ~/ 60}:${'${m % 60}'.padLeft(2, '0')}';
  }
}

/// `iso()`: text typed in either script, kept from reordering the sentence.
String iso(String s) =>
    s.isEmpty || (s.startsWith('\u2068') && s.endsWith('\u2069'))
    ? s
    : '\u2068$s\u2069';

/// 0–9 in place of Arabic-Indic digits typed by the member.
String latinDigits(String s) => s.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) {
  final c = m[0]!.codeUnitAt(0);
  return String.fromCharCode(0x30 + (c >= 0x6F0 ? c - 0x6F0 : c - 0x660));
});

/// `formatPhone`: +974 5512 3456.
String formatPhone(String p) {
  final d = latinDigits(p).replaceAll(RegExp(r'\D'), '');
  final local = d.startsWith('974') ? d.substring(3) : d;
  if (local.length != 8) return p;
  return '+974 ${local.substring(0, 4)} ${local.substring(4)}';
}

/// The prototype's `fmt.*` that need other strings (`relDay`, `when`,
/// `ago`) live here so [Fmt] needn't know `AppLocalizations`.
extension FmtContext on BuildContext {
  Fmt get fmt => Fmt.of(this);

  /// Today / Tomorrow / Thu 29 Oct.
  String relDay(DateTime t) {
    final f = fmt;
    return switch (f.daysFromToday(t)) {
      0 => l10n.today,
      1 => l10n.tomorrow,
      -1 => l10n.yesterday,
      _ => f.date(t),
    };
  }

  /// Today · 9:00 AM.
  String when(DateTime t) => '${relDay(t)} · ${fmt.time(t)}';

  /// A length of time in words: `2 h 15 min`, `3 h`, `40 min` (QA B #14:
  /// "17:35 of 3:00" read as clock times).
  String hoursMinutes(Duration d) {
    final m = d.isNegative ? 0 : d.inMinutes;
    final h = m ~/ 60, r = m % 60;
    if (h == 0) return l10n.durM(r);
    if (r == 0) return l10n.durH(h);
    return l10n.durHM(h, r);
  }

  /// Just now / 5 min ago / 2 h ago / Yesterday / 29 Oct.
  String ago(DateTime t) {
    final f = fmt;
    final diff = f.nowUtc.difference(t.toUtc());
    if (diff.inSeconds < 60) return l10n.justNow;
    if (diff.inMinutes < 60) return l10n.minAgo(diff.inMinutes);
    if (diff.inHours < 24 && f.daysFromToday(t) == 0) {
      return l10n.hAgo(diff.inHours);
    }
    if (f.daysFromToday(t) == -1) return l10n.yesterday;
    return f.dayMonth(t);
  }
}
