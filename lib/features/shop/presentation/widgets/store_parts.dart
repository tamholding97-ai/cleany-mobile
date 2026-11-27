import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import 'shop_text.dart';

const _r16 = BorderRadius.all(Radius.circular(16));
const _r20 = BorderRadius.all(Radius.circular(20));
const _cardShadows = [...Shadows.sh1, CssShadow.line(CustomColors.line)];

/// "Opens tomorrow at 7:00 AM", "Opens at 4:00 PM", or the day and time.
String storeOpensText(BuildContext context, DateTime at) {
  final l = context.l10n;
  final time = context.fmt.time(at);
  return switch (context.fmt.daysFromToday(at)) {
    0 => l.msOpensAtTime(time),
    1 => l.msOpensTomorrowAt(time),
    _ => l.msOpensAtTime('${context.relDay(at)} $time'),
  };
}

/// "7:00 AM" today, "Tomorrow 7:00 AM", "Thu 29 Oct 7:00 AM".
String storeWhen(BuildContext context, DateTime at) {
  final time = context.fmt.time(at);
  return context.fmt.daysFromToday(at) == 0
      ? time
      : '${context.relLower(at)} $time';
}

/// The clock the hours are read against: a new minute every 30 s, so a
/// store that opens or closes while the page is open says so.
final shopNowProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now()),
);

DateTime shopNow(WidgetRef ref) =>
    ref.watch(shopNowProvider).value ?? DateTime.now();

/// Open at [now]: the server's `open`, moved on by its own times once
/// they pass (closed after `closesAt`, open from `opensAt`) until the
/// list is read again.
bool storeOpenAt(Storefront s, DateTime now) {
  if (s.open) {
    final c = s.closesAt;
    return c == null || now.isBefore(c);
  }
  final o = s.opensAt;
  return o != null && !now.isBefore(o);
}

/// The hours line of a row or tile: closed → "Opens tomorrow at 7:00 AM";
/// open and closing within the hour → "Closes at 9:00 PM" (amber); else
/// null.
({String text, Color color})? storeHoursLine(
  BuildContext context,
  Storefront s,
  DateTime now,
) {
  final l = context.l10n;
  if (!storeOpenAt(s, now)) {
    final o = s.opensAt;
    return (
      text: o == null || !o.isAfter(now)
          ? l.msClosed
          : storeOpensText(context, o),
      color: CustomColors.ink2,
    );
  }
  final c = s.closesAt;
  if (c != null && c.difference(now).inMinutes < 60) {
    return (text: l.msClosesAt(context.fmt.time(c)), color: CustomColors.warn);
  }
  return null;
}

/// The store page's status: "Open · until 10:00 PM" (green), "Open", or
/// "Closed · opens 7:00 AM".
({String text, Color color}) storeStatusLine(
  BuildContext context,
  Storefront s,
  DateTime now,
) {
  final l = context.l10n;
  if (storeOpenAt(s, now)) {
    final c = s.closesAt;
    return (
      text: c == null ? l.msOpenShort : l.msOpenUntil(context.fmt.time(c)),
      color: CustomColors.ok,
    );
  }
  final o = s.opensAt;
  return (
    text: o == null || !o.isAfter(now)
        ? l.msClosed
        : l.msClosedOpens(storeWhen(context, o)),
    color: CustomColors.ink3,
  );
}

/// "Al Gharrafa branch · 3.2 km", whatever of it the shop sends.
String? storeBranchLine(BuildContext context, Storefront s) {
  final fmt = context.fmt;
  final l = context.l10n;
  final branch = s.branch == null ? null : fmt.l(s.branch);
  final km = s.distanceKm;
  if (branch == null) return km == null ? null : '$km km';
  return km == null ? l.msBranchOnly(branch) : l.msBranchKm(branch, '$km');
}

