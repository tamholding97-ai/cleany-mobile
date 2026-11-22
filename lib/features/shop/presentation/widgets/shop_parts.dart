import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../core/widgets/app_error.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import 'store_parts.dart';
import 'product_art.dart';
import 'shop_text.dart';

const pillR = BorderRadius.all(Radius.circular(Radii.pill));

/// `var(--sh-1), inset 0 0 0 1px var(--line)`.
const cardShadows = [...Shadows.sh1, CssShadow.line(CustomColors.line)];

/// A tile of tinted art: `.sp-it-art`, `.sp-line-art`, `.sp-othumb`...
class ArtTile extends StatelessWidget {
  const ArtTile({
    super.key,
    required this.category,
    required this.child,
    this.width,
    this.height,
    this.radius = BorderRadius.zero,
    this.padding,
    this.shadows = const [],
    this.cy = 0.7,
  });

  final String? category;
  final Widget child;
  final double? width, height;
  final BorderRadius radius;
  final EdgeInsets? padding;
  final List<CssShadow> shadows;
  final double cy;

  @override
  Widget build(BuildContext context) => CssBox(
    width: width,
    height: height,
    radius: radius,
    clip: true,
    gradient: tintOf(category, cy: cy),
    shadows: shadows,
    child: padding == null ? child : Padding(padding: padding!, child: child),
  );
}

/// `addToCart`: the toast, and the error if there's no room. A basket
/// of another shop asks first (`cart_other_store`): keep it, or clear it
/// and add.
Future<bool> addToCart(
  BuildContext context,
  WidgetRef ref,
  ShopProduct p, [
  int n = 1,
]) async {
  Haptics.tap();
  final name = context.fmt.l(p.name);
  final added = context.l10n.spAdded(name);
  final store = ref.read(shopStoreProvider.notifier);
  var result = await store.add(p.id, n);
  if (result.errorOrNull?.errorCode == 'cart_other_store' && context.mounted) {
    final clear = await showNewBasketSheet(
      context,
      from: ref.read(shopStoreProvider).value?.cart.store,
    );
    if (!clear || !context.mounted) return false;
    result = await store.add(p.id, n, replace: true);
  }
  return result.when(
    success: (_) {
      AppToast.show(added);
      return true;
    },
    error: (e) {
      if (context.mounted) {
        AppToast.error(context.shopError(e));
      }
      return false;
    },
  );
}

/// `.hdr-badge` inside `.sp-cart-btn`.
class _CartBadge extends StatelessWidget {
  const _CartBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: -2,
    end: -3,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Motion.spring,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: CssBox(
        constraints: const BoxConstraints(minWidth: 17),
        height: 17,
        color: CustomColors.err,
        radius: const BorderRadius.all(Radius.circular(9)),
        shadows: const [CssShadow(spread: 2, color: CustomColors.paper)],
        padding: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        child: Text(
          count > 9 ? '9+' : '$count',
          style: context.type.bodyFont(
            size: 10.5,
            weight: 700,
            height: 1,
            color: CustomColors.white,
          ),
        ),
      ),
    ),
  );
}

/// `CartButton`.
class CartButton extends StatelessWidget {
  const CartButton({super.key, required this.count, this.glass = false});

  final int count;
  final bool glass;

  @override
  Widget build(BuildContext context) => AppIconButton(
    icon: AppIcon.bag,
    label: count > 0 ? context.l10n.spCartN(count) : context.l10n.spCart,
    variant: glass ? IconButtonVariant.glass : IconButtonVariant.soft,
    onPressed: () => context.pushTo(AppRoutes.cart),
    children: [if (count > 0) _CartBadge(count)],
  );
}

/// `.sp-flag`.
class _Flag extends StatelessWidget {
  const _Flag({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg, fg;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: 8,
    start: 8,
    child: CssBox(
      height: 22,
      color: bg,
      radius: pillR,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.type.bodyFont(
              size: 11,
              weight: 650,
              height: context.type.baseHeight,
              color: fg,
            ),
          ),
        ],
      ),
    ),
  );
}

