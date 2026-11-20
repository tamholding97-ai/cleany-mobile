import 'dart:async';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/repositories/address_repository.dart';
import '../datasources/address_remote_data_source.dart';
import '../../domain/kit/booking_kit.dart';

String? _str(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty || s == 'null' ? null : s;
}

/// The label the app sends for a kind with no name of its own.
const _kindLabels = {'home': 'Home', 'work': 'Work', 'other': 'Other'};

/// A saved address from `GET /addresses` (and the whole address that
/// `POST` / `PATCH` answer). `kind` (`home` · `work` · `other`) is the
/// icon; `label` is free text, shown only when it isn't just the kind's
/// own name. Rows from before `kind` existed are read from the label.
SavedAddress savedAddressFromJson(Map<String, dynamic> j, {String? userId}) {
  final area = j['area'];
  final key = area is Map ? '${area['key'] ?? ''}' : '${area ?? ''}';
  final label = '${j['label'] ?? ''}'.trim();
  final kind = switch (_str(j['kind'])) {
    final k? when _kindLabels.containsKey(k) => k,
    _ => switch (label.toLowerCase()) {
      'home' || '' => 'home',
      'work' || 'office' => 'work',
      _ => 'other',
    },
  };
  final own = _kindLabels.values.any(
    (x) => x.toLowerCase() == label.toLowerCase(),
  );
  return SavedAddress(
    id: '${j['id']}',
    userId: userId,
    kind: kind,
    label: own ? '' : label,
    // A townhouse is offered as a villa now.
    propertyType: switch (_str(j['propertyType'])) {
      // Not said: none of the app's own (the form asks for one).
      null => '',
      'townhouse' => 'villa',
      final t => t,
    },
    area: areaToApp(key) ?? key,
    areaName: area is Map ? '${area['name'] ?? ''}' : '',
    zone: '${j['zone'] ?? ''}',
    street: '${j['street'] ?? ''}',
    building: '${j['building'] ?? ''}',
    buildingName: '${j['buildingName'] ?? ''}',
    unit: '${j['unit'] ?? ''}',
    floor: '${j['floor'] ?? ''}',
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    isDefault: j['isDefault'] == true,
    accessNotes: '${j['accessNotes'] ?? ''}',
  );
}

String _cap(String v, int max) {
  final t = v.trim();
  return t.length > max ? t.substring(0, max) : t;
}

