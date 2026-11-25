import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/providers/private_file_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_text.dart';
import '../widgets/store_parts.dart';
import '../widgets/track_map.dart';

/// "5:18–5:28 PM".
String trackRange(BuildContext context, DateTime from, DateTime? to) {
  final fmt = context.fmt;
  return to == null ? fmt.time(from) : '${fmt.time(from)}–${fmt.time(to)}';
}

/// The stage in words: "Heading to you", "Packing your order"…
String trackStageTitle(BuildContext context, ShopTracking t) {
  final l = context.l10n;
  return switch (t.stage) {
    'packing' => l.trkPacking,
    'picked_up' || 'on_the_way' => l.trkHeadingYou,
    'delivered' => l.trkStepDelivered,
    _ => l.trkAccepted,
  };
}

/// The bubble on the driver: "Heading to you · Arrives in 13 min" (from
/// the server's arrival time). The map only shows once on the way.
String trackBubble(BuildContext context, ShopTracking t, DateTime now) {
  final l = context.l10n;
  final at = t.etaFrom;
  if (at == null || !at.isAfter(now)) return l.trkHeadingYou;
  final min = (at.difference(now).inSeconds / 60).ceil();
  return '${l.trkHeadingYou} · ${l.trkArrivesIn(min)}';
}

/// The order on its way, live: the map over the top, the details in a
/// sheet that can be dragged up. Our parts only: arrival, steps, the
/// courier with a Call button (no chat), where it goes, the store, the
/// total and items, the order summary, cancel (when allowed) and help.
class LiveOrderView extends ConsumerStatefulWidget {
  const LiveOrderView({
    super.key,
    required this.order,
    required this.tracking,
    required this.payLine,
    required this.onCancel,
    required this.onHelp,
  });

  final ShopOrder order;
  final ShopTracking tracking;
  final String payLine;
  final VoidCallback? onCancel;
  final VoidCallback onHelp;

  @override
  ConsumerState<LiveOrderView> createState() => _LiveOrderViewState();
}

class _LiveOrderViewState extends ConsumerState<LiveOrderView> {
  final _map = GlobalKey<TrackMapState>();
  double _extent = 0.5;

  static const _min = 0.42, _initial = 0.5, _max = 0.92;

