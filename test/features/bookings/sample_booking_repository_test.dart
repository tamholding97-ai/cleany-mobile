import 'package:cleany/features/booking/data/repositories/sample_address_repository.dart';
import 'package:cleany/features/booking/data/repositories/sample_booking_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/domain/services/booking_engine.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// A Monday morning in Doha, so morning windows and offers apply.
final t0 = DateTime.utc(2026, 11, 9, 6).millisecondsSinceEpoch;

class Rig {
  Rig({this._customer = noorCustomerId}) {
    addresses = SampleAddressRepository(
      customerId: () => _customer,
      delay: () async {},
    );
    repo = SampleBookingRepository(
      catalog: buildSampleCatalog(),
      addresses: addresses,
      customerId: () => _customer,
      now: () => now,
      delay: (_, _) async {},
      simulate: false,
    );
  }

  final String? _customer;
  int now = t0;
  late final SampleAddressRepository addresses;
  late final SampleBookingRepository repo;

  void advance(Duration d) {
    now += d.inMilliseconds;
    repo.tick();
  }

  Booking byRef(String ref) => repo.list().firstWhere((b) => b.ref == ref);
}

BookingPayload form({
  String category = 'residential_cleaning',
  List<String> types = const ['res_regular'],
  String date = '2026-11-11',
  String window = 'morning',
  String payment = 'cash',
  String pricing = 'estimate',
}) {
  final p = BK.blank();
  p['customer'] = <String, dynamic>{
    'name': 'Noor',
    'mobile': '55123456',
    'email': 'noor@example.com',
    'type': 'individual',
  };
  (p['service'] as Map)
    ..['category'] = category
    ..['types'] = <dynamic>[...types];
  p['property'] = <String, dynamic>{
    'property_type': 'apartment',
    'rooms': 2,
    'bathrooms': 2,
    'size': '100',
    'units': 1,
    'frequency': 'once',
  };
  p['location'] = <String, dynamic>{
    'area': 'the_pearl',
    'street': '360',
    'zone': '66',
    'building_number': '12',
    'unit': '1504',
  };
  (p['schedule'] as Map)
    ..['date'] = date
    ..['window'] = window;
  (p['review'] as Map)
    ..['pricing'] = pricing
    ..['payment'] = payment
    ..['consent'] = true;
  if (category == 'ac_maintenance') {
    (p['service'] as Map)
      ..['description'] = 'The bedroom AC blows warm air all day.'
      ..['started'] = 'days'
      ..['urgency'] = 'soon';
  }
  return p;
}

const _ok = SubmitOptions(addressId: 'a_home', idem: 'k1');

