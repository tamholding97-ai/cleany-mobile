import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:cleany/core/utils/date_digits.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar'));

  test('Arabic dates and times keep 0–9 (the month and ص / م in Arabic)', () {
    final date = DateFormat(
      'd MMMM y',
      'ar',
    ).westernDigits.format(DateTime(2029, 10, 9));
    expect(date, '9 أكتوبر 2029');

    final time = DateFormat.jm('ar').westernDigits
        .format(DateTime(2000, 1, 1, 21));
    expect(time, contains('9:00'));
    expect(time, contains('م'));
    expect(time, isNot(contains('٩')));
  });
}
