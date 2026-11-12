import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/addresses_page.dart';
import 'presentation/pages/delete_account_page.dart';
import 'presentation/pages/notif_prefs_page.dart';
import 'presentation/pages/payments_page.dart';
import 'presentation/pages/personal_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/security_page.dart';

/// Profile's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final profileRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.personal,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: PersonalPage()),
  ),
  GoRoute(
    path: AppRoutes.addresses,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: AddressesPage()),
  ),
  GoRoute(
    path: AppRoutes.payments,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: PaymentsPage()),
  ),
  GoRoute(
    path: AppRoutes.security,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: SecurityPage()),
  ),
  GoRoute(
    path: AppRoutes.notifPrefs,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: NotifPrefsPage()),
  ),
  GoRoute(
    path: AppRoutes.deleteAccount,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: DeleteAccountPage()),
  ),
];

/// This feature's tab root, under `app_router.dart`'s `StatefulShellRoute`.
const Widget kProfileTabRoot = ProfilePage();
