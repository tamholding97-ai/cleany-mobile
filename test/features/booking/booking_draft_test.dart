import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:flutter_test/flutter_test.dart';

/// Booking again: a new form starts clean (answers, photos, address,
/// schedule), with a new idempotency key so the server makes a new
/// booking.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a second booking starts with nothing left from the first', () async {
    final d = BookingDraft();
    addTearDown(d.dispose);
    d.start(
      payload: BK.blank()
        ..['service'] = {
          'category': 'residential_cleaning',
          'types': ['res_regular', 'res_deep'],
        },
      provider: 'cleany',
      addressId: 'a1',
    );
    final firstKey = d.idem;
    d
      ..setP('date', '2026-11-16')
      ..setP('window', 'morning')
      ..setP('instructions', 'Ring twice')
      ..update(
        (x) => x.attachments = const [
          BookingAttachment(kind: 'image', name: 'a.jpg', path: '/tmp/a.jpg'),
        ],
      );
    expect(BK.typesIn(d.p), hasLength(2));

    await Future<void>.delayed(const Duration(microseconds: 5));
    d.start(payload: BK.blank(), provider: 'p2');
    expect(d.attachments, isEmpty);
    expect(d.addressId, isNull);
    expect(d.addrMode, isNull);
    expect(BK.get(d.p, 'date'), isNull);
    expect(BK.get(d.p, 'window'), isNull);
    expect(BK.get(d.p, 'instructions'), isNull);
    expect(BK.typesIn(d.p), isEmpty);
    expect(d.providerId, 'p2');
    expect(d.idem, isNot(firstKey));
  });
}
