import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/profile/data/sample/sample_account_seed.dart';
import 'package:cleany/features/support/data/repositories/sample_support_repository.dart';
import 'package:cleany/features/support/data/support_catalog.dart';
import 'package:cleany/features/support/domain/entities/support_entities.dart';
import 'package:cleany/features/support/presentation/pages/new_ticket_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 11, 9, 9);

  SampleSupportRepository make({Duration? review}) => SampleSupportRepository(
    SampleAccountSeed(now),
    ownsBooking: (id) async => id == 'b_seed0',
    clock: () => now,
    delay: () async {},
    reviewAfter: review ?? const Duration(hours: 1),
  );

  test('the seed has one resolved request, with its note', () async {
    final list = (await make().page()).dataOrNull!.items;
    expect(list.single.ref, 'SR-1036');
    expect(list.single.isOpen, isFalse);
    expect(list.single.resolution?.note, 'resolved_reclean');
  });

  group('sending a request', () {
    test('needs a type, 10 characters and a Qatar mobile', () async {
      final repo = make();
      Future<Iterable<String>> fields({
        String? type = 'late',
        String description = 'A long enough description',
        String? phone = '5512 3456',
      }) async {
        final r = await repo.create(
          type: type,
          description: description,
          contactPhone: phone,
        );
        return r.when(
          success: (_) => const <String>[],
          error: (e) => (e as ValidationException).fieldErrors.keys,
        );
      }

      expect(await fields(type: null), ['type']);
      expect(await fields(description: 'short'), ['description']);
      expect(await fields(phone: '1234'), ['contactPhone']);
    });

    test('rejects a booking that is not the member\'s', () async {
      final r = await make().create(
        bookingId: 'b_other',
        type: 'late',
        description: 'A long enough description',
        contactPhone: '5512 3456',
      );
      expect(
        r.when(success: (_) => null, error: (e) => e.errorCode),
        'not_found',
      );
    });

    test('numbers from SR-1041 and normalises the phone', () async {
      final t = (await make().create(
        bookingId: 'b_seed0',
        type: 'late',
        description: '  A long enough description  ',
        contactPhone: '55123456',
      )).dataOrNull!;
      expect(t.ref, 'SR-1041');
      expect(t.description, 'A long enough description');
      expect(t.contactPhone, '+974 5512 3456');
      expect(t.status, 'open');
    });

    test('customer care picks it up after the wait', () async {
      final repo = make(review: const Duration(milliseconds: 5));
      final next = repo.reviewed.first;
      await repo.create(
        type: 'late',
        description: 'A long enough description',
        contactPhone: '55123456',
      );
      final Ticket t = await next;
      expect(t.status, 'in_review');
      expect(t.history.last.status, 'in_review');
    });
  });

  test('isQatarMobile takes 8 digits starting 3, 5, 6 or 7', () {
    expect(isQatarMobile('5512 3456'), isTrue);
    expect(isQatarMobile('٥٥١٢٣٤٥٦'), isTrue);
    expect(isQatarMobile('4512 3456'), isFalse);
    expect(isQatarMobile('5512'), isFalse);
  });

  test('tel links keep only the digits and the plus', () {
    expect(SupportConfig.telHref(SupportConfig.phone), 'tel:+97431333973');
  });
}
