import 'package:cleany/features/booking/domain/kit/booking_areas.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/widgets/visit_text.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA B #16: in Arabic, English typed text (street names, findings,
/// reviews) is one isolated run, so it neither splits the line nor moves
/// its full stop.
void main() {
  const fsi = '\u2068', pdi = '\u2069';

  test('the plate: each part, and each typed value, one run', () {
    final l = lookupAppLocalizations(const Locale('ar'));
    final plate = plateText(l, '66', 'Porto Arabia Drive', '12');
    expect(plate, contains('${fsi}Porto Arabia Drive$pdi'));
    for (final part in plate.split(' · ')) {
      expect(part.startsWith(fsi) && part.endsWith(pdi), isTrue, reason: part);
    }
  });

  test('the form\'s address line: each part one run', () {
    final p = BK.blank()
      ..['location'] = {
        'area': 'the_pearl',
        'street': 'QA B Street',
        'zone': '66',
        'building_number': '12',
      };
    final text = BK.addressText(p, 'ar');
    expect(text, contains('${fsi}QA B Street$pdi'));
    for (final part in text.split('، ')) {
      expect(part.startsWith(fsi), isTrue, reason: part);
    }
  });

  test('a label that is only a kind\'s name is translated (QA B #17)', () {
    expect(kindOfLabel('Office'), 'office');
    expect(kindOfLabel('Home'), 'home');
    expect(kindOfLabel('المكتب'), 'office');
    expect(kindOfLabel('Mum\'s flat'), isNull);
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(ar.addrOffice, 'المكتب');
  });
}
