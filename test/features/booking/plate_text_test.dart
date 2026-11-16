import 'package:cleany/features/booking/presentation/widgets/visit_text.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The plate line: only the parts there are, no "Street" twice (QA r4/r5).
/// Without the isolate marks every part is wrapped in (QA B #16).
String _plain(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');

void main() {
  test('parts and street names', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(_plain(plateText(l, '', '360', '12')), 'Street 360 · Bldg 12');
    expect(
      _plain(plateText(l, '66', 'QA Kahraba Street', '')),
      'Zone 66 · QA Kahraba Street',
    );
    expect(_plain(plateText(l, '', '', '')), '');
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(_plain(plateText(ar, '', 'شارع الكهرباء', '')), 'شارع الكهرباء');
  });
}