/// `ProductCard`.
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({super.key, required this.product, required this.onOpen});

  final ShopProduct product;
  final VoidCallback onOpen;

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  bool _busy = false;

  Future<void> _add() async {
    if (_busy) return;
    setState(() => _busy = true);
    await addToCart(context, ref, widget.product);
    if (mounted) setState(() => _busy = false);
  }

  /// One more or one less of what's in the cart (0 takes it out).
  Future<void> _setQty(int qty) async {
    if (_busy) return;
    Haptics.tap();
    setState(() => _busy = true);
    final r = await ref
        .read(shopStoreProvider.notifier)
        .setQty(widget.product.id, qty);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(success: (_) {}, error: (e) => AppToast.error(context.shopError(e)));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final out = p.state == StockState.out;
    final qty =
        ref
            .watch(shopStoreProvider)
            .value
            ?.cart
            .lines
            .where((x) => x.product.id == p.id)
            .fold<int>(0, (n, x) => n + x.qty) ??
        0;
    Widget art = Padding(
      padding: const EdgeInsets.all(10),
      child: ProductArt(art: p.art, photo: p.photo),
    );
    if (out) {
      art = Opacity(
        opacity: 0.45,
        child: ColorFiltered(colorFilter: grayscale(0.6), child: art),
      );
    }
    // The rating as a share of happy customers, when there are reviews.
    final likes = p.reviews > 0 ? (p.rating / 5 * 100).round() : null;
    // Several shops: the offer ("15% OFF", "Buy 1 Get 1"), else "Best
    // seller", as a tag on the picture.
    final multi = ref.watch(shopMultiStoreProvider);
    final tag = p.offer != null
        ? fmt.l(p.offer!.label)
        : multi && p.best
        ? l.msBestSellerTag
        : null;
    return Semantics(
      button: true,
      label: fmt.l(p.name),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The photo on its category's tinted tile (as before), the add
            // button over its corner.
            AspectRatio(
              aspectRatio: 1,
              child: ArtTile(
                category: p.category,
                radius: const BorderRadius.all(Radius.circular(18)),
                shadows: cardShadows,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    art,
                    if (tag != null && !out && p.state != StockState.low)
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: OfferBadge(label: tag),
                      )
                    else if (likes != null && !out && p.state != StockState.low)
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: _Badge(icon: AppIcon.thumbs, label: '$likes%'),
                      ),
                    if (p.state == StockState.low)
                      _Flag(
                        label: l.spLeft(p.left),
                        bg: CustomColors.warnSoft,
                        fg: CustomColors.warn,
                      ),
                    if (out)
                      _Flag(
                        label: l.spOut,
                        bg: const Color(0xBF17120E),
                        fg: CustomColors.white,
                      ),
                    if (!out)
                      PositionedDirectional(
                        end: 8,
                        bottom: 8,
                        child: qty == 0
                            ? _RoundButton(
                                icon: AppIcon.plus,
                                label: l.spAddName(fmt.l(p.name)),
                                busy: _busy,
                                onTap: _add,
                              )
                            : _QtyPill(
                                qty: qty,
                                busy: _busy,
                                max:
                                    ref
                                        .watch(shopStoreProvider)
                                        .value
                                        ?.catalog
                                        .settings
                                        .cap(p.left) ??
                                    p.left,
                                onMinus: () => _setQty(qty - 1),
                                onPlus: () => _setQty(qty + 1),
                              ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Money(
                  p.price,
                  exact: true,
                  style: type.displayFont(
                    size: 15,
                    weight: 700,
                    em: -0.01,
                    height: 1.2,
                    color: p.percentOff == null
                        ? CustomColors.ink
                        : CustomColors.err,
                  ),
                ),
                if (p.percentOff case final off?) ...[
                  Money(
                    p.wasPrice!,
                    exact: true,
                    style: type
                        .bodyFont(
                          size: 12,
                          height: 1.2,
                          color: CustomColors.ink4,
                        )
                        .copyWith(decoration: TextDecoration.lineThrough),
                  ),
                  CssBox(
                    color: CustomColors.errSoft,
                    radius: const BorderRadius.all(Radius.circular(6)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    child: Text(
                      l.msOffPct(off),
                      style: type.bodyFont(
                        size: 11,
                        weight: 700,
                        height: 1.25,
                        color: CustomColors.err,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (p.best && !multi) ...[
              const SizedBox(height: 2),
              Text(
                '\u{1F525} ${l.spBestSeller}',
                style: type.bodyFont(
                  size: 12.5,
                  weight: 650,
                  height: 1.25,
                  color: const Color(0xFFE2541B),
                ),
              ),
            ],
            const SizedBox(height: 2),
            Text(
              fmt.l(p.name),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.bodyFont(
                size: 13.5,
                weight: 500,
                height: 1.25,
                color: CustomColors.ink,
              ),
            ),
            if (fmt.l(p.size).isNotEmpty)
              Text(
                fmt.l(p.size),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.bodyFont(
                  size: 12,
                  height: 1.3,
                  color: CustomColors.ink3,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small white pill over the photo's corner (the rating).
class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final AppIcon icon;
  final String label;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.night,
    radius: pillR,
    padding: const EdgeInsets.fromLTRB(8, 3, 9, 3),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Ic(icon, size: 13, color: CustomColors.white),
        Text(
          label,
          textDirection: TextDirection.ltr,
          style: context.type.bodyFont(
            size: 12,
            weight: 650,
            height: 1.2,
            color: CustomColors.white,
          ),
        ),
      ],
    ),
  );
}

/// The dark round "+" on a product that isn't in the cart.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.busy,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: busy ? 0.4 : 1,
    duration: const Duration(milliseconds: 200),
    child: PressScale(
      scale: 0.9,
      duration: const Duration(milliseconds: 150),
      semanticLabel: label,
      onTap: busy ? null : onTap,
      child: CssBox(
        width: 40,
        height: 40,
        color: const Color(0xE617120E),
        radius: pillR,
        alignment: Alignment.center,
        child: Ic(icon, size: 19, color: CustomColors.white),
      ),
    ),
  );
}

/// "− 2 +" over the photo once the product is in the cart.
class _QtyPill extends StatelessWidget {
  const _QtyPill({
    required this.qty,
    required this.busy,
    required this.max,
    required this.onMinus,
    required this.onPlus,
  });

  final int qty, max;
  final bool busy;
  final VoidCallback onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canAdd = !busy && qty < max;
    Widget tap(AppIcon icon, String label, VoidCallback? onTap) => PressScale(
      scale: 0.85,
      semanticLabel: label,
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 40,
        child: Center(
          child: Ic(
            icon,
            size: 17,
            color: onTap == null ? CustomColors.nightFg2 : CustomColors.white,
          ),
        ),
      ),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: CssBox(
        height: 40,
        color: const Color(0xE617120E),
        radius: pillR,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            tap(AppIcon.minus, l.spLess, busy ? null : onMinus),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: Text(
                '$qty',
                key: ValueKey(qty),
                style: context.type.displayFont(
                  size: 15,
                  weight: 650,
                  height: 1.2,
                  color: CustomColors.white,
                ),
              ),
            ),
            tap(AppIcon.plus, l.spMore, canAdd ? onPlus : null),
          ],
        ),
      ),
    );
  }
}

