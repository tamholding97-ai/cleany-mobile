import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/favourites/data/models/favourite_company_model.dart';
import 'package:fpdart/fpdart.dart';

abstract class FavouritesRepo {
  Future<Either<Failure, List<FavouriteCompany>>> getFavourites();
  Future<Either<Failure, String>> toggleFavourite(int companyId);
}
