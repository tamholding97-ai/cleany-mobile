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
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/store_parts.dart';

/// Screen 2, one store (the branch that delivers to the address): its
/// banner with back and a search of this store, the info card over the
/// banner, "Shop by categories" and "Best sellers near you".
class ShopStorePage extends ConsumerStatefulWidget {
  const ShopStorePage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ShopStorePage> createState() => _ShopStorePageState();
}

class _ShopStorePageState extends ConsumerState<ShopStorePage> {
  late final ShopStoreStack _stack = ref.read(shopStoreStackProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Not while the tree builds: on the next microtask.
    Future.microtask(() => _stack.enter(widget.id));
  }

  @override
  void dispose() {
    final stack = _stack;
    final id = widget.id;
    Future.microtask(() => stack.leave(id));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(shopStoresProvider);
    final front = ref.watch(shopStorefrontProvider(widget.id));
    if (stores.hasValue && front == null) {
      // A link to a store that doesn't deliver here (or is gone).
      final l = context.l10n;
      return ShopNotFound(
        icon: AppIcon.store,
        title: l.msEmptyT,
        body: l.msNoMatchB,
        actionLabel: l.msAllShops,
        onAction: () => context.goTab(AppRoutes.shopTab),
      );
    }
    if (front == null) return ShopSkeletons.store(context);
    return ShopGate(
      skeleton: ShopSkeletons.store,
      builder: (context, data) => _StoreView(store: front, data: data),
    );
  }
}

class _StoreView extends StatelessWidget {
  const _StoreView({required this.store, required this.data});

  final Storefront store;
  final ShopData data;

  @override
  Widget build(BuildContext context) {
    final s = store;
    final l = context.l10n;
    final cat = data.catalog;
    final sat = MediaQuery.paddingOf(context).top;
    final sab = MediaQuery.paddingOf(context).bottom;
    final bannerH = sat + 176;
    final categories = [
      for (final c in cat.categories)
        if (cat.products.any((p) => p.category == c.key)) c,
    ];
    final best = [
      for (final p in cat.products)
        if (p.best || p.offer != null) p,
    ];
    final open = s.open && cat.open;
    return ScrolledBuilder(
      threshold: bannerH - sat - 54,
      builder: (context, scrolled) => Screen(
        children: [
          Expanded(
            child: Stack(
              children: [
                AppScroll(
                  expanded: false,
                  onRefresh: () => refreshShop(context),
                  children: [
                    SizedBox(
                      height: bannerH + 96,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: bannerH,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                StoreCover(cover: s.cover, dim: !open),
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: CssLinearGradient(
                                      angle: 180,
                                      colors: [
                                        Color(0x3317120E),
                                        Color(0x0017120E),
                                      ],
                                      stops: [0, 0.55],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PositionedDirectional(
                            start: kGutter,
                            end: kGutter,
                            top: bannerH - 70,
                            child: _InfoCard(store: s, open: open),
                          ),
                        ],
                      ),
                    ),
                    if (categories.isNotEmpty) ...[
                      const SizedBox(height: 30),
                      SecHead(title: l.msShopByCats),
                      Pad(
                        child: _CategoryGrid(
                          categories: categories,
                          onOpen: (k) =>
                              context.pushTo(AppRoutes.shopCategoryOf(k)),
                        ),
                      ),
                    ],
                    if (best.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      SecHead(
                        title: l.msBestNear,
                        action: l.seeAll,
                        onAction: () =>
                            context.pushTo(AppRoutes.shopCategoryOf('best')),
                      ),
                      ProductRail(
                        products: best,
                        onOpen: (p) =>
                            context.pushTo(AppRoutes.productOf(p.id)),
                      ),
                    ],
                    const EndSpace(small: true),
                    if (data.cart.count > 0) const SizedBox(height: 72),
                  ],
                ),
                AppNavBar(
                  over: true,
                  glass: true,
                  scrolled: scrolled,
                  title: context.fmt.l(s.name),
                  right: AppIconButton(
                    icon: AppIcon.search,
                    label: l.msSearchIn(context.fmt.l(s.name)),
                    variant: scrolled
                        ? IconButtonVariant.plain
                        : IconButtonVariant.glass,
                    onPressed: () => context.pushTo(AppRoutes.shopFindIn(s.id)),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: sab + 12,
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

/// The card over the banner: logo, name, "{branch} branch · serving your
/// area", and three tiles (time, fee, minimum). A closed store says when
/// it opens.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.store, required this.open});

  final Storefront store;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final s = store;
    final fee = s.deliveryFee;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(22)),
      shadows: const [...Shadows.sh2, CssShadow.line(CustomColors.line)],
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StoreLogo(name: s.name, logo: s.logo, size: 54),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmt.l(s.name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.displayFont(
                        size: 20,
                        weight: 650,
                        em: -0.01,
                        height: 1.2,
                        color: CustomColors.ink,
                      ),
                    ),
                    if (s.branch != null || !open)
                      Text(
                        !open && s.opensAt != null
                            ? '${l.msClosed} · ${storeOpensText(context, s.opensAt!)}'
                            : l.msServing(fmt.l(s.branch)),
                        maxLines: 2,
                        style: type.bodyFont(
                          size: 12.5,
                          height: type.baseHeight,
                          color: open ? CustomColors.ink3 : CustomColors.warn,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Gaps.y12,
          Row(
            children: [
              Expanded(
                child: _Tile(
                  label: l.msDeliveryTime,
                  value: s.etaMin == null || s.etaMax == null
                      ? '—'
                      : l.msEta(s.etaMin!, s.etaMax!),
                ),
              ),
              Gaps.x8,
              Expanded(
                child: _Tile(
                  label: l.msDeliveryFeeT,
                  value: fee == null
                      ? '—'
                      : fee <= 0
                      ? l.msFree
                      : fmt.money(fee),
                  good: fee != null && fee <= 0,
                ),
              ),
              Gaps.x8,
              Expanded(
                child: _Tile(
                  label: l.msMinOrderT,
                  value: (s.minOrder ?? 0) > 0
                      ? fmt.money(s.minOrder!)
                      : l.msNone,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, this.good = false});

  final String label, value;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return CssBox(
      color: CustomColors.paper2,
      radius: const BorderRadius.all(Radius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.bodyFont(
              size: 11.5,
              height: 1.3,
              color: CustomColors.ink3,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: type.bodyFont(
                size: 14.5,
                weight: 700,
                height: 1.3,
                color: good ? CustomColors.ok : CustomColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Shop by categories": four to a row, a picture (or the drawn still
/// life) over the name.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onOpen});

  final List<ShopCategory> categories;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 10.0;
      final w = (box.maxWidth - gap * 3) / 4;
      return Wrap(
        spacing: gap,
        runSpacing: 14,
        children: [
          for (final c in categories)
            SizedBox(
              width: w,
              child: Semantics(
                button: true,
                label: context.fmt.l(c.name),
                child: PressScale(
                  scale: 0.95,
                  onTap: () => onOpen(c.key),
                  child: Column(
                    children: [
                      ArtTile(
                        category: c.key,
                        width: w,
                        height: w,
                        radius: const BorderRadius.all(Radius.circular(18)),
                        shadows: cardShadows,
                        child: c.photo != null
                            ? AppImage(c.photo!, fit: BoxFit.cover)
                            : Padding(
                                padding: const EdgeInsets.all(4),
                                child: SceneArt(categoryKey: c.key),
                              ),
                      ),
                      Gaps.y6,
                      Text(
                        context.fmt.l(c.name),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.bodyFont(
                          size: 12.5,
                          weight: 550,
                          height: 1.25,
                          color: CustomColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