/// `.sp-grid`: two equal columns, each row as tall as its tallest card.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, required this.onOpen});

  final List<ShopProduct> products;
  final ValueChanged<ShopProduct> onOpen;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < products.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _cell(products[i])),
              Gaps.x12,
              Expanded(
                child: i + 1 < products.length
                    ? _cell(products[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kGutter),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Gaps.y12,
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _cell(ShopProduct p) =>
      ProductCard(key: ValueKey(p.id), product: p, onOpen: () => onOpen(p));
}

/// `.sp-rail`.
class ProductRail extends StatelessWidget {
  const ProductRail({super.key, required this.products, required this.onOpen});

  final List<ShopProduct> products;
  final ValueChanged<ShopProduct> onOpen;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const BouncingScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 8),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < products.length; i++) ...[
            if (i > 0) Gaps.x12,
            SizedBox(
              width: 156,
              child: ProductCard(
                key: ValueKey(products[i].id),
                product: products[i],
                onOpen: () => onOpen(products[i]),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

/// `CategoryTiles`.
class CategoryTiles extends StatelessWidget {
  const CategoryTiles({
    super.key,
    required this.categories,
    required this.onOpen,
  });

  final List<ShopCategory> categories;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    Widget tile(int i) {
      final c = categories[i];
      return FadeUp(
        duration: const Duration(milliseconds: 450),
        delay: Duration(milliseconds: i * 35),
        child: PressScale(
          scale: 0.97,
          onTap: () => onOpen(c.key),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArtTile(
                category: c.key,
                height: 94,
                radius: const BorderRadius.all(Radius.circular(18)),
                padding: const EdgeInsets.only(top: 4),
                shadows: const [CssShadow.line(CustomColors.line)],
                child: SceneArt(categoryKey: c.key),
              ),
              const SizedBox(height: 7),
              Text(
                fmt.l(c.name),
                textAlign: TextAlign.center,
                style: type.bodyFont(
                  size: 12.5,
                  weight: 600,
                  height: 1.2,
                  color: CustomColors.ink,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 12, kGutter, 0),
      child: Column(
        children: [
          for (var row = 0; row < categories.length; row += 3) ...[
            if (row > 0) Gaps.y12,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = row; i < row + 3; i++) ...[
                  if (i > row) Gaps.x10,
                  Expanded(
                    child: i < categories.length
                        ? tile(i)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// `StatusPillShop`.
class ShopStatusPill extends StatelessWidget {
  const ShopStatusPill({super.key, required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (order.status) {
      ShopStatus.confirmed => (CustomColors.infoSoft, CustomColors.info),
      ShopStatus.packed => (CustomColors.goldSoft, CustomColors.goldInk),
      ShopStatus.out => (CustomColors.night, CustomColors.gold),
      ShopStatus.delivered => (CustomColors.okSoft, CustomColors.ok),
      _ => (CustomColors.paper3, CustomColors.ink3),
    };
    return CssBox(
      height: 24,
      color: bg,
      radius: pillR,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CssBox(width: 6, height: 6, color: fg, radius: pillR),
          Gaps.x6,
          Text(
            context.orderTitle(order),
            maxLines: 1,
            softWrap: false,
            style: context.type.bodyFont(
              size: 11.5,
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

/// `OrderRow`.
class OrderRow extends StatelessWidget {
  const OrderRow({super.key, required this.order, required this.onOpen});

  final ShopOrder order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final o = order;
    final thumbs = o.items.take(3).toList();
    final line2 = o.status == ShopStatus.delivered
        ? l.spDeliveredOn(fmt.dayMonth(o.deliveredAt ?? o.delivery.to))
        : o.status == ShopStatus.cancelled
        // Who and why, as on the order's page (C144).
        ? [
            l.spCancelledOn(fmt.dayMonth(o.cancelledAt ?? o.placedAt)),
            ?context.cancelLine(o),
          ].join(' · ')
        : o.isVisit
        ? l.spWithVisitWhen(context.relDay(o.delivery.from))
        : context.orderWhen(o);
    return PressScale(
      scale: 1,
      onTap: onOpen,
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(20)),
        shadows: cardShadows,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Row(
          children: [
            _Thumbs(items: thumbs),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (o.store case final store?) ...[
                    StoreLine(store: store, size: 18),
                    Gaps.y4,
                  ],
                  // The whole ref; the pill moves under it when both don't
                  // fit (QA B #13: "CS-202…" at 360 dp and font 1.3).
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        o.ref,
                        style: mono(
                          type.bodyFont(
                            size: 13,
                            weight: 650,
                            height: type.baseHeight,
                            color: CustomColors.ink,
                          ),
                        ),
                      ),
                      ShopStatusPill(order: o),
                    ],
                  ),
                  Gaps.y4,
                  DefaultTextStyle(
                    style: type.rowSub,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${context.productsLabel(o.productCount)} · '),
                        Money(o.total, exact: true, style: type.rowSub),
                      ],
                    ),
                  ),
                  Text(line2, style: type.rowSub),
                ],
              ),
            ),
            Gaps.x12,
            const Ic(
              AppIcon.chev,
              size: 16,
              color: CustomColors.ink4,
              flip: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// `.sp-othumbs`.
class _Thumbs extends StatelessWidget {
  const _Thumbs({required this.items});

  final List<OrderItem> items;

  static const _r = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final thumb = ArtTile(
        category: items[i].category,
        width: 40,
        height: 40,
        radius: _r,
        shadows: const [CssShadow(spread: 2, color: CustomColors.card)],
        child: ProductArt(art: items[i].art, photo: items[i].photo),
      );
      children.add(
        i == 0
            ? thumb
            : Padding(
                padding: EdgeInsetsDirectional.only(start: 26.0 * i),
                child: thumb,
              ),
      );
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }
}

/// `QtyStep`.
class QtyStep extends StatelessWidget {
  const QtyStep({
    super.key,
    required this.value,
    this.min = 0,
    required this.max,
    required this.onChanged,
    this.small = false,
  });

  final int value, min, max;
  final ValueChanged<int> onChanged;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final size = small ? 30.0 : 34.0;
    final font = small ? 15.0 : 16.0;
    final gap = small ? 10.0 : 12.0;
    final minusIcon = value <= 1 && min == 0 ? AppIcon.trash : AppIcon.minus;
    Widget button({
      required bool on,
      required bool enabled,
      required AppIcon icon,
      required VoidCallback onTap,
      required String label,
    }) => AnimatedOpacity(
      opacity: enabled ? 1 : 0.3,
      duration: const Duration(milliseconds: 200),
      child: PressScale(
        scale: 0.9,
        duration: const Duration(milliseconds: 150),
        semanticLabel: label,
        onTap: enabled
            ? () {
                Haptics.select();
                onTap();
              }
            : null,
        child: CssBox(
          width: size,
          height: size,
          color: on ? CustomColors.night : CustomColors.card,
          radius: pillR,
          shadows: on ? const [] : const [CssShadow.line(CustomColors.line2)],
          alignment: Alignment.center,
          child: Ic(
            icon,
            size: font,
            color: on ? CustomColors.white : CustomColors.ink,
          ),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(
          on: false,
          enabled: value > min,
          icon: minusIcon,
          onTap: () => onChanged(value - 1),
          label: context.l10n.decrease,
        ),
        SizedBox(width: gap),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 18),
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: context.type.displayFont(
              size: font,
              weight: 650,
              tabular: true,
              color: CustomColors.ink,
            ),
          ),
        ),
        SizedBox(width: gap),
        button(
          on: true,
          enabled: value < max,
          icon: AppIcon.plus,
          onTap: () => onChanged(value + 1),
          label: context.l10n.increase,
        ),
      ],
    );
  }
}

/// `.large-title` with `paddingTop: 0`, under a [AppNavBar].
class UnderBarTitle extends StatelessWidget {
  const UnderBarTitle(this.title, {super.key, this.sub});

  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: type.largeTitle),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                sub!,
                style: type.body.copyWith(color: CustomColors.ink3),
              ),
            ),
        ],
      ),
    );
  }
}

/// `.sp-sum`: three rows; the last is the total.
class ShopSummary extends StatelessWidget {
  const ShopSummary({
    super.key,
    required this.subtotal,
    required this.fee,
    required this.total,
    this.inCard = false,
  });

  final num subtotal, fee, total;
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final base = type.bodyFont(
      size: 14,
      height: type.baseHeight,
      color: CustomColors.ink2,
    );
    final tot = type.displayFont(
      size: 17,
      weight: 650,
      height: type.baseHeight,
      color: CustomColors.ink,
    );
    Widget row(String k, Widget v) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: base),
        Gaps.x12,
        Flexible(child: v),
      ],
    );
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        row(l.spProducts, Money(subtotal, exact: true, style: base)),
        const SizedBox(height: 7),
        row(
          l.spDelivery,
          fee != 0
              ? Money(fee, exact: true, style: base)
              : Text(
                  l.spFree,
                  style: base.weight(650).copyWith(color: CustomColors.ok),
                ),
        ),
        const SizedBox(height: 7),
        CssBox(
          border: const Border(top: BorderSide(color: CustomColors.line)),
          padding: const EdgeInsets.only(top: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.total, style: tot),
              Gaps.x12,
              Flexible(child: Money(total, exact: true, style: tot)),
            ],
          ),
        ),
      ],
    );
    if (!inCard) return summary;
    return CssBox(
      border: const Border(top: BorderSide(color: CustomColors.line)),
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 4),
      child: summary,
    );
  }
}

