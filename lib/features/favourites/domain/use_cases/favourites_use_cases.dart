import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/core/use_cases/use_case.dart';
import 'package:Cleany/features/favourites/data/models/favourite_company_model.dart';
import 'package:Cleany/features/favourites/domain/repositories/favourites_repo.dart';
import 'package:fpdart/fpdart.dart';

class FetchFavouritesUseCase extends UseCaseNoParam<List<FavouriteCompany>> {
  FetchFavouritesUseCase({required this.repo});

  final FavouritesRepo repo;

  @override
  Future<Either<Failure, List<FavouriteCompany>>> call() {
    return repo.getFavourites();
  }
}

class ToggleFavouriteUseCase extends UseCaseParam<String, int> {
  ToggleFavouriteUseCase({required this.repo});

  final FavouritesRepo repo;

  @override
  Future<Either<Failure, String>> call(int companyId) {
    return repo.toggleFavourite(companyId);
  }
}