void main() {
  group('seed', () {
    test("Noor's demo bookings are there", () {
      final r = Rig();
      expect(r.byRef('CLN-40226').status, 'assigned');
      expect(r.byRef('CLN-40229').providerId, 'lumen');
      final ac = r.byRef('CLN-40230');
      expect(ac.status, 'quote_sent');
      expect(ac.quote!.amount, 180);
      expect(ac.tentative, isTrue);
    });

    test('a guest and a new customer see none', () {
      expect(Rig(customer: null).repo.list(), isEmpty);
      expect(Rig(customer: 'u_99').repo.list(), isEmpty);
    });

    test('completed visits have a receipt', () {
      final r = Rig();
      final paid = r.byRef('CLN-40204');
      expect(r.repo.payment(paid)!.receiptNo, startsWith('RC-'));
      expect(r.repo.tabOf(paid), 'past');
    });
  });

  group('availability', () {
    test('a Friday has no morning', () {
      final r = Rig();
      final wins = r.repo.windows(form(), '2026-11-13', 'cleany');
      expect(wins.firstWhere((w) => w.k == 'morning').ok, isFalse);
      expect(wins.firstWhere((w) => w.k == 'morning').reason, 'closed');
    });

    test('today runs out as the day goes', () {
      final r = Rig();
      r.now = DateTime.utc(2026, 11, 9, 15).millisecondsSinceEpoch;
      final wins = r.repo.windows(form(), '2026-11-09', 'cleany');
      expect(wins.firstWhere((w) => w.k == 'afternoon').reason, 'past');
    });

    test('a morning offer beats no offer, but only the largest applies', () {
      final r = Rig();
      final morning = r.repo.price(
        form(),
        'cleany',
        day: '2026-11-11',
        window: 'morning',
      );
      final evening = r.repo.price(
        form(),
        'cleany',
        day: '2026-11-11',
        window: 'evening',
      );
      expect(morning.price!.discount?.kind, 'morning');
      expect(evening.price!.discount, isNull);
      expect(morning.price!.total, lessThan(evening.price!.total));
    });

    test("a new customer's first booking gets 15%", () {
      final r = Rig(customer: 'u_99');
      final p = r.repo.price(
        form(),
        'cleany',
        day: '2026-11-11',
        window: 'evening',
      );
      expect(p.price!.discount?.kind, 'first');
      expect(p.price!.discount?.pct, 15);
    });
  });

  group('submit', () {
    test('estimate: confirmed with a time, then a team', () async {
      final r = Rig();
      final res = await r.repo.submit(form(), _ok);
      final b = r.repo.get(res.dataOrNull!)!;
      expect(b.status, 'received');
      expect(b.tentative, isTrue);
      r.advance(const Duration(seconds: 6));
      expect(b.status, 'confirmed');
      expect(b.timeSet, isTrue);
      expect(b.confirmedWhen!.window, 'morning');
      r.advance(const Duration(seconds: 7));
      expect(b.status, 'assigned');
      expect(b.staff, isNotEmpty);
      expect(r.repo.tabOf(b), 'upcoming');
    });

    test(
      'a visit starts and finishes by itself and cash is collected',
      () async {
        final r = Rig();
        final b = r.repo.get((await r.repo.submit(form(), _ok)).dataOrNull!)!;
        r.advance(const Duration(seconds: 6));
        r.advance(const Duration(seconds: 7));
        r.now = b.start + 3 * kMin;
        r.repo.tick();
        expect(b.status, 'in_progress');
        expect(r.repo.tabOf(b), 'active');
        r.now = b.end + kMin;
        r.repo.tick();
        expect(b.status, 'completed');
        final p = r.repo.payment(b)!;
        expect(p.status, 'collected');
        expect(p.receiptNo, isNotNull);
      },
    );

    test('the same key never makes a second booking', () async {
      final r = Rig();
      final a = await r.repo.submit(form(), _ok);
      final b = await r.repo.submit(form(), _ok);
      expect(a.dataOrNull, b.dataOrNull);
    });

    test('bad answers fail with field errors', () async {
      final r = Rig();
      final p = form();
      (p['review'] as Map)['consent'] = false;
      final res = await r.repo.submit(p, _ok);
      expect(res.isError, isTrue);
    });

    test('a closed window is slot_taken', () async {
      final r = Rig();
      final res = await r.repo.submit(form(date: '2026-11-13'), _ok);
      res.when(
        success: (_) => fail('should not book'),
        error: (e) => expect(e.errorCode, anyOf('slot_taken', 'validation')),
      );
    });

    test('online needs a verified card; 0002 is declined', () async {
      final r = Rig();
      final p = form(payment: 'online');
      final missing = await r.repo.submit(
        p,
        const SubmitOptions(addressId: 'a_home'),
      );
      expect((missing as dynamic).errorCode, 'payment_required');
      final co = (await r.repo.checkout(p, 'cleany')).dataOrNull!;
      final bad = await r.repo.payOnline(
        co.id,
        const CardDetails(number: '4000000000000002'),
      );
      expect((bad as dynamic).errorCode, 'card_declined');
      await r.repo.payOnline(
        co.id,
        const CardDetails(number: '4242424242424242'),
      );
      await r.repo.verifyPayment(co.id);
      final done = await r.repo.submit(
        p,
        SubmitOptions(addressId: 'a_home', checkoutId: co.id),
      );
      final b = r.repo.get(done.dataOrNull!)!;
      expect(r.repo.payment(b)!.status, 'paid');
      expect(r.repo.payment(b)!.card!.last4, '4242');
    });
  });

  group('quotations', () {
    Future<(Rig, Booking)> requested() async {
      final r = Rig();
      final res = await r.repo.submit(
        form(
          category: 'ac_maintenance',
          types: const ['ac_repair'],
          pricing: 'quote',
        ),
        _ok,
      );
      return (r, r.repo.get(res.dataOrNull!)!);
    }

    test('reviewed, then quoted', () async {
      final (r, b) = await requested();
      expect(b.pricing, 'quote');
      expect(b.status, 'received');
      r.advance(const Duration(seconds: 4));
      expect(b.status, 'reviewing');
      r.advance(const Duration(seconds: 5));
      expect(b.status, 'quote_sent');
      expect(b.quote!.note, 'inspection');
      expect(b.quote!.validUntil - b.quote!.sentAt, 3 * kDay);
    });

    test('accepting fixes the price and books a time', () async {
      final (r, b) = await requested();
      r.advance(const Duration(seconds: 4));
      r.advance(const Duration(seconds: 5));
      await r.repo.acceptQuote(b.id);
      expect(b.status, 'quote_accepted');
      expect(b.price!.total, b.quote!.amount);
      expect(r.repo.payment(b)!.status, 'due');
      r.advance(const Duration(seconds: 6));
      expect(b.status, 'confirmed');
    });

    test('declining closes it', () async {
      final (r, b) = await requested();
      r.advance(const Duration(seconds: 4));
      r.advance(const Duration(seconds: 5));
      await r.repo.declineQuote(b.id, 'Too much');
      expect(b.status, 'quote_declined');
      expect(b.quote!.reason, 'Too much');
      expect(r.repo.tabOf(b), 'past');
    });

    test('an expired quotation cannot be accepted', () async {
      final r = Rig();
      final b = r.byRef('CLN-40230');
      r.now = b.quote!.validUntil + 1;
      final res = await r.repo.acceptQuote(b.id);
      expect((res as dynamic).errorCode, 'quote_expired');
    });
  });

  group('reschedule and cancellation', () {
    test('Cleany: reschedule only, until 24 h before', () {
      final r = Rig();
      final b = r.byRef('CLN-40226');
      expect(r.repo.cancelQuote(b).reason, 'cleany');
      expect(r.repo.rescheduleRule(b).allowed, isTrue);
      r.now = b.start - 23 * kHour;
      final rule = r.repo.rescheduleRule(b);
      expect(rule.allowed, isFalse);
      expect(rule.reason, 'late');
    });

    test('a request before the time is confirmed can move freely', () {
      final r = Rig();
      final rule = r.repo.rescheduleRule(r.byRef('CLN-40230'));
      expect(rule.allowed, isTrue);
      expect(rule.tentative, isTrue);
    });

    test('moving it asks for the time again and keeps the price', () async {
      final r = Rig();
      final b = r.byRef('CLN-40226');
      final price = b.price!.total;
      final res = await r.repo.rescheduleWindow(
        b.id,
        date: '2026-11-18',
        window: 'afternoon',
      );
      expect(res.isSuccess, isTrue);
      expect(b.timeSet, isFalse);
      expect(b.status, 'received');
      expect(b.staff, isEmpty);
      expect(b.price!.total, price);
      expect(b.rescheduled, 1);
      r.advance(const Duration(seconds: 6));
      expect(b.status, 'confirmed');
    });

    test('free over 24 h; the company accepts and it is refunded', () async {
      final r = Rig();
      final b = r.byRef('CLN-40229');
      final q = r.repo.cancelQuote(b);
      expect(q.allowed, isTrue);
      expect(q.free, isTrue);
      expect(q.refund, b.price!.total);
      await r.repo.requestCancel(b.id, 'plans', '');
      expect(r.repo.cancelQuote(b).reason, 'requested');
      expect(r.repo.rescheduleRule(b).reason, 'cancel_pending');
      r.advance(const Duration(seconds: 11));
      expect(b.status, 'cancelled');
      final p = r.repo.payment(b)!;
      expect(p.status, 'refund_pending');
      r.advance(const Duration(seconds: 8));
      expect(p.status, 'refunded');
    });

    test('under 24 h a request is charged half, fixed when sent', () async {
      final r = Rig();
      final b = r.byRef('CLN-40229');
      r.now = b.start - 10 * kHour;
      final q = r.repo.cancelQuote(b);
      expect(q.free, isFalse);
      expect(q.fee, closeTo(b.price!.total / 2, 0.01));
      await r.repo.requestCancel(b.id, 'time', 'sorry');
      expect(b.cancelRequest!.fee, q.fee);
      r.advance(const Duration(seconds: 11));
      expect(b.status, 'cancelled');
      expect(r.repo.payment(b)!.refunds.first.amount, closeTo(q.refund, 0.01));
    });

    test('a reason must be one of the list', () async {
      final r = Rig();
      final res = await r.repo.requestCancel(
        r.byRef('CLN-40229').id,
        'whim',
        '',
      );
      expect(res.isError, isTrue);
    });

    test('a pay-after booking owes its late fee in the app', () async {
      final r = Rig();
      // The first time of day Lumen's team is free.
      final day = r.repo
          .days(form(), 'lumen')
          .firstWhere((d) => d.any && d.day != '2026-11-09')
          .day;
      final open = r.repo.windows(form(), day, 'lumen').firstWhere((w) => w.ok);
      final res = await r.repo.submit(
        form(date: day, window: open.k),
        const SubmitOptions(
          providerId: 'lumen',
          addressId: 'a_home',
          idem: 'z',
        ),
      );
      res.when(success: (_) {}, error: (e) => fail('${e.errorCode}'));
      final b = r.repo.get(res.dataOrNull!)!;
      r.advance(const Duration(seconds: 6));
      r.advance(const Duration(seconds: 7));
      expect(b.status, 'assigned');
      r.now = b.start - 10 * kHour;
      final q = r.repo.cancelQuote(b);
      expect(q.fee, closeTo(b.price!.total / 2, 0.01));
      await r.repo.requestCancel(b.id, 'plans', '');
      r.advance(const Duration(seconds: 11));
      expect(b.status, 'cancelled');
      final due = r.repo.dueFor(b)!;
      expect(due.amount, q.fee);
      await r.repo.payDue(b.id, const CardDetails(number: '4242424242424242'));
      expect(r.repo.payment(b)!.status, 'paid');
      expect(r.repo.dueFor(b), isNull);
    });
  });

  group('addresses', () {
    test('default first; rules from the prototype', () async {
      final r = Rig();
      expect(r.addresses.list().first.id, 'a_home');
      r.addresses.setDefault('a_office');
      expect(r.addresses.list().first.id, 'a_office');
      final bad = await r.addresses.save(const SavedAddress(area: 'other'));
      expect(bad.isError, isTrue);
      final ok = await r.addresses.save(
        const SavedAddress(
          kind: 'other',
          label: 'Mum',
          propertyType: 'villa',
          area: 'waab',
          zone: '55',
          street: '12',
          building: '7',
        ),
      );
      expect(ok.dataOrNull, isNotNull);
      await r.addresses.remove('a_office');
      expect(r.addresses.list().first.isDefault, isTrue);
    });
  });
}