/// `nav.reset` to the Shop tab, then this page on top: an order placed.
/// Takes the router, not a context: by now the page that asked may be gone
/// (placing an order empties the cart, which rebuilds Checkout).
void resetToShopThen(GoRouter router, String path) {
  router.go(AppRoutes.shopTab);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NavRequest.fadeNext();
    router.push(path);
  });
}

/// `.bk-label`.
class BkLabel extends StatelessWidget {
  const BkLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: context.type.bodyFont(
        size: 15,
        weight: 650,
        height: context.type.baseHeight,
        color: CustomColors.ink,
      ),
    ),
  );
}

/// `ShopClosed` / `NotFound`: the page when there's nothing to show.
class ShopNotFound extends StatelessWidget {
  const ShopNotFound({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final AppIcon icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Screen(
    children: [
      const AppNavBar(),
      AppScroll(
        children: [
          Pad(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Empty(
                icon: icon,
                title: title,
                body: body,
                action: actionLabel == null
                    ? null
                    : AppButton(
                        variant: ButtonVariant.soft,
                        label: actionLabel,
                        onPressed: onAction,
                      ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Waits for the shop's data: the page's [skeleton] meanwhile (the
/// prototype's data is synchronous and has none; the API's isn't). On an
/// error, a retry.
class ShopGate extends ConsumerWidget {
  const ShopGate({
    super.key,
    required this.builder,
    this.nav = true,
    this.skeleton,
  });

  final Widget Function(BuildContext context, ShopData data) builder;
  final bool nav;

  /// The page's own skeleton (`ShopSkeletons`); a plain page skeleton if
  /// null and [nav], else paper.
  final WidgetBuilder? skeleton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(shopStoreProvider);
    final store = ref.watch(shopCurrentStoreProvider);
    // Another shop's catalogue while the open one loads: its skeleton.
    if (async.value case final data? when data.storeId == store) {
      return builder(context, data);
    }
    final hasError = async.hasError && !async.isLoading;
    if (!hasError) {
      if (skeleton != null) return skeleton!(context);
      if (nav) return const PageSkeleton();
    }
    return Screen(
      children: [
        if (nav) const AppNavBar() else const SizedBox.shrink(),
        Expanded(
          child: hasError
              ? AppError(
                  error: async.error,
                  onRetry: () => ref.invalidate(shopStoreProvider),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// `.sp-bar`.
class ShopProgressBar extends StatelessWidget {
  const ShopProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => CssBox(
      height: 6,
      width: double.infinity,
      color: CustomColors.paper3,
      radius: const BorderRadius.all(Radius.circular(3)),
      clip: true,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Motion.ease,
        width: c.maxWidth * value,
        height: 6,
        decoration: const BoxDecoration(
          gradient: CustomColors.champ,
          borderRadius: BorderRadius.all(Radius.circular(3)),
        ),
      ),
    ),
  );
}

/// `.sp-it`: a line in the cart summary or on an order.
class ShopItemRow extends StatelessWidget {
  const ShopItemRow({
    super.key,
    required this.category,
    required this.art,
    required this.name,
    required this.size,
    required this.qty,
    required this.total,
    this.photo,
    this.divider = false,
    this.onTap,
  });

  final String? category, photo;
  final String art, name, size;
  final int qty;
  final num total;
  final bool divider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: divider
            ? const Border(top: BorderSide(color: CustomColors.line))
            : null,
      ),
      child: Row(
        children: [
          ArtTile(
            category: category,
            width: 46,
            height: 46,
            radius: const BorderRadius.all(Radius.circular(12)),
            child: ProductArt(art: art, photo: photo),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: type.bodyFont(
                    size: 13.5,
                    weight: 600,
                    height: 1.25,
                    color: CustomColors.ink,
                  ),
                ),
                Text(
                  // No dangling "·" when there's no size.
                  [if (size.trim().isNotEmpty) size, '×$qty'].join(' · '),
                  style: type.tiny.copyWith(color: CustomColors.ink3),
                ),
              ],
            ),
          ),
          Gaps.x12,
          Money(
            total,
            exact: true,
            style: type.displayFont(
              size: 14,
              weight: 650,
              height: type.baseHeight,
              color: CustomColors.ink,
            ),
          ),
        ],
      ),
    );
    return onTap == null
        ? row
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: row,
          );
  }
}
