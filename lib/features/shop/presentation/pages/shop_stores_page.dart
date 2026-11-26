import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/refresh_actions.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/shop_order_tracker.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_text.dart';
import '../widgets/store_parts.dart';

/// Screen 1, the Shop page with several shops: where it delivers, search,
/// big brands near you, filters (Offers · Free delivery · Under 30 mins,
/// all must match) and every store, the closed ones last.
class ShopStoresPage extends ConsumerStatefulWidget {
  const ShopStoresPage({super.key});

  @override
  ConsumerState<ShopStoresPage> createState() => _ShopStoresPageState();
}

enum _Filter { offers, free, fast }

class _ShopStoresPageState extends ConsumerState<ShopStoresPage> {
  final _on = <_Filter>{};
  final _allKey = GlobalKey();

  void _open(Storefront s) => context.pushTo(AppRoutes.shopStoreOf(s.id));

  bool _matches(Storefront s) =>
      (!_on.contains(_Filter.offers) || s.offer != null) &&
      (!_on.contains(_Filter.free) || s.freeDelivery) &&
      (!_on.contains(_Filter.fast) || (s.etaMax ?? 999) <= 30);

  @override
  Widget build(BuildContext context) {
    final mart = ref.watch(shopMartProvider).value;
    final listed = ref.watch(shopStoresProvider).value ?? const [];
    // Cleany Mart: Cleany's own shop is the banner; the rest are the list.
    final featured = mart?.featured;
    final stores = mart?.stores ?? listed;
    final data = ref.watch(shopStoreProvider).value;
    final l = context.l10n;
    final type = context.type;
    bool here(Storefront s) => s.deliversHere != false;
    // Open first, then closed; the ones that don't deliver here last.
    final shown = [
      for (final open in [true, false])
        for (final s in stores)
          if (here(s) && s.open == open && _matches(s)) s,
      for (final s in stores)
        if (!here(s) && _matches(s)) s,
    ];
    final openNow = _on.isEmpty && mart?.openCount != null
        ? mart!.openCount!
        : shown.where((s) => s.open && here(s)).length;
    final big =
        mart?.brands ??
        [
          for (final s in stores)
            if (s.featured && s.open) s,
        ];
    final orders = data?.orders ?? const <ShopOrder>[];
    final count = data?.cart.count ?? 0;
    final sab = MediaQuery.paddingOf(context).bottom;
    final tracker = ref.watch(shopTrackerInsetProvider);
    return ScrolledBuilder(
      threshold: 60,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(
            back: false,
            title: l.msListT,
            scrolled: scrolled,
            right: scrolled ? CartButton(count: count) : null,
          ),
          Expanded(
            child: Stack(
              children: [
                AppScroll(
                  expanded: false,
                  onRefresh: () => refreshShopStores(context),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        8,
                        kGutter,
                        0,
                      ),
                      child: Row(
                        children: [
                          const Expanded(child: _DeliverTo()),
                          Gaps.x12,
                          CartButton(count: count),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        14,
                        kGutter,
                        0,
                      ),
                      child: _SearchPill(
                        label: l.msSearchAllPh,
                        onTap: () => context.pushTo(AppRoutes.shopFind),
                      ),
                    ),
                    if (featured != null) ...[
                      const SizedBox(height: 18),
                      Pad(
                        child: SizedBox(
                          height: 206,
                          child: BigBrandCard(
                            store: featured,
                            onOpen: () => _open(featured),
                          ),
                        ),
                      ),
                    ],
                    if (big.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      SecHead(
                        title: l.msBigBrands,
                        action: l.seeAll,
                        onAction: () {
                          final c = _allKey.currentContext;
                          if (c != null) {
                            Scrollable.ensureVisible(
                              c,
                              duration: const Duration(milliseconds: 420),
                              curve: Motion.ease,
                            );
                          }
                        },
                      ),
                      SizedBox(
                        height: 206,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            4,
                            kGutter,
                            6,
                          ),
                          itemCount: big.length,
                          separatorBuilder: (_, _) => Gaps.x12,
                          itemBuilder: (context, i) => FadeUp(
                            delay: Duration(milliseconds: 50 * i),
                            child: SizedBox(
                              width: 264,
                              child: BigBrandCard(
                                store: big[i],
                                onOpen: () => _open(big[i]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    // No other shop yet (only Cleany's, the banner): no
                    // filters and no empty "All stores".
                    if (stores.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: ChipsRow(
                          scroll: true,
                          bleed: false,
                          children: [
                            for (final (f, icon, label) in [
                              (_Filter.offers, AppIcon.tag, l.msFilterOffers),
                              (_Filter.free, AppIcon.truck, l.msFreeDelivery),
                              (_Filter.fast, AppIcon.lightning, l.msFilterFast),
                            ])
                              AppChip(
                                label: label,
                                icon: icon,
                                on: _on.contains(f),
                                onTap: () => setState(
                                  () => _on.contains(f)
                                      ? _on.remove(f)
                                      : _on.add(f),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(key: _allKey, height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: kGutter,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: Text(l.msAllShops, style: type.h2)),
                            Text(
                              l.msOpenNow(openNow),
                              style: type.bodyFont(
                                size: 13,
                                height: type.baseHeight,
                                color: CustomColors.ink3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gaps.y12,
                      if (shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            10,
                            kGutter,
                            0,
                          ),
                          child: Empty(
                            icon: AppIcon.store,
                            title: stores.isEmpty ? l.msEmptyT : l.msNoMatchT,
                            body: stores.isEmpty ? l.msEmptyB : l.msNoMatchB,
                          ),
                        )
                      else
                        Pad(
                          child: Column(
                            children: [
                              for (var i = 0; i < shown.length; i++) ...[
                                if (i > 0) Gaps.y10,
                                FadeUp(
                                  key: ValueKey('${_on.length}:${shown[i].id}'),
                                  delay: Duration(milliseconds: 30 * i),
                                  child: StoreRow(
                                    store: shown[i],
                                    // Not delivering here: listed, not open.
                                    onOpen: here(shown[i])
                                        ? () => _open(shown[i])
                                        : null,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                    if (orders.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      SecHead(
                        title: l.spYourOrders,
                        action: orders.length > 2 ? l.seeAll : null,
                        onAction: () => context.pushTo(AppRoutes.shopOrders),
                      ),
                      Pad(
                        child: Column(
                          children: [
                            for (
                              var i = 0;
                              i < orders.length && i < 2;
                              i++
                            ) ...[
                              if (i > 0) Gaps.y8,
                              OrderRow(
                                order: orders[i],
                                onOpen: () => context.pushTo(
                                  AppRoutes.shopOrderOf(orders[i].id),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const EndSpace(),
                    if (count > 0) const SizedBox(height: 72),
                    const TrackerSpace(),
                  ],
                ),
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: sab + 72 + tracker,
                  child: const StoreCartBar(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Deliver to · Home · Al Sadd ⌄": opens the address sheet.
class _DeliverTo extends ConsumerWidget {
  const _DeliverTo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final a = ref.watch(shopDeliveryAddressProvider);
    final where = a == null
        ? l.msSetAddress
        : '${context.addrLabel(a)} · ${context.addrArea(a)}';
    return Semantics(
      button: true,
      label: '${l.msDeliverTo}: $where',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showDeliverToSheet(context, ref),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.msDeliverTo,
              style: type.bodyFont(
                size: 12.5,
                height: type.baseHeight,
                color: CustomColors.ink3,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Ic(
                  AppIcon.pinFill,
                  size: 17,
                  color: CustomColors.goldInk,
                ),
                Gaps.x6,
                Flexible(
                  child: Text(
                    where,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.bodyFont(
                      size: 16,
                      weight: 650,
                      height: 1.25,
                      color: CustomColors.ink,
                    ),
                  ),
                ),
                Gaps.x4,
                const Ic(AppIcon.caretDown, size: 16, color: CustomColors.ink2),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The search bar that opens the search across the stores.
class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        height: 50,
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(16)),
        shadows: const [...Shadows.sh1, CssShadow.line(CustomColors.line2)],
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Ic(AppIcon.search, size: 20, color: CustomColors.ink3),
            Gaps.x12,
            Expanded(
              child: Text(
                label,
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
    ),
  );
}
