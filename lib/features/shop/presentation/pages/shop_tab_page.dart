import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/providers/boot_provider.dart';
import '../../../../app/providers/shop_seen_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import 'shop_home_page.dart';
import 'shop_stores_page.dart';

/// The Shop tab: the shop list with several shops (`GET /shop/stores`),
/// else the one shop as before. Order banners and the tab's dot live
/// here, once for both.
class ShopTabPage extends ConsumerStatefulWidget {
  const ShopTabPage({super.key});

  @override
  ConsumerState<ShopTabPage> createState() => _ShopTabPageState();
}

class _ShopTabPageState extends ConsumerState<ShopTabPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(shopSeenProvider.notifier).markSeen();
    });
  }

  void _banner(ShopOrderEvent e) {
    final l = context.l10n;
    final o = e.order;
    final String title;
    final String body;
    switch (e.kind) {
      case 'shop_packed':
        title = l.nShopPackedT;
        body = o.isVisit
            ? l.nShopPackedBVisit(o.ref, context.relLower(o.delivery.from))
            : l.nShopPackedB(o.ref, context.orderWhen(o, inside: true));
      case 'shop_out':
        title = o.isVisit ? l.nShopOutTVisit : l.nShopOutT;
        body = o.isVisit
            ? l.nShopOutBVisit(o.ref)
            : l.nShopOutB(context.orderWhen(o, inside: true));
      case 'shop_delivered':
        title = l.nShopDeliveredT;
        body = l.nShopDeliveredB(o.ref);
      case 'shop_moved':
        title = l.nShopMovedT;
        body = l.nShopMovedB(o.ref, context.orderWhen(o, inside: true));
      default:
        return; // Placed and cancelled are the customer's own: no push.
    }
    // A signed-out phone doesn't show the last member's order.
    if (ref.read(authSessionProvider).value != true) return;
    AppBanner.show(
      title: title,
      body: body,
      onTap: () => context.pushTo(AppRoutes.shopOrderOf(o.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(shopOrderEventsProvider, (_, next) {
      final e = next.value;
      if (e != null) _banner(e);
    });
    if (!ref.watch(shopEnabledProvider)) {
      final l = context.l10n;
      return ShopNotFound(
        icon: AppIcon.store,
        title: l.spClosedT,
        body: l.spClosedB,
        actionLabel: l.backHome,
        onAction: () => context.goTab(AppRoutes.homeTab),
      );
    }
    // The Shop switched off on the server (`shopOn` false).
    if (ref.watch(shopMartProvider).value?.shopOn == false) {
      final l = context.l10n;
      return ShopNotFound(
        icon: AppIcon.store,
        title: l.spClosedT,
        body: l.spClosedB,
        actionLabel: l.backHome,
        onAction: () => context.goTab(AppRoutes.homeTab),
      );
    }
    final stores = ref.watch(shopStoresProvider);
    if (stores.value case final list?) {
      // Owner, 26 Nov: the Cleany Mart page whenever a shop is listed
      // (Cleany's alone too); today's page only with none.
      return list.isNotEmpty ? const ShopStoresPage() : const ShopHomePage();
    }
    final e = stores.error;
    if (e != null && !stores.isLoading) {
      // Offline: say so, with a retry. Any other failure of the list
      // keeps the one shop, as before the shops.
      if (e is NoInternetException || e is NetworkTimeoutException) {
        return Screen(
          children: [
            AppNavBar(back: false, title: context.l10n.shopT),
            Expanded(
              child: AppError(
                error: e,
                onRetry: () => ref.invalidate(shopStoresProvider),
              ),
            ),
          ],
        );
      }
      return const ShopHomePage();
    }
    // Against the API the one shop is the usual answer: its skeleton.
    return ref.watch(useApiProvider)
        ? ShopSkeletons.home(context)
        : ShopSkeletons.stores(context);
  }
}
