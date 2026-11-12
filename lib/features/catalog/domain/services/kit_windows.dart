import '../entities/kit_entities.dart';

/// The booking form's dates and times of day (`bookingForm.js`), all in
/// Asia/Qatar. A day is `YYYY-MM-DD`.
class KitWindows {
  const KitWindows(this.windows, this.hours);

  final List<KitWindow> windows;
  final KitHours hours;

  static const _doha = Duration(hours: 3);
  static const _dows = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

  static String _pad(int n) => '$n'.padLeft(2, '0');

  static String today(DateTime now) {
    final d = now.toUtc().add(_doha);
    return '${d.year}-${_pad(d.month)}-${_pad(d.day)}';
  }

  static DateTime _utc(String day) => DateTime.parse('${day}T00:00:00Z');

  static String addDays(String day, int n) {
    final d = _utc(day).add(Duration(days: n));
    return '${d.year}-${_pad(d.month)}-${_pad(d.day)}';
  }

  /// `new Date(day).getUTCDay()`: 0 = Sunday.
  static int dowIndex(String day) => _utc(day).weekday % 7;

  static int mins(String hm) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hm);
    return m == null ? 0 : int.parse(m[1]!) * 60 + int.parse(m[2]!);
  }

  /// [day] at [minutes] after midnight, in Qatar.
  static DateTime dayTs(String day, [int minutes = 0]) =>
      _utc(day).subtract(_doha).add(Duration(minutes: minutes));

  /// Noon in Qatar, for `fmt.relDay`.
  static DateTime dayNoon(String day) =>
      DateTime.parse('${day}T12:00:00+03:00');

  KitWindow? _window(String k) {
    for (final w in windows) {
      if (w.k == k) return w;
    }
    return null;
  }

  /// `windowSpan`: the part of a window Cleany works that day, in minutes.
  (int, int)? span(String day, String w) {
    final win = _window(w);
    final hrs = hours.days[_dows[dowIndex(day)]];
    if (win == null || hrs == null) return null;
    final a = mins(win.from) > mins(hrs[0]) ? mins(win.from) : mins(hrs[0]);
    final b = mins(win.to) < mins(hrs[1]) ? mins(win.to) : mins(hrs[1]);
    return b > a ? (a, b) : null;
  }

  /// `windowOpen`: at least an hour must remain after the lead time.
  bool open(String day, String w, DateTime now) {
    final sp = span(day, w);
    if (sp == null) return false;
    final first = today(now);
    final last = addDays(first, hours.daysAhead);
    if (day.compareTo(first) < 0 || day.compareTo(last) > 0) return false;
    final earliest = now.toUtc().add(Duration(minutes: hours.leadMinutes));
    final slotStart = dayTs(day, sp.$1);
    final start = slotStart.isAfter(earliest) ? slotStart : earliest;
    return dayTs(day, sp.$2).difference(start) >= const Duration(hours: 1);
  }

  /// `fmtTime` in its compact form: "8 AM", "2:30 PM".
  static String _fmtTime(int m, bool ar) {
    var h = m ~/ 60;
    final mm = m % 60;
    final pm = h >= 12;
    h = h % 12 == 0 ? 12 : h % 12;
    final t = mm == 0 ? '$h' : '$h:${_pad(mm)}';
    return ar ? '$t ${pm ? 'م' : 'ص'}' : '$t ${pm ? 'PM' : 'AM'}';
  }

  /// `windowText`: "Morning, 8 AM–12 PM".
  String text(String day, String w, bool ar) {
    final win = _window(w);
    if (win == null) return '';
    final sp = span(day, w);
    final a = sp?.$1 ?? mins(win.from);
    final b = sp?.$2 ?? mins(win.to);
    final name = ar ? win.name.ar : win.name.en;
    return '$name${ar ? '، ' : ', '}${_fmtTime(a, ar)}–${_fmtTime(b, ar)}';
  }
}
