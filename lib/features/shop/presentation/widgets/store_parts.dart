import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';

const _r16 = BorderRadius.all(Radius.circular(16));
const _r22 = BorderRadius.all(Radius.circular(22));

/// When a closed shop opens: "8:00 AM", or "Tomorrow 8:00 AM".
String storeOpensText(BuildContext context, DateTime at) {
  final time = context.fmt.time(at);
  return context.fmt.daysFromToday(at) == 0
      ? time
      : '${context.relDay(at)} $time';
}

/// A shop's logo: its picture, else its initial on the gold paper. Never
/// a made-up mark.
class StoreLogo extends StatelessWidget {
  const StoreLogo({
    super.key,
    required this.name,
    this.logo,
    this.size = 44,
    this.ring = false,
  });

  final Bilingual name;
  final String? logo;
  final double size;

  /// A white ring and a shadow, over a cover.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.all(Radius.circular(size * 0.3));
    final label = context.fmt.l(name).trim();
    final initial = label.isEmpty ? '·' : label.characters.first;
    final src = logo;
    return CssBox(
      width: size,
      height: size,
      radius: r,
      color: CustomColors.card,
      clip: true,
      shadows: ring
          ? const [
              ...Shadows.sh2,
              CssShadow(spread: 3, color: CustomColors.card),
            ]
          : const [CssShadow.line(CustomColors.line2)],
      child: src != null && src.isNotEmpty
          ? AppImage(src, width: size, height: size)
          : DecoratedBox(
              decoration: const BoxDecoration(gradient: CustomColors.champ),
              child: Center(
                child: Text(
                  initial,
                  style: context.type.displayFont(
                    size: size * 0.44,
                    weight: 700,
                    height: 1,
                    color: CustomColors.night,
                  ),
                ),
              ),
            ),
    );
  }
}

/// A shop's cover picture, else the Cleany placeholder.
class StoreCover extends StatelessWidget {
  const StoreCover({super.key, this.cover, this.dim = false});

  final String? cover;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final src = cover;
    Widget pic = src != null && src.isNotEmpty
        ? AppImage(src, fit: BoxFit.cover)
        : const CleanyImagePlaceholder(pulse: false);
    if (dim) {
      pic = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.33, 0.59, 0.11, 0, 0, //
          0.33, 0.59, 0.11, 0, 0, //
          0.33, 0.59, 0.11, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: pic,
      );
    }
    return pic;
  }
}

/// ★ 4.9 (1,240) · 25–35 min · Delivery QAR 10 · Min. order QAR 30: what
/// the shop sends, nothing more.
class StoreMeta extends StatelessWidget {
  const StoreMeta({super.key, required this.store, this.minOrder = true});

  final Storefront store;
  final bool minOrder;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final s = store;
    final text = type.bodyFont(
      size: 12.5,
      height: type.baseHeight,
      color: CustomColors.ink3,
    );
    Widget item(AppIcon icon, String label, {Color? color}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Ic(icon, size: 14, color: color ?? CustomColors.ink3),
        Gaps.x4,
        Flexible(
          child: Text(
            label,
            style: color == null ? text : text.copyWith(color: color),
          ),
        ),
      ],
    );
    final fee = s.deliveryFee;
    final items = <Widget>[
      if ((s.rating ?? 0) > 0) Rating(value: s.rating!, count: s.ratingCount),
      if (s.etaMin != null && s.etaMax != null)
        item(AppIcon.clock, l.msEta(s.etaMin!, s.etaMax!)),
      if (fee != null)
        fee <= 0
            ? item(AppIcon.truck, l.msFreeDelivery, color: CustomColors.ok)
            : item(AppIcon.truck, l.msFee(fmt.money(fee))),
      if (minOrder && (s.minOrder ?? 0) > 0)
        item(AppIcon.bag, l.msMinOrder(fmt.money(s.minOrder!))),
    ];
    return Wrap(spacing: 12, runSpacing: 4, children: items);
  }
}

/// The ribbon over a cover: the shop's own offer.
class _Ribbon extends StatelessWidget {
  const _Ribbon(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => CssBox(
    gradient: CustomColors.champBtn,
    radius: const BorderRadius.all(Radius.circular(Radii.pill)),
    shadows: Shadows.sh1,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Ic(AppIcon.tag, size: 13, color: CustomColors.night),
        Gaps.x4,
        Text(
          label,
          style: context.type.bodyFont(
            size: 12,
            weight: 650,
            height: 1.2,
            color: CustomColors.night,
          ),
        ),
      ],
    ),
  );
}

/// "Closed · Opens 8:00 AM" over a closed shop's cover.
class _ClosedTag extends StatelessWidget {
  const _ClosedTag({required this.store});

