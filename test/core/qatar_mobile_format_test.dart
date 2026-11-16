import 'package:cleany/core/utils/qatar_phone.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA B #1: the booking form's mobile reads "5512 3456"; the digits are
/// what is sent.
void main() {
  TextEditingValue type(String text) => const QatarMobileFormatter()
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

  test('typed and prefilled numbers read 5512 3456', () {
    expect(type('55123456').text, '5512 3456');
    expect(type('5512').text, '5512');
    expect(type('55123').text, '5512 3');
    expect(type('٥٥١٢٣٤٥٦').text, '5512 3456');
    expect(type('551234567').text, '5512 3456');
    expect(localMobileText('+974 5512 3456'), '5512 3456');
    // Letters and signs never get in (final QA #2).
    expect(type('12345678.a-,').text, '1234 5678');
  });

  test('sent as before', () {
    expect(BK.phoneOk('5512 3456'), isTrue);
    expect(BK.fmtPhone('5512 3456'), '+974 5512 3456');
  });
}
