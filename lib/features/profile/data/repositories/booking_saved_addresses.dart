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
  Future<List<SavedAddress>> list() async => [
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