  final Storefront store;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final at = store.opensAt;
    return CssBox(
      color: const Color(0xD917120E),
      radius: const BorderRadius.all(Radius.circular(Radii.pill)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Ic(AppIcon.moon, size: 13, color: CustomColors.nightFg),
          Gaps.x6,
          Flexible(
            child: Text(
              at == null
                  ? l.msClosed
                  : '${l.msClosed} · ${l.msOpensAt(storeOpensText(context, at))}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyFont(
                size: 12,
                weight: 600,
                height: 1.2,
                color: CustomColors.nightFg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One shop in the list: the cover with the logo over its lower edge,
/// the name, tagline, rating, time, fee and minimum order. A closed shop
/// is dimmed with when it opens; it still opens to browse.
class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.store, required this.onOpen});

  final Storefront store;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final l = context.l10n;
    final s = store;
    final free = s.freeOver;
    return Semantics(
      button: true,
      label: fmt.l(s.name),
      child: PressScale(
        scale: 0.985,
        onTap: onOpen,
        child: CssBox(
          color: CustomColors.card,
          radius: _r22,
          clip: true,
          shadows: const [...Shadows.sh1, CssShadow.line(CustomColors.line)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 132,
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    Opacity(
                      opacity: s.open ? 1 : 0.7,
                      child: StoreCover(cover: s.cover, dim: !s.open),
                    ),
                    if (s.promo != null && s.open)
                      PositionedDirectional(
                        top: 12,
                        start: 12,
                        child: _Ribbon(fmt.l(s.promo)),
                      ),
                    if (!s.open)
                      PositionedDirectional(
                        top: 12,
                        start: 12,
                        end: 12,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _ClosedTag(store: s),
                        ),
                      ),
                    PositionedDirectional(
                      start: 14,
                      bottom: -22,
                      child: Opacity(
                        opacity: s.open ? 1 : 0.85,
                        child: StoreLogo(
                          name: s.name,
                          logo: s.logo,
                          size: 52,
                          ring: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 28, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmt.l(s.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.displayFont(
                        size: 17,
                        weight: 650,
                        em: -0.01,
                        height: 1.2,
                        color: CustomColors.ink,
                      ),
                    ),
                    if (s.tagline != null) ...[
                      Gaps.y4,
                      Text(
                        fmt.l(s.tagline),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.bodyFont(
                          size: 13,
                          height: type.baseHeight,
                          color: CustomColors.ink3,
                        ),
                      ),
                    ],
                    Gaps.y8,
                    StoreMeta(store: s),
                    if (free != null && free > 0 && (s.deliveryFee ?? 0) > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          l.msFreeOver(fmt.money(free)),
                          style: type.bodyFont(
                            size: 12.5,
                            weight: 600,
                            height: type.baseHeight,
                            color: CustomColors.goldInk,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A featured shop: a wide cover with its name and offer over a scrim.
class StoreFeaturedCard extends StatelessWidget {
  const StoreFeaturedCard({
    super.key,
    required this.store,
    required this.onOpen,
  });

  final Storefront store;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final s = store;
    final eta = s.etaMin != null && s.etaMax != null
        ? context.l10n.msEta(s.etaMin!, s.etaMax!)
        : null;
    return Semantics(
      button: true,
      label: fmt.l(s.name),
      child: PressScale(
        scale: 0.98,
        onTap: onOpen,
        child: CssBox(
          radius: _r22,
          clip: true,
          color: CustomColors.night,
          shadows: Shadows.sh2,
          child: Stack(
            fit: StackFit.expand,
            children: [
              StoreCover(cover: s.cover, dim: !s.open),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: CssLinearGradient(
                    angle: 180,
                    colors: [Color(0x0017120E), Color(0xCC17120E)],
                    stops: [0.25, 1],
                  ),
                ),
              ),
              if (s.promo != null)
                PositionedDirectional(
                  top: 12,
                  end: 12,
                  child: _Ribbon(fmt.l(s.promo)),
                ),
              PositionedDirectional(
                start: 14,
                end: 14,
                bottom: 14,
                child: Row(
                  children: [
                    StoreLogo(name: s.name, logo: s.logo, size: 40, ring: true),
                    Gaps.x10,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            fmt.l(s.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.displayFont(
                              size: 17,
                              weight: 650,
                              height: 1.2,
                              color: CustomColors.white,
                            ),
                          ),
                          if (eta != null || (s.rating ?? 0) > 0)
                            Text(
                              [
                                if ((s.rating ?? 0) > 0)
                                  '★ ${s.rating!.toStringAsFixed(1)}',
                                ?eta,
                              ].join('  ·  '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.bodyFont(
                                size: 12.5,
                                height: 1.3,
                                color: CustomColors.nightFg,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The shop a basket or an order is from: its logo and name.
class StoreLine extends StatelessWidget {
  const StoreLine({super.key, required this.store, this.prefix, this.size});

  final StoreRef store;

  /// "From {shop}" and the like; null: the name alone.
  final String Function(String name)? prefix;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final name = context.fmt.l(store.name);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StoreLogo(name: store.name, logo: store.logo, size: size ?? 22),
        Gaps.x8,
        Flexible(
          child: Text(
            prefix == null ? name : prefix!(name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.bodyFont(
              size: 13,
              weight: 600,
              height: context.type.baseHeight,
              color: CustomColors.ink2,
            ),
          ),
        ),
      ],
    );
  }
}

/// "Start a new basket?": the basket holds [from]'s items. True: clear it.
Future<bool> showNewBasketSheet(
  BuildContext context, {
  StoreRef? from,
  bool reorder = false,
}) async {
  final l = context.l10n;
  final shop = from == null ? l.msAnotherShop : context.fmt.l(from.name);
  final result = await showSheet<bool>(
    context,
    label: l.msNewBasketT,
    builder: (context, close) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.msNewBasketT, onClose: () => close(false)),
        SheetBody(
          gap: 8,
          children: [
            CssBox(
              color: CustomColors.paper2,
              radius: _r16,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (from != null)
                    StoreLogo(name: from.name, logo: from.logo, size: 44)
                  else
                    const CssBox(
                      width: 44,
                      height: 44,
                      color: CustomColors.goldSoft,
                      radius: BorderRadius.all(Radius.circular(13)),
                      alignment: Alignment.center,
                      child: Ic(
                        AppIcon.bag,
                        size: 22,
                        color: CustomColors.goldInk,
                      ),
                    ),
                  Gaps.x12,
                  Expanded(
                    child: Text(
                      reorder
                          ? l.msNewBasketReorderB(shop)
                          : l.msNewBasketB(shop),
                      style: context.type.body.copyWith(
                        color: CustomColors.ink2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Ic(AppIcon.info, size: 15, color: CustomColors.ink3),
                  Gaps.x6,
                  Expanded(
                    child: Text(
                      l.msOneShopNote,
                      style: context.type.bodyFont(
                        size: 12.5,
                        height: context.type.baseHeight,
                        color: CustomColors.ink3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Gaps.y4,
            AppButton(
              block: true,
              label: reorder ? l.msClearReorder : l.msClearAdd,
              icon: AppIcon.trash,
              variant: ButtonVariant.ink,
              onPressed: () => close(true),
            ),
            AppButton(
              block: true,
              label: l.msKeep,
              variant: ButtonVariant.soft,
              onPressed: () => close(false),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}

/// The basket bar floating over the shops: the shop's logo and name, how
/// many items, and either the total or how much more reaches the shop's
/// minimum order. Only with several shops and a basket.
class StoreCartBar extends ConsumerWidget {
  const StoreCartBar({super.key, this.bottom = 0});

  /// Space kept below it (the tab bar, the live order's tracker).
  final double bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(shopStoreProvider).value;
    final cart = data?.cart;
    if (!ref.watch(shopMultiStoreProvider) || cart == null || cart.count == 0) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final store = cart.store;
    final short = cart.toMin;
    return Padding(
      padding: EdgeInsets.fromLTRB(kGutter, 0, kGutter, bottom),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.fadeUp,
        curve: Motion.ease,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 16),
            child: child,
          ),
        ),
        child: Semantics(
          button: true,
          label: l.msViewBasket,
          child: PressScale(
            scale: 0.98,
            onTap: () => context.pushTo(AppRoutes.cart),
            child: CssBox(
              color: CustomColors.night,
              radius: const BorderRadius.all(Radius.circular(20)),
              shadows: Shadows.sh3,
              padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 16, 10),
              child: Row(
                children: [
                  if (store != null)
                    StoreLogo(name: store.name, logo: store.logo, size: 40)
                  else
                    const CssBox(
                      width: 40,
                      height: 40,
                      color: CustomColors.night3,
                      radius: BorderRadius.all(Radius.circular(12)),
                      alignment: Alignment.center,
                      child: Ic(
                        AppIcon.bag,
                        size: 20,
                        color: CustomColors.gold,
                      ),
                    ),
                  Gaps.x12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          store == null
                              ? l.msViewBasket
                              : l.msBasketFrom(fmt.l(store.name)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodyFont(
                            size: 14,
                            weight: 650,
                            height: 1.25,
                            color: CustomColors.white,
                          ),
                        ),
                        Text(
                          short > 0
                              ? l.msAddMore(fmt.money(short))
                              : l.msItemsN(cart.count),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodyFont(
                            size: 12.5,
                            height: 1.3,
                            color: short > 0
                                ? CustomColors.gold
                                : CustomColors.nightFg2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gaps.x10,
                  Money(
                    cart.subtotal,
                    exact: true,
                    style: type.displayFont(
                      size: 15,
                      weight: 700,
                      height: 1.2,
                      color: CustomColors.white,
                    ),
                  ),
                  Gaps.x6,
                  const Ic(
                    AppIcon.chev,
                    size: 16,
                    color: CustomColors.nightFg2,
                    flip: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
