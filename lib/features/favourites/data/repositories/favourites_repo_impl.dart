import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/favourites/data/datasources/favourites_data_source.dart';
import 'package:Cleany/features/favourites/data/models/favourite_company_model.dart';
import 'package:Cleany/features/favourites/domain/repositories/favourites_repo.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

class FavouritesRepoImpl implements FavouritesRepo {
  FavouritesRepoImpl({required this.dataSource});

  final FavouritesDataSource dataSource;

  @override
  Future<Either<Failure, List<FavouriteCompany>>> getFavourites() async {
    try {
      final list = await dataSource.getFavourites();
      return Right(list);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, String>> toggleFavourite(int companyId) async {
    try {
      final msg = await dataSource.toggleFavourite(companyId);
      return Right(msg);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }
}
