import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../data/datasources/catalog_remote_data_source.dart';
import '../../data/repositories/api_catalog_repository.dart';
import '../../data/repositories/sample_catalog_repository.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_activity.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/entities/dashboard_config.dart';
import '../../domain/entities/kit_entities.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/services/catalog_search.dart';
import '../../domain/usecases/catalog_usecases.dart';

/// The API's catalogue, or the sample's (`SAMPLE_DATA`).
final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ref.watch(appConfigProvider).useSampleData
      ? SampleCatalogRepository(
          isSampleCustomer: () async =>
              ref.mounted &&
              (await ref.read(currentUserProvider.future))?.id == '1',
        )
      : ApiCatalogRepository(
          CatalogRemoteDataSource(ref.watch(dioClientProvider)),
        ),
);

final activityStoreProvider = Provider<ActivityStore>(
  (ref) => SampleActivityStore(),
);

final getCatalogUseCaseProvider = Provider<GetCatalogUseCase>(
  (ref) => GetCatalogUseCase(ref.watch(catalogRepositoryProvider)),
);

final getDashboardConfigUseCaseProvider = Provider<GetDashboardConfigUseCase>(
  (ref) => GetDashboardConfigUseCase(ref.watch(catalogRepositoryProvider)),
);

final getCompanyReviewsUseCaseProvider = Provider<GetCompanyReviewsUseCase>(
  (ref) => GetCompanyReviewsUseCase(ref.watch(catalogRepositoryProvider)),
);

final getNextWindowsUseCaseProvider = Provider<GetNextWindowsUseCase>(
  (ref) => GetNextWindowsUseCase(ref.watch(catalogRepositoryProvider)),
);

final getEarliestWindowUseCaseProvider = Provider<GetEarliestWindowUseCase>(
  (ref) => GetEarliestWindowUseCase(ref.watch(catalogRepositoryProvider)),
);

T _orThrow<T>(dynamic result) =>
    result.when(success: (T data) => data, error: (e) => throw e as Object);

/// The whole catalogue, loaded once.
final catalogProvider = FutureProvider<Catalog>((ref) async {
  final result = await ref.watch(getCatalogUseCaseProvider).call();
  return _orThrow<Catalog>(result);
});

/// What the dashboard controls: the Home categories, the pop-up, the Shop.
final dashboardConfigProvider = FutureProvider<DashboardConfig>((ref) async {
  final result = await ref.watch(getDashboardConfigUseCaseProvider).call();
  return _orThrow<DashboardConfig>(result);
});

final catalogSearchProvider = FutureProvider<CatalogSearch>(
  (ref) async => CatalogSearch(await ref.watch(catalogProvider.future)),
);

final companyReviewsProvider =
    FutureProvider.family<List<CompanyReview>, String>((ref, id) async {
      final result = await ref.watch(getCompanyReviewsUseCaseProvider).call(id);
      return _orThrow<List<CompanyReview>>(result);
    });

final earliestWindowProvider = FutureProvider.family<EarliestWindow?, String>((
  ref,
  serviceId,
) async {
  final result = await ref
      .watch(getEarliestWindowUseCaseProvider)
      .call(serviceId);
  return _orThrow<EarliestWindow?>(result);
});

/// Whose activity this is: the member, or `guest`.
final activityOwnerProvider = Provider<String>((ref) {
  final id = ref.watch(currentUserProvider).value?.id;
  return id == null ? 'guest' : 'c:$id';
});

/// `activity`: the last service looked at, the pop-up's last showing and
/// recent searches. The clock is injectable for the tests.
final activityClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

class CatalogActivityController extends Notifier<CatalogActivity> {
  late String _owner;

  @override
  CatalogActivity build() {
    _owner = ref.watch(activityOwnerProvider);
    return ref.read(activityStoreProvider).read(_owner);
  }

  DateTime get _now => ref.read(activityClockProvider)();

  void _save(CatalogActivity next) {
    state = next;
    ref.read(activityStoreProvider).write(_owner, next);
  }

  /// `activity.viewed`.
  void viewed(String category, {String? type}) => _save(
    state.copyWith(
      viewed: ViewedService(category: category, type: type, at: _now),
    ),
  );

  /// `activity.shown`.
  void shown() => _save(state.copyWith(shownAt: _now, handledAt: _now));

  /// `activity.handled`.
  void handled() => _save(state.copyWith(handledAt: _now));

  /// `activity.searched`: at most eight, newest first, no duplicates.
  void searched(String query) {
    var text = query.trim();
    if (text.length > 60) text = text.substring(0, 60);
    if (text.length < 2) return;
    final lower = text.toLowerCase();
    _save(
      state.copyWith(
        searches: [
          text,
          ...state.searches.where((x) => x.toLowerCase() != lower),
        ].take(8).toList(),
      ),
    );
  }

  /// `activity.clearSearches`.
  void clearSearches() => _save(state.copyWith(searches: const []));
}

final catalogActivityProvider =
    NotifierProvider<CatalogActivityController, CatalogActivity>(
      CatalogActivityController.new,
    );

/// Home's search bar opens the Search tab with the keyboard up.
class SearchFocusRequest extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state++;
}

final searchFocusRequestProvider = NotifierProvider<SearchFocusRequest, int>(
  SearchFocusRequest.new,
);
