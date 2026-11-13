import 'dart:async';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/sample/sample_support.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/repositories/address_repository.dart';
import '../datasources/address_remote_data_source.dart';
import 'sample_address_repository.dart';

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

/// A saved address from `GET /addresses`. The API keeps a free `label`:
/// `Home` and `Work` are the app's kinds, anything else is "other" with
/// that name.
SavedAddress savedAddressFromJson(Map<String, dynamic> j, {String? userId}) {
  final area = j['area'];
  final key = area is Map ? '${area['key'] ?? ''}' : '${area ?? ''}';
  final label = '${j['label'] ?? ''}'.trim();
  final kind = switch (label.toLowerCase()) {
    'home' || '' => 'home',
    'work' || 'office' => 'work',
    _ => 'other',
  };
  return SavedAddress(
    id: '${j['id']}',
    userId: userId,
    kind: kind,
    label: kind == 'other' ? label : '',
    // A townhouse is offered as a villa now.
    propertyType: switch (_str(j['propertyType'])) {
      null => 'apartment',
      'townhouse' => 'villa',
      final t => t,
    },
    area: areaToApp(key) ?? key,
    zone: '${j['zone'] ?? ''}',
    street: '${j['street'] ?? ''}',
    building: '${j['building'] ?? ''}',
    buildingName: '${j['buildingName'] ?? ''}',
    unit: '${j['unit'] ?? ''}',
    floor: '${j['floor'] ?? ''}',
    map: '${j['mapUrl'] ?? ''}',
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    isDefault: j['isDefault'] == true,
  );
}

/// `POST` / `PATCH /addresses`' body.
Map<String, dynamic> savedAddressBody(SavedAddress a) => {
  'label': switch (a.kind) {
    'work' => 'Work',
    'other' => a.label.trim().isEmpty ? 'Other' : a.label.trim(),
    _ => 'Home',
  },
  'area': areaToKit(a.area) ?? a.area,
  'zone': '${int.tryParse(a.zone) ?? a.zone}',
  'street': '${int.tryParse(a.street) ?? a.street}',
  'building': '${int.tryParse(a.building) ?? a.building}',
  'buildingName': a.buildingName.trim(),
  'unit': a.unit.trim(),
  'propertyType': a.propertyType,
  if (a.floor.trim().isNotEmpty) 'floor': a.floor.trim(),
  if (a.map.trim().isNotEmpty) 'mapUrl': a.map.trim(),
  if (a.lat != null && a.lng != null) ...{'lat': a.lat, 'lng': a.lng},
  if (a.isDefault) 'isDefault': true,
};

String _code(String c) => switch (c) {
  'AREA_NOT_SERVED' || 'AREA_NOT_FOUND' => 'outside_area',
  'TOO_MANY_ADDRESSES' => 'too_many',
  'ADDRESS_NOT_FOUND' => 'not_found',
  _ => c.toLowerCase(),
};

/// Saved addresses against the API (`/addresses`). [list] answers from
/// what was read last (the form and Home read it synchronously) and reads
/// again in the background; [changes] fires when it lands.
///
/// The map pin is `lat`/`lng` (and a Maps link in `mapUrl`). The property
/// type and floor are sent too; the server may ignore them.
class ApiAddressRepository implements AddressRepository {
  ApiAddressRepository(this._remote, {required this._customerId});

  final AddressRemoteDataSource _remote;
  final String? Function() _customerId;
  final _changes = StreamController<void>.broadcast();

  String? _owner;
  List<SavedAddress>? _list;
  Future<void>? _loading;

  void dispose() => _changes.close();

  void _changed() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void _checkOwner() {
    final me = _customerId();
    if (me == _owner) return;
    _owner = me;
    _list = null;
    _loading = null;
  }

  /// Reads the list again; failures keep the last one.
  Future<void> refresh() {
    _checkOwner();
    if (_owner == null) return Future.value();
    return _loading ??= () async {
      final owner = _owner;
      try {
        final rows = await _remote.list();
        if (owner != _owner) return;
        final list = [
          for (final r in rows) savedAddressFromJson(r, userId: owner),
        ];
        _list = [
          ...list.where((a) => a.isDefault),
          ...list.where((a) => !a.isDefault),
        ];
      } on AppException {
        _list ??= const [];
      }
      _changed();
    }().whenComplete(() => _loading = null);
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  List<SavedAddress> list() {
    _checkOwner();
    if (_owner == null) return const [];
    if (_list == null) unawaited(refresh());
    return _list ?? const [];
  }

  @override
  SavedAddress? get(String id) {
    for (final a in list()) {
      if (a.id == id) return a;
    }
    return null;
  }

  AppException _recode(AppException e) {
    final c = e.errorCode;
    if (e is ValidationException || c == null || c != c.toUpperCase()) {
      return e;
    }
    return BadRequestException(e.message, errorCode: _code(c));
  }

  @override
  Future<ApiResult<String>> save(SavedAddress a) async {
    _checkOwner();
    if (_owner == null) return ApiResult.error(sampleError('signed_out'));
    final errors = SampleAddressRepository.validate(a);
    if (errors.isNotEmpty) return ApiResult.error(sampleValidation(errors));
    try {
      final body = savedAddressBody(a);
      final String id;
      if (a.id != null) {
        await _remote.update(a.id!, body);
        id = a.id!;
      } else {
        id = '${(await _remote.create(body))['id']}';
      }
      await refresh();
      return ApiResult.success(id);
    } on AppException catch (e) {
      return ApiResult.error(_recode(e));
    }
  }

  @override
  Future<ApiResult<void>> remove(String id) async {
    try {
      await _remote.delete(id);
      await refresh();
      return const ApiResult.success(null);
    } on AppException catch (e) {
      return ApiResult.error(_recode(e));
    }
  }

  /// At once on this device, then on the server.
  @override
  void setDefault(String id) {
    final list = _list;
    if (list == null) return;
    final next = [for (final a in list) a.copyWith(isDefault: a.id == id)];
    _list = [
      ...next.where((a) => a.isDefault),
      ...next.where((a) => !a.isDefault),
    ];
    _changed();
    unawaited(() async {
      try {
        await _remote.update(id, {'isDefault': true});
      } on AppException {
        // The next read shows the server's default again.
      }
      await refresh();
    }());
  }
}
