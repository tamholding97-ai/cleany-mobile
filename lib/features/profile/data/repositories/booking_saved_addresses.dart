import '../../../booking/data/repositories/api_address_repository.dart';
import '../../../../core/utils/i18n.dart';
import '../../../booking/domain/kit/booking_areas.dart';
import '../../../booking/domain/repositories/address_repository.dart';
import '../../domain/entities/account_entities.dart';
import '../../domain/repositories/account_repository.dart';

/// `/profile/addresses` reading the booking feature's addresses.
class BookingSavedAddresses implements SavedAddressesSource {
  BookingSavedAddresses(this._repo);

  final AddressRepository _repo;

  @override
  Stream<void> get changes => _repo.changes;

  @override
  Future<List<SavedAddress>> list() async {
    // The last read failed (offline): read again, and fail if it still
    // does, so the page shows the error, not "No saved addresses".
    final repo = _repo;
    if (repo.loadError != null && repo is ApiAddressRepository) {
      await repo.refresh();
      if (_repo.loadError case final e?) throw e;
    }
    return _addresses();
  }

  List<SavedAddress> _addresses() => [
    for (final a in _repo.list())
      SavedAddress(
        id: a.id ?? '',
        kind: a.kind,
        label: a.label,
        propertyType: a.propertyType,
        area: serviceAreaById(a.area)?.name ?? const Bilingual('', ''),
        zone: a.zone,
        street: a.street,
        building: a.building,
        buildingName: a.buildingName,
        unit: a.unit,
        isDefault: a.isDefault,
        accessNotes: a.accessNotes,
      ),
  ];
}
