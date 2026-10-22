import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/data/models/category_model.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/data/models/get_offer_model.dart';
import 'package:Cleany/features/home/data/models/get_regions_model.dart';
import 'package:Cleany/features/home/domain/repositories/home_repo.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';

class FetchCategoriesParams {
  const FetchCategoriesParams({this.search});

  /// When null or empty, loads all categories (same as home list).
  final String? search;
}

class FetchCategoriesUseCase
    extends UseCaseParam<List<GetCategories>, FetchCategoriesParams> {
  final HomeRepo homeRepo;

  FetchCategoriesUseCase({required this.homeRepo});

  @override
  Future<Either<Failure, List<GetCategories>>> call(
    FetchCategoriesParams params,
  ) async {
    return homeRepo.getCategories(search: params.search);
  }
}



class FetchCompaniesUseCase extends UseCaseNoParam<List<GetCompanies>> {
  final HomeRepo homeRepo;

  FetchCompaniesUseCase({required this.homeRepo});

  @override
  Future<Either<Failure, List<GetCompanies>>> call([void param]) async {
    final res = await homeRepo.getCompanies();
    return res;
  }
}

class CategoryDetailsParams {
  const CategoryDetailsParams({
    required this.categoryId,
    this.regionId,
    this.search,
  });

  final int categoryId;
  final int? regionId;
  /// Filters companies on `GET categories/{id}?search=…`.
  final String? search;
}

class FetchCategoryDetailsUseCase
    extends UseCaseParam<GetCategoryDetails, CategoryDetailsParams> {
  final HomeRepo homeRepo;

  FetchCategoryDetailsUseCase({required this.homeRepo});

  @override
  Future<Either<Failure, GetCategoryDetails>> call(
      CategoryDetailsParams params) async {
    final res = await homeRepo.getCategoryDetails(
      params.categoryId,
      regionId: params.regionId,
      search: params.search,
    );
    return res;
  }
}


class FetchCompanyDetailsUseCase extends UseCaseParam<GetCompanies , int> {
  final HomeRepo homeRepo;

  FetchCompanyDetailsUseCase({required this.homeRepo});

  @override
  Future<Either<Failure, GetCompanies>> call(int companyId) async {
    final res = await homeRepo.getCompanyDetails(companyId);
    return res;
  }
}

class FetchAvaiableSlots extends UseCaseParam<List<GetAvailableSlotsByComapny> , int> {
  final HomeRepo homeRepo;

  FetchAvaiableSlots({required this.homeRepo});

  @override
  Future<Either<Failure, List<GetAvailableSlotsByComapny>>> call(int companyId) async {
    final res = await homeRepo.getAvailableSolts(companyId);
    return res;
  }
}

class FetchOfferUseCase extends UseCaseParam<List<GetOfferModel> , int> {
  final HomeRepo homeRepo;

  FetchOfferUseCase({required this.homeRepo});

  @override
  Future<Either<Failure, List<GetOfferModel>>> call(int categoryId) async {
    final res = await homeRepo.getOffer(categoryId);
    return res;
  }
}


class FetchRegionsUseCase extends UseCaseNoParam<List<GetRegionsModel>> {
  final HomeRepo homeRepo;

  FetchRegionsUseCase({required this.homeRepo});

  @override
  Future<Either<Failure, List<GetRegionsModel>>> call([void param]) async {
    final res = await homeRepo.getRegions();
    return res;
  }
}