import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/data/models/category_model.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/data/models/get_offer_model.dart';
import 'package:Cleany/features/home/data/models/get_regions_model.dart';
import '../../../../core/service/webservice/dio_helper.dart';

abstract class HomeDataSource {
  Future<List<GetCategories>> getCategories({String? search});
  Future<GetCategoryDetails> getCategoryDetails(int categoryId,
      {int? regionId, String? search});
  Future<List<GetCompanies>> getCompanies();
  Future<GetCompanies> getCompanyDetails(int companyId);
  Future<List<GetAvailableSlotsByComapny>> getAvailableSolts(int companyId);
  Future<List<GetOfferModel>> getOffer(int categoryId);
  Future<List<GetRegionsModel>> getRegions();
}

class HomeDataSourceImp extends HomeDataSource {
  final ApiService apiService;

  HomeDataSourceImp({required this.apiService});

  @override
  Future<List<GetCategories>> getCategories({String? search}) async {
    final q = search?.trim();
    final res = await apiService.get(
      url: ApiPath.categories,
      queryParameters:
          q != null && q.isNotEmpty ? <String, dynamic>{'search': q} : null,
      returnDataOnly: false,
    );
    final list = res['data'] as List<dynamic>;
    return list.map((e) => GetCategories.fromJson(e)).toList();
  }

  @override
  Future<List<GetCompanies>> getCompanies() async {
    final res = await apiService.get(
      url: ApiPath.companies,
      returnDataOnly: false);
    final list = res["data"] as List<dynamic>;
    return list.map((e) => GetCompanies.fromJson(e)).toList();
  }



  @override
  Future<GetCategoryDetails> getCategoryDetails(int categoryId,
      {int? regionId, String? search}) async {
    final qp = <String, dynamic>{};
    if (regionId != null) qp['region_id'] = regionId;
    final s = search?.trim();
    if (s != null && s.isNotEmpty) qp['search'] = s;

    final res = await apiService.get<Map<String, dynamic>>(
      url: '${ApiPath.categories}/$categoryId',
      queryParameters: qp.isEmpty ? null : qp,
    );
    return GetCategoryDetails.fromJson(Map<String, dynamic>.from(res));
  }


  @override
  Future<GetCompanies> getCompanyDetails(int companyId) async {
    final res = await apiService.get<Map<String, dynamic>>(
      url: '${ApiPath.companies}/$companyId',
      returnDataOnly: true,
    );
    return GetCompanies.fromJson(Map<String, dynamic>.from(res));
  }



   @override
  Future<List<GetAvailableSlotsByComapny>> getAvailableSolts(int companyId) async {
    final res = await apiService.get(
      url: '${ApiPath.companies}/$companyId/available-slots',
      returnDataOnly: false);
    final list = res["data"] as List<dynamic>;
    return list.map((e) => GetAvailableSlotsByComapny.fromJson(e)).toList();
  }


  @override
  Future<List<GetOfferModel>> getOffer(int categoryId) async {
    final res = await apiService.get(
      url: ApiPath.offer,
      // queryParameters: {'category_id': categoryId},
      returnDataOnly: false);
    final list = res["data"] as List<dynamic>;
    return list.map((e) => GetOfferModel.fromJson(e)).toList();
  }


    @override
  Future<List<GetRegionsModel>> getRegions() async {
    final res = await apiService.get(
      url: ApiPath.regions,
      returnDataOnly: false);
    final list = res["data"] as List<dynamic>;
    return list.map((e) => GetRegionsModel.fromJson(e)).toList();
  }
}