  @override
  Widget build(BuildContext context) {
    final t = widget.tracking;
    final o = widget.order;
    final l = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final sat = MediaQuery.paddingOf(context).top;
    return Screen(
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: size.height * (1 - _min) + 28,
            child: TrackMap(
              key: _map,
              tracking: t,
              bubble: trackBubble(context, t, DateTime.now()),
              bottomInset: size.height * (_initial - _min),
            ),
          ),
          PositionedDirectional(
            top: sat + 8,
            start: 12,
            child: AppIconButton(
              icon: AppIcon.back,
              flip: true,
              label: l.back,
              variant: IconButtonVariant.glass,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          PositionedDirectional(
            end: 14,
            bottom: size.height * _extent + 12,
            child: AppIconButton(
              icon: AppIcon.target,
              label: l.trkRecenter,
              variant: IconButtonVariant.glass,
              onPressed: () => _map.currentState?.recenter(),
            ),
          ),
          NotificationListener<DraggableScrollableNotification>(
            onNotification: (n) {
              setState(() => _extent = n.extent);
              return false;
            },
            child: DraggableScrollableSheet(
              minChildSize: _min,
              initialChildSize: _initial,
              maxChildSize: _max,
              snap: true,
              builder: (context, scroll) => CssBox(
                color: CustomColors.paper,
                radius: const BorderRadius.vertical(top: Radius.circular(26)),
                shadows: Shadows.sh3,
                clip: true,
                child: ListView(
                  controller: scroll,
                  padding: EdgeInsets.fromLTRB(
                    kGutter,
                    10,
                    kGutter,
                    MediaQuery.paddingOf(context).bottom + 24,
                  ),
                  children: [
                    Center(
                      child: CssBox(
                        width: 40,
                        height: 5,
                        color: CustomColors.paper3,
                        radius: const BorderRadius.all(Radius.circular(3)),
                      ),
                    ),
                    Gaps.y14,
                    TrackHeader(order: o, tracking: t),
                    Gaps.y16,
                    TrackSteps(tracking: t),
                    if (t.driver case final d?) ...[
                      Gaps.y16,
                      DriverRow(driver: d),
                    ],
                    Gaps.y12,
                    _DeliverTo(order: o, tracking: t),
                    if (t.store ?? o.store case final s?) ...[
                      Gaps.y12,
                      _StoreRow(store: s),
                    ],
                    Gaps.y12,
                    _TotalCard(order: o, payLine: widget.payLine),
                    const SizedBox(height: 18),
                    if (widget.onCancel != null) ...[
                      AppButton(
                        block: true,
                        variant: ButtonVariant.soft,
                        icon: AppIcon.calX,
                        label: l.spCancel,
                        onPressed: widget.onCancel,
                      ),
                      Gaps.y8,
                    ],
                    AppButton(
                      block: true,
                      variant: ButtonVariant.ghost,
                      icon: AppIcon.headset,
                      label: l.spHelp,
                      onPressed: widget.onHelp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "#CS-2026-0160 · Heading to you", then the arrival: "Estimated arrival
/// 5:18–5:28 PM", or "Updated arrival …" with "Originally …" under it.
class TrackHeader extends StatelessWidget {
  const TrackHeader({super.key, required this.order, required this.tracking});

  final ShopOrder order;
  final ShopTracking tracking;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final t = tracking;
    final from = t.etaFrom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '#${order.ref} · ${trackStageTitle(context, t)}',
          style: type.bodyFont(
            size: 13,
            weight: 650,
            height: type.baseHeight,
            color: CustomColors.goldInk,
          ),
        ),
        if (from != null) ...[
          Gaps.y6,
          Text(
            t.etaUpdated
                ? l.trkEtaUpdated(trackRange(context, from, t.etaTo))
                : l.trkEta(trackRange(context, from, t.etaTo)),
            style: type.displayFont(
              size: 22,
              weight: 650,
              em: -0.01,
              height: 1.2,
              color: CustomColors.ink,
            ),
          ),
          if (t.etaUpdated)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.trkEtaOriginal(
                  trackRange(context, t.etaOriginalFrom!, t.etaOriginalTo),
                ),
                style: type
                    .bodyFont(
                      size: 13,
                      height: type.baseHeight,
                      color: CustomColors.ink3,
                    )
                    .copyWith(decoration: TextDecoration.lineThrough),
              ),
            ),
        ],
      ],
    );
  }
}

/// Accepted → Packing → On the way → Delivered, with icons; the active
/// part fills as it goes (on the way: by the distance left).
class TrackSteps extends StatelessWidget {
  const TrackSteps({super.key, required this.tracking});

  final ShopTracking tracking;

  double _progress() {
    final t = tracking;
    if (t.step != 2) return t.step == 1 ? 0.5 : 0.35;
    final d = t.driver?.location, s = t.storeLocation, h = t.destination;
    if (d == null || s == null || h == null) return 0.5;
    double dist(GeoPoint a, GeoPoint b) =>
        (a.lat - b.lat) * (a.lat - b.lat) + (a.lng - b.lng) * (a.lng - b.lng);
    final all = dist(s, h);
    if (all <= 0) return 0.5;
    return (1 - dist(d, h) / all).clamp(0.05, 0.95);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final step = tracking.step;
    final steps = [
      (AppIcon.checkCircle, l.trkStepAccepted),
      (AppIcon.package, l.trkStepPacking),
      (AppIcon.truck, l.trkStepOnWay),
      (AppIcon.home, l.trkStepDelivered),
    ];
    final p = _progress();
    return Semantics(
      label: steps[step].$2,
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                _StepDot(icon: steps[i].$1, done: i <= step, active: i == step),
                if (i < steps.length - 1)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(3),
                        ),
                        child: SizedBox(
                          height: 5,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              const ColoredBox(color: CustomColors.paper3),
                              TweenAnimationBuilder<double>(
                                tween: Tween(
                                  end: i < step
                                      ? 1
                                      : i == step
                                      ? p
                                      : 0,
                                ),
                                duration: const Duration(milliseconds: 600),
                                curve: Motion.ease,
                                builder: (context, v, _) =>
                                    FractionallySizedBox(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      widthFactor: v,
                                      child: const DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: CustomColors.champ,
                                        ),
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
          Gaps.y8,
          Row(
            children: [
              for (var i = 0; i < steps.length; i++)
                Expanded(
                  child: Text(
                    steps[i].$2,
                    textAlign: i == 0
                        ? TextAlign.start
                        : i == steps.length - 1
                        ? TextAlign.end
                        : TextAlign.center,
                    maxLines: 2,
                    style: type.bodyFont(
                      size: 11.5,
                      weight: i == step ? 650 : 500,
                      height: 1.25,
                      color: i <= step ? CustomColors.ink : CustomColors.ink3,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.icon,
    required this.done,
    required this.active,
  });

  final AppIcon icon;
  final bool done, active;

  @override
  Widget build(BuildContext context) => CssBox(
    width: 32,
    height: 32,
    radius: const BorderRadius.all(Radius.circular(16)),
    gradient: done ? CustomColors.champ : null,
    color: done ? null : CustomColors.paper2,
    shadows: active
        ? const [CssShadow(spread: 3, color: CustomColors.goldSoft)]
        : const [],
    alignment: Alignment.center,
    child: Ic(
      icon,
      size: 17,
      color: done ? CustomColors.night : CustomColors.ink4,
    ),
  );
}

/// The courier: photo (or initials), name, "Motorcycle · 33103", and a
/// Call button. No chat.
class DriverRow extends ConsumerWidget {
  const DriverRow({super.key, required this.driver});

  final TrackDriver driver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final d = driver;
    final line = [
      if (d.vehicle != null) context.fmt.l(d.vehicle),
      ?d.plate,
    ].join(' · ');
    final phone = d.phone;
    return _Card(
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 48,
              height: 48,
              child: switch (d.photo) {
                // The API's private file (`/api/v1/shop/orders/…/driver-
                // photo?v=…`): with the customer's token; initials while
                // it loads or when it can't.
                final url?
                    when !url.startsWith('http') || url.contains('/api/v1/') =>
                  Image(
                    image: ref.watch(privateImageProvider(url)),
                    fit: BoxFit.cover,
                    frameBuilder: (_, child, frame, sync) =>
                        frame == null && !sync ? Avatar(name: d.name) : child,
                    errorBuilder: (_, _, _) => Avatar(name: d.name),
                  ),
                final url? => AppImage(url, fit: BoxFit.cover),
                null => Avatar(name: d.name),
              },
            ),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.trkCourier, style: type.rowSub),
                Text(
                  d.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.rowTitle,
                ),
                if (line.isNotEmpty) Text(line, style: type.rowSub),
              ],
            ),
          ),
          if (phone != null && phone.isNotEmpty)
            AppButton(
              size: ButtonSize.sm,
              variant: ButtonVariant.ink,
              icon: AppIcon.phone,
              label: l.trkCall,
              onPressed: () => safeLaunch(
                'tel:${phone.replaceAll(' ', '')}',
                extraSchemes: const {'tel'},
              ),
            ),
        ],
      ),
    );
  }
}

class _DeliverTo extends StatelessWidget {
  const _DeliverTo({required this.order, required this.tracking});

  final ShopOrder order;
  final ShopTracking tracking;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final a = order.address;
    final label = tracking.destinationLabel ?? context.addrLabel(a);
    final address = tracking.destinationAddress ?? context.addrLine(a);
    return _Card(
      child: Row(
        children: [
          const CssBox(
            width: 44,
            height: 44,
            color: CustomColors.goldSoft,
            radius: BorderRadius.all(Radius.circular(13)),
            alignment: Alignment.center,
            child: Ic(AppIcon.home, size: 21, color: CustomColors.goldInk),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.trkDeliverTo(label), style: type.rowTitle),
                Text(address, style: type.rowSub),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreRow extends ConsumerWidget {
  const _StoreRow({required this.store});

  final StoreRef store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = context.type;
    final multi = ref.watch(shopMultiStoreProvider);
    final row = _Card(
      child: Row(
        children: [
          StoreLogo(name: store.name, logo: store.logo, size: 44),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.fmt.l(store.name), style: type.rowTitle),
                if (store.branch != null)
                  Text(
                    context.l10n.msBranchOnly(context.fmt.l(store.branch)),
                    style: type.rowSub,
                  ),
              ],
            ),
          ),
          if (multi)
            const Ic(
              AppIcon.chev,
              size: 16,
              color: CustomColors.ink4,
              flip: true,
            ),
        ],
      ),
    );
    if (!multi) return row;
    return PressScale(
      scale: 0.985,
      onTap: () => context.pushTo(AppRoutes.shopStoreOf(store.id)),
      child: row,
    );
  }
}

class _TotalCard extends StatefulWidget {
  const _TotalCard({required this.order, required this.payLine});

