import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

/// The customer's saved addresses (`/addresses`, Bearer).
class AddressRemoteDataSource {
  AddressRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// The default first.
  Future<List<Map<String, dynamic>>> list() async {
    final page = await _dioClient.unwrapPaged(
      () => _dioClient.get(ApiEndpoints.addresses),
      item: (j) => j,
    );
    return page.items;
  }

  /// Answers `{id, isDefault}`.
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) =>
      _dioClient.unwrap(
        () => _dioClient.post(ApiEndpoints.addresses, data: body),
        fromJson: _map,
      );

  /// Any of the fields; `isDefault: true` makes it the default.
  Future<Map<String, dynamic>> update(String id, Map<String, dynamic> body) =>
      _dioClient.unwrap(
        () => _dioClient.patch(ApiEndpoints.address(id), data: body),
        fromJson: _map,
      );

  Future<void> delete(String id) =>
      _dioClient.unwrapVoid(() => _dioClient.delete(ApiEndpoints.address(id)));
}
