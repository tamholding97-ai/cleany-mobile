import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Live check 24 Nov: the live map read "يصل خلال 5 دقيقة"; 3–10 take
/// the plural.
void main() {
  test('Arabic: arrives in N minutes, with the right plural', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(ar.trkArrivesIn(1), 'يصل خلال دقيقة');
    expect(ar.trkArrivesIn(2), 'يصل خلال دقيقتين');
    expect(ar.trkArrivesIn(5), 'يصل خلال 5 دقائق');
    expect(ar.trkArrivesIn(15), 'يصل خلال 15 دقيقة');
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.trkArrivesIn(5), 'Arrives in 5 min');
  });
}
