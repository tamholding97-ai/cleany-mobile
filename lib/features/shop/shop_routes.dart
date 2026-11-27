import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/checkout_page.dart';
import 'presentation/pages/order_placed_page.dart';
import 'presentation/pages/product_page.dart';
import 'presentation/pages/shop_category_page.dart';
import 'presentation/pages/shop_store_page.dart';
import 'presentation/pages/shop_find_page.dart';
import 'presentation/pages/shop_returns_pages.dart';
import 'presentation/pages/shop_stores_grid_page.dart';
import 'presentation/pages/shop_tab_page.dart';
import 'presentation/pages/store_cart_page.dart';
import 'presentation/pages/store_category_page.dart';
import 'presentation/pages/store_checkout_page.dart';
import 'presentation/providers/shop_providers.dart';
import 'presentation/viewmodels/shop_store.dart';
import 'presentation/pages/shop_order_page.dart';
import 'presentation/pages/shop_orders_page.dart';
import 'presentation/pages/shop_search_page.dart';

/// Shop's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final shopRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.shopCategory,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: _ByShops(
        one: ShopCategoryPage(categoryKey: s.pathParameters['key']!),
        many: StoreCategoryPage(categoryKey: s.pathParameters['key']!),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.product,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ProductPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.shopSearch,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: ShopSearchPage()),
  ),
  GoRoute(
    path: AppRoutes.shopStore,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ShopStorePage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.shopFind,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ShopFindPage(
        store: s.uri.queryParameters['store'],
        category: s.uri.queryParameters['category'],
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.shopStoresAllPath,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ShopStoresGridPage(
        bigBrand: s.uri.queryParameters['brands'] == '1',
        title: s.uri.queryParameters['title'],
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.shopReturns,
    pageBuilder: (_, s) =>
        AppPage(key: s.pageKey, child: const ShopReturnsPage()),
  ),
  GoRoute(
    path: AppRoutes.shopReturn,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ShopReturnPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.shopReturnNew,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ShopReturnFormPage(orderId: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.cart,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: const _ByShops(one: CartPage(), many: StoreCartPage()),
    ),
  ),
  GoRoute(
    path: AppRoutes.checkout,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: const _ByShops(
        one: CheckoutPage(),
        many: _NowOr(now: StoreCheckoutPage(), windows: CheckoutPage()),
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.orderPlaced,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: OrderPlacedPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.shopOrders,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: ShopOrdersPage()),
  ),
  GoRoute(
    path: AppRoutes.shopOrder,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ShopOrderPage(
        id: s.pathParameters['id']!,
        details: s.uri.queryParameters['details'] == '1',
      ),
    ),
  ),
];

/// This feature's tab root, under `app_router.dart`'s `StatefulShellRoute`.
const Widget kShopTabRoot = ShopTabPage();

/// With several shops, the store pages ([many]); else today's ([one]).
class _ByShops extends ConsumerWidget {
  const _ByShops({required this.one, required this.many});

  final Widget one, many;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(shopMultiStoreProvider) ? many : one;
}

/// The basket's shop delivers now (`GET /shop/delivery` `now`): the store
/// checkout; else (Cleany's own shop, in day windows) the window one.
class _NowOr extends ConsumerWidget {
  const _NowOr({required this.now, required this.windows});

  final Widget now, windows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offered =
        ref.watch(shopStoreProvider).value?.delivery.now?.offered ?? false;
    return offered ? now : windows;
  }
}
