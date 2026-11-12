import '../../../../core/network/api_result.dart';
import '../entities/catalog.dart';
import '../entities/catalog_entities.dart';
import '../entities/dashboard_config.dart';
import '../entities/kit_entities.dart';
import '../repositories/catalog_repository.dart';

class GetCatalogUseCase {
  const GetCatalogUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<Catalog>> call() => _repository.getCatalog();
}

class GetDashboardConfigUseCase {
  const GetDashboardConfigUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<DashboardConfig>> call() => _repository.getDashboardConfig();
}

class GetCompanyReviewsUseCase {
  const GetCompanyReviewsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<List<CompanyReview>>> call(String companyId) =>
      _repository.getReviews(companyId);
}

class GetNextWindowsUseCase {
  const GetNextWindowsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<List<FreeWindow>>> call({
    required String category,
    String? type,
    int aheadDays = 3,
  }) => _repository.getNextWindows(
    category: category,
    type: type,
    aheadDays: aheadDays,
  );
}

class GetEarliestWindowUseCase {
  const GetEarliestWindowUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<EarliestWindow?>> call(String serviceId) =>
      _repository.getEarliestWindow(serviceId);
}
