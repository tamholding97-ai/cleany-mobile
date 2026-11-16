import 'package:cleany/features/booking/domain/kit/booking_areas.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/widgets/form_parts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/live_api.dart';

/// QA part A (16 Nov): the form's limits and ready-made notes come from
/// `GET /booking/form`, not the app.
void main() {
  tearDown(BK.useSampleRules);

  void useForm(Map<String, dynamic> Function(Map<String, dynamic>) edit) {
    final l = live();
    BK.useServerKit(
      form: edit(liveForm16()),
      catalog: l['catalog'] as Map<String, dynamic>,
      rates: const {},
    );
  }

  Map<String, dynamic> limitsOf(Map<String, dynamic> f) =>
      f['limits'] as Map<String, dynamic>;

  test('booking limits: limits.fields (A-4)', () {
    useForm((f) {
      final fields = limitsOf(f)['fields'] as Map<String, dynamic>;
      fields['rooms'] = {'min': 0, 'max': 12};
      fields['street'] = {'max': 77};
      return f;
    });
    expect(BookingLimits.max['rooms'], 12);
    expect(BookingLimits.length['street'], 77);
    // Sent as the server sends them today.
    expect(BookingLimits.length['zone'], 20);
    expect(BookingLimits.max['size'], 100000);
    // A number's size isn't a text's length.
    expect(BookingLimits.length.containsKey('rooms'), isFalse);
  });

  test('saved address limits: limits.saved_address (A-4)', () {
    useForm((f) {
      final a = limitsOf(f)['saved_address'] as Map<String, dynamic>;
      a['zone'] = {'max': 8};
      a['building_number'] = {'max': 15};
      a['access'] = {'max': 300};
      return f;
    });
    expect(AddressLimits.zone, 8);
    expect(AddressLimits.building, 15);
    expect(AddressLimits.accessNotes, 300);
    expect(AddressLimits.label, 40);
  });

  test('the spec\'s values only when the form sends none (A-4)', () {
    useForm((f) {
      limitsOf(f)
        ..remove('fields')
        ..remove('saved_address');
      return f;
    });
    expect(BookingLimits.max['rooms'], 50);
    expect(AddressLimits.zone, 10);
  });

  test('cancellation note and review comment: the server\'s (A-5)', () {
    useLiveServerKit(latest: true);
    expect(BK.limitMax('cancel_note'), 500);
    expect(BK.limitMax('review_comment'), 1000);
  });

  test('ready-made notes: the server\'s suggestions (A-6)', () {
    useLiveServerKit(latest: true);
    expect(
      BK.suggestions('access_suggestions', 'en'),
      contains('Call me on arrival'),
    );
    expect(
      BK.suggestions('request_suggestions', 'en'),
      contains('There are pets at home'),
    );
  });

  test('API mode starts from an empty form, never the demo kit (A-9)', () {
    BK.useEmptyServerKit();
    expect(BK.serverRules, isTrue);
    expect(BK.steps, isEmpty);
    expect(BK.opts('workers'), isEmpty);
    expect(BK.maxWorkers, isNull);
    expect(BK.suggestions('access_suggestions', 'en'), isEmpty);
    // The server's form, once in, isn't replaced by an empty one.
    useLiveServerKit(latest: true);
    BK.useEmptyServerKit();
    expect(BK.steps, isNotEmpty);
  });

  test('step 3\'s address fields: the saved address limits (QA B #5)', () {
    useLiveServerKit(latest: true);
    expect(BookingLimits.lengthOf('street'), 60);
    expect(BookingLimits.lengthOf('zone'), 10);
    expect(BookingLimits.lengthOf('building_number'), 20);
    expect(BookingLimits.lengthOf('unit'), 40);
    // Booking fields keep the booking limits.
    expect(BookingLimits.lengthOf('description'), 2000);
  });

  test('a number stops at its most while typed (QA B #6)', () {
    const f = AtMostFormatter(100000);
    TextEditingValue v(String t) => TextEditingValue(text: t);
    expect(f.formatEditUpdate(v('99999'), v('999999')).text, '99999');
    expect(f.formatEditUpdate(v('1000'), v('10000')).text, '10000');
    expect(f.formatEditUpdate(v('10000'), v('100000')).text, '100000');
    expect(f.formatEditUpdate(v(''), v('')).text, '');
  });

  test('C148: the options name the booked company', () {
    useLiveServerKit(latest: true);
    String label(String list, String k) => BK.forCompany(
      BK.optLabel(list, k, 'en'),
      'Sidra Cleaning Services',
      cleany: false,
    );
    expect(label('provider', 'cleany'), 'Sidra Cleaning Services brings it');
    expect(label('materials', 'cleany'), startsWith('Sidra Cleaning Services'));
    expect(label('workers', 'auto'), 'Let Sidra Cleaning Services decide');
    final pricing = BK.opts('pricing').first;
    expect(
      BK.forCompany(BK.L(pricing, 'en', 'sub'), 'Najma', cleany: false),
      startsWith('Najma confirms'),
    );
    for (final list in ['provider', 'materials', 'workers', 'pricing']) {
      for (final o in BK.opts(list)) {
        final t = BK.forCompany(BK.L(o, 'en'), 'Najma', cleany: false);
        expect(t, isNot(contains('{company}')), reason: '$list ${o['k']}');
      }
    }
  });
}
