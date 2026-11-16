import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/catalog/presentation/pages/company_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// QA B #18: the server's hours text in 12-hour times.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  test('English and Arabic', () {
    const en = Fmt('en'), ar = Fmt('ar');
    final e = twelveHourText(en, 'Every day 08:00–20:00');
    expect(e, isNot(contains('20:00')));
    expect(e, contains(en.time(DateTime.utc(2026, 1, 1, 17))));
    expect(e, startsWith('Every day '));
    final a = twelveHourText(ar, 'يوميًا 08:00–20:00');
    expect(a, isNot(contains('20:00')));
  });
}
