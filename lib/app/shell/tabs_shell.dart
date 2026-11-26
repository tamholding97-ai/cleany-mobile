import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/custom_colors.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/screen.dart';
import '../../features/bookings/bookings_routes.dart';
import '../../features/catalog/catalog_routes.dart';
import '../../features/home/home_routes.dart';
import '../../features/profile/profile_routes.dart';
import '../../features/shop/presentation/providers/shop_providers.dart';
import '../../features/shop/shop_routes.dart';
import '../providers/boot_provider.dart';
import '../router/app_page.dart';
import '../router/app_routes.dart';

/// Each tab's "go to the top" signals (see [TabScrollSignal]).
final tabSignals = List.generate(5, (_) => TabSignal());

/// The five tabs. Each is its own navigator holding only the tab's root
/// page, so a tab keeps its data when you come back; everything pushed
/// goes on the frame's navigator above.
final tabsRoute = StatefulShellRoute.indexedStack(
  pageBuilder: (context, state, shell) => AppPage(
    key: const ValueKey('tabs'),
    transition: NavTransition.fade,
    child: _TabsShell(shell: shell),
  ),
  branches: [
    _branch(0, AppRoutes.homeTab, kHomeTabRoot),
    _branch(1, AppRoutes.bookingsTab, kBookingsTabRoot),
    _branch(2, AppRoutes.shopTab, kShopTabRoot),
    _branch(3, AppRoutes.searchTab, kCatalogTabRoot),
    _branch(4, AppRoutes.profileTab, kProfileTabRoot),
  ],
);

StatefulShellBranch _branch(int i, String path, Widget page) =>
    StatefulShellBranch(
      routes: [
        GoRoute(
          path: path,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: TabScrollSignal(signal: tabSignals[i], child: page),
          ),
        ),
      ],
    );

/// `tab-in`: the tab area fades on a switch. The stack itself stays, so
/// tabs aren't rebuilt.
class _TabsShell extends StatefulWidget {
  const _TabsShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<_TabsShell> createState() => _TabsShellState();
}

class _TabsShellState extends State<_TabsShell>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: Motion.tabIn,
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _TabsShell old) {
    super.didUpdateWidget(old);
    if (old.shell.currentIndex != widget.shell.currentIndex) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Paper behind the fade, as in the design: otherwise a switch starts
  // from the empty window, which is black.
  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      // Read the Shop (Cleany Mart) in the background from the start, so
      // the Shop tab opens at once instead of loading then.
      if (ref.watch(shopEnabledProvider)) {
        ref.listen(shopStoresProvider, (_, _) {});
      }
      return child!;
    },
    child: ColoredBox(
      color: CustomColors.paper,
      child: FadeTransition(
        opacity: _c.drive(CurveTween(curve: Motion.ease)),
        child: widget.shell,
      ),
    ),
  );
}
