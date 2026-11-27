import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/refresh_actions.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/card_deck.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/app_error.dart';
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

/// The filter chips: the server's (`filters`, C176), else these three
/// in the app's words until it sends them.
List<StoreFilter> storeFilterChips(BuildContext context, ShopMart? mart) {
  final l = context.l10n;
  final server = mart?.filters ?? const <StoreFilter>[];
  if (server.isNotEmpty) return server;
  return [
    StoreFilter(key: 'offers', label: l.msFilterOffers, icon: 'tag'),
    StoreFilter(key: 'free_delivery', label: l.msFreeDelivery, icon: 'truck'),
    StoreFilter(key: 'fast', label: l.msFilterFast, icon: 'lightning'),
  ];
}

class _ShopStoresPageState extends ConsumerState<ShopStoresPage> {
  /// The filters on, in the chips' order (all must match).
  final _on = <String>[];

  void _open(Storefront s) => context.pushTo(AppRoutes.shopStoreOf(s.id));

  @override
  Widget build(BuildContext context) {
    final mart = ref.watch(shopMartProvider).value;
    final listed = ref.watch(shopStoresProvider).value ?? const [];
    // Owner, 26 Nov: the design's page always: Cleany's own shop is one of
    // the stores (in Big brands and All stores), not a banner of its own.
    final featured = mart?.featured;
    final all = mart == null ? listed : [?featured, ...mart.stores];
    final chips = storeFilterChips(context, mart);
    final keys = [
      for (final c in chips)
        if (_on.contains(c.key)) c.key,
    ];
    // With filters on, the server's filtered list (`/shop/stores?filter=`).
    final filtered = keys.isEmpty
        ? null
        : ref.watch(shopFilteredStoresProvider(keys.join(',')));
    final stores = filtered == null ? all : filtered.value?.items ?? const [];
    final data = ref.watch(shopStoreProvider).value;
    final l = context.l10n;
    final type = context.type;
    bool here(Storefront s) => s.deliversHere != false;
    // Open first, then closed; the ones that don't deliver here last.
    final shown = [
      for (final open in [true, false])
        for (final s in stores)
          if (here(s) && s.open == open) s,
      for (final s in stores)
        if (!here(s)) s,
    ];
    // Counted here: the server's `openCount` leaves Cleany's own shop out.
    final openNow = shown.where((s) => s.open && here(s)).length;
    final brands = mart?.brands ?? const <Storefront>[];
    final big = [
      // Cleany's shop first, then the server's big brands.
      if (featured != null && featured.open && here(featured)) featured,
      for (final s in brands)
        if (s.id != featured?.id) s,
      if (mart == null)
        for (final s in stores)
          if (s.featured && s.open) s,
    ];
    final orders = data?.orders ?? const <ShopOrder>[];
    final count = data?.cart.count ?? 0;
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
                    if (big.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      SecHead(
                        title: l.msBigBrands,
                        action: l.seeAll,
                        onAction: () => context.pushTo(
                          AppRoutes.shopStoresAll(bigBrand: true),
                        ),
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
                    if (orders.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      SecHead(title: l.spYourOrders),
                      Pad(
                        child: _OrderDeck(
                          orders: orders,
                          onOpen: (o) =>
                              context.pushTo(AppRoutes.shopOrderOf(o.id)),
                          onSeeAll: () => context.pushTo(AppRoutes.shopOrders),
                        ),
                      ),
                    ],
                    // Owner, 26 Nov: Big brands, your orders, then the
                    // filters and All stores (none listed: neither).
                    if (all.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: ChipsRow(
                          scroll: true,
                          bleed: false,
                          children: [
                            for (final f in chips)
                              AppChip(
                                label: f.label,
                                // The server's icon names (`zap`: ours is
                                // `lightning`).
                                icon:
                                    AppIcon.fromName(f.icon) ??
                                    (f.icon == 'zap'
                                        ? AppIcon.lightning
                                        : null),
                                on: _on.contains(f.key),
                                onTap: () => setState(
                                  () => _on.contains(f.key)
                                      ? _on.remove(f.key)
                                      : _on.add(f.key),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: kGutter,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: Text(l.msAllShops, style: type.h2)),
                            if (filtered == null || filtered.hasValue)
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
                      if (filtered != null &&
                          !filtered.hasValue &&
                          filtered.hasError)
                        AppError(
                          error: filtered.error,
                          onRetry: () => ref.invalidate(
                            shopFilteredStoresProvider(keys.join(',')),
                          ),
                        )
                      else if (filtered != null && !filtered.hasValue)
                        const SkeletonArea(
                          child: SkeletonList(
                            count: 3,
                            gap: 10,
                            item: SkeletonCard(leading: 64, leadingRadius: 16),
                          ),
                        )
                      else if (shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            10,
                            kGutter,
                            0,
                          ),
                          child: Empty(
                            icon: AppIcon.store,
                            title: all.isEmpty ? l.msEmptyT : l.msNoMatchT,
                            body: all.isEmpty ? l.msEmptyB : l.msNoMatchB,
                          ),
                        )
                      else
                        Pad(
                          child: Column(
                            children: [
                              for (var i = 0; i < shown.length; i++) ...[
                                if (i > 0) Gaps.y10,
                                FadeUp(
                                  key: ValueKey(
                                    '${keys.join()}:${shown[i].id}',
                                  ),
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
                    const EndSpace(),
                    const TrackerSpace(),
                  ],
                ),
                // No cart bar here (owner, 26 Nov): the cart button at the top
                // already shows the basket.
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

/// "Your orders" on the Mart: the orders under way first, then the
/// latest, as Home's deck of cards (one behind another, swipe for the
/// next, dots under it). One order: one card. "See all" when the orders
/// are more than the deck holds.
class _OrderDeck extends StatelessWidget {
  const _OrderDeck({
    required this.orders,
    required this.onOpen,
    required this.onSeeAll,
  });

  final List<ShopOrder> orders;
  final ValueChanged<ShopOrder> onOpen;
  final VoidCallback onSeeAll;

  static const max = 5;

  @override
  Widget build(BuildContext context) {
    final deck = [
      ...orders.where((o) => o.isLive),
      ...orders.where((o) => !o.isLive),
    ].take(max).toList();
    return CardDeck(
      count: deck.length,
      keyPrefix: 'orders-deck',
      radius: 20,
      semanticsLabel: (i) => deck[i].ref,
      onSeeAll: orders.length > deck.length ? onSeeAll : null,
      card: (context, i, front) =>
          OrderRow(order: deck[i], onOpen: () => onOpen(deck[i])),
    );
  }
}
