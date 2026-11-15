import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/providers/boot_provider.dart';
import '../../../../app/providers/shop_seen_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../../../../app/providers/refresh_actions.dart';

/// `ShopHome`: the Shop tab.
class ShopHomePage extends ConsumerStatefulWidget {
  const ShopHomePage({super.key});

  @override
  ConsumerState<ShopHomePage> createState() => _ShopHomePageState();
}

class _ShopHomePageState extends ConsumerState<ShopHomePage> {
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
    return ShopGate(
      skeleton: ShopSkeletons.home,
      nav: false,
      builder: (context, data) => _ShopHome(data: data),
    );
  }
}

class _ShopHome extends StatelessWidget {
  const _ShopHome({required this.data});

  final ShopData data;

  void _open(BuildContext context, ShopProduct p) =>
      context.pushTo(AppRoutes.productOf(p.id));

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final cat = data.catalog;
    final count = data.cart.count;
    final best = [
      for (final p in cat.products)
        if (p.best) p,
    ];
    final live = data.live;
    return ScrolledBuilder(
      threshold: 60,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(
            back: false,
            title: l.shopT,
            scrolled: scrolled,
            right: scrolled ? CartButton(count: count) : null,
          ),
          AppScroll(
            onRefresh: () => refreshShop(context),
            children: [
              Padding(
                // `.sp-head` adds `--sat` here too, but the nav bar above
                // already has it: 14 below the bar, as the design looks
                // on a phone without a notch.
                padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.shopT,
                            style: type.displayFont(
                              size: 31,
                              weight: 650,
                              em: -0.025,
                              height: 1.05,
                              color: CustomColors.ink,
                            ),
                          ),
                          Gaps.y6,
                          Text(
                            l.shopSub,
                            style: type.bodyFont(
                              size: 14,
                              height: type.baseHeight,
                              color: CustomColors.ink3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Gaps.x12,
                    CartButton(count: count),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                child: _SearchPill(
                  onTap: () => context.pushTo(AppRoutes.shopSearch),
                ),
              ),
              if (live.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 0),
                  child: _LiveCard(order: live.first),
                ),
              // Only with the server's free-delivery amount.
              if (cat.settings.freeOver case final over? when over > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                  child: _Promo(freeOver: over),
                ),
              const SizedBox(height: 24),
              Pad(child: Eyebrow(l.spByCat)),
              CategoryTiles(
                categories: cat.categories,
                onOpen: (k) => context.pushTo(AppRoutes.shopCategoryOf(k)),
              ),
              const SizedBox(height: 26),
              SecHead(
                title: l.spBest,
                action: l.seeAll,
                onAction: () =>
                    context.pushTo(AppRoutes.shopCategoryOf('best')),
              ),
              ProductRail(products: best, onOpen: (p) => _open(context, p)),
              if (data.orders.isNotEmpty) ...[
                const SizedBox(height: 26),
                SecHead(
                  title: l.spYourOrders,
                  action: data.orders.length > 2 ? l.seeAll : null,
                  onAction: () => context.pushTo(AppRoutes.shopOrders),
                ),
                Pad(
                  child: Column(
                    children: [
                      for (var i = 0; i < data.orders.length && i < 2; i++) ...[
                        if (i > 0) Gaps.y8,
                        OrderRow(
                          order: data.orders[i],
                          onOpen: () => context.pushTo(
                            AppRoutes.shopOrderOf(data.orders[i].id),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 26),
              SecHead(title: l.spAll),
              ProductGrid(
                products: cat.products,
                onOpen: (p) => _open(context, p),
              ),
              const EndSpace(),
            ],
          ),
        ],
      ),
    );
  }
}

/// `.sp-search`.
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: CssBox(
      height: 50,
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(16)),
      shadows: const [CssShadow.line(CustomColors.line2)],
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Ic(AppIcon.search, size: 20, color: CustomColors.ink3),
          Gaps.x12,
          Expanded(
            child: Text(
              context.l10n.spSearchPh,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyFont(
                size: 15,
                height: context.type.baseHeight,
                color: CustomColors.ink3,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// `.sp-live`: the order on its way.
class _LiveCard extends StatelessWidget {
  const _LiveCard({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final o = order;
    final icon = switch (o.status) {
      ShopStatus.packed => AppIcon.package,
      ShopStatus.out => AppIcon.truck,
      _ => AppIcon.package,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.pushTo(AppRoutes.shopOrderOf(o.id)),
      child: CssBox(
        color: CustomColors.goldSoft,
        radius: const BorderRadius.all(Radius.circular(18)),
        shadows: const [CssShadow.line(CustomColors.goldLine)],
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Row(
          children: [
            CssBox(
              width: 40,
              height: 40,
              color: CustomColors.night,
              radius: const BorderRadius.all(Radius.circular(12)),
              alignment: Alignment.center,
              child: Ic(icon, size: 21, color: CustomColors.gold),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.orderTitle(o), style: type.rowTitle),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: o.ref, style: mono(type.rowSub)),
                          TextSpan(
                            text:
                                ' · ${o.isVisit ? l.spWithVisitWhen(context.relDay(o.delivery.from)) : context.orderWhen(o)}',
                          ),
                        ],
                      ),
                      style: type.rowSub,
                    ),
                  ),
                ],
              ),
            ),
            Gaps.x12,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.spTrack,
                  style: type.bodyFont(
                    size: 13.5,
                    weight: 650,
                    height: type.baseHeight,
                    color: CustomColors.goldInk,
                  ),
                ),
                const SizedBox(width: 2),
                const Ic(
                  AppIcon.chev,
                  size: 13.5,
                  color: CustomColors.goldInk,
                  flip: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// `.sp-promo`: The Cleany Collection.
class _Promo extends StatelessWidget {
  const _Promo({required this.freeOver});

  final num freeOver;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final rtl = context.isRtl;
    return CssBox(
      height: 92,
      color: CustomColors.night,
      radius: const BorderRadius.all(Radius.circular(20)),
      clip: true,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: CssRadialGradient.ellipse(
                  rx: 0.7,
                  ry: 1.2,
                  cx: rtl ? 0.15 : 0.85,
                  cy: 0.6,
                  colors: const [Color(0x38C9A86A), Color(0x00C9A86A)],
                  stops: const [0, 0.7],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
            child: Row(
              children: [
                Expanded(
                  child: // A fixed-height card: its words grow up to 1.1 (no overflow at 1.3).
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l.spCollection,
                          style: type.displayFont(
                            size: 16,
                            weight: 650,
                            height: 1.15,
                            color: CustomColors.white,
                          ),
                        ),
                        Gaps.y4,
                        Text(
                          l.spFreeOver(context.fmt.money(freeOver)),
                          style: type.bodyFont(
                            size: 12.5,
                            height: type.baseHeight,
                            color: CustomColors.nightFg2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Gaps.x12,
                const SizedBox(width: 126, height: 92, child: CollectionArt()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
