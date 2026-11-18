import 'dart:convert';
import 'dart:io';

import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// A-11: texts shown with the API carry no business number of their own
/// (the Shop's order cut-off, the reschedule limit when the policy has
/// none); in English and Arabic.
void main() {
  for (final lang in ['en', 'ar']) {
    test('$lang: no fixed hours in the Shop and pay-later texts', () {
      final l = lookupAppLocalizations(Locale(lang));
      for (final text in [l.spWinClosed, l.plHow3Any]) {
        expect(text, isNot(matches(RegExp(r'[0-9٠-٩]'))), reason: text);
        expect(text, isNot(contains('two hours')));
        expect(text, isNot(contains('ساعتين')));
      }
      // The policy's hours, when sent, go in as given.
      expect(l.plHow3(12), contains('12'));
    });
  }

  test('no "free inspection" claim except the texts siteVisitFee: 0 shows '
      '(QA B #19, C160)', () {
    for (final f in ['lib/l10n/app_en.arb', 'lib/l10n/app_ar.arb']) {
      final arb = jsonDecode(File(f).readAsStringSync()) as Map;
      for (final e in arb.entries) {
        if (e.value is! String) continue;
        // Shown only when the API says the inspection is free
        // (`siteVisitFee: 0`, C160).
        if (const {'inspectionFree', 'quoteAfterFreeInspection'}
            .contains(e.key)) {
          continue;
        }
        final v = (e.value as String).toLowerCase();
        expect(
          RegExp(r'free (inspection|site visit)|معاينة مجانية').hasMatch(v),
          isFalse,
          reason: '$f ${e.key}: ${e.value}',
        );
      }
    }
  });
}
