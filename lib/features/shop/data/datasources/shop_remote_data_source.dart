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
  /// products, read from the server each time a category opens — every
  /// page (100 a page, the API's most), as [catalog] does.
  Future<Map<String, dynamic>> categoryProducts({
    String? category,
    bool bestSeller = false,
  }) async {
    Future<Map<String, dynamic>> page(int n) => _get(
      ApiEndpoints.shop,
      query: {
        'pageSize': 100,
        if (n > 1) 'page': n,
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
  Future<Map<String, dynamic>> setQty(String productId, int qty) =>
      _post(ApiEndpoints.shopCart, data: {'productId': productId, 'qty': qty});

  Future<Map<String, dynamic>> delivery() => _get(ApiEndpoints.shopDelivery);

  /// [delivery]: `{type: window, day, slot}` · `{type: standard}` ·
  /// `{type: visit, bookingId}`.
  Future<Map<String, dynamic>> quote(Map<String, dynamic> delivery) =>
      // The checkout's price, read as it changes: its failure shows on the
      // page, never as a toast.
      _post(
        ApiEndpoints.shopQuote,
        data: {'delivery': delivery},
        options: DioClient.silent(),
      );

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
  Future<Map<String, dynamic>> buyAgain(String id) =>
      _post(ApiEndpoints.shopOrderBuyAgain(id));
}
