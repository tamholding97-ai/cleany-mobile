import 'package:go_router/go_router.dart';

import '../../app/router/app_page.dart';
import '../../app/router/app_routes.dart';
import 'presentation/pages/auth_gate_page.dart';
import 'presentation/pages/forgot_page.dart';
import 'presentation/pages/sign_in_page.dart';
import 'presentation/pages/sign_up_page.dart';
import 'presentation/pages/verify_page.dart';
import 'presentation/pages/verify_email_step_page.dart';
import 'presentation/pages/welcome_page.dart';

/// Auth's pages. Pushed over the tabs; add new ones here, never in
/// `app_router.dart`.
final authRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.welcome,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      transition: NavTransition.fade,
      child: const WelcomePage(),
    ),
  ),
  GoRoute(
    path: AppRoutes.signIn,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: SignInPage()),
  ),
  GoRoute(
    path: AppRoutes.signUp,
    pageBuilder: (_, s) => AppPage(key: s.pageKey, child: SignUpPage()),
  ),
  GoRoute(
    path: AppRoutes.verify,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: VerifyPage(
        identifier: s.uri.queryParameters['identifier'],
        mode: s.uri.queryParameters['mode'],
      ),
    ),
  ),
  GoRoute(
    path: AppRoutes.verifyEmailStep,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      transition: NavTransition.fade,
      child: const VerifyEmailStepPage(),
    ),
  ),
  GoRoute(
    path: AppRoutes.forgot,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: ForgotPage(identifier: s.uri.queryParameters['identifier']),
    ),
  ),
  GoRoute(
    path: AppRoutes.authGate,
    pageBuilder: (_, s) => AppPage(
      key: s.pageKey,
      child: AuthGatePage(reason: s.uri.queryParameters['reason']),
    ),
  ),
];
