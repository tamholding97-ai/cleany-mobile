import '../../../../core/network/api_result.dart';
import '../entities/catalog.dart';
import '../entities/catalog_activity.dart';
import '../entities/catalog_entities.dart';
import '../entities/dashboard_config.dart';
import '../entities/kit_entities.dart';

abstract class CatalogRepository {
  Future<ApiResult<Catalog>> getCatalog();

  /// `appConfig.get()`, normalised.
  Future<ApiResult<DashboardConfig>> getDashboardConfig();

  /// `companies.reviews`.
  Future<ApiResult<List<CompanyReview>>> getReviews(String companyId);

  /// `form.nextWindows`: up to [max] open times of day from today to
  /// [aheadDays] ahead for one service.
  Future<ApiResult<List<FreeWindow>>> getNextWindows({
    required String category,
    String? type,
    String providerId = 'cleany',
    int aheadDays = 3,
    int max = 4,
  });

  /// `earliestWindow` for one of Cleany's services.
  Future<ApiResult<EarliestWindow?>> getEarliestWindow(String serviceId);
}

/// Per-customer memory of what they looked at and searched for. Local, not
/// a server call, so plain and synchronous.
abstract class ActivityStore {
  CatalogActivity read(String owner);

  void write(String owner, CatalogActivity activity);
}
