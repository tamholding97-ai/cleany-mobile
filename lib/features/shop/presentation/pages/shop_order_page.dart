import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/toast.dart';
import '../../../bookings/presentation/widgets/booking_api_parts.dart'
    show RemoteFilesCard;
import '../../../support/presentation/widgets/contact_sheet.dart';
import '../../domain/entities/shop_entities.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/store_parts.dart';
import '../viewmodels/shop_tracking.dart';
import 'shop_live_order.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../../../../app/providers/refresh_actions.dart';
import '../../../booking/domain/kit/booking_kit.dart';

const _stepIcon = {
  ShopStatus.placed: AppIcon.receipt,
  ShopStatus.confirmed: AppIcon.checkBold,
  ShopStatus.packed: AppIcon.package,
  ShopStatus.out: AppIcon.truck,
  ShopStatus.delivered: AppIcon.home,
  ShopStatus.cancelled: AppIcon.xcircle,
};

/// `ShopOrder`: tracking an order.
class ShopOrderPage extends ConsumerWidget {
  const ShopOrderPage({super.key, required this.id, this.details = false});

  final String id;

  /// The order's full details ("Order summary" from the live page): never
  /// the map.
  final bool details;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: (context) => ShopSkeletons.list(context, context.l10n.spMyOrders),
    builder: (context, data) {
      final o = data.orderOf(id);
      if (o == null) {
        final l = context.l10n;
        return ShopNotFound(
          icon: AppIcon.bag,
          title: l.spOrderNone,
          actionLabel: l.spBrowse,
          onAction: () => context.goTab(AppRoutes.shopTab),
        );
      }
      return _Tracking(order: o, details: details);
    },
  );
}

class _Tracking extends ConsumerWidget {
  const _Tracking({required this.order, this.details = false});

  final ShopOrder order;
  final bool details;

  String _payLine(BuildContext context) {
    final o = order;
    final l = context.l10n;
    final fmt = context.fmt;
    return switch (o.payment.status) {
      'paid' => l.spPaidOnline,
      'refunded' => l.spRefunded(fmt.money(o.payment.amount, exact: true)),
      'collected' =>
        o.payment.method == ShopPay.cash ? l.spPaidCash : l.spPaidCard,
      'void' => l.spPayVoid,
      // Delivered and still due: the amount, plainly (QA shop E2E).
      'due' when o.status == ShopStatus.delivered => l.spPayDue(
        fmt.money(o.payment.amount, exact: true),
      ),
      _ => o.payment.method == ShopPay.cash ? l.spPayCashDue : l.spPayCardDue,
    };
  }

  void _cancel(BuildContext context, WidgetRef ref) {
    final o = order;
    final l = context.l10n;
    final fmt = context.fmt;
    showSheet<void>(
      context,
      label: l.spCancelT,
      builder: (ctx, close) => _CancelSheet(
        ref: o.ref,
        body: o.payment.status == 'paid'
            ? l.spCancelBRefund(fmt.money(o.payment.amount, exact: true))
            : l.spCancelB,
        onConfirm: () async {
          final toasted = l.spCancelledToast;
          final r = await ref.read(shopStoreProvider.notifier).cancel(o.id);
          close();
          r.when(
            success: (_) => AppToast.show(toasted),
            error: (e) {
              if (context.mounted) {
                AppToast.error(context.shopError(e));
              }
            },
          );
        },
        onKeep: () => close(),
      ),
    );
  }

