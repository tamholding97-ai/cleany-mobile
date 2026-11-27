import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../entities/shop_entities.dart';

/// The planned `api/shop.php` (README › Cleany Shop API). Failures carry
/// the API's error codes in `errorCode`: `out_of_stock`, `max_qty`,
/// `not_found`, `shop_closed`, `cart_empty`, `window_closed`,
/// `visit_unavailable`, `no_address`, `outside_area`, `price_changed`,
/// `card_declined`, `card_invalid`, `too_late`, `signed_out`, `validation`,
/// `cart_other_store` (the cart holds another shop's items: add again with
/// `replace`).
abstract interface class ShopRepository {
  /// Orders a page: [orders] and each [ordersPage].
  static const ordersPageSize = 50;

  /// Paying by card in the app. False where the backend has no card
  /// gateway yet: Checkout offers card or cash on delivery only.
  bool get supportsOnlinePayment;

  /// The shops (`GET /shop/stores`). Empty or one: the Shop is one shop,
  /// as before (no list, no `store` sent). An API without the route
  /// answers an empty list.
  ///
  /// For [address] (the delivery address): per brand, the branch that
  /// delivers there (open, fastest). Null: the server's default.
  Future<ApiResult<List<Storefront>>> stores({ShopAddress? address});

  /// The shop [catalog], [categoryProducts] and [product] read; null for
  /// the one shop (nothing sent).
  String? get storeId;
  void useStore(String? id);

  /// Shops and products across the shops (`GET /shop/search`), or within
  /// [store]. Null when the API has no search: the caller searches the
  /// loaded catalogue instead.
  /// [category] limits it to one category of [store].
  Future<ApiResult<ShopSearchResult>?> search(
    String q, {
    String? store,
    String? category,
  });

  /// The Shop page in one read (`GET /shop/mart`) for [address]; null
  /// when the server has no Mart (the one shop, as before).
  Future<ApiResult<ShopMart?>> mart({ShopAddress? address});

  /// A page of the stores (`GET /shop/stores`): [filters] (all must
  /// match), [q] (name or tag), [bigBrand] (Big brands only).
  Future<ApiResult<StoresPage>> storesPage({
    ShopAddress? address,
    List<String> filters = const [],
    String? q,
    bool bigBrand = false,
    int page = 1,
    int pageSize = 20,
  });

  /// Empties the basket (`DELETE /shop/cart`).
  Future<ApiResult<ShopCart>> clearCart();

  /// A ticket for the live updates; null when the live service is off
  /// (`LIVE_OFF`): poll the tracking instead.
  Future<ApiResult<ShopLiveTicket?>> liveTicket();

  Future<ApiResult<ReturnReasons>> returnReasons();

  /// Asks to return [items] (`(productId, qty)`) of an order, with
  /// [photos] (local paths).
  Future<ApiResult<ShopReturn>> createReturn(
    String orderId, {
    required String reason,
    required List<({String productId, int qty})> items,
    List<String> photos = const [],
    String? note,
  });

  /// [tab] `open` · `done`; null: all. [orderId]: one order's.
  Future<ApiResult<List<ShopReturn>>> returns({String? tab, String? orderId});

  Future<ApiResult<ShopReturn>> returnOf(String id);

  Future<ApiResult<ShopReturn>> escalateReturn(String id, {String? note});

  Future<ApiResult<ShopReturn>> cancelReturn(String id);

  Future<ApiResult<ShopCatalog>> catalog();

  /// One category's products ([category] a category key, `best` for the
  /// best sellers, `all` for everything).
  /// [sort]: `recommended` (the shop's order), `price_asc`, `price_desc`,
  /// `name`, `offers`.
  Future<ApiResult<List<ShopProduct>>> categoryProducts(
    String category, {
    String sort = 'recommended',
  });

  Future<ApiResult<ShopProduct>> product(String id);

  /// The cart with the home-delivery fee.
  Future<ApiResult<ShopCart>> cart();

  /// 0 takes the product out.
  Future<ApiResult<ShopCart>> setQty(String productId, int qty);

  /// Adds on top of what is already in the cart. A product from another
  /// shop than the cart's fails with `cart_other_store`, unless [replace]
  /// empties the cart first.
  Future<ApiResult<ShopCart>> add(
    String productId,
    int n, {
    bool replace = false,
  });

  Future<ApiResult<DeliveryOptions>> delivery();

  /// The cart's totals for a delivery choice; `visit` is free.
  Future<ApiResult<ShopCart>> quote({required bool visit});

  /// Places the order, once per [PlaceOrderRequest.idempotencyKey]: the
  /// result is the order's id.
  Future<ApiResult<String>> place(PlaceOrderRequest request);

  /// The newest orders (page 1, [ordersPageSize] of them).
  Future<ApiResult<List<ShopOrder>>> orders();

  /// Page [page] of the orders, [ordersPageSize] a page, newest first:
  /// My orders reads the ones after [orders]' as it scrolls.
  Future<ApiResult<Paged<ShopOrder>>> ordersPage(int page);

  Future<ApiResult<ShopOrder>> order(String id);

  /// The live tracking (`GET /shop/orders/{id}/track`); null when the
  /// server has none for it (404, or no tracking yet).
  Future<ApiResult<ShopTracking?>> tracking(String id);

  /// Until the order is packed; an online payment is refunded.
  Future<ApiResult<ShopOrder>> cancel(String id);

  /// Another shop's order than the cart's fails with `cart_other_store`
  /// unless [replace].
  Future<ApiResult<BuyAgainResult>> buyAgain(String id, {bool replace = false});

  /// `notify`: an order reached a new step. Banners and the bell listen.
  Stream<ShopOrderEvent> get events;

  /// The signed-in customer changed; a guest's cart joins the customer's.
  Future<ApiResult<void>> sessionChanged(String? customerId);
}