/// "Lulu Hypermarket · Al Gharrafa".
String storeAndBranch(BuildContext context, StoreRef s) => [
  context.fmt.l(s.name),
  if (s.branch != null) context.fmt.l(s.branch),
].join(' · ');

/// A shop's logo: its picture, else its initials on the gold paper. Never
/// a made-up mark.
class StoreLogo extends StatelessWidget {
  const StoreLogo({
    super.key,
    required this.name,
    this.logo,
    this.size = 44,
    this.ring = false,
    this.dim = false,
  });

  final Bilingual name;
  final String? logo;
  final double size;
  final bool ring, dim;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.all(Radius.circular(size * 0.28));
    final words = context.fmt
        .l(name)
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final initials = words.isEmpty
        ? '·'
        : words
              .take(context.fmt.isAr ? 1 : 2)
              .map((w) => w.characters.first)
              .join()
              .toUpperCase();
    final src = logo;
    Widget box = CssBox(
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
              decoration: BoxDecoration(
                gradient: dim ? null : CustomColors.champ,
                color: dim ? CustomColors.paper3 : null,
              ),
              child: Center(
                child: Text(
                  initials,
                  style: context.type.displayFont(
                    size: size * 0.34,
                    weight: 700,
                    em: 0.02,
                    height: 1,
                    color: dim ? CustomColors.ink3 : CustomColors.night,
                  ),
                ),
              ),
            ),
    );
    if (dim && src != null) {
      box = ColorFiltered(colorFilter: _grey, child: box);
    }
    return box;
  }
}

const _grey = ColorFilter.matrix([
  0.33, 0.59, 0.11, 0, 0, //
  0.33, 0.59, 0.11, 0, 0, //
  0.33, 0.59, 0.11, 0, 0, //
  0, 0, 0, 1, 0,
]);

/// A shop's banner picture, else the Cleany placeholder.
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
    if (dim) pic = ColorFiltered(colorFilter: _grey, child: pic);
    return pic;
  }
}

/// "⏱ 25–35 min   🛵 Free delivery": always one line (it shrinks to fit).
class StoreEtaFee extends StatelessWidget {
  const StoreEtaFee({super.key, required this.store, this.light = false});

  final Storefront store;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final s = store;
    final ink = light ? CustomColors.nightFg : CustomColors.ink2;
    final text = type.bodyFont(size: 12.5, height: 1.3, color: ink);
    final fee = s.deliveryFee;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s.etaMin != null && s.etaMax != null) ...[
            Ic(AppIcon.clock, size: 14, color: ink),
            Gaps.x4,
            Text(l.msEta(s.etaMin!, s.etaMax!), style: text),
            Gaps.x12,
          ],
          if (fee != null) ...[
            Ic(
              AppIcon.truck,
              size: 14,
              color: fee <= 0 && !light ? CustomColors.ok : ink,
            ),
            Gaps.x4,
            Text(
              fee <= 0 ? l.msFreeDelivery : context.fmt.money(fee),
              style: fee <= 0 && !light
                  ? text.copyWith(color: CustomColors.ok)
                  : text,
            ),
          ],
        ],
      ),
    );
  }
}

/// "20% OFF", "Buy 1 Get 1", or the dark "Closed".
class OfferBadge extends StatelessWidget {
  const OfferBadge({super.key, required this.label, this.closed = false});

  final String label;
  final bool closed;

  @override
  Widget build(BuildContext context) => CssBox(
    color: closed ? CustomColors.night : null,
    gradient: closed ? null : CustomColors.champ,
    radius: const BorderRadius.all(Radius.circular(8)),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    child: Text(
      label,
      maxLines: 1,
      style: context.type.bodyFont(
        size: 11.5,
        weight: 700,
        height: 1.3,
        color: closed ? CustomColors.nightFg : CustomColors.night,
      ),
    ),
  );
}

/// One shop in "All stores": logo tile, name, branch · distance, time and
/// fee on one line, the offer badge. Closed: grey, a dark "Closed" badge
/// and when it opens instead of the time and fee.
class StoreRow extends ConsumerWidget {
  const StoreRow({
    super.key,
    required this.store,
    required this.onOpen,
    this.trailing,
  });

