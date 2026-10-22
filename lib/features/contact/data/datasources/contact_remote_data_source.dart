import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:dio/dio.dart';

import '../models/app_contact_channels_model.dart';

abstract class ContactRemoteDataSource {
  Future<AppContactChannelsModel> fetchContactChannels();
}

class ContactRemoteDataSourceImpl implements ContactRemoteDataSource {
  ContactRemoteDataSourceImpl({required ApiService apiService})
      : _api = apiService;

  final ApiService _api;

  @override
  Future<AppContactChannelsModel> fetchContactChannels() async {
    try {
      final res = await _api.get(
        url: ApiPath.contact,
        skipAuth: true,
        returnDataOnly: false,
      );
      return AppContactChannelsModel.fromResponse(res);
    } on DioException catch (e) {
      if (_isGetNotSupported(e)) {
        return AppContactChannelsModel.fallback();
      }
      rethrow;
    }
  }

  bool _isGetNotSupported(DioException e) {
    if (e.response?.statusCode == 405) return true;
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message']?.toString() ?? '';
      if (msg.contains('GET method is not supported') &&
          msg.toLowerCase().contains('contact')) {
        return true;
      }
    }
    return false;
  }
}
