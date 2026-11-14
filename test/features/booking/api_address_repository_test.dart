import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/booking/data/datasources/address_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_address_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements AddressRemoteDataSource {}

// The spec's example (signed in only: checked against the schema).
const _home = {
  'id': 'a1',
  'label': 'Home',
  'area': {'key': 'al_sadd', 'name': 'Al Sadd'},
  'zone': '38',
  'street': '850',
  'building': '12',
  'buildingName': 'Tower B',
  'unit': 'Flat 1204',
  'mapUrl': 'https://maps.app.goo.gl/abc',
  'lat': 25.2854,
  'lng': 51.531,
  'accessNotes': 'Gate code 2580',
  'isDefault': true,
};

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('a saved address maps onto the app\'s', () {
    final a = savedAddressFromJson(_home);
    expect(a.kind, 'home');
    expect(a.label, '');
    expect(a.area, 'sadd');
    expect(a.buildingName, 'Tower B');
    expect(a.isDefault, isTrue);
    final other = savedAddressFromJson({..._home, 'label': 'Mum\'s'});
    expect(other.kind, 'other');
    expect(other.label, 'Mum\'s');
  });

  test('the body: the API\'s area key, only what the customer gave', () {
    const a = SavedAddress(
      kind: 'work',
      propertyType: 'office',
      area: 'pearl',
      zone: '66',
      street: '360',
      building: '012',
      buildingName: ' Porto Arabia ',
      unit: '1504',
    );
    final body = savedAddressBody(a);
    expect(body['kind'], 'work');
    // No label of the app's own (the API shows the kind).
    expect(body.containsKey('label'), isFalse);
    expect(body['propertyType'], 'office');
    expect(body['area'], 'the_pearl');
    expect(body['building'], '12');
    expect(body['buildingName'], 'Porto Arabia');
    // The pin, never a Maps link.
    expect(body.containsKey('mapUrl'), isFalse);
    expect(body.containsKey('lat'), isFalse);
    final pinned = savedAddressBody(
      a.copyWith(lat: 25.3712, lng: 51.5511, map: 'https://x.example'),
    );
    expect(pinned['lat'], 25.3712);
    expect(pinned['lng'], 51.5511);
    expect(pinned.containsKey('mapUrl'), isFalse);
  });

  test('kind comes from the server, not guessed from the label', () {
    final a = savedAddressFromJson({
      ..._home,
      'kind': 'work',
      'label': 'Head office',
      'propertyType': 'commercial',
      'floor': '3',
    });
    expect(a.kind, 'work');
    expect(a.label, 'Head office');
    expect(a.propertyType, 'commercial');
    expect(a.floor, '3');
    final plain = savedAddressFromJson({..._home, 'kind': 'home'});
    expect(plain.label, '');
    // An older row without `kind`: read from the label.
    expect(savedAddressFromJson({..._home, 'label': 'Work'}).kind, 'work');
  });

  test('all five property types go as they are', () {
    for (final t in ['apartment', 'villa', 'office', 'commercial', 'other']) {
      final body = savedAddressBody(
        SavedAddress(kind: 'other', propertyType: t, area: 'pearl'),
      );
      expect(body['propertyType'], t);
      expect(
        savedAddressFromJson({..._home, 'propertyType': t}).propertyType,
        t,
      );
    }
  });

  test("the body stays within the server's lengths", () {
    final body = savedAddressBody(
      SavedAddress(
        kind: 'other',
        label: 'L' * 60,
        area: 'pearl',
        buildingName: 'B' * 140,
        unit: 'U' * 50,
        floor: '12345678901234',
      ),
    );
    expect((body['label'] as String).length, 40);
    expect((body['buildingName'] as String).length, 100);
    expect((body['unit'] as String).length, 40);
    expect((body['floor'] as String).length, 10);
  });

  test('access notes are read and sent; an edit clears what was emptied', () {
    expect(savedAddressFromJson(_home).accessNotes, 'Gate code 2580');
    const edited = SavedAddress(
      id: 'a1',
      kind: 'home',
      area: 'sadd',
      zone: '38',
      street: '850',
      building: '12',
      unit: '1204',
    );
    final body = savedAddressBody(edited);
    // Cleared by the member: sent empty (the pin as null), not left out.
    expect(body['floor'], '');
    expect(body['accessNotes'], '');
    expect(body.containsKey('lat'), isTrue);
    expect(body['lat'], isNull);
    expect(body['isDefault'], isFalse);
    final notes =
        savedAddressBody(edited.copyWith(accessNotes: 'x' * 600))['accessNotes']
            as String;
    expect(notes.length, 500);
  });

  group('the repository', () {
    late _Remote remote;
    late ApiAddressRepository repo;
    String? me = 'u_1';

    setUp(() {
      remote = _Remote();
      me = 'u_1';
      repo = ApiAddressRepository(remote, customerId: () => me);
      when(() => remote.list()).thenAnswer((_) async => [_home]);
    });

    test('lists from the server, a guest none', () async {
      expect(repo.list(), isEmpty);
      await _settle();
      expect(repo.list().single.id, 'a1');
      me = null;
      expect(repo.list(), isEmpty);
    });

    test('saving checks the fields first, then POSTs', () async {
      final bad = await repo.save(const SavedAddress(area: 'sadd'));
      expect(bad.isError, isTrue);
      verifyNever(() => remote.create(any()));

      when(() => remote.create(any()))
          .thenAnswer((_) async => {'id': 'a2', 'isDefault': false});
      final r = await repo.save(
        const SavedAddress(
          area: 'lusail',
          zone: '69',
          street: '301',
          building: '18',
          unit: '1802',
        ),
      );
      expect(r.dataOrNull, 'a2');
    });

    test('the whole address the server answers goes in the list', () async {
      repo.list();
      await _settle();
      when(() => remote.create(any())).thenAnswer(
        (_) async => {
          ..._home,
          'id': 'a3',
          'kind': 'work',
          'label': 'Work',
          'propertyType': 'office',
          'floor': '15',
          'isDefault': true,
        },
      );
      final r = await repo.save(
        const SavedAddress(
          kind: 'work',
          propertyType: 'office',
          area: 'lusail',
          zone: '69',
          street: '301',
          building: '18',
          unit: '1802',
          isDefault: true,
        ),
      );
      expect(r.dataOrNull, 'a3');
      final list = repo.list();
      expect(list.first.id, 'a3');
      expect(list.first.floor, '15');
      expect(list.first.kind, 'work');
      // The earlier default stops being it.
      expect(list.where((a) => a.isDefault).single.id, 'a3');
      verify(() => remote.list()).called(1);
    });

    test('an area Cleany doesn\'t serve', () async {
      when(() => remote.create(any())).thenThrow(
        const BadRequestException('Not served', errorCode: 'AREA_NOT_SERVED'),
      );
      final r = await repo.save(
        const SavedAddress(
          area: 'lusail',
          zone: '69',
          street: '301',
          building: '18',
          unit: '1802',
        ),
      );
      expect(
        r.when(success: (_) => null, error: (e) => e.errorCode),
        'outside_area',
      );
    });
  });

  group('the API\'s rules for a saved address (QA r2)', () {
    test('words are fine: any text within the spec\'s lengths', () {
      const a = SavedAddress(
        kind: '',
        propertyType: '',
        area: 'pearl',
        zone: '66',
        street: 'Porto Arabia Drive',
        building: 'Tower 12',
      );
      expect(validateAddressForApi(a), isEmpty);
      final body = savedAddressBody(a);
      expect(body.containsKey('kind'), isFalse);
      expect(body.containsKey('propertyType'), isFalse);
      expect(body['street'], 'Porto Arabia Drive');
    });

    test('too long, or no area: a reason for that field', () {
      final a = SavedAddress(
        kind: '',
        propertyType: '',
        area: '',
        zone: '1' * 11,
        street: 's' * 61,
        building: 'b' * 21,
      );
      final e = validateAddressForApi(a);
      expect(e['area'], 't:err_area');
      expect(e['zone'], 't:err_too_long?n=10');
      expect(e['street'], 't:err_too_long?n=60');
      expect(e['building'], 't:err_too_long?n=20');
    });
  });
}
