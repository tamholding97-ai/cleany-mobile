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
}
