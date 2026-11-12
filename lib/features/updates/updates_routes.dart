import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/notifications_page.dart';
import 'presentation/pages/updates_page.dart';

/// Updates's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final updatesRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.notifications,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: NotificationsPage(part: s.uri.queryParameters['part']),
    ),
  ),
  GoRoute(
    path: AppRoutes.updates,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: UpdatesPage()),
  ),
];
