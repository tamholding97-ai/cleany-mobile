import '../../../../core/network/api_result.dart';
import '../entities/booking_entities.dart';

/// The customer's saved addresses, for any feature that needs them.
/// Reads are synchronous, like the prototype's `addresses.list()`.
abstract class AddressRepository {
  /// Fires after any change.
  Stream<void> get changes;

  /// Default first. Empty for a guest.
  List<SavedAddress> list();

  SavedAddress? get(String id);

  /// Why the list couldn't be read (offline), while nothing is known;
  /// null once it has been.
  Object? get loadError;

  /// Returns the address's id. Field errors come as a
  /// `ValidationException`.
  Future<ApiResult<String>> save(SavedAddress address);

  Future<ApiResult<void>> remove(String id);

  void setDefault(String id);
}
