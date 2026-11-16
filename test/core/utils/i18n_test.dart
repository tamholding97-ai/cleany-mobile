import 'package:cleany/core/utils/i18n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  const en = Fmt('en');
  const ar = Fmt('ar');

  test('money: QAR, grouped, 2 places only when needed', () {
    expect(en.money(1250), 'QAR 1,250');
    expect(en.money(1250.5), 'QAR 1,250.50');
    expect(en.money(1250, exact: true), 'QAR 1,250.00');
    expect(ar.money(1250), '1,250 ر.ق');
  });

  test('times are Qatar time, with Western digits in Arabic', () {
    final t = DateTime.utc(2026, 10, 29, 6, 5); // 09:05 in Doha.
    expect(en.time(t), '9:05 AM');
    expect(ar.time(t), contains('9:05'));
    expect(en.date(t), 'Thu 29 Oct');
    expect(ar.date(t), contains('29'));
    // 22:00 UTC is already the next day in Doha.
    expect(en.dayNum(DateTime.utc(2026, 10, 29, 22)), '30');
  });

  test('Arabic plurals', () {
    expect(ar.hoursLabel(1), 'ساعة واحدة');
    expect(ar.hoursLabel(2), 'ساعتان');
    expect(ar.hoursLabel(3), '3 ساعات');
    expect(ar.hoursLabel(11), '11 ساعة');
    expect(en.hoursLabel(1), '1 hour');
  });

  test('phones and digits', () {
    expect(formatPhone('55123456'), '+974 5512 3456');
    expect(latinDigits('٥٥١٢'), '5512');
    expect(iso('a'), '\u2068a\u2069');
  });

  test('final QA #5: the Arabic comma in date and time; "نحو ساعتين"', () {
    final t = DateTime.utc(2026, 11, 17, 12, 30);
    expect(ar.dateTime(t), contains('، '));
    expect(ar.dateTime(t), isNot(contains(', ')));
    expect(en.dateTime(t), '${en.date(t)}, ${en.time(t)}');
    expect(ar.hoursLabel(2), 'ساعتان');
    expect(ar.hoursLabel(2, genitive: true), 'ساعتين');
    expect(en.hoursLabel(2, genitive: true), '2 hours');
  });
}
