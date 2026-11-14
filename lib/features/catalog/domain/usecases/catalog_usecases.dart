import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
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

  Future<ApiResult<Paged<CompanyReview>>> call(
    String companyId, {
    int page = 1,
    int pageSize = 20,
  }) => _repository.getReviews(companyId, page: page, pageSize: pageSize);
}

class GetNextWindowsUseCase {
  const GetNextWindowsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<List<FreeWindow>>> call({
    required String category,
    String? type,
    required int aheadDays,
    required int max,
  }) => _repository.getNextWindows(
    category: category,
    type: type,
    aheadDays: aheadDays,
    max: max,
  );
}

class GetEarliestWindowUseCase {
  const GetEarliestWindowUseCase(this._repository);

  final CatalogRepository _repository;

  Future<ApiResult<EarliestWindow?>> call(String serviceId) =>
      _repository.getEarliestWindow(serviceId);
}
