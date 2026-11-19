import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/address_form_page.dart';
import 'presentation/pages/book_customer_page.dart';
import 'presentation/pages/book_extras_page.dart';
import 'presentation/pages/book_intro_gate.dart';
import 'presentation/pages/book_property_page.dart';
import 'presentation/pages/book_review_page.dart';
import 'presentation/pages/book_schedule_page.dart';
import 'presentation/pages/book_sent_page.dart';
import 'presentation/pages/book_service_page.dart';
import 'presentation/pages/pay_later_page.dart';

/// Booking's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final bookingRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.bookCustomer,
    pageBuilder: (_, s) {
      final q = s.uri.queryParameters;
      final entry = BookEntry.of(q);
      if (q['intro'] == '1' && entry.category != null) {
        // Good to know sits over the page the customer came from.
        return CustomTransitionPage<void>(
          key: s.pageKey,
          opaque: false,
          barrierColor: null,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          transitionsBuilder: (_, _, _, child) => child,
          child: BookIntroGate(entry: entry),
        );
      }
      return AppPage(
        key: s.pageKey,
        child: BookCustomerPage(entry: entry),
      );
    },
  ),
  GoRoute(
    path: AppRoutes.bookService,
    pageBuilder: (_, s) =>
        AppPage(key: s.pageKey, child: const BookServicePage()),
  ),
  GoRoute(
    path: AppRoutes.bookProperty,
    pageBuilder: (_, s) =>
        AppPage(key: s.pageKey, child: const BookPropertyPage()),
  ),
  GoRoute(
    path: AppRoutes.bookSchedule,
    pageBuilder: (_, s) =>
        AppPage(key: s.pageKey, child: const BookSchedulePage()),
  ),
  GoRoute(
    path: AppRoutes.bookExtras,
    pageBuilder: (_, s) =>
        AppPage(key: s.pageKey, child: const BookExtrasPage()),
  ),
  GoRoute(
    path: AppRoutes.bookReview,
    pageBuilder: (_, s) =>
        AppPage(key: s.pageKey, child: const BookReviewPage()),
  ),
  GoRoute(
    path: AppRoutes.bookSent,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: BookSentPage(id: s.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: AppRoutes.addressForm,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: AddressFormPage(
        id: s.uri.queryParameters['id'],
        makeDefault: s.uri.queryParameters['default'] == '1',
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.payLater,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: PayLaterPage(
        args: s.extra is PayLaterArgs
            ? s.extra! as PayLaterArgs
            : const PayLaterArgs(),
      ),
    ),
  ),
];
