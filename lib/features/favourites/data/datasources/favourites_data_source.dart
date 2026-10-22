import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:Cleany/features/favourites/data/models/favourite_company_model.dart';
import 'package:dio/dio.dart';

abstract class FavouritesDataSource {
  Future<List<FavouriteCompany>> getFavourites();
  Future<String> toggleFavourite(int companyId);
}

class FavouritesDataSourceImpl implements FavouritesDataSource {
  FavouritesDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<List<FavouriteCompany>> getFavourites() async {
    final res = await apiService.get<Map<String, dynamic>>(
      url: ApiPath.favourites,
      returnDataOnly: false,
    );
    final raw = res['data'];
    if (raw is! List) return [];
    return raw
        .map((e) => FavouriteCompany.fromJson(
              Map<String, dynamic>.from(e as Map),
            ))
        .toList();
  }

  @override
  Future<String> toggleFavourite(int companyId) async {
    final fd = FormData.fromMap(<String, dynamic>{
      'company': companyId.toString(),
    });
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.favouritesToggle,
      requestBody: fd,
      returnDataOnly: false,
    );
    return (res['message'] ?? '').toString();
  }
}