  final Storefront store;

  /// Null: shown dimmed, can't be opened (it doesn't deliver here).
  final VoidCallback? onOpen;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = context.type;
    final fmt = context.fmt;
    final l = context.l10n;
    final s = store;
    final now = shopNow(ref);
    final open = storeOpenAt(s, now);
    final hours = storeHoursLine(context, s, now);
    final away = s.deliversHere == false;
    final closed = !open || away;
    final branch = storeBranchLine(context, s);
    return Semantics(
      button: true,
      label: fmt.l(s.name),
      enabled: onOpen != null,
      child: PressScale(
        scale: 0.985,
        onTap: onOpen,
        child: CssBox(
          color: closed ? CustomColors.paper2 : CustomColors.card,
          radius: _r20,
          shadows: closed
              ? const [CssShadow.line(CustomColors.line)]
              : _cardShadows,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CssBox(
                width: 64,
                height: 64,
                radius: _r16,
                clip: true,
                child: s.cover != null
                    ? StoreCover(cover: s.cover, dim: closed)
                    : Center(
                        child: StoreLogo(
                          name: s.name,
                          logo: s.logo,
                          size: 64,
                          dim: closed,
                        ),
                      ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            fmt.l(s.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.bodyFont(
                              size: 15.5,
                              weight: 650,
                              height: 1.25,
                              color: closed
                                  ? CustomColors.ink3
                                  : CustomColors.ink,
                            ),
                          ),
                        ),
                        if (!open)
                          OfferBadge(label: l.msClosed, closed: true)
                        else if (s.offer case final o?)
                          OfferBadge(label: fmt.l(o.label)),
                      ],
                    ),
                    if (branch != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          branch,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodyFont(
                            size: 12.5,
                            height: 1.3,
                            color: CustomColors.ink3,
                          ),
                        ),
                      ),
                    Gaps.y4,
                    if (away)
                      Text(
                        l.msNotHere,
                        maxLines: 2,
                        style: type.bodyFont(
                          size: 12.5,
                          weight: 600,
                          height: 1.3,
                          color: CustomColors.warn,
                        ),
                      )
                    else if (closed)
                      Text(
                        hours?.text ?? l.msClosed,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.bodyFont(
                          size: 12.5,
                          weight: 600,
                          height: 1.3,
                          color: CustomColors.ink2,
                        ),
                      )
                    else ...[
                      StoreEtaFee(store: s),
                      // Closing within the hour.
                      if (hours case final h?)
                        Text(
                          h.text,
                          maxLines: 1,
                          style: type.bodyFont(
                            size: 12,
                            weight: 600,
                            height: 1.3,
                            color: h.color,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// "Big brands near you": a banner with the logo over its edge, the name,
/// and "branch · time · fee".
class BigBrandCard extends StatelessWidget {
  const BigBrandCard({
    super.key,
    required this.store,
    required this.onOpen,
    this.tagline = false,
  });

  final Storefront store;
  final VoidCallback onOpen;

  /// The shop's tagline under its name (the Mart's banner shop).
  final bool tagline;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final l = context.l10n;
    final s = store;
    final fee = s.deliveryFee;
    final line = [
      if (s.branch != null) fmt.l(s.branch),
      if (s.etaMin != null && s.etaMax != null) l.msEta(s.etaMin!, s.etaMax!),
      if (fee != null)
        fee <= 0 ? l.msFreeDelivery : '${l.msDelivery} ${fmt.money(fee)}',
    ].join(' · ');
    final words = tagline && s.tagline != null ? fmt.l(s.tagline) : null;
    return Semantics(
      button: true,
      label: fmt.l(s.name),
      // A card of fixed height: its words grow up to 1.2.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: PressScale(
          scale: 0.98,
          onTap: onOpen,
          child: CssBox(
            color: CustomColors.card,
            radius: const BorderRadius.all(Radius.circular(22)),
            clip: true,
            shadows: _cardShadows,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 108,
                  child: Stack(
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,
                    children: [
                      StoreCover(cover: s.cover),
                      if (s.offer case final o?)
                        PositionedDirectional(
                          top: 10,
                          end: 10,
                          child: OfferBadge(label: fmt.l(o.label)),
                        ),
                      PositionedDirectional(
                        start: 12,
                        bottom: -18,
                        child: StoreLogo(
                          name: s.name,
                          logo: s.logo,
                          size: 44,
                          ring: true,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fmt.l(s.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.bodyFont(
                          size: 15,
                          weight: 650,
                          height: 1.25,
                          color: CustomColors.ink,
                        ),
                      ),
                      if (words != null && words.isNotEmpty) ...[
                        Gaps.y4,
                        Text(
                          words,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodyFont(
                            size: 13,
                            height: 1.3,
                            color: CustomColors.ink2,
                          ),
                        ),
                      ],
                      Gaps.y4,
                      Text(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.bodyFont(
                          size: 12.5,
                          height: 1.3,
                          color: CustomColors.ink3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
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
  final String Function(String name)? prefix;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final name = storeAndBranch(context, store);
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

/// A sheet in the basket's style: a tinted card with [lead] and [body],
/// a note, the primary [yes] and the soft [no]. True: yes.
Future<bool> _askSheet(
  BuildContext context, {
  required String title,
  required String body,
  required Widget lead,
  required String yes,
  required String no,
  String? note,
  AppIcon yesIcon = AppIcon.trash,
}) async {
  final result = await showSheet<bool>(
    context,
    label: title,
    builder: (context, close) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: title, onClose: () => close(false)),
        SheetBody(
          gap: 8,
          children: [
            CssBox(
              color: CustomColors.paper2,
              radius: _r16,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  lead,
                  Gaps.x12,
                  Expanded(
                    child: Text(
                      body,
                      style: context.type.body.copyWith(
                        color: CustomColors.ink2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Ic(AppIcon.info, size: 15, color: CustomColors.ink3),
                    Gaps.x6,
                    Expanded(
                      child: Text(
                        note,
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
              label: yes,
              icon: yesIcon,
              variant: ButtonVariant.ink,
              onPressed: () => close(true),
            ),
            AppButton(
              block: true,
              label: no,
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

Widget _bagLead() => const CssBox(
  width: 44,
  height: 44,
  color: CustomColors.goldSoft,
  radius: BorderRadius.all(Radius.circular(13)),
  alignment: Alignment.center,
  child: Ic(AppIcon.bag, size: 22, color: CustomColors.goldInk),
);

/// "Start a new basket?": the basket holds [from]'s items. True: clear it.
Future<bool> showNewBasketSheet(
  BuildContext context, {
  StoreRef? from,
  bool reorder = false,
}) {
  final l = context.l10n;
  final shop = from == null ? l.msAnotherShop : context.fmt.l(from.name);
  return _askSheet(
    context,
    title: l.msNewBasketT,
    body: reorder ? l.msNewBasketReorderB(shop) : l.msNewBasketB(shop),
    note: l.msOneShopNote,
    lead: from == null
        ? _bagLead()
        : StoreLogo(name: from.name, logo: from.logo, size: 44),
    yes: reorder ? l.msClearReorder : l.msClearAdd,
    no: l.msKeep,
  );
}

/// The basket bar: "3 items · View cart · QAR 78.50". Only with several
/// shops and a basket.
class StoreCartBar extends ConsumerWidget {
  const StoreCartBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(shopStoreProvider).value;
    final cart = data?.cart;
    if (!ref.watch(shopMultiStoreProvider) || cart == null || cart.count == 0) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final type = context.type;
    final short = cart.toMin;
    final white = type.bodyFont(
      size: 14.5,
      weight: 650,
      height: 1.25,
      color: CustomColors.white,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kGutter),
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
          label: l.msViewCart,
          child: PressScale(
            scale: 0.98,
            onTap: () => context.pushTo(AppRoutes.cart),
            child: CssBox(
              color: CustomColors.night,
              radius: const BorderRadius.all(Radius.circular(18)),
              shadows: Shadows.sh3,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      CssBox(
                        color: CustomColors.night3,
                        radius: const BorderRadius.all(Radius.circular(9)),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        child: Text(
                          l.msItemsN(cart.count),
                          style: type.bodyFont(
                            size: 12.5,
                            weight: 650,
                            height: 1.3,
                            color: CustomColors.gold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          l.msViewCart,
                          textAlign: TextAlign.center,
                          style: white,
                        ),
                      ),
                      Money(
                        cart.subtotal - cart.discount,
                        exact: true,
                        style: white,
                      ),
                    ],
                  ),
                  if (short > 0) ...[
                    Gaps.y6,
                    Text(
                      l.msAddMore(context.fmt.money(short)),
                      style: type.bodyFont(
                        size: 12,
                        height: 1.3,
                        color: CustomColors.gold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cart total, Discount (when an offer applies), Delivery fee with its
/// (?) — "Free" with the usual fee struck through — and Total amount.
class PaySummary extends StatelessWidget {
  const PaySummary({super.key, required this.cart});

  final ShopCart cart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final row = type.bodyFont(
      size: 14.5,
      height: 1.4,
      color: CustomColors.ink2,
    );
    final val = type.bodyFont(
      size: 14.5,
      weight: 600,
      height: 1.4,
      color: CustomColors.ink,
    );
    final green = val.copyWith(color: CustomColors.ok);
    Widget line(Widget a, Widget b) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: a),
          b,
        ],
      ),
    );
    final info = cart.feeInfo;
    return CssBox(
      color: CustomColors.card,
      radius: _r20,
      shadows: _cardShadows,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.msPaySummary, style: type.h3),
          Gaps.y6,
          line(
            Text(l.msCartTotal, style: row),
            Money(cart.subtotal, exact: true, style: val),
          ),
          if (cart.discount > 0)
            line(
              Text(l.msDiscount, style: row),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('− ', style: green),
                  Money(cart.discount, exact: true, style: green),
                ],
              ),
            ),
          line(
            Row(
              children: [
                Flexible(child: Text(l.msDeliveryFeeT, style: row)),
                if (info != null) ...[
                  Gaps.x6,
                  Semantics(
                    button: true,
                    label: l.msFeeHelp,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showFeeInfoSheet(context, info),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Ic(
                          AppIcon.help,
                          size: 18,
                          color: CustomColors.ink3,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            cart.fee > 0
                ? Money(cart.fee, exact: true, style: val)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (cart.feeBefore case final before?
                          when before > 0) ...[
                        Money(
                          before,
                          exact: true,
                          style: row.copyWith(
                            color: CustomColors.ink4,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        Gaps.x6,
                      ],
                      Text(l.msFree, style: green),
                    ],
                  ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: AppDivider(),
          ),
          line(
            Text(
              l.msTotalAmount,
              style: type.bodyFont(
                size: 16,
                weight: 700,
                height: 1.3,
                color: CustomColors.ink,
              ),
            ),
            Money(
              cart.total,
              exact: true,
              style: type.displayFont(
                size: 17,
                weight: 700,
                height: 1.3,
                color: CustomColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The delivery fee's (?) sheet: the server's title, a delivery bike,
/// the heading and text, "Read about fees" (with a page) and "Got it".
Future<void> showFeeInfoSheet(BuildContext context, FeeInfo info) {
  final l = context.l10n;
  final fmt = context.fmt;
  final type = context.type;
  final url = info.url;
  return showSheet<void>(
    context,
    label: fmt.l(info.heading ?? info.title),
    builder: (context, close) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (info.title != null)
          SheetHead(title: fmt.l(info.title), onClose: close)
        else
          Gaps.y20,
        SheetBody(
          children: [
            const Center(
              child: SizedBox(
                width: 200,
                height: 128,
                child: DeliveryBikeArt(),
              ),
            ),
            Gaps.y14,
            if (info.heading != null)
              Text(
                fmt.l(info.heading),
                textAlign: TextAlign.center,
                style: type.h3,
              ),
            Gaps.y6,
            Text(
              fmt.l(info.text),
              textAlign: TextAlign.center,
              style: type.body.copyWith(color: CustomColors.ink2),
            ),
            Gaps.y20,
            Row(
              children: [
                if (url != null && url.isNotEmpty) ...[
                  Expanded(
                    child: AppButton(
                      block: true,
                      label: l.msReadFees,
                      variant: ButtonVariant.soft,
                      onPressed: () => safeLaunch(url),
                    ),
                  ),
                  Gaps.x10,
                ],
                Expanded(
                  child: AppButton(
                    block: true,
                    label: l.msGotIt,
                    variant: ButtonVariant.ink,
                    onPressed: close,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

/// A delivery bike with its box, drawn in the app's own tones.
class DeliveryBikeArt extends StatelessWidget {
  const DeliveryBikeArt({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _BikePainter(
        flip: Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _BikePainter extends CustomPainter {
  _BikePainter({required this.flip});

  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    canvas.save();
    if (flip) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.scale(s);
    final ink = Paint()
      ..color = CustomColors.night
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Shadow.
    canvas.drawOval(
      const Rect.fromLTWH(30, 112, 140, 12),
      Paint()..color = CustomColors.paper3,
    );
    // Wheels.
    canvas.drawCircle(const Offset(56, 96), 18, ink);
    canvas.drawCircle(const Offset(150, 96), 18, ink);
    // Frame.
    final frame = Path()
      ..moveTo(56, 96)
      ..lineTo(96, 96)
      ..lineTo(116, 70)
      ..lineTo(138, 70)
      ..moveTo(116, 70)
      ..lineTo(150, 96);
    canvas.drawPath(frame, ink);
    // Handlebar.
    canvas.drawLine(const Offset(130, 52), const Offset(140, 52), ink);
    canvas.drawLine(const Offset(132, 52), const Offset(124, 70), ink);
    // Box.
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(30, 44, 50, 40),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE6CD98), CustomColors.gold],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(box.outerRect),
    );
    canvas.drawLine(
      const Offset(40, 58),
      const Offset(66, 58),
      Paint()
        ..color = CustomColors.night
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    // Rider.
    canvas.drawCircle(
      const Offset(112, 22),
      9,
      Paint()..color = CustomColors.goldInk,
    );
    final rider = Path()
      ..moveTo(110, 32)
      ..lineTo(104, 58)
      ..lineTo(122, 66)
      ..moveTo(108, 40)
      ..lineTo(130, 50);
    canvas.drawPath(
      rider,
      Paint()
        ..color = CustomColors.goldInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BikePainter old) => old.flip != flip;
}

/// A calm drawn map with the pin, over an address (no live map needed).
class MapPinArt extends StatelessWidget {
  const MapPinArt({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(painter: _MapPainter()),
        Center(
          child: Transform.translate(
            offset: const Offset(0, -12),
            child: const Ic(
              AppIcon.pinFill,
              size: 38,
              color: CustomColors.goldInk,
            ),
          ),
        ),
      ],
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = CustomColors.paper2);
    final block = Paint()..color = CustomColors.paper3;
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * 0.05,
        h * 0.1,
        w * 0.3,
        h * 0.42,
        const Radius.circular(8),
      ),
      block,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * 0.7,
        h * 0.62,
        w * 0.98,
        h * 0.92,
        const Radius.circular(8),
      ),
      block,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * 0.08,
        h * 0.66,
        w * 0.26,
        h * 0.88,
        const Radius.circular(8),
      ),
      Paint()..color = CustomColors.okSoft,
    );
    final road = Paint()
      ..color = CustomColors.card
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, h * 0.52), Offset(w, h * 0.52), road);
    canvas.drawLine(Offset(w * 0.42, 0), Offset(w * 0.42, h), road);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.6, 0)
        ..quadraticBezierTo(w * 0.65, h * 0.34, w, h * 0.34),
      road,
    );
  }

  @override
  bool shouldRepaint(_MapPainter old) => false;
}

/// "Deliver to" — choose another saved address. The shops follow it;
/// a basket whose branch doesn't deliver there asks first.
Future<void> showDeliverToSheet(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final list = await ref
      .read(shopAddressesProvider.future)
      .catchError((_) => const <ShopAddress>[]);
  if (!context.mounted) return;
  final current = ref.read(shopDeliveryAddressProvider);
  final picked = await showSheet<ShopAddress?>(
    context,
    label: l.msAddressT,
    builder: (context, close) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.msAddressT, onClose: () => close()),
        SheetBody(
          gap: 8,
          children: [
            for (final a in list)
              RadioCard(
                on: a.id == current?.id,
                icon: a.kind == 'work' || a.kind == 'office'
                    ? AppIcon.office
                    : AppIcon.home,
                title: context.addrLabel(a),
                sub: context.addrLine(a),
                onTap: () => close(a),
              ),
            AppButton(
              block: true,
              variant: ButtonVariant.soft,
              icon: AppIcon.plus,
              label: l.msAddAddress,
              onPressed: () {
                close();
                context.pushTo(AppRoutes.addressForm);
              },
            ),
          ],
        ),
      ],
    ),
  );
  if (picked == null || picked.id == current?.id || !context.mounted) return;
  await changeDeliveryAddress(context, ref, picked);
}

/// Moves the Shop to [to]. When the basket's branch doesn't deliver
/// there, the new branch is used and the customer is asked before the
/// basket is cleared; "Keep" leaves the address as it was.
Future<bool> changeDeliveryAddress(
  BuildContext context,
  WidgetRef ref,
  ShopAddress to,
) async {
  final l = context.l10n;
  final cart = ref.read(shopStoreProvider).value?.cart;
  final mine = cart?.store;
  if (mine != null && (cart?.count ?? 0) > 0) {
    final r = await ref.read(shopRepositoryProvider).stores(address: to);
    if (!context.mounted) return false;
    final stores = r.dataOrNull;
    if (stores == null) {
      if (r.errorOrNull case final e?) AppToast.error(context.shopError(e));
      return false;
    }
    if (!stores.any((s) => s.id == mine.id)) {
      final was = ref.read(shopStorefrontProvider(mine.id));
      final brand = was?.brand;
      final next = brand == null
          ? null
          : stores.where((s) => s.brand == brand).firstOrNull;
      final name = context.fmt.l(mine.name);
      final ok = await _askSheet(
        context,
        title: next?.branch == null
            ? l.msBranchGoneT
            : l.msBranchT(context.fmt.l(next!.branch)),
        body: next?.branch == null
            ? l.msBranchGoneB(name)
            : l.msBranchB(
                name,
                context.fmt.l(mine.branch ?? mine.name),
                context.fmt.l(next!.branch),
              ),
        lead: StoreLogo(name: mine.name, logo: mine.logo, size: 44),
        yes: l.msBranchYes,
        no: l.msBranchNo,
        yesIcon: AppIcon.pin,
      );
      if (!ok || !context.mounted) return false;
      final cleared = await ref.read(shopStoreProvider.notifier).clearCart();
      if (cleared.errorOrNull case final e? when context.mounted) {
        AppToast.error(context.shopError(e));
        return false;
      }
    }
  }
  ref.read(shopDeliveryAddressProvider.notifier).pick(to);
  return true;
}
