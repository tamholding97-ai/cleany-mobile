import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:Cleany/features/address/data/models/saved_address_model.dart';
import 'package:dio/dio.dart';

abstract class AddressRemoteDataSource {
  Future<List<SavedAddressModel>> fetchAddresses();
  Future<SavedAddressModel> createAddress(Map<String, String> fields);
}

class AddressRemoteDataSourceImpl implements AddressRemoteDataSource {
  AddressRemoteDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<List<SavedAddressModel>> fetchAddresses() async {
    final res = await apiService.get<Map<String, dynamic>>(
      url: ApiPath.addresses,
      returnDataOnly: false,
    );
    final raw = res['data'];
    if (raw is! List) return [];
    return raw
        .map((e) => SavedAddressModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ))
        .toList();
  }

  @override
  Future<SavedAddressModel> createAddress(Map<String, String> fields) async {
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.addresses,
      requestBody: fields,
      returnDataOnly: false,
      additionalHeaders: {
        Headers.contentTypeHeader: Headers.formUrlEncodedContentType,
      },
    );
    final data = res['data'];
    if (data is! Map) {
      throw StateError('Invalid create address response');
    }
    return SavedAddressModel.fromJson(Map<String, dynamic>.from(data));
  }
}
