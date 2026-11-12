import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../entities/shop_entities.dart';

/// The planned `api/shop.php` (README › Cleany Shop API). Failures carry
/// the API's error codes in `errorCode`: `out_of_stock`, `max_qty`,
/// `not_found`, `shop_closed`, `cart_empty`, `window_closed`,
/// `visit_unavailable`, `no_address`, `outside_area`, `price_changed`,
/// `card_declined`, `card_invalid`, `too_late`, `signed_out`, `validation`.
abstract interface class ShopRepository {
  /// Orders a page: [orders] and each [ordersPage].
  static const ordersPageSize = 50;

  /// Paying by card in the app. False where the backend has no card
  /// gateway yet: Checkout offers card or cash on delivery only.
  bool get supportsOnlinePayment;

  Future<ApiResult<ShopCatalog>> catalog();

  /// One category's products ([category] a category key, `best` for the
  /// best sellers, `all` for everything).
  Future<ApiResult<List<ShopProduct>>> categoryProducts(String category);

  Future<ApiResult<ShopProduct>> product(String id);

  /// The cart with the home-delivery fee.
  Future<ApiResult<ShopCart>> cart();

  /// 0 takes the product out.
  Future<ApiResult<ShopCart>> setQty(String productId, int qty);

  /// Adds on top of what is already in the cart.
  Future<ApiResult<ShopCart>> add(String productId, int n);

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

  /// Until the order is packed; an online payment is refunded.
  Future<ApiResult<ShopOrder>> cancel(String id);

  Future<ApiResult<BuyAgainResult>> buyAgain(String id);

  /// `notify`: an order reached a new step. Banners and the bell listen.
  Stream<ShopOrderEvent> get events;

  /// The signed-in customer changed; a guest's cart joins the customer's.
  Future<ApiResult<void>> sessionChanged(String? customerId);
}
