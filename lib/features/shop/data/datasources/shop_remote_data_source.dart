import 'package:dio/dio.dart' show Options;

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

/// Cleany Shop (`/shop/*`). Replies stay JSON: [ApiShopRepository] maps
/// them. The cart works for a guest too (`X-Device-Id` from
/// `AppHeadersInterceptor`); orders need the Bearer token.
class ShopRemoteDataSource {
  ShopRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  static final _public = Options(extra: {'skipAuth': true});

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
    Options? options,
  }) => _dioClient.unwrap(
    () => _dioClient.get(path, queryParameters: query, options: options),
    fromJson: _map,
  );

  Future<Map<String, dynamic>> _post(
    String path, {
    Object? data,
    Options? options,
  }) => _dioClient.unwrap(
    () => _dioClient.post(path, data: data ?? const {}, options: options),
    fromJson: _map,
  );

  /// `GET /shop`, every page (100 a page): `open`, `categories`,
  /// `products`, `settings`.
  Future<Map<String, dynamic>> catalog() async {
    final first = await _get(
      ApiEndpoints.shop,
      query: {'pageSize': 100},
      options: _public,
    );
    final products = [...(first['products'] as List? ?? const [])];
    final pages = first['pages'] is num ? (first['pages'] as num).toInt() : 1;
    for (var page = 2; page <= pages && page <= 10; page++) {
      final next = await _get(
        ApiEndpoints.shop,
        query: {'pageSize': 100, 'page': page},
        options: _public,
      );
      products.addAll(next['products'] as List? ?? const []);
    }
    return {...first, 'products': products};
  }

  /// `GET /shop?category=` (or `bestSeller=true`): one category's
  /// products, read from the server each time a category opens.
  Future<Map<String, dynamic>> categoryProducts({
    String? category,
    bool bestSeller = false,
  }) => _get(
    ApiEndpoints.shop,
    query: {
      'pageSize': 100,
      'category': ?category,
      if (bestSeller) 'bestSeller': true,
    },
    options: _public,
  );

  Future<Map<String, dynamic>> product(String id) =>
      _get(ApiEndpoints.shopProduct(id), options: _public);

  Future<Map<String, dynamic>> cart() => _get(ApiEndpoints.shopCart);

  /// 0 takes the product out.
  Future<Map<String, dynamic>> setQty(String productId, int qty) =>
      _post(ApiEndpoints.shopCart, data: {'productId': productId, 'qty': qty});

  Future<Map<String, dynamic>> delivery() => _get(ApiEndpoints.shopDelivery);

  /// [delivery]: `{type: window, day, slot}` · `{type: standard}` ·
  /// `{type: visit, bookingId}`.
  Future<Map<String, dynamic>> quote(Map<String, dynamic> delivery) =>
      _post(ApiEndpoints.shopQuote, data: {'delivery': delivery});

  /// The same [idempotencyKey] answers the first order again.
  Future<Map<String, dynamic>> place(
    Map<String, dynamic> body, {
    required String idempotencyKey,
  }) => _post(
    ApiEndpoints.shopOrders,
    data: body,
    options: Options(headers: {'Idempotency-Key': idempotencyKey}),
  );

  /// The first [pageSize] orders, newest first.
  Future<List<Map<String, dynamic>>> orders({int pageSize = 50}) async {
    final page = await _dioClient.unwrapPaged(
      () => _dioClient.get(
        ApiEndpoints.shopOrders,
        queryParameters: {'pageSize': pageSize},
      ),
      item: (j) => j,
    );
    return page.items;
  }

  Future<Map<String, dynamic>> order(String id) =>
      _get(ApiEndpoints.shopOrder(id));

  /// `status`, `tracking` (phase, eta, progress) and the `driver`.
  Future<Map<String, dynamic>> track(String id) =>
      _get(ApiEndpoints.shopOrderTrack(id));

  Future<Map<String, dynamic>> cancel(String id) =>
      _post(ApiEndpoints.shopOrderCancel(id));

  /// `added`, `skipped` and the `cart`.
  Future<Map<String, dynamic>> buyAgain(String id) =>
      _post(ApiEndpoints.shopOrderBuyAgain(id));
}
