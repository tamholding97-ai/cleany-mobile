import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/screen_loader_service.dart';
import '../../features/auth/auth_routes.dart';
import '../../features/booking/booking_routes.dart';
import '../../features/bookings/bookings_routes.dart';
import '../../features/catalog/catalog_routes.dart';
import '../../features/home/home_routes.dart';
import '../../features/profile/profile_routes.dart';
import '../../features/shop/shop_routes.dart';
import '../../features/support/support_routes.dart';
import '../../features/updates/updates_routes.dart';
import '../../features/profile/presentation/widgets/pending_email.dart';
import '../providers/api_mode_provider.dart';
import '../providers/auth_session_provider.dart';
import '../providers/guest_session_provider.dart';
import '../shell/app_frame.dart';
import '../shell/tabs_shell.dart';
import 'app_page.dart';
import 'app_routes.dart';
import 'not_found_page.dart';
import 'pending_link.dart';

/// The auth screens: left for Home the moment there's a session.
const _authRoutes = <String>{
  AppRoutes.welcome,
  AppRoutes.signIn,
  AppRoutes.signUp,
  AppRoutes.verify,
  AppRoutes.forgot,
  AppRoutes.authGate,
};

/// Reachable with neither a session nor guest browsing.
const _signedOutRoutes = <String>{
  AppRoutes.welcome,
  AppRoutes.signIn,
  AppRoutes.signUp,
  AppRoutes.verify,
  AppRoutes.forgot,
};

/// Re-runs the router's redirect when something it reads changes.
class GoRouterRefreshNotifier extends ChangeNotifier {
  GoRouterRefreshNotifier(Ref ref) {
    ref.listen(authSessionProvider, (previous, next) => notifyListeners());
    ref.listen(guestSessionProvider, (previous, next) => notifyListeners());
  }
}

final goRouterRefreshNotifierProvider = Provider<GoRouterRefreshNotifier>((
  ref,
) {
  final notifier = GoRouterRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// The frame's navigator: every page, with the tab bar over it. Sheets go
/// on the root one, over the tab bar, as `.layer` sits over `.tabbar`.
final _frameKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  late final GoRouter router;
  // Someone here a moment ago: their sign-out isn't a link to come back to.
  var hadVisitor = false;
  // A new member's email still to verify (`VerifyEmailStepPage`). API
  // mode only: the sample sign-up has no separate email step.
  bool emailPending() =>
      ref.read(useApiProvider) && ref.read(pendingEmailProvider) != null;
  router = GoRouter(
    initialLocation: AppRoutes.start,
    refreshListenable: ref.watch(goRouterRefreshNotifierProvider),
    errorBuilder: (_, _) => const NotFoundPage(),
    navigatorKey: ScreenLoaderService.navigatorKey,
    redirect: (context, state) {
      // No such page: the 404, not a redirect.
      if (state.topRoute == null) return null;
      final path = state.uri.path;
      final auth = ref.read(authSessionProvider);
      final guest = ref.read(guestSessionProvider);

      if (auth.isLoading || guest.isLoading) {
        if (path != AppRoutes.start) {
          ref.read(pendingLinkProvider.notifier).keep(state.uri.toString());
        }
        return path == AppRoutes.start ? null : AppRoutes.start;
      }

      final signedIn = auth.value ?? false;
      final isGuest = guest.value ?? false;
      final justLeft = hadVisitor && !signedIn && !isGuest;
      hadVisitor = signedIn || isGuest;

      if (signedIn) {
        // After a push the state keeps its base location: the sign-in pages
        // a guest went through over the tabs are found on top of the stack.
        if (!_authRoutes.contains(path) &&
            _authRoutes.contains(topPathOf(router))) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_authRoutes.contains(topPathOf(router))) return;
            if (emailPending()) {
              router.go(AppRoutes.verifyEmailStep);
              return;
            }
            final pending = ref.read(pendingLinkProvider.notifier).take();
            router.go(AppRoutes.homeTab);
            if (pending != null) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => router.push(pending),
              );
            }
          });
          return null;
        }
        if (path != AppRoutes.start && !_authRoutes.contains(path)) return null;
        // Just signed up with the mobile: the email's code before anything
        // else.
        if (emailPending()) return AppRoutes.verifyEmailStep;
        // Signed in: Home, with the page they were on the way to pushed
        // over it (`takeAfterAuth`).
        final pending = ref.read(pendingLinkProvider.notifier).take();
        if (pending != null) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => router.push(pending),
          );
        }
        return AppRoutes.homeTab;
      }
      if (isGuest) {
        if (path == AppRoutes.start || path == AppRoutes.welcome) {
          return AppRoutes.homeTab;
        }
        return null;
      }
      if (_signedOutRoutes.contains(path)) return null;
      if (path != AppRoutes.start && !justLeft) {
        ref.read(pendingLinkProvider.notifier).keep(state.uri.toString());
      }
      return AppRoutes.welcome;
    },
    routes: [
      ShellRoute(
        navigatorKey: _frameKey,
        builder: (context, state, child) => AppFrame(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.start,
            pageBuilder: (_, s) =>
                AppPage(key: s.pageKey, child: const _Blank()),
          ),
          tabsRoute,
          ...authRoutes,
          ...homeRoutes,
          ...catalogRoutes,
          ...bookingRoutes,
          ...bookingsRoutes,
          ...profileRoutes,
          ...supportRoutes,
          ...updatesRoutes,
          ...shopRoutes,
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// `/`, under the splash for the moment before the router knows where to go.
class _Blank extends StatelessWidget {
  const _Blank();

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(color: Color(0xFF120D0A));
}
