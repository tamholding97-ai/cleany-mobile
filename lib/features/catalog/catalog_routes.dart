import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/categories_page.dart';
import 'presentation/pages/category_page.dart';
import 'presentation/pages/companies_page.dart';
import 'presentation/pages/company_page.dart';
import 'presentation/pages/kit_category_page.dart';
import 'presentation/pages/maintenance_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/pages/service_detail_page.dart';
import 'presentation/pages/services_page.dart';

/// Catalog's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final catalogRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.services,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: ServicesPage()),
  ),
  GoRoute(
    path: AppRoutes.service,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ServiceDetailPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.maintenance,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: MaintenancePage()),
  ),
  GoRoute(
    path: AppRoutes.companies,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: CompaniesPage(cat: s.uri.queryParameters['cat']),
    ),
  ),
  GoRoute(
    path: AppRoutes.company,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: CompanyPage(
        id: s.pathParameters['id']!,
        tab: s.uri.queryParameters['tab'],
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.categories,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: CategoriesPage()),
  ),
  GoRoute(
    path: AppRoutes.category,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: CategoryPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.kitCategory,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: KitCategoryPage(categoryKey: s.pathParameters['key']!),
    ),
  ),
];

/// This feature's tab root, under `app_router.dart`'s `StatefulShellRoute`.
const Widget kCatalogTabRoot = SearchPage();
