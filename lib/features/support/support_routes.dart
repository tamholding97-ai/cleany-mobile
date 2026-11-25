import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/help_page.dart';
import 'presentation/pages/new_ticket_page.dart';
import 'presentation/pages/rate_page.dart';
import 'presentation/pages/ticket_page.dart';
import 'presentation/pages/tickets_page.dart';

/// Support's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final supportRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.help,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: HelpPage()),
  ),
  GoRoute(
    path: AppRoutes.tickets,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: TicketsPage()),
  ),
  GoRoute(
    path: AppRoutes.newTicket,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: NewTicketPage(
        bookingId: s.uri.queryParameters['bookingId'],
        shopOrderId: s.uri.queryParameters['shopOrderId'],
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.ticket,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: TicketPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.rate,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: RatePage(
        id: s.pathParameters['id']!,
        rating: s.uri.queryParameters['rating'],
      ),
    ),
  ),
];
