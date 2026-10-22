import 'package:Cleany/core/service/local_data_manager.dart';
import 'package:Cleany/features/favourites/data/models/favourite_company_model.dart';
import 'package:Cleany/features/favourites/domain/use_cases/favourites_use_cases.dart';
import 'package:Cleany/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fetchFavouritesProvider =
    FutureProvider.autoDispose<List<FavouriteCompany>>((ref) async {
  final token = dataManager.getToken()?.toString().trim();
  if (token == null || token.isEmpty) return [];
  final res = await getIt<FetchFavouritesUseCase>().call();
  return res.fold((l) => throw l, (r) => r);
});