  Future<void> _again(BuildContext context, WidgetRef ref) async {
    final store = ref.read(shopStoreProvider.notifier);
    var r = await store.buyAgain(order.id);
    if (!context.mounted) return;
    // The basket holds another shop's items: ask before clearing it.
    if (r.errorOrNull?.errorCode == 'cart_other_store') {
      final clear = await showNewBasketSheet(
        context,
        from: ref.read(shopStoreProvider).value?.cart.store,
        reorder: true,
      );
      if (!clear || !context.mounted) return;
      r = await store.buyAgain(order.id, replace: true);
      if (!context.mounted) return;
    }
    r.when(
      success: (x) {
        if (x.added > 0) {
          AppToast.show(
            context.l10n.spAgainDone(context.productsLabel(x.added)),
          );
          context.pushTo(AppRoutes.cart);
        } else {
          AppToast.show(context.l10n.spEOut, icon: AppIcon.info);
        }
      },
      error: (e) => AppToast.error(context.shopError(e)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = order;
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final visit = o.isVisit;
    final where = o.address.buildingName.isNotEmpty
        ? o.address.buildingName
        : context.addrLine(o.address);
    final eta = o.status == ShopStatus.cancelled
        ? l.spEtaCancelled
        : o.status == ShopStatus.delivered
        ? l.spEtaDelivered(
            '${context.relLower(o.deliveredAt!)}${l.comma} ${fmt.time(o.deliveredAt!)}',
          )
        : visit
        ? l.spEtaVisit(
            context.relLower(o.delivery.from),
            fmt.time(o.delivery.from),
          )
        // The delivery time has passed and it isn't delivered: say so,
        // not "Arriving today, 10 AM–2 PM" (QA r5).
        // The server's flag (C146); the window's end and a passed arrival
        // time as fallback.
        : o.late ||
              DateTime.now().isAfter(o.delivery.to) ||
              o.etaPassed(DateTime.now())
        ? l.spEtaLate
        : l.spEta(context.orderWhen(o, inside: true));
    final payLine = _payLine(context);
    // Out for delivery (not with a visit): the live map once the courier
    // has set it on its way (`on_the_way`) and sent where they are. Before
    // that (placed, accepted, packing, picked up), or without it: this
    // page with its steps, refreshed like any order.
    final live = !details && !visit && o.status == ShopStatus.out;
    if (live) {
      final tracking = ref.watch(shopTrackingProvider(o.id)).value;
      if (tracking != null && tracking.hasMap) {
        return LiveOrderView(
          order: o,
          tracking: tracking,
          payLine: payLine,
          onCancel: o.canCancel ? () => _cancel(context, ref) : null,
          onHelp: () => _help(context, o),
        );
      }
    }
    final cancelled = o.status == ShopStatus.cancelled;
    final driver = o.driverName;
    final due =
        o.status == ShopStatus.delivered &&
        o.payment.status == 'due' &&
        o.payment.amount > 0;
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(title: o.ref, scrolled: scrolled),
          AppScroll(
            onRefresh: () => refreshShop(context),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 2, kGutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (o.store case final store?) ...[
                      StoreLine(store: store, size: 24),
                      Gaps.y10,
                    ],
                    Text(
                      type.upper(l.spOrderRef(o.ref)),
                      style: type.bodyFont(
                        size: 12,
                        weight: 650,
                        em: context.isRtl ? 0 : 0.08,
                        height: type.baseHeight,
                        color: CustomColors.ink3,
                      ),
                    ),
                    Gaps.y6,
                    BalancedText(
                      o.status == ShopStatus.out && !visit
                          ? l.spOnWay
                          : context.orderTitle(o),
                      style: type.h1,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _EtaCard(
                      order: o,
                      eta: eta,
                      sub: cancelled
                          ? payLine
                          : visit
                          ? l.spEtaVisitB(where)
                          // The driver's name once one is assigned.
                          : driver != null
                          ? l.spEtaByDriver(driver, where)
                          : l.spEtaB(where),
                    ),
                    // Chosen before it leaves (accepted or packed, C145): who
                    // brings it. By name only: no number to call.
                    if (driver != null &&
                        !visit &&
                        (o.status == ShopStatus.confirmed ||
                            o.status == ShopStatus.packed)) ...[
                      Gaps.y12,
                      Note(icon: AppIcon.truck, text: l.spDriverNamed(driver)),
                    ],
                    if (driver != null &&
                        o.status == ShopStatus.out &&
                        !visit) ...[
                      Gaps.y12,
                      Note(
                        icon: AppIcon.truck,
                        // No minutes once the arrival time has passed.
                        text: switch (o.etaMinutesAt(DateTime.now())) {
                          final m? when m > 0 => l.spDriverEta(driver, '$m'),
                          _ => l.spDriverOnWay(driver),
                        },
                      ),
                    ],
                    if (due) ...[
                      Gaps.y12,
                      Note(
                        icon: AppIcon.receipt,
                        tone: NoteTone.warn,
                        text: o.payment.method == ShopPay.cash
                            ? l.spPayDueCash(
                                fmt.money(o.payment.amount, exact: true),
                              )
                            : l.spPayDue(
                                fmt.money(o.payment.amount, exact: true),
                              ),
                      ),
                    ],
                    // Who cancelled it and why (`cancel`, C144).
                    if (cancelled)
                      if (context.cancelLine(o) case final line?) ...[
                        Gaps.y12,
                        Note(icon: AppIcon.info, text: line),
                      ],
                    if (o.delivery.movedFrom != null) ...[
                      Gaps.y12,
                      Note(
                        icon: AppIcon.calendar,
                        tone: NoteTone.warn,
                        // "Free delivery" only when this order's fee is 0.
                        text: (o.fee == 0 ? l.spMovedNoteFree : l.spMovedNote)(
                          o.delivery.movedFrom!,
                          context.orderWhen(o, inside: true),
                        ),
                      ),
                    ],
                    if (!cancelled) ...[Gaps.y12, _Timeline(order: o)],
                    if (o.deliveryPhotos.isNotEmpty) ...[
                      Gaps.y12,
                      RemoteFilesCard(
                        title: l.spDeliveryPhotos,
                        files: o.deliveryPhotos,
                      ),
                    ],
                    Gaps.y12,
                    _Items(order: o),
                    Gaps.y12,
                    _ReceiptRow(
                      order: o,
                      payLine: payLine,
                      onTap: () => _openReceipt(context, o),
                    ),
                    const SizedBox(height: 18),
                    if (o.canCancel) ...[
                      AppButton(
                        block: true,
                        variant: ButtonVariant.soft,
                        icon: AppIcon.calX,
                        label: l.spCancel,
                        onPressed: () => _cancel(context, ref),
                      ),
                      Gaps.y8,
                    ],
                    if (o.status == ShopStatus.delivered) ...[
                      AppButton(
                        block: true,
                        icon: AppIcon.refresh,
                        label: l.spBuyAgain,
                        onPressed: () => _again(context, ref),
                      ),
                      Gaps.y8,
                    ],
                    // Delivered: its items can be returned (the server
                    // says when; why not, in its words).
                    if (o.status == ShopStatus.delivered && o.canReturn) ...[
                      AppButton(
                        block: true,
                        variant: ButtonVariant.soft,
                        icon: AppIcon.undo,
                        label: l.rtReturnItems,
                        onPressed: () =>
                            context.pushTo(AppRoutes.shopReturnNewOf(o.id)),
                      ),
                      Gaps.y8,
                    ] else if (o.status == ShopStatus.delivered &&
                        o.returnWhy != null) ...[
                      Note(icon: AppIcon.info, text: o.returnWhy!),
                      Gaps.y8,
                    ],
                    AppButton(
                      block: true,
                      variant: ButtonVariant.ghost,
                      icon: AppIcon.headset,
                      label: l.spHelp,
                      onPressed: () => _help(context, o),
                    ),
                  ],
                ),
              ),
              const EndSpace(small: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _EtaCard extends StatelessWidget {
  const _EtaCard({required this.order, required this.eta, required this.sub});

  final ShopOrder order;
  final String eta, sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cancelled = order.status == ShopStatus.cancelled;
    Widget bag = const BagArt();
    if (cancelled) {
      bag = Opacity(
        opacity: 0.5,
        child: ColorFiltered(colorFilter: grayscale(0.8), child: bag),
      );
    }
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(22)),
      shadows: cardShadows,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        children: [
          bag,
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  eta,
                  style: type.displayFont(
                    size: 17,
                    weight: 650,
                    height: 1.2,
                    color: CustomColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  sub,
                  style: type.bodyFont(
                    size: 12.5,
                    height: 1.35,
                    color: CustomColors.ink3,
                  ),
                ),
                if (!cancelled) ...[
                  Gaps.y10,
                  ShopProgressBar(value: ShopStatus.progressOf(order.status)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final ShopOrder order;

  String _sub(BuildContext context, String s) {
    final o = order;
    final l = context.l10n;
    final fmt = context.fmt;
    // "Order placed": when it was placed, never the delivery window.
    final ts = o.timeOf(s) ?? (s == ShopStatus.placed ? o.placedAt : null);
    if (ts != null) {
      final paid = s == ShopStatus.confirmed
          ? ' · ${o.payment.method == ShopPay.online ? l.spTlPaid : l.spTlDue}'
          : '';
      return '${context.relDay(ts)}${l.comma} ${fmt.time(ts)}$paid';
    }
    if (s == ShopStatus.packed) return l.spTlPackedSoon;
    // Late (`tracking.late`, or the window has ended): no promise of the
    // window that has passed (C146).
    final late =
        !o.isVisit &&
        (o.late || DateTime.now().isAfter(o.delivery.to)) &&
        (s == ShopStatus.out || s == ShopStatus.delivered);
    if (late) return l.spTlRunningLate;
    if (s == ShopStatus.out) {
      return o.isVisit
          ? l.spTlWithTeam(context.relDay(o.delivery.from))
          : l.spTlOutWhen(context.orderWhen(o, inside: true));
    }
    return o.isVisit
        ? l.spTlAtVisit(
            '${context.relDay(o.delivery.from)}${l.comma} ${fmt.time(o.delivery.from)}',
          )
        : context.orderWhen(o);
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    final l = context.l10n;
    final cur = ShopStatus.steps.indexOf(o.status);
    final steps = ShopStatus.steps;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(22)),
      shadows: cardShadows,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++)
            _TimelineItem(
              title: steps[i] == ShopStatus.out && o.isVisit
                  ? l.spStWithTeam
                  : steps[i] == ShopStatus.delivered && o.isVisit
                  ? l.spStDeliveredVisit
                  : context.t('sp_st_${steps[i]}'),
              sub: _sub(context, steps[i]),
              icon: _stepIcon[steps[i]] ?? AppIcon.dots,
              state: i < cur || (i == cur && steps[i] != ShopStatus.out)
                  ? _Step.done
                  : i == cur
                  ? _Step.now
                  : _Step.todo,
              last: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

enum _Step { done, now, todo }

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.sub,
    required this.icon,
    required this.state,
    required this.last,
  });

  final String title, sub;
  final AppIcon icon;
  final _Step state;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final (bg, fg, shadow) = switch (state) {
      _Step.done => (
        CustomColors.gold,
        CustomColors.white,
        const <CssShadow>[],
      ),
      _Step.now => (
        CustomColors.night,
        CustomColors.white,
        const [CssShadow(spread: 5, color: Color(0x1A17120E))],
      ),
      _Step.todo => (
        CustomColors.paper3,
        CustomColors.ink4,
        const <CssShadow>[],
      ),
    };
    return Stack(
      children: [
        if (!last)
          PositionedDirectional(
            start: 11,
            top: 25,
            bottom: 2,
            width: 2,
            child: CssBox(
              color: state == _Step.done
                  ? CustomColors.gold
                  : CustomColors.paper3,
              radius: const BorderRadius.all(Radius.circular(1)),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: last ? 0 : 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CssBox(
                width: 24,
                height: 24,
                color: bg,
                radius: pillR,
                shadows: shadow,
                alignment: Alignment.center,
                child: Ic(
                  state == _Step.done ? AppIcon.checkBold : icon,
                  size: 13,
                  color: fg,
                ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.bodyFont(
                        size: 14,
                        weight: 650,
                        height: 1.25,
                        color: state == _Step.todo
                            ? CustomColors.ink3
                            : CustomColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: type.bodyFont(
                        size: 12.5,
                        height: type.baseHeight,
                        color: CustomColors.ink3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Items extends StatelessWidget {
  const _Items({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final fmt = context.fmt;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(20)),
      shadows: cardShadows,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < o.items.length; i++)
            ShopItemRow(
              key: ValueKey(o.items[i].id),
              category: o.items[i].category,
              art: o.items[i].art,
              photo: o.items[i].photo,
              name: fmt.l(o.items[i].name),
              size: fmt.l(o.items[i].size),
              qty: o.items[i].qty,
              total: o.items[i].total,
              divider: i > 0,
              onTap: () => context.pushTo(AppRoutes.productOf(o.items[i].id)),
            ),
          const SizedBox(height: 4),
          ShopSummary(
            subtotal: o.subtotal,
            fee: o.fee,
            total: o.total,
            inCard: true,
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.order,
    required this.payLine,
    required this.onTap,
  });

  final ShopOrder order;
  final String payLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final o = order;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(20)),
        shadows: cardShadows,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Row(
          children: [
            const CssBox(
              width: 44,
              height: 44,
              color: CustomColors.goldSoft,
              radius: BorderRadius.all(Radius.circular(12)),
              alignment: Alignment.center,
              child: Ic(AppIcon.receipt, size: 21, color: CustomColors.goldInk),
            ),
            Gaps.x12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.productsLabel(o.productCount)} · ${fmt.money(o.total, exact: true)}',
                    style: type.rowTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(payLine, style: type.rowSub),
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

class _CancelSheet extends StatefulWidget {
  const _CancelSheet({
    required this.ref,
    required this.body,
    required this.onConfirm,
    required this.onKeep,
  });

  final String ref;
  final String body;
  final Future<void> Function() onConfirm;
  final VoidCallback onKeep;

  @override
  State<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<_CancelSheet> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.spCancelT, sub: widget.ref, onClose: widget.onKeep),
        SheetBody(
          gap: 14,
          children: [
            Text(
              widget.body,
              style: context.type.body.copyWith(color: CustomColors.ink3),
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.danger,
              loading: _busy,
              label: l.spCancelYes,
              onPressed: () async {
                setState(() => _busy = true);
                await widget.onConfirm();
                if (mounted) setState(() => _busy = false);
              },
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.ghost,
              label: l.spCancelNo,
              onPressed: widget.onKeep,
            ),
          ],
        ),
      ],
    );
  }
}

void _openReceipt(BuildContext context, ShopOrder o) {
  final l = context.l10n;
  showSheet<void>(
    context,
    tall: true,
    label: l.spReceipt,
    builder: (ctx, close) {
      final type = ctx.type;
      final fmt = ctx.fmt;
      final row = type.bodyFont(
        size: 14,
        height: type.baseHeight,
        color: CustomColors.ink,
      );
      final tot = type.displayFont(
        size: 17,
        weight: 650,
        height: type.baseHeight,
        color: CustomColors.ink,
      );
      final meta = type.bodyFont(
        size: 13,
        height: type.baseHeight,
        color: CustomColors.ink3,
      );
      Widget receiptRow(Widget k, Widget v, {TextStyle? style}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: CustomColors.line)),
        ),
        child: DefaultTextStyle(
          style: style ?? row,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: k),
              Gaps.x12,
              v,
            ],
          ),
        ),
      );
      Widget metaRow(String k, Widget v) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: meta),
          Gaps.x12,
          Flexible(
            child: DefaultTextStyle(
              style: meta.copyWith(color: CustomColors.ink),
              textAlign: TextAlign.end,
              child: v,
            ),
          ),
        ],
      );
      final pay = o.payment;
      final method = pay.hasCard
          ? '${pay.cardBrand} •••• ${pay.cardLast4}'
          : pay.method == ShopPay.cash
          ? l.spPayCash
          : l.spPayCard;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHead(title: l.spReceipt, sub: o.ref, onClose: () => close()),
          SheetBody(
            gap: 12,
            children: [
              CssBox(
                color: CustomColors.card,
                radius: const BorderRadius.all(Radius.circular(18)),
                shadows: const [CssShadow.line(CustomColors.line2)],
                clip: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: CustomColors.night,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cleany',
                            style: type.displayFont(
                              size: 19,
                              weight: 650,
                              height: type.baseHeight,
                              color: CustomColors.gold,
                            ),
                          ),
                          Text(
                            l.shopT,
                            style: type.tiny.copyWith(
                              color: CustomColors.nightFg2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final x in o.items)
                      receiptRow(
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${fmt.l(x.name)} '),
                              TextSpan(
                                text: '×${x.qty}',
                                style: row.copyWith(color: CustomColors.ink3),
                              ),
                            ],
                          ),
                        ),
                        Money(x.total, exact: true, style: row),
                      ),
                    receiptRow(
                      Text(l.spDelivery),
                      o.fee != 0
                          ? Money(o.fee, exact: true, style: row)
                          : Text(l.spFree),
                    ),
                    receiptRow(
                      Text(l.total),
                      Money(o.total, exact: true, style: tot),
                      style: tot,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          metaRow(
                            l.spRPlaced,
                            Text(
                              '${fmt.dateYear(o.placedAt)} · ${fmt.time(o.placedAt)}',
                            ),
                          ),
                          Gaps.y6,
                          metaRow(l.spRPayment, Text(method)),
                          Gaps.y6,
                          metaRow(
                            l.spRStatus,
                            Text(ctx.t('sp_r_pay_${pay.status}')),
                          ),
                          if (pay.receiptNo != null) ...[
                            Gaps.y6,
                            metaRow(
                              l.spRNo,
                              Text(
                                pay.receiptNo!,
                                style: mono(
                                  meta.copyWith(color: CustomColors.ink),
                                ),
                              ),
                            ),
                          ],
                          Gaps.y6,
                          metaRow(
                            l.spRTo,
                            Text(
                              o.address.buildingName.isNotEmpty
                                  ? o.address.buildingName
                                  : ctx.addrLine(o.address),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // The server's `text.vat_none` when its VAT rate is 0; no
              // rate or note from the server: nothing (V-17).
              if (BK.serverRules && BK.vatPct == 0)
                if (BK.text('vat_none', context.fmt.isAr ? 'ar' : 'en')
                    case final vat when vat.isNotEmpty)
                  Text(
                    vat,
                    textAlign: TextAlign.center,
                    style: type.tiny.copyWith(color: CustomColors.ink3),
                  ),
            ],
          ),
        ],
      );
    },
  );
}

/// "Help with this order": a request about it (Cleany Mart, after
/// delivery 8: the shop reads it on the order, with its photos).
void _help(BuildContext context, ShopOrder o) =>
    context.pushTo('${AppRoutes.newTicket}?shopOrderId=${o.id}');
