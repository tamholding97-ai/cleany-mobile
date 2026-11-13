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

  test('the body: the API\'s area key and a label', () {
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
    expect(body['label'], 'Work');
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
}