  final ShopOrder order;
  final String payLine;

  @override
  State<_TotalCard> createState() => _TotalCardState();
}

class _TotalCardState extends State<_TotalCard> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final o = widget.order;
    final items = _all ? o.items : o.items.take(3).toList();
    final more = o.items.length - 3;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.total, style: type.h3)),
              Money(o.total, exact: true, style: type.h3),
            ],
          ),
          Text(widget.payLine, style: type.rowSub),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: AppDivider(),
          ),
          for (final x in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  ArtTile(
                    category: x.category,
                    width: 34,
                    height: 34,
                    radius: const BorderRadius.all(Radius.circular(9)),
                    padding: const EdgeInsets.all(3),
                    child: ProductArt(art: x.art, photo: x.photo),
                  ),
                  Gaps.x10,
                  Expanded(
                    child: Text(
                      '${x.qty} × ${fmt.l(x.name)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.body,
                    ),
                  ),
                ],
              ),
            ),
          if (more > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: LinkButton(
                label: _all ? l.trkFewerItems : l.trkMoreItems(more),
                onPressed: () => setState(() => _all = !_all),
              ),
            ),
          Gaps.y6,
          AppButton(
            block: true,
            variant: ButtonVariant.soft,
            icon: AppIcon.receipt,
            label: l.trkOrderSummary,
            onPressed: () =>
                context.pushTo('${AppRoutes.shopOrderOf(o.id)}?details=1'),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(20)),
    shadows: cardShadows,
    padding: const EdgeInsets.all(14),
    child: child,
  );
}
