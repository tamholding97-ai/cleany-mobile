import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/widgets/bars.dart';
import '../../core/widgets/icons.dart';
import '../../features/legal/presentation/widgets/legal_pending_gate.dart';
import '../providers/auth_session_provider.dart';
import '../providers/boot_provider.dart';
import '../providers/guest_session_provider.dart';
import '../providers/shop_seen_provider.dart';
import '../router/app_page.dart';
import '../router/app_routes.dart';
import '../../features/shop/presentation/widgets/shop_order_tracker.dart';
import 'app_update_gate.dart';
import 'tabs_shell.dart';

/// Every page, with the tab bar over them: it leaves the screen when a
/// page is pushed (`.tabbar.hidden`) while the page slides in under it.
class AppFrame extends ConsumerWidget {
  const AppFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Stack(
    children: [
      // An unsupported app version, then Terms / Privacy versions still to
      // accept, come first (API mode).
      AppUpdateGate(child: LegalPendingGate(child: child)),
      // The live Shop order sits just above the tab bar (Home, Shop).
      PositionedDirectional(
        start: 0,
        end: 0,
        bottom: 0,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [const _Tracker(), _Tabs()],
        ),
      ),
    ],
  );
}

class _Tracker extends StatelessWidget {
  const _Tracker();

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = topPathOf(router);
        return ShopOrderTracker(
          visible: path == AppRoutes.homeTab || path == AppRoutes.shopTab,
        );
      },
    );
  }
}

class _Tabs extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final router = GoRouter.of(context);
    final signedIn = ref.watch(authSessionProvider).value ?? false;
    final guest = ref.watch(guestSessionProvider).value ?? false;
    final shopOn = ref.watch(shopEnabledProvider);
    final shopSeen = ref.watch(shopSeenProvider).value ?? true;
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = topPathOf(router);
        final index = tabPaths.indexOf(path);
        // Dropped from the bar when the Shop is off, not from `tabPaths`.
        final paths = [
          for (final p in tabPaths)
            if (shopOn || p != AppRoutes.shopTab) p,
        ];
        final items = [
          TabItem(icon: AppIcon.home, iconOn: AppIcon.homeOn, label: l.tabHome),
          TabItem(
            icon: AppIcon.bookings,
            iconOn: AppIcon.bookingsOn,
            label: l.tabBookings,
          ),
          if (shopOn)
            TabItem(
              icon: AppIcon.store,
              iconOn: AppIcon.storeOn,
              label: l.tabShop,
              dot: !shopSeen,
            ),
          TabItem(
            icon: AppIcon.search,
            iconOn: AppIcon.searchOn,
            label: l.tabSearch,
          ),
          TabItem(
            icon: AppIcon.profile,
            iconOn: AppIcon.profileOn,
            label: l.tabProfile,
          ),
        ];
        final visible = index >= 0 && (signedIn || guest);
        return AppTabBar(
          items: items,
          index: index < 0 ? 0 : paths.indexOf(tabPaths[index]),
          visible: visible,
          onTap: (i) {
            final target = tabPaths.indexOf(paths[i]);
            if (target == index) {
              tabSignals[target].reselect();
              return;
            }
            tabSignals[target].reset();
            context.goTab(paths[i]);
          },
        );
      },
    );
  }
}
