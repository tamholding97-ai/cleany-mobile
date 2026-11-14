import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../../../../app/providers/refresh_actions.dart';

/// `ProductPage`.
class ProductPage extends ConsumerWidget {
  const ProductPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: ShopSkeletons.product,
    builder: (context, data) {
      final listed = data.catalog.productOf(id);
      // The catalogue's rows have no description: the product's own read
      // (`GET /shop/products/{id}`) brings it.
      final read = ref.watch(shopProductProvider(id));
      final full = read.value;
      final p = listed == null || full == null
          ? listed
          : listed.copyWith(desc: full.desc, how: full.how);
      if (p == null) {
        final l = context.l10n;
        return ShopNotFound(
          icon: AppIcon.store,
          title: l.spClosedT,
          body: l.spClosedB,
        );
      }
      return _Product(
        data: data,
        product: p,
        reading: full == null && read.isLoading,
      );
    },
  );
}

class _Product extends ConsumerStatefulWidget {
  const _Product({
    required this.data,
    required this.product,
    this.reading = false,
  });

  final ShopData data;
  final ShopProduct product;

  /// The description is still on its way (`GET /shop/products/{id}`).
  final bool reading;

  @override
  ConsumerState<_Product> createState() => _ProductState();
}

class _ProductState extends ConsumerState<_Product> {
  int _qty = 1;
  bool _busy = false;

