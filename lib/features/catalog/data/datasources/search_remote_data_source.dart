import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

/// The Search screen's server side (`/search/*`): recent searches (per
/// customer, or per install with `X-Device-Id`), popular and trending.
/// The results themselves are matched in the app, over the catalogue and
/// the Shop it already holds.
class SearchRemoteDataSource {
  SearchRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// `recent`, `popular`, `trending`, `recentlyViewed`, `categories`,
  /// `shopOpen`.
  Future<Map<String, dynamic>> home() => _dioClient.unwrap(
    () => _dioClient.get(ApiEndpoints.searchHome),
    fromJson: _map,
  );

  /// Runs a search so the server keeps it in Recent searches (and counts
  /// it for trending); only the totals are asked for.
  Future<void> record(String q) => _dioClient.unwrapVoid(
    () => _dioClient.get(
      ApiEndpoints.search,
      queryParameters: {'q': q, 'type': 'all', 'pageSize': 1},
    ),
  );

  Future<void> clearRecent() =>
      _dioClient.unwrapVoid(() => _dioClient.delete(ApiEndpoints.searchRecent));

  Future<void> removeRecent(String id) => _dioClient.unwrapVoid(
    () => _dioClient.delete(ApiEndpoints.searchRecentOne(id)),
  );
}

/// The Search screen's chips from `GET /search/home`.
class SearchHome {
  const SearchHome({
    this.recent = const [],
    this.popular = const [],
    this.trending = const [],
  });

  final List<({String id, String query})> recent;
  final List<String> popular, trending;
}

SearchHome searchHomeFromJson(Map<String, dynamic> j) => SearchHome(
  recent: [
    for (final r in j['recent'] is List ? j['recent'] as List : const [])
      if (_map(r)['query'] case final q? when '$q'.trim().isNotEmpty)
        (id: '${_map(r)['id']}', query: '$q'),
  ],
  popular: [
    for (final p in j['popular'] is List ? j['popular'] as List : const [])
      if ('$p'.trim().isNotEmpty) '$p',
  ],
  trending: [
    for (final t in j['trending'] is List ? j['trending'] as List : const [])
      if (_map(t)['query'] case final q? when '$q'.trim().isNotEmpty) '$q',
  ],
);
