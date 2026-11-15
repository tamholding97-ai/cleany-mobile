import 'dart:async';

import '../../../../core/network/api_result.dart';
import '../../../../core/sample/sample_support.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/repositories/address_repository.dart';

/// Who the seeded bookings and addresses belong to: Noor (user 1).
const noorCustomerId = 'u_1';

/// `addresses` in `server/api.js`, in memory.
class SampleAddressRepository implements AddressRepository {
  @override
  Object? get loadError => null;

  @override
  Future<void> reload() async {}

  SampleAddressRepository({
    required this._customerId,
    Future<void> Function()? delay,
  }) : _delay = delay ?? sampleDelay;

  final String? Function() _customerId;
  final Future<void> Function() _delay;
  final _changes = StreamController<void>.broadcast();
  var _seq = 0;

  final _all = <SavedAddress>[
    const SavedAddress(
      id: 'a_home',
      userId: noorCustomerId,
      kind: 'home',
      propertyType: 'apartment',
      area: 'pearl',
      zone: '66',
      street: '360',
      building: '12',
      buildingName: 'Porto Arabia, Tower 12',
      unit: '1504',
      floor: '15',
      pin: (x: 0.79, y: 0.27),
      isDefault: true,
    ),
    const SavedAddress(
      id: 'a_office',
      userId: noorCustomerId,
      kind: 'work',
      propertyType: 'office',
      area: 'lusail',
      zone: '69',
      street: '301',
      building: '18',
      buildingName: 'Marina District, Tower 18',
      unit: '1802',
      floor: '18',
      pin: (x: 0.655, y: 0.17),
    ),
  ];

  @override
  Stream<void> get changes => _changes.stream;

  @override
  List<SavedAddress> list() {
    final me = _customerId();
    final mine = _all.where((a) => a.userId == me).toList();
    return [
      ...mine.where((a) => a.isDefault),
      ...mine.where((a) => !a.isDefault),
    ];
  }

  @override
  SavedAddress? get(String id) {
    for (final a in _all) {
      if (a.id == id) return a;
    }
    return null;
  }

  static Map<String, String> validate(SavedAddress a) {
    final errors = <String, String>{};
    final digits = RegExp(r'^\d{1,6}$');
    if (a.area.isEmpty) {
      errors['area'] = 'area';
    } else if (serviceAreaById(a.area) == null) {
      errors['area'] = 'outside';
    }
    if (!digits.hasMatch(a.zone)) errors['zone'] = 'zone';
    if (!digits.hasMatch(a.street)) errors['street'] = 'street';
    if (!digits.hasMatch(a.building)) errors['building'] = 'building';
    if (a.propertyType.isEmpty) errors['propertyType'] = 'type';
    if ((a.propertyType == 'apartment' || a.propertyType == 'office') &&
        a.unit.trim().isEmpty) {
      errors['unit'] = 'unit';
    }
    // The server's lengths (the form's inputs already stop there).
    if (a.buildingName.trim().length > AddressLimits.buildingName) {
      errors['buildingName'] = 'buildingName';
    }
    if (a.unit.trim().length > AddressLimits.unit) errors['unit'] = 'unit';
    if (a.floor.trim().length > AddressLimits.floor) errors['floor'] = 'floor';
    if (a.label.trim().length > AddressLimits.label) errors['label'] = 'label';
    if (a.accessNotes.trim().length > AddressLimits.accessNotes) {
      errors['accessNotes'] = 'accessNotes';
    }
    return errors;
  }

  @override
  Future<ApiResult<String>> save(SavedAddress a) async {
    await _delay();
    final me = _customerId();
    if (me == null) return ApiResult.error(sampleError('signed_out'));
    final errors = validate(a);
    if (errors.isNotEmpty) return ApiResult.error(sampleValidation(errors));
    final clean = a.copyWith(
      userId: me,
      label: a.label.trim(),
      zone: '${int.parse(a.zone)}',
      street: '${int.parse(a.street)}',
      building: '${int.parse(a.building)}',
      buildingName: a.buildingName.trim(),
      unit: a.unit.trim(),
      floor: a.floor.trim(),
    );
    final String id;
    if (a.id != null) {
      final i = _all.indexWhere((x) => x.id == a.id && x.userId == me);
      if (i < 0) return ApiResult.error(sampleError('not_found'));
      id = a.id!;
      _all[i] = clean.copyWith(id: id, isDefault: _all[i].isDefault);
    } else {
      id = 'a_${++_seq}';
      final first = !_all.any((x) => x.userId == me);
      _all.add(clean.copyWith(id: id, isDefault: first));
    }
    // Asked to be the default: it takes the place of the last one.
    if (a.isDefault) {
      setDefault(id);
    } else {
      _changes.add(null);
    }
    return ApiResult.success(id);
  }

  @override
  Future<ApiResult<void>> remove(String id) async {
    await _delay();
    final me = _customerId();
    if (me == null) return ApiResult.error(sampleError('signed_out'));
    final i = _all.indexWhere((x) => x.id == id && x.userId == me);
    if (i < 0) return ApiResult.error(sampleError('not_found'));
    final wasDefault = _all[i].isDefault;
    _all.removeAt(i);
    if (wasDefault) {
      final next = _all.indexWhere((x) => x.userId == me);
      if (next >= 0) _all[next] = _all[next].copyWith(isDefault: true);
    }
    _changes.add(null);
    return const ApiResult.success(null);
  }

  @override
  void setDefault(String id) {
    final me = _customerId();
    for (var i = 0; i < _all.length; i++) {
      if (_all[i].userId == me) {
        _all[i] = _all[i].copyWith(isDefault: _all[i].id == id);
      }
    }
    _changes.add(null);
  }

  void dispose() => _changes.close();
}
