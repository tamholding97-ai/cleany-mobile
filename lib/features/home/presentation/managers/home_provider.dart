import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/features/home/data/models/category_model.dart';
import 'package:Cleany/features/home/data/models/company_model.dart';
import 'package:Cleany/features/home/data/models/get_category_details.dart';
import 'package:Cleany/features/home/data/models/get_offer_model.dart';
import 'package:Cleany/features/home/data/models/get_regions_model.dart';
import 'package:Cleany/features/home/domain/use_case/home_use_case.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';

/// Cache key for [fetchCategoryDetailsProvider] (category + optional company search).
@immutable
class CategoryDetailsQuery {
  const CategoryDetailsQuery({required this.categoryId, this.search});

  final int categoryId;
  final String? search;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryDetailsQuery &&
          other.categoryId == categoryId &&
          other.search == search;

  @override
  int get hashCode => Object.hash(categoryId, search);
}

/// User-selected region, shared by [GeneralAppBar] on home, category companies, etc.
/// Updates only when the user picks a region from the sheet.
class SelectedRegion {
  const SelectedRegion({this.id, required this.name});

  final int? id;
  final String name;
}

final selectedRegionProvider = StateProvider<SelectedRegion?>((ref) => null);

final fetchCategoriesProvider = FutureProvider.autoDispose<List<GetCategories>>((ref) async {
  final categories = await getIt<FetchCategoriesUseCase>().call(
    const FetchCategoriesParams(),
  );

  return categories.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});

/// Categories from `GET categories?search=…` (debounced query should be passed as [family] argument).
final searchCategoriesProvider =
    FutureProvider.autoDispose.family<List<GetCategories>, String>((ref, query) async {
  final q = query.trim();
  if (q.isEmpty) {
    return [];
  }
  final res = await getIt<FetchCategoriesUseCase>().call(
    FetchCategoriesParams(search: q),
  );
  return res.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});


final fetchCompaniesProvider = FutureProvider.autoDispose<List<GetCompanies>>((ref) async {
  final companies = await getIt<FetchCompaniesUseCase>().call();

  return companies.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});


final fetchCategoryDetailsProvider =
    FutureProvider.autoDispose.family<GetCategoryDetails, CategoryDetailsQuery>(
        (ref, query) async {
  final region = ref.watch(selectedRegionProvider);
  final categoryDetails = await getIt<FetchCategoryDetailsUseCase>().call(
    CategoryDetailsParams(
      categoryId: query.categoryId,
      regionId: region?.id,
      search: query.search,
    ),
  );

  return categoryDetails.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});


final fetchCompanyDetailsProvider = FutureProvider.autoDispose.family<GetCompanies, int>((ref, companyId) async {
  final companyDetails = await getIt<FetchCompanyDetailsUseCase>().call(companyId);

  return companyDetails.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});


final fetchAvailableSlotsProvider = FutureProvider.autoDispose.family<List<GetAvailableSlotsByComapny>, int>((ref, companyId) async {
  final availableSlots = await getIt<FetchAvaiableSlots>().call(companyId);

  return availableSlots.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});


final fetchofferProvider = FutureProvider.autoDispose.family<List<GetOfferModel>, int>((ref, categoryId) async {
  final offers = await getIt<FetchOfferUseCase>().call(categoryId);

  return offers.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});



final fetchRegionsProvider = FutureProvider.autoDispose<List<GetRegionsModel>>((ref) async {
  final companies = await getIt<FetchRegionsUseCase>().call();

  return companies.fold((l) {
    throw l;
  }, (r) {
    return r;
  });
});