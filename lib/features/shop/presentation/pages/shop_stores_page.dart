import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/refresh_actions.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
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
import '../widgets/store_parts.dart';

/// The Shop tab with several shops: search, the shops' tags, the shops
/// with an offer, then every shop (open first). A shop opens its page.
class ShopStoresPage extends ConsumerStatefulWidget {
  const ShopStoresPage({super.key});

  @override
  ConsumerState<ShopStoresPage> createState() => _ShopStoresPageState();
}

class _ShopStoresPageState extends ConsumerState<ShopStoresPage> {
  /// The chosen tag, as shown (in the member's language); null: all.
  String? _tag;

  void _open(Storefront s) => context.pushTo(AppRoutes.shopStoreOf(s.id));

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(shopStoresProvider).value ?? const [];
    final data = ref.watch(shopStoreProvider).value;
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final tags = <String>{
      for (final s in stores)
        for (final t in s.tags) fmt.l(t),
    }.toList();
    final tag = tags.contains(_tag) ? _tag : null;
    final shown = [
      for (final open in [true, false])
        for (final s in stores)
          if (s.open == open &&
              (tag == null || s.tags.any((t) => fmt.l(t) == tag)))
            s,
    ];
    final featured = [
      for (final s in stores)
        if (s.open && s.promo != null) s,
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
                        14,
                        kGutter,
                        0,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.msListT,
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
                                  l.msListSub,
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
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        14,
                        kGutter,
                        0,
                      ),
                      child: _SearchPill(
                        label: l.msSearchPh,
                        onTap: () => context.pushTo(AppRoutes.shopFind),
                      ),
                    ),
                    if (tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: ChipsRow(
                          scroll: true,
                          bleed: false,
                          children: [
                            AppChip(
                              label: l.msAll,
                              on: tag == null,
                              onTap: () => setState(() => _tag = null),
                            ),
                            for (final t in tags)
                              AppChip(
                                label: t,
                                on: tag == t,
                                onTap: () =>
                                    setState(() => _tag = tag == t ? null : t),
                              ),
                          ],
                        ),
                      ),
                    if (tag == null && featured.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Pad(child: Eyebrow(l.msFeatured)),
                      SizedBox(
                        height: 158,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(
                            kGutter,
                            8,
                            kGutter,
                            4,
                          ),
                          itemCount: featured.length,
                          separatorBuilder: (_, _) => Gaps.x12,
                          itemBuilder: (context, i) => FadeUp(
                            delay: Duration(milliseconds: 60 * i),
                            child: SizedBox(
                              width: featured.length == 1
                                  ? MediaQuery.sizeOf(context).width -
                                        kGutter * 2
                                  : 290,
                              child: StoreFeaturedCard(
                                store: featured[i],
                                onOpen: () => _open(featured[i]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SecHead(
                      title: tag ?? l.msAllShops,
                      action: l.msShopsN(shown.length),
                    ),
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
                              if (i > 0) Gaps.y16,
                              FadeUp(
                                key: ValueKey('${tag ?? ''}:${shown[i].id}'),
                                delay: Duration(milliseconds: 40 * i),
                                child: StoreCard(
                                  store: shown[i],
                                  onOpen: () => _open(shown[i]),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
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
                    // The basket bar and the live order's tracker.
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

/// The search bar that opens the search across the shops.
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
