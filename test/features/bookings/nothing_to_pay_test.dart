import 'package:cleany/features/bookings/presentation/pages/booking_detail_page.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Final QA #4: CLN-40015 (unable) read "Cash after the visit · QAR 92"
/// and "Any payment is refunded in full" while payments are cash only.
void main() {
  test('unable or cancelled with nothing taken: nothing to pay', () {
    expect(nothingToPay('unable', 'void'), isTrue);
    expect(nothingToPay('unable', 'due'), isTrue);
    expect(nothingToPay('cancelled', 'due'), isTrue);
    expect(nothingToPay('cancelled', 'collected'), isFalse);
    expect(nothingToPay('completed', 'due'), isFalse);
  });

  for (final lang in ['en', 'ar']) {
    test('$lang: no refund wording, "nothing to pay"', () {
      final l = lookupAppLocalizations(Locale(lang));
      expect(l.stLongUnable, isNot(contains('refund')));
      expect(l.stLongUnable, isNot(contains('يُعاد')));
      expect(l.payNothing, isNotEmpty);
      expect(l.nBookingUnableB('Sidra', 'Tue'), isNot(contains('refund')));
    });
  }
}
