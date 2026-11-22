import 'package:dio/dio.dart' show Options;

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_envelope.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/paged.dart';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const <String, dynamic>{};

/// Cleany Shop (`/shop/*`). Replies stay JSON: [ApiShopRepository] maps
/// them. The cart works for a guest too (`X-Device-Id` from
/// `AppHeadersInterceptor`); orders need the Bearer token.
class ShopRemoteDataSource {
  ShopRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  /// The shop the per-shop calls name (`store`); null with one shop:
  /// nothing is sent, as before the shops.
  String? store;

  /// The cart's shop, for delivery, quote and the order.
  String? cartStore;

  /// `GET /shop/stores`: the shops (a plain list, or `{items}`).
  /// For [addressId]: per brand, the branch delivering there.
  Future<List<Map<String, dynamic>>> stores({String? addressId}) async {
    final list = await _dioClient.unwrap(
      () => _dioClient.get(
        ApiEndpoints.shopStores,
        queryParameters: {'addressId': ?addressId},
        // Its absence isn't an error to show: the Shop stays one shop.
        options: DioClient.silent(_public),
      ),
      fromJson: (v) => v is List
          ? v
          : (v is Map && v['items'] is List ? v['items'] as List : const []),
    );
    return [for (final s in list) _map(s)];
  }

  /// `GET /shop/search?q=&store=`.
  Future<Map<String, dynamic>> search(
    String q, {
    String? store,
    String? category,
  }) => _get(
    ApiEndpoints.shopSearch,
    query: {'q': q, 'store': ?store, 'category': ?category, 'pageSize': 30},
    options: DioClient.silent(_public),
  );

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
      query: {'pageSize': 100, 'store': ?store},
      options: _public,
    );
    final products = [...(first['products'] as List? ?? const [])];
    final pages = first['pages'] is num ? (first['pages'] as num).toInt() : 1;
    for (var page = 2; page <= pages && page <= 10; page++) {
      final next = await _get(
        ApiEndpoints.shop,
        query: {'pageSize': 100, 'page': page, 'store': ?store},
        options: _public,
      );
      products.addAll(next['products'] as List? ?? const []);
    }
    return {...first, 'products': products};
  }

  /// `GET /shop?category=` (or `bestSeller=true`): one category's
  /// products, read from the server each time a category opens — every
  /// page (100 a page, the API's most), as [catalog] does.
  Future<Map<String, dynamic>> categoryProducts({
    String? category,
    bool bestSeller = false,
    String? sort,
  }) async {
    Future<Map<String, dynamic>> page(int n) => _get(
      ApiEndpoints.shop,
      query: {
        'pageSize': 100,
        if (n > 1) 'page': n,
        'store': ?store,
        'sort': ?sort,
        'category': ?category,
        if (bestSeller) 'bestSeller': true,
      },
      options: _public,
    );
    final first = await page(1);
    final pages = first['pages'] is num ? (first['pages'] as num).toInt() : 1;
    if (pages <= 1) return first;
    final products = [...(first['products'] as List? ?? const [])];
    for (var n = 2; n <= pages && n <= 10; n++) {
      products.addAll((await page(n))['products'] as List? ?? const []);
    }
    return {...first, 'products': products};
  }

  Future<Map<String, dynamic>> product(String id) =>
      _get(ApiEndpoints.shopProduct(id), options: _public);

  Future<Map<String, dynamic>> cart() => _get(ApiEndpoints.shopCart);

  /// 0 takes the product out.
  /// [replace] empties a cart holding another shop's items first.
  Future<Map<String, dynamic>> setQty(
    String productId,
    int qty, {
    bool replace = false,
  }) => _post(
    ApiEndpoints.shopCart,
    data: {
      'productId': productId,
      'qty': qty,
      'store': ?store,
      if (replace) 'replace': true,
    },
  );

  Future<Map<String, dynamic>> delivery() => _get(
    ApiEndpoints.shopDelivery,
    query: cartStore == null ? null : {'store': cartStore},
  );

  /// [delivery]: `{type: window, day, slot}` · `{type: standard}` ·
  /// `{type: visit, bookingId}`.
  Future<Map<String, dynamic>> quote(Map<String, dynamic> delivery) =>
      // The checkout's price, read as it changes: its failure shows on the
      // page, never as a toast.
      _post(
        ApiEndpoints.shopQuote,
        data: {'delivery': delivery, 'store': ?cartStore},
        options: DioClient.silent(),
      );

  /// The same [idempotencyKey] answers the first order again.
  Future<Map<String, dynamic>> place(
    Map<String, dynamic> body, {
    required String idempotencyKey,
  }) => _post(
    ApiEndpoints.shopOrders,
    data: {...body, 'store': ?cartStore},
    options: Options(headers: {'Idempotency-Key': idempotencyKey}),
  );

  /// The first [pageSize] orders, newest first.
  Future<List<Map<String, dynamic>>> orders({int pageSize = 50}) async =>
      (await ordersPage(pageSize: pageSize)).items;

  /// Page [page] of the orders, newest first.
  Future<Paged<Map<String, dynamic>>> ordersPage({
    int page = 1,
    int pageSize = 50,
  }) => _dioClient.unwrapPaged(
    () => _dioClient.get(
      ApiEndpoints.shopOrders,
      queryParameters: {'page': page, 'pageSize': pageSize},
    ),
    item: (j) => j,
  );

  Future<Map<String, dynamic>> order(String id) =>
      _get(ApiEndpoints.shopOrder(id));

  /// `status`, `tracking` (phase, eta, progress) and the `driver`.
  Future<Map<String, dynamic>> track(String id) =>
      _get(ApiEndpoints.shopOrderTrack(id));

  Future<Map<String, dynamic>> cancel(String id) =>
      _post(ApiEndpoints.shopOrderCancel(id));

  /// `added`, `skipped` and the `cart`.
  Future<Map<String, dynamic>> buyAgain(String id, {bool replace = false}) =>
      _post(
        ApiEndpoints.shopOrderBuyAgain(id),
        data: {if (replace) 'replace': true},
      );
}
