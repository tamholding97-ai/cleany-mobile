import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/domain/services/booking_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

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
  group('the server\'s form (API mode)', () {
    tearDown(BK.useSampleRules);

    test('steps, fields, options, limits and rules are the server\'s', () {
      useLiveServerKit();
      final form = liveOf('form');
      final booking = liveOf('catalog')['booking'] as Map<String, dynamic>;
      expect(BK.serverRules, isTrue);
      expect(BK.steps.map((x) => x['k']), [
        for (final x in form['steps'] as List) (x as Map)['key'],
      ]);
      expect(BK.maxTypes, booking['maxTypes']);
      expect(BK.maxTypeHours, booking['maxTypeHours']);
      expect(BK.maxWorkers, (booking['estimate'] as Map)['maxWorkers']);
      expect(BK.materialsRate, isNull);
      expect(BK.limit('files'), (form['limits'] as Map)['files']);
      expect(BK.limit('instructions'), (form['limits'] as Map)['instructions']);
      // Nothing of the demo kit's own (the shortest description).
      expect(BK.limit('description_min'), isNull);
      expect(BK.hours['days_ahead'], booking['daysAhead']);
      expect(BK.opts('window').map((w) => w['k']), [
        'morning',
        'afternoon',
        'evening',
      ]);
      // The server's names for the windows and options.
      expect(BK.optLabel('window', 'morning', 'en'), 'Morning');
      expect(BK.opts('property_type').map((o) => o['k']), [
        for (final o in (form['options'] as Map)['property_type'] as List)
          (o as Map)['key'],
      ]);
      expect(BK.fieldLabel('access', 'en', 'cleaning'), 'Access instructions');
      // A type's estimate rules are the catalogue's.
      final est = BK.typeOf('res_regular')!.type['est'] as Map;
      expect(
        [est['base'], est['room'], est['bath'], est['sqm']],
        [1, 0.75, 0.5, 45],
      );
      expect(est['rate'], 40);
      // A quoted type has no estimate.
      expect(BK.typeOf('pl_leak')!.type['est'], isNull);

      BK.useSampleRules();
      expect(BK.serverRules, isFalse);
    });

    test('the server\'s conditions decide which questions apply', () {
      useLiveServerKit();
      final p = cleaning();
      BK.set(p, 'property_type', 'apartment');
      var keys = BK.fields('property', p).map((f) => f.k).toList();
      expect(keys, containsAll(['rooms', 'bathrooms']));
      expect(keys, isNot(contains('size')));
      // `size` applies to office, commercial and other (the server's
      // list; the demo kit had no "other").
      BK.set(p, 'property_type', 'other');
      keys = BK.fields('property', p).map((f) => f.k).toList();
      expect(keys, contains('size'));
      expect(keys, isNot(contains('rooms')));
      expect(
        BK.fields('property', p).firstWhere((f) => f.k == 'size').req,
        isTrue,
      );
    });

    test('an answer whose condition is off is dropped (QA r3: size for an '
        'office, then Apartment)', () {
      useLiveServerKit();
      final p = cleaning();
      BK.set(p, 'property_type', 'office');
      BK.set(p, 'size', '5000');
      BK.set(p, 'property_type', 'apartment');
      BK.set(p, 'rooms', 2);
      BK.set(p, 'bathrooms', 1);
      final clean = BK.prune(p);
      expect(BK.get(clean, 'size'), isNull);
      expect(BK.get(clean, 'rooms'), 2);
      // The stale size neither makes it a quotation nor changes the hours.
      final withStale = BK.estimate(p);
      final without = BK.estimate(clean);
      expect(withStale.quote, isNull);
      expect(withStale.hours, without.hours);
    });

    test('photos: the owner\'s 4 at most, whatever the server allows', () {
      useLiveServerKit();
      expect(BK.limit('files'), 6);
      expect(BK.photoLimit, 4);
    });

    test('no Google Maps link field: the address\'s pin is the place', () {
      useLiveServerKit();
      final keys = BK.fields('property', cleaning()).map((f) => f.k);
      expect(keys, isNot(contains('map')));
      expect(keys, containsAll(['area', 'street', 'access']));
    });

    test('the team: as many workers as the server allows', () {
      useLiveServerKit();
      final p = cleaning(workers: '5');
      expect(BK.estimate(p).workers, 5);
      expect(BK.estimate(cleaning(workers: '9')).workers, lessThanOrEqualTo(5));
    });
  });

  test('a server placeholder is filled, never shown raw (QA r5)', () {
    expect(
      BK.fill('{company} confirms the exact time.', {'company': 'Sidra'}),
      'Sidra confirms the exact time.',
    );
    expect(BK.fill('Call {company} now.', const {}), 'Call now.');
    expect(BK.fill('About {h} hours', {'h': 2.5}), 'About 2.5 hours');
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