  Future<void> _add(int n) async {
    setState(() => _busy = true);
    final ok = await addToCart(context, ref, widget.product, n);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _qty = 1;
    });
  }

  /// Already in the cart: the stepper is the cart's quantity (0 takes it
  /// out), as on the product cards.
  Future<void> _setInCart(int qty) async {
    if (_busy) return;
    Haptics.tap();
    setState(() => _busy = true);
    final r = await ref
        .read(shopStoreProvider.notifier)
        .setQty(widget.product.id, qty);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {},
      error: (e) => AppToast.show(context.shopError(e), icon: AppIcon.info),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final p = widget.product;
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final sat = MediaQuery.paddingOf(context).top;
    final inCart = data.cart.qtyOf(p.id);
    final settings = data.catalog.settings;
    final room = settings.cap(p.left) - inCart < 0
        ? 0
        : settings.cap(p.left) - inCart;
    final n = _qty.clamp(1, room < 1 ? 1 : room);
    final first = data.delivery.days.isEmpty
        ? null
        : data.delivery.days.first.firstOpen;
    final category = data.catalog.categoryOf(p.category);
    final related = [
      ...data.catalog.products.where(
        (x) => x.category == p.category && x.id != p.id,
      ),
      ...data.catalog.products.where((x) => x.best && x.category != p.category),
    ].take(6).toList();
    final out = p.state == StockState.out;
    final artH = sat + 330;
    return ScrolledBuilder(
      threshold: 240,
      builder: (context, scrolled) => Screen(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppScroll(
                    onRefresh: () => refreshShop(context),
                    expanded: false,
                    children: [
                      SizedBox(
                        height: artH - 18,
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minHeight: artH,
                          maxHeight: artH,
                          child: ArtTile(
                            category: p.category,
                            height: artH,
                            cy: 0.66,
                            padding: EdgeInsets.fromLTRB(24, sat + 54, 24, 30),
                            child: ProductArt(
                              art: p.art,
                              photo: p.photo,
                              scale: 1.06,
                            ),
                          ),
                        ),
                      ),
                      CssBox(
                        color: CustomColors.paper,
                        radius: const BorderRadius.vertical(
                          top: Radius.circular(26),
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          kGutter,
                          20,
                          kGutter,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Eyebrow(fmt.l(category?.name)),
                            Gaps.y8,
                            Text(
                              fmt.l(p.name),
                              style: type.displayFont(
                                size: 25,
                                weight: 650,
                                em: -0.02,
                                height: 1.1,
                                color: CustomColors.ink,
                              ),
                            ),
                            Gaps.y8,
                            _Meta(p: p),
                            Gaps.y14,
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Money(
                                  p.price,
                                  exact: true,
                                  style: type.displayFont(
                                    size: 26,
                                    weight: 650,
                                    em: -0.02,
                                    color: CustomColors.ink,
                                  ),
                                ),
                                _StockPill(p: p, firstSlot: first),
                              ],
                            ),
                            if (widget.reading) ...[
                              Gaps.y14,
                              const SkeletonArea(
                                child: SkeletonLines(
                                  lines: 3,
                                  height: 13,
                                  gap: 9,
                                ),
                              ),
                            ] else if (fmt.l(p.desc).isNotEmpty) ...[
                              Gaps.y14,
                              Text(
                                fmt.l(p.desc),
                                style: type.bodyFont(
                                  size: 15,
                                  height: 1.5,
                                  color: CustomColors.ink2,
                                ),
                              ),
                            ],
                            if (fmt.l(p.how).isNotEmpty) ...[
                              Gaps.y14,
                              _HowTo(text: fmt.l(p.how)),
                            ],
                            if (!out)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: inCart > 0
                                    ? _QtyCard(
                                        value: inCart,
                                        min: 0,
                                        max: math.max(
                                          inCart,
                                          settings.cap(p.left),
                                        ),
                                        sub: l.spInCartNow,
                                        onChanged: _busy ? null : _setInCart,
                                      )
                                    : _QtyCard(
                                        value: n,
                                        min: 1,
                                        max: room < 1 ? 1 : room,
                                        onChanged: (v) =>
                                            setState(() => _qty = v),
                                      ),
                              )
                            else
                              Note(text: l.spOutNote),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      SecHead(title: l.spRelated),
                      ProductRail(
                        products: related,
                        onOpen: (x) =>
                            context.pushTo(AppRoutes.productOf(x.id)),
                      ),
                      Gaps.y24,
                    ],
                  ),
                  AppNavBar(
                    over: true,
                    glass: true,
                    title: fmt.l(p.name),
                    scrolled: scrolled,
                    right: CartButton(count: data.cart.count, glass: !scrolled),
                  ),
                ],
              ),
            ),
            BottomBar(
              children: [
                Expanded(
                  child: AppButton(
                    block: true,
                    icon: AppIcon.bag,
                    loading: _busy,
                    // In the cart already: the stepper above changes it,
                    // so the button goes to the cart.
                    label: out
                        ? l.spOut
                        : inCart > 0
                        ? l.spViewCart(inCart)
                        : l.spAddCart(fmt.money(p.price * n, exact: true)),
                    onPressed: out
                        ? null
                        : inCart > 0
                        ? () => context.pushTo(AppRoutes.cart)
                        : () => _add(n),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.p});

  final ShopProduct p;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final style = type.bodyFont(
      size: 13.5,
      height: type.baseHeight,
      color: CustomColors.ink3,
    );
    return Row(
      children: [
        Text(context.fmt.l(p.size), style: style),
        // No rating yet (the API has no product reviews): the size alone.
        if (p.reviews > 0) ...[
          Gaps.x8,
          Text('·', style: style),
          Gaps.x8,
          const Ic(AppIcon.star, size: 14, color: CustomColors.gold),
          const SizedBox(width: 3),
          Text(
            p.rating.toStringAsFixed(1),
            style: type.bodyFont(
              size: 13.5,
              weight: 600,
              height: type.baseHeight,
              color: CustomColors.ink,
            ),
          ),
          Gaps.x8,
          Text('(${p.reviews})', style: style),
        ],
      ],
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.p, required this.firstSlot});

  final ShopProduct p;
  final DeliverySlot? firstSlot;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (p.state) {
      StockState.inStock => (
        CustomColors.okSoft,
        CustomColors.ok,
        AppIcon.checkCircle,
      ),
      StockState.low => (
        CustomColors.warnSoft,
        CustomColors.warn,
        AppIcon.hourglass,
      ),
      StockState.out => (
        CustomColors.paper3,
        CustomColors.ink2,
        AppIcon.xcircle,
      ),
    };
    final slot = firstSlot;
    final text = p.state == StockState.inStock && slot != null
        ? context.l10n.spInWhen(context.relLower(slot.from))
        : context.stockLine(p);
    return CssBox(
      height: 26,
      color: bg,
      radius: pillR,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Ic(icon, size: 12.5, color: fg),
          const SizedBox(width: 5),
          Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: context.type.bodyFont(
              size: 12.5,
              weight: 600,
              height: context.type.baseHeight,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _HowTo extends StatelessWidget {
  const _HowTo({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return CssBox(
      color: CustomColors.paper2,
      radius: const BorderRadius.all(Radius.circular(16)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Ic(AppIcon.list, size: 18, color: CustomColors.goldInk),
              Gaps.x8,
              Text(
                context.l10n.spHow,
                style: type.bodyFont(
                  size: 13.5,
                  weight: 650,
                  height: type.baseHeight,
                  color: CustomColors.ink,
                ),
              ),
            ],
          ),
          Gaps.y6,
          Text(
            text,
            style: type.bodyFont(
              size: 14,
              height: 1.45,
              color: CustomColors.ink2,
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyCard extends StatelessWidget {
  const _QtyCard({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.sub,
  });

  final int value, min, max;
  final String? sub;

  /// Null while the cart is being changed.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(18)),
      shadows: cardShadows,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.spQty,
                  style: type.bodyFont(
                    size: 14.5,
                    weight: 700,
                    height: type.baseHeight,
                    color: CustomColors.ink,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: type.tiny.copyWith(color: CustomColors.ink3),
                  ),
              ],
            ),
          ),
          Gaps.x12,
          IgnorePointer(
            ignoring: onChanged == null,
            child: QtyStep(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged ?? (_) {},
            ),
          ),
        ],
      ),
    );
  }
}
