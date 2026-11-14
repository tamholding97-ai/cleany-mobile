import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/domain/services/booking_engine.dart';
import 'package:flutter_test/flutter_test.dart';

BookingPayload cleaning({
  List<String> types = const ['res_regular'],
  String category = 'residential_cleaning',
  Object? rooms = 2,
  Object? baths = 2,
  String materials = 'cleany',
  String workers = 'auto',
}) {
  final p = BK.blank();
  (p['service'] as Map)
    ..['category'] = category
    ..['types'] = <dynamic>[...types];
  p['property'] = <String, dynamic>{
    'property_type': 'apartment',
    'rooms': rooms,
    'bathrooms': baths,
    'size': '',
    'frequency': 'once',
  };
  (p['extras'] as Map)
    ..['materials'] = materials
    ..['workers'] = workers;
  return p;
}

// Mon 9 Nov 2026, 09:00 in Doha.
final monMorning = DateTime.utc(2026, 11, 9, 6).millisecondsSinceEpoch;

void main() {
  group('the server\'s rules (API mode)', () {
    tearDown(BK.useSampleRules);

    void useServer({int? maxTypes = 2, num? vat = 5}) => BK.useServerRules(
      days: const {
        'sat': ['08:00', '20:00'],
        'sun': ['08:00', '20:00'],
        'fri': ['14:00', '20:00'],
      },
      leadMinutes: 60,
      daysAhead: 10,
      closedDays: const ['2026-11-15'],
      windows: const [
        (k: 'morning', from: '09:00', to: '12:00'),
        (k: 'late', from: '18:00', to: '20:00'),
      ],
      maxTypes: maxTypes,
      maxTypeHours: 6,
      maxVisitHours: 9,
      vatPct: vat,
    );

    test('limits, hours and windows replace the kit\'s', () {
      useServer();
      expect(BK.serverRules, isTrue);
      expect(BK.maxTypes, 2);
      expect(BK.maxTypeHours, 6);
      expect(BK.vatPct, 5);
      expect(BK.materialsRate, isNull);
      // The App API's documented upload and text limits (guide §4.3);
      // nothing of the sample's own (the shortest description).
      expect(BK.limit('files'), 6);
      expect(BK.limit('image_mb'), 10);
      expect(BK.limit('video_mb'), 40);
      expect(BK.limit('total_mb'), 100);
      expect(BK.limit('description_min'), isNull);
      expect(BK.hours['days_ahead'], 10);
      expect(BK.opts('window').map((w) => w['k']), ['morning', 'late']);
      // A known window keeps its name; a new one shows its key.
      expect(BK.optLabel('window', 'morning', 'en'), 'Morning');
      expect(BK.optLabel('window', 'late', 'en'), 'late');
      // A closed day (Sunday 15 Nov) has no window.
      expect(BK.windowSpan('2026-11-15', 'morning'), isNull);
      expect(BK.windowSpan('2026-11-14', 'morning'), [540, 720]);
      expect(BK.lateStart('2026-11-20', 'en'), '2 PM');
      expect(BK.lateStart('2026-11-14', 'en'), isNull);

      BK.useSampleRules();
      expect(BK.serverRules, isFalse);
      expect(BK.maxTypes, 4);
      expect(BK.limit('files'), 6);
    });

    test('no max from the server: no limit of the app\'s own', () {
      useServer(maxTypes: null);
      final p = cleaning(
        types: const ['res_regular', 'res_move', 'res_postfinish'],
      );
      expect(BK.validateStep('service', p, 0)['types'], isNull);
      useServer(maxTypes: 2);
      expect(BK.validateStep('service', p, 0)['types'], 'too_many');
    });
  });

  group('estimate', () {
    test('matches the kit: hours, team, materials, total', () {
      final e = BK.estimate(cleaning());
      final rules = BK.typeOf('res_regular')!.type['est'] as Map;
      final ch =
          (rules['base'] as num) +
          (rules['room'] as num) * 2 +
          (rules['bath'] as num) * 2;
      expect(e.quote, isNull);
      expect(e.lines, hasLength(1));
      expect(e.workers, greaterThan(0));
      // Rounded up to half hours per worker.
      expect((e.hours * 2) % 1, 0);
      expect(e.hours * e.workers, greaterThanOrEqualTo(ch - 1e-9));
      final materials =
          (BK.estimateRules['materials_per_hour'] as num) * e.hours * e.workers;
      expect(e.materials, closeTo(materials, 0.001));
      expect(
        e.total,
        closeTo(e.hours * e.workers * (rules['rate'] as num) + materials, 0.01),
      );
    });

    test('bringing your own materials costs nothing extra', () {
      expect(BK.estimate(cleaning(materials: 'customer')).materials, 0);
    });

    test('a chosen team size splits the same work', () {
      final two = BK.estimate(cleaning(workers: '2'));
      expect(two.workers, 2);
      expect(
        two.hours,
        lessThanOrEqualTo(BK.estimate(cleaning(workers: '1')).hours),
      );
    });

    test('other families and quoted types are by quotation', () {
      final p = BK.blank();
      (p['service'] as Map)
        ..['category'] = 'ac_maintenance'
        ..['types'] = <dynamic>['ac_repair'];
      expect(BK.estimate(p).quote, 'family');
      expect(BK.pricing(p), 'quote');
      expect(BK.estimate(cleaning(types: const [])).quote, 'empty');
    });

    test('a quoted type next to an estimated one makes it mixed', () {
      final p = cleaning(
        category: 'commercial_cleaning',
        types: const ['com_shop', 'com_facade'],
      );
      expect(BK.estimate(p).quote, anyOf('mixed', 'type'));
    });

    test('over the most hours in a visit goes to a quotation', () {
      final p = cleaning(rooms: 20, baths: 20, workers: '1');
      expect(BK.estimate(p).quote, 'big');
    });
  });

  group('validation', () {
    test('customer step: required, phone and email', () {
      final p = cleaning();
      expect(
        BK.validateStep('customer', p, monMorning),
        allOf(
          containsPair('name', 'required'),
          containsPair('mobile', 'required'),
        ),
      );
      (p['customer'] as Map)
        ..['name'] = 'Noor'
        ..['mobile'] = '1234'
        ..['email'] = 'nope';
      final e = BK.validateStep('customer', p, monMorning);
      expect(e['mobile'], 'phone');
      expect(e['email'], 'email');
      (p['customer'] as Map)
        ..['mobile'] = '5512 3456'
        ..['email'] = 'noor@example.com';
      expect(BK.validateStep('customer', p, monMorning), isEmpty);
    });

    test('a business needs its company name', () {
      final p = cleaning();
      (p['customer'] as Map)
        ..['name'] = 'Noor'
        ..['mobile'] = '55123456'
        ..['email'] = 'a@b.co'
        ..['type'] = 'business';
      expect(BK.validateStep('customer', p, monMorning)['company'], 'required');
    });

    test('Maps links are exact hosts only', () {
      expect(BK.mapOk('25.37,51.53'.replaceFirst('25.37', '25.37000')), isTrue);
      expect(BK.mapOk('https://maps.app.goo.gl/abc'), isTrue);
      expect(BK.mapOk('https://www.google.com/maps/place/x'), isTrue);
      expect(BK.mapOk('https://maps.google.evil.example/x'), isFalse);
      expect(BK.mapOk('https://user@maps.google.com/x'), isFalse);
    });

    test('schedule: past, far, alternative the same', () {
      final p = cleaning();
      void at(String? date, {String? window, String? alt}) {
        (p['schedule'] as Map)
          ..['date'] = date
          ..['window'] = window
          ..['alt_date'] = alt;
      }

      at('2026-11-08', window: 'morning');
      expect(BK.validateStep('schedule', p, monMorning)['date'], 'past');
      at('2027-01-30', window: 'morning');
      expect(BK.validateStep('schedule', p, monMorning)['date'], 'far');
      at('2026-11-10', window: 'morning', alt: '2026-11-10');
      expect(BK.validateStep('schedule', p, monMorning)['alt_date'], 'same');
      at('2026-11-10', window: 'morning', alt: '2026-11-11');
      expect(BK.validateStep('schedule', p, monMorning), isEmpty);
    });

    test('review needs consent', () {
      final p = cleaning();
      expect(BK.validateStep('review', p, monMorning)['consent'], 'required');
    });
  });

  group('windows', () {
    test('morning, afternoon, evening on a normal day', () {
      expect(BK.windowSpan('2026-11-10', 'morning'), [480, 720]);
      expect(BK.windowSpan('2026-11-10', 'afternoon'), [720, 960]);
      expect(BK.windowSpan('2026-11-10', 'evening'), [960, 1200]);
    });

    test('Fridays start after the midday prayer', () {
      // 13 Nov 2026 is a Friday.
      expect(BK.dow('2026-11-13'), 'fri');
      expect(BK.windowSpan('2026-11-13', 'morning'), isNull);
      expect(BK.windowSpan('2026-11-13', 'afternoon'), [780, 960]);
      expect(BK.windowOpen('2026-11-13', 'morning', monMorning), isFalse);
    });

    test('needs an hour left after the two-hour lead time', () {
      // 09:00 now: earliest is 11:00, one hour of morning remains.
      expect(BK.windowOpen('2026-11-09', 'morning', monMorning), isTrue);
      final later = monMorning + 90 * 60000;
      expect(BK.windowOpen('2026-11-09', 'morning', later), isFalse);
      expect(BK.windowOpen('2026-11-09', 'afternoon', later), isTrue);
    });

    test('words a window with its hours', () {
      expect(
        BK.windowText('2026-11-13', 'afternoon', 'en'),
        'Afternoon, 1 PM–4 PM',
      );
    });

    test('dates read as in Chrome', () {
      expect(BK.dateText('2026-11-09', 'en'), 'Mon 9 Nov');
      expect(BK.dateText('2026-11-09', 'ar'), 'الاثنين، 9 نوفمبر');
    });
  });

  test('the generated schedule matches the prototype seed', () {
    final h = hashStr('cleany:2026-11-09');
    expect(h, 4292528908);
    final r = prng(h);
    expect(r(), closeTo(0.44658524566330016, 1e-12));
    expect(r(), closeTo(0.013576823053881526, 1e-12));
    expect(r(), closeTo(0.07156124454922974, 1e-12));
  });
}
