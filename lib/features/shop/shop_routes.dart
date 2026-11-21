import 'package:flutter/widgets.dart';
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
import 'presentation/pages/shop_tab_page.dart';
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
      child: ShopCategoryPage(categoryKey: s.pathParameters['key']!),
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
      child: ShopFindPage(store: s.uri.queryParameters['store']),
    ),
  ),
  GoRoute(
    path: AppRoutes.cart,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: CartPage()),
  ),
  GoRoute(
    path: AppRoutes.checkout,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: CheckoutPage()),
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
      child: ShopOrderPage(id: s.pathParameters['id']!),
    ),
  ),
];

/// This feature's tab root, under `app_router.dart`'s `StatefulShellRoute`.
const Widget kShopTabRoot = ShopTabPage();
