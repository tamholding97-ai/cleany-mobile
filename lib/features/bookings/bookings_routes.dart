import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/booking_detail_page.dart';
import 'presentation/pages/bookings_page.dart';
import 'presentation/pages/receipt_page.dart';
import 'presentation/pages/reschedule_page.dart';

/// Bookings's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final bookingsRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.booking,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: BookingDetailPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.reschedule,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ReschedulePage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.receipt,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ReceiptPage(id: s.pathParameters['id']!),
    ),
  ),
];

/// This feature's tab root, under `app_router.dart`'s `StatefulShellRoute`.
const Widget kBookingsTabRoot = BookingsPage();
