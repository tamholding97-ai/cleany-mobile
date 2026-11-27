import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState, WidgetsBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/riverpod/paginated_state.dart';
import '../../../../core/riverpod/pagination_mixin.dart';
import '../../domain/entities/shop_entities.dart';
import '../../domain/repositories/shop_repository.dart';
import '../providers/shop_providers.dart';

/// Everything the shop's screens read, kept together as the prototype's
/// synchronous `shop.*` calls are.
class ShopData {
  const ShopData({
    required this.catalog,
    required this.cart,
    required this.windowQuote,
    required this.visitQuote,
    required this.delivery,
    required this.orders,
    required this.signedIn,
    this.storeId,
  });

  /// The shop [catalog] is from: null with one shop, or on the list.
  final String? storeId;

  final ShopCatalog catalog;

  /// The cart with the home-delivery fee.
  final ShopCart cart;
  final ShopCart windowQuote, visitQuote;
  final DeliveryOptions delivery;
  final List<ShopOrder> orders;
  final bool signedIn;

  List<ShopOrder> get live => orders.where((o) => o.isLive).toList();

  ShopOrder? orderOf(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }
}

/// Holds [ShopData], refreshes after every change, and follows the order
/// as the warehouse and the driver move it on.
class ShopStore extends AsyncNotifier<ShopData> {
  Timer? _poll;
  int _ticks = 0;

  ShopRepository get _repo => ref.read(shopRepositoryProvider);

  @override
  Future<ShopData> build() async {
    final customer = await ref.watch(shopCustomerIdProvider.future);
    // Only when the visit itself changes (the bookings are read several
    // times at start: each read reloaded the whole Shop).
    await ref.watch(shopNextVisitProvider.selectAsync((v) => v));
    await ref.watch(shopRepositoryProvider).sessionChanged(customer);
    // The Mart first (it sets the address and whether there are several
    // shops), so the Shop loads once, not again when those arrive.
    try {
      await ref.watch(shopStoresProvider.future);
    } catch (_) {
      // No Mart (offline, an older server): the Shop as before.
    }
    _storeId = ref.watch(shopCurrentStoreProvider);
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
    ref.onDispose(() => _poll?.cancel());
    return _load(signedIn: customer != null);
  }

  String? _storeId;

  Future<ShopData> _load({required bool signedIn}) async {
    final repo = _repo;
    // Several shops: the open one's catalogue (null: the list's default).
    if (ref.read(shopMultiStoreProvider)) repo.useStore(_storeId);
    final (catalog, cart, window, visit, delivery, orders) = await (
      repo.catalog(),
      repo.cart(),
      repo.quote(visit: false),
      repo.quote(visit: true),
      repo.delivery(),
      repo.orders(),
    ).wait;
    return ShopData(
      catalog: _value(catalog),
      cart: _value(cart),
      windowQuote: _value(window),
      visitQuote: _value(visit),
      delivery: _value(delivery),
      orders: _value(orders),
      signedIn: signedIn,
      storeId: _storeId,
    );
  }

  static T _value<T>(ApiResult<T> r) =>
      r.when(success: (v) => v, error: (e) => throw e);

  // Only while the app is on screen. Every 30 s while an order is on its
  // way: the order list alone (an order's details are read again only when
  // its status moves). Everything every 5 min, for delivery windows
  // closing as time passes. Pushes and coming back to the app refresh at
  // once (`ShopOrderTracker`).
  void _tick() {
    final data = state.value;
    if (data == null) return;
    final life = WidgetsBinding.instance.lifecycleState;
    if (life != null && life != AppLifecycleState.resumed) return;
    _ticks++;
    if (_ticks % 10 == 0) {
      unawaited(refresh());
    } else if (data.live.isNotEmpty) {
      unawaited(_refreshOrders());
    }
  }

  Future<void> _refreshOrders() async {
    final result = await _repo.orders();
    final previous = state.value;
    if (!ref.mounted || previous == null) return;
    result.when(
      success: (orders) => state = AsyncData(
        ShopData(
          catalog: previous.catalog,
          cart: previous.cart,
          windowQuote: previous.windowQuote,
          visitQuote: previous.visitQuote,
          delivery: previous.delivery,
          orders: orders,
          signedIn: previous.signedIn,
          storeId: previous.storeId,
        ),
      ),
      // Keep what the screen shows; the next tick tries again.
      error: (_) {},
    );
  }

  Future<void> refresh() async {
    final previous = state.value;
    if (previous == null) {
      ref.invalidateSelf();
      return;
    }
    try {
      final next = await _load(signedIn: previous.signedIn);
      if (ref.mounted) state = AsyncData(next);
    } catch (_) {
      // Keep what the screen shows; the next refresh tries again.
    }
  }

  /// [replace] empties a cart of another shop first.
  Future<ApiResult<ShopCart>> add(
    String productId,
    int n, {
    bool replace = false,
  }) =>
      _then(ref.read(addToCartUseCaseProvider)(productId, n, replace: replace));

  /// Empties the basket (`DELETE /shop/cart`).
  Future<ApiResult<ShopCart>> clearCart() =>
      _then(ref.read(shopRepositoryProvider).clearCart());

  Future<ApiResult<ShopCart>> setQty(String productId, int qty) =>
      _then(ref.read(setCartQtyUseCaseProvider)(productId, qty));

  Future<ApiResult<String>> place(PlaceOrderRequest request) =>
      _then(ref.read(placeOrderUseCaseProvider)(request));

  Future<ApiResult<ShopOrder>> cancel(String id) =>
      _then(ref.read(cancelOrderUseCaseProvider)(id));

  Future<ApiResult<BuyAgainResult>> buyAgain(
    String id, {
    bool replace = false,
  }) => _then(ref.read(buyAgainUseCaseProvider)(id, replace: replace));

  Future<ApiResult<T>> _then<T>(Future<ApiResult<T>> call) async {
    final result = await call;
    if (ref.mounted) await refresh();
    return result;
  }
}

final shopStoreProvider = AsyncNotifierProvider<ShopStore, ShopData>(
  ShopStore.new,
);

/// My orders after [ShopData.orders] (the store's page 1, kept fresh by
/// its polling): page 2 onwards (`GET /shop/orders?page=`), loaded as the
/// list scrolls. A full first page is the only sign there may be more.
class OlderShopOrders extends AsyncNotifier<PaginatedState<ShopOrder>>
    with PaginationMixin<ShopOrder> {
  @override
  Future<PaginatedState<ShopOrder>> build() async {
    await ref.watch(shopCustomerIdProvider.future);
    final full = ref.watch(
      shopStoreProvider.select(
        (a) => (a.value?.orders.length ?? 0) >= ShopRepository.ordersPageSize,
      ),
    );
    return PaginatedState(items: const [], page: 1, hasMore: full);
  }

  @override
  Future<ApiResult<Paged<ShopOrder>>> fetchPage(int page) =>
      ref.read(shopRepositoryProvider).ordersPage(page);
}

final olderShopOrdersProvider =
    AsyncNotifierProvider<OlderShopOrders, PaginatedState<ShopOrder>>(
      OlderShopOrders.new,
    );