/// `POST` / `PATCH /addresses`' body: `kind` for the icon, a `label`, and
/// every field within the server's lengths ([AddressLimits]). The
/// optional fields always go, empty when the member cleared them, so a
/// `PATCH` clears them too (the pin as null).
/// Only what the customer gave: no kind, label or property type of the
/// app's own.
Map<String, dynamic> savedAddressBody(SavedAddress a) => {
  if (a.kind.isNotEmpty) 'kind': a.kind,
  if (a.label.trim().isNotEmpty) 'label': _cap(a.label, AddressLimits.label),
  'area': areaToKit(a.area) ?? a.area,
  'zone': '${int.tryParse(a.zone) ?? a.zone}',
  'street': '${int.tryParse(a.street) ?? a.street}',
  'building': '${int.tryParse(a.building) ?? a.building}',
  'buildingName': _cap(a.buildingName, AddressLimits.buildingName),
  'unit': _cap(a.unit, AddressLimits.unit),
  if (a.propertyType.isNotEmpty) 'propertyType': a.propertyType,
  'floor': _cap(a.floor, AddressLimits.floor),
  'accessNotes': _cap(a.accessNotes, AddressLimits.accessNotes),
  if (a.lat != null && a.lng != null) ...{
    'lat': a.lat,
    'lng': a.lng,
  } else if (a.id != null) ...{
    'lat': null,
    'lng': null,
  },
  'isDefault': a.isDefault,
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
/// The map pin is `lat`/`lng` (no `mapUrl`: the pin is enough). `POST` and
/// `PATCH` answer the whole address: the list takes it from there.
class ApiAddressRepository implements AddressRepository {
  Object? _error;

  @override
  Object? get loadError => _error;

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

  @override
  Future<void> reload() => refresh();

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
        _error = null;
      } on AppException catch (e) {
        // Offline: "no saved addresses" would be wrong; the error shows
        // until a read works (QA). Failing again changes nothing (no
        // loop of reads).
        final again = _error != null;
        if (_list == null || _list!.isEmpty) _error = e;
        _list ??= const [];
        if (again) return;
      }
      _changed();
    }().whenComplete(() => _loading = null);
  }

  /// The server's list has been read for this customer (not a stand-in
  /// while it loads, nor after a failed read): an empty list then really
  /// means "no saved address" (Home's "Add your address" prompt).
  bool get loaded {
    _checkOwner();
    return _owner != null && _list != null && _error == null;
  }

  /// The first read for this customer is still on its way (no list, no
  /// failure yet): an empty [list] then means "not known yet".
  bool get pending {
    _checkOwner();
    return _owner != null && _list == null && _error == null;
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
    if (_owner == null) {
      return const ApiResult.error(
        UnauthorizedException('t:err_signed_out', 'signed_out'),
      );
    }
    final errors = validateAddressForApi(a);
    if (errors.isNotEmpty) {
      return ApiResult.error(
        ValidationException(
          't:err_validation',
          errorCode: 'validation',
          fieldErrors: {
            for (final e in errors.entries) e.key: [e.value],
          },
        ),
      );
    }
    final owner = _owner;
    try {
      final body = savedAddressBody(a);
      final reply = a.id != null
          ? await _remote.update(a.id!, body)
          : await _remote.create(body);
      final id = _str(reply['id']) ?? a.id;
      if (id == null) {
        await refresh();
        return const ApiResult.error(UnknownException());
      }
      if (owner == _owner) {
        _put(
          reply.length > 2
              ? savedAddressFromJson(reply, userId: owner)
              : a.copyWith(id: id, userId: owner),
        );
      }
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

  /// The address the server answered, in its place (or first when new);
  /// a new default turns the earlier one off, as the server does.
  void _put(SavedAddress saved) {
    final list = _list ?? const <SavedAddress>[];
    final next = [
      for (final x in list)
        if (x.id != saved.id)
          saved.isDefault && x.isDefault ? x.copyWith(isDefault: false) : x,
    ];
    final i = list.indexWhere((x) => x.id == saved.id);
    if (i >= 0 && i <= next.length) {
      next.insert(i, saved);
    } else {
      next.add(saved);
    }
    _list = [
      ...next.where((x) => x.isDefault),
      ...next.where((x) => !x.isDefault),
    ];
    _changed();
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

/// The API's rules for a saved address (`POST /addresses`): an area, the
/// street when the booking form asks for it, and the spec's lengths. Any
/// text: the server takes words as well as numbers. `{field: message}`.
Map<String, String> validateAddressForApi(SavedAddress a) {
  final errors = <String, String>{};
  String long(int n) => 't:err_too_long?n=$n';
  if (a.area.trim().isEmpty) {
    errors['area'] = 't:err_area';
  } else if (a.area.trim().length > AddressLimits.area) {
    errors['area'] = long(AddressLimits.area);
  }
  if (BK.locationRequired('street') && a.street.trim().isEmpty) {
    errors['street'] = 't:err_street';
  }
  if (BK.locationRequired('unit') && a.unit.trim().isEmpty) {
    errors['unit'] = 't:err_unit';
  }
  for (final (k, v, n) in [
    ('zone', a.zone, AddressLimits.zone),
    ('street', a.street, AddressLimits.street),
    ('building', a.building, AddressLimits.building),
    ('buildingName', a.buildingName, AddressLimits.buildingName),
    ('unit', a.unit, AddressLimits.unit),
    ('floor', a.floor, AddressLimits.floor),
    ('label', a.label, AddressLimits.label),
    ('accessNotes', a.accessNotes, AddressLimits.accessNotes),
  ]) {
    if (v.trim().length > n) errors[k] = long(n);
  }
  return errors;
}
