import 'package:cleany/core/utils/i18n.dart';
import 'package:flutter_test/flutter_test.dart';

/// Last check: in Arabic an English note ("Cancelled as asked.") showed
/// its period on the wrong side. The member's own words go in a
/// direction isolate (FSI … PDI).
void main() {
  test('free text is isolated; empty stays empty', () {
    expect(iso('Cancelled as asked.'), '\u2068Cancelled as asked.\u2069');
    expect(iso(''), '');
    expect(iso(iso('x')), iso('x'));
  });
}
