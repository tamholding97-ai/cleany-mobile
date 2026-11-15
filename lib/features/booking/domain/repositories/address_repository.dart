import '../../../../core/network/api_result.dart';
import '../../../../core/utils/reloadable.dart';
import '../entities/booking_entities.dart';

/// The customer's saved addresses, for any feature that needs them.
/// Reads are synchronous, like the prototype's `addresses.list()`.
abstract class AddressRepository implements Reloadable {
  /// Fires after any change.
  Stream<void> get changes;

  /// Default first. Empty for a guest.
  List<SavedAddress> list();

  SavedAddress? get(String id);

  /// Returns the address's id. Field errors come as a
  /// `ValidationException`.
  Future<ApiResult<String>> save(SavedAddress address);

  Future<ApiResult<void>> remove(String id);

  void setDefault(String id);
}
