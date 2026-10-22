import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/data/models/category_model.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/data/models/get_offer_model.dart';
import 'package:Cleany/features/home/data/models/get_regions_model.dart';
import 'package:dio/dio.dart';
import 'package:Cleany/features/home/data/data_source/home_data_source.dart';
import 'package:Cleany/features/home/domain/repositories/home_repo.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failure.dart';

class HomeRepoImp extends HomeRepo {
  final HomeDataSource homeDataSource;

  HomeRepoImp({required this.homeDataSource});

  @override
  Future<Either<Failure, List<GetCategories>>> getCategories({String? search}) async {
    try {
      final res = await homeDataSource.getCategories(search: search);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, List<GetCompanies>>> getCompanies() async {
    try {
      final res = await homeDataSource.getCompanies();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, GetCategoryDetails>> getCategoryDetails(
      int categoryId,
      {int? regionId, String? search}) async {
    try {
      final res = await homeDataSource.getCategoryDetails(
        categoryId,
        regionId: regionId,
        search: search,
      );
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }


    @override
  Future<Either<Failure, GetCompanies>> getCompanyDetails(
      int companyId) async {
    try {
      final res = await homeDataSource.getCompanyDetails(companyId);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }


   @override
  Future<Either<Failure, List<GetAvailableSlotsByComapny>>> getAvailableSolts(int companyId) async {
    try {
      final res = await homeDataSource.getAvailableSolts(companyId);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }
 

    @override
  Future<Either<Failure, List<GetOfferModel>>> getOffer(int categoryId) async {
    try {
      final res = await homeDataSource.getOffer(categoryId);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }


    @override
  Future<Either<Failure, List<GetRegionsModel>>> getRegions() async {
    try {
      final res = await homeDataSource.getRegions();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }
}
