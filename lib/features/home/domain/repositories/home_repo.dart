import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/data/models/category_model.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/data/models/get_offer_model.dart';
import 'package:Cleany/features/home/data/models/get_regions_model.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';

abstract class HomeRepo {
  Future<Either<Failure, List<GetCategories>>> getCategories({String? search});
  Future<Either<Failure, List<GetCompanies>>> getCompanies();
  Future<Either<Failure, GetCategoryDetails>> getCategoryDetails(int categoryId,
      {int? regionId, String? search});
  Future<Either<Failure, GetCompanies>> getCompanyDetails(int companyId);
  Future<Either<Failure, List<GetAvailableSlotsByComapny>>> getAvailableSolts(int companyId);
  Future<Either<Failure, List<GetOfferModel>>> getOffer(int categoryId);
  Future<Either<Failure, List<GetRegionsModel>>> getRegions();
}