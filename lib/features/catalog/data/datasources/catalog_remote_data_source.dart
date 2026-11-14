import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/paged.dart';

typedef Json = Map<String, dynamic>;

/// The public catalogue: `GET /catalog`, `/catalog/{category}`,
/// `/companies`, `/companies/{id}` and `/availability`. Raw JSON: the
/// repository maps it onto the app's entities.
class CatalogRemoteDataSource {
  CatalogRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// No sign-in needed; a stale token mustn't make them fail.
  static final _public = Options(extra: {'skipAuth': true});

  static Json _obj(dynamic json) => json as Json;

  /// The categories with their `types` and `providers` (one call),
  /// `families`, `featured`, `booking` (hours, windows, estimate, policy)
  /// and `discounts` (guide §4.10).
  Future<Json> catalog() => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.catalog,
      queryParameters: const {'include': 'types,providers'},
      options: _public,
    ),
    fromJson: _obj,
  );

  /// `category`, its `types`, and `providers` with their services. Loaded
  /// in the background: not recorded as viewed.
  Future<Json> category(String key) => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.catalogCategory(key),
      queryParameters: const {'record': 'false'},
      options: _public,
    ),
    fromJson: _obj,
  );

  /// The booking form: steps, each family's fields with `required` and
  /// `when`, `conditions`, labels, options, limits and texts (guide §4.11).
  Future<Json> bookingForm() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.bookingForm, options: _public),
    fromJson: _obj,
  );

  /// One page of the partner companies.
  Future<Paged<Json>> companies({int page = 1, int pageSize = 50}) =>
      _dioClient.unwrapPaged(
        () => _dioClient.get(
          ApiEndpoints.companies,
          queryParameters: {'page': page, 'pageSize': pageSize},
          options: _public,
        ),
        item: (json) => json,
      );

  /// Every partner company, page after page.
  Future<List<Json>> allCompanies() async {
    final out = <Json>[];
    for (var page = 1; page <= 20; page++) {
      final p = await companies(page: page);
      out.addAll(p.items);
      if (!p.hasMore) break;
    }
    return out;
  }

  /// `company` (with `about`, `website`), `materialsPerHour`, `categories`.
  Future<Json> company(String id, {bool record = false}) => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.company(id),
      queryParameters: record ? null : const {'record': 'false'},
      options: _public,
    ),
    fromJson: _obj,
  );

  /// `days` (each with its `windows`) and `next` (the next free ones).
  /// [companyId] null is Cleany's own team.
  Future<Json> availability({
    String? companyId,
    required List<String> types,
    num? hours,
    int? teamSize,
    String? from,
    int? days,
  }) => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.availability,
      queryParameters: {
        'company': ?companyId,
        if (types.isNotEmpty) 'types': types.join(','),
        'hours': ?hours,
        'teamSize': ?teamSize,
        'from': ?from,
        'days': ?days,
      },
      options: _public,
    ),
    fromJson: _obj,
  );

  /// What the dashboard sets for Home: `categories` (order, `visible`),
  /// `nextAvailable` and `shop`.
  Future<Json> appConfig() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.appConfig, options: _public),
    fromJson: _obj,
  );

  /// `average`, `count`, `spread` and a page of published `items`.
  Future<Json> companyReviews(
    String id, {
    int page = 1,
    int pageSize = 20,
    String sort = 'newest',
  }) => _dioClient.unwrap(
    () => _dioClient.get(
      ApiEndpoints.companyReviews(id),
      queryParameters: {'page': page, 'pageSize': pageSize, 'sort': sort},
      options: _public,
    ),
    fromJson: _obj,
  );
}
