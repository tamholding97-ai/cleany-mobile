import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/payment_methods_provider.dart';

import 'package:go_router/go_router.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../widgets/store_parts.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_payment_sheet.dart';
import '../widgets/shop_text.dart';

/// `Checkout`.
class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: (context) => ShopSkeletons.list(context, context.l10n.spCheckout),
    builder: (context, data) {
      final l = context.l10n;
      if (!data.signedIn) {
        return ShopNotFound(
          icon: AppIcon.user,
          title: l.gateTShop,
          actionLabel: l.spBrowse,
          onAction: () => context.goTab(AppRoutes.shopTab),
        );
      }
      if (data.windowQuote.lines.isEmpty) {
        return Screen(
          children: [
            AppNavBar(title: l.spCheckout),
            AppScroll(
              children: [
                Pad(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Empty(
                      icon: AppIcon.bag,
                      title: l.spCartEmptyT,
                      body: l.spCartEmptyB,
                      action: AppButton(
                        variant: ButtonVariant.soft,
                        label: l.spBrowse,
                        onPressed: () => context.goTab(AppRoutes.shopTab),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      }
      return _Checkout(data: data);
    },
  );
}

class _Checkout extends ConsumerStatefulWidget {
  const _Checkout({required this.data});

  final ShopData data;

  @override
  ConsumerState<_Checkout> createState() => _CheckoutState();
}

/// The ways to pay the checkout offers: those `/app/config`
/// `values.shopPaymentMethods` has `available` (every one when it sends
/// none), within the app's own: cash only for now, online only with a
/// gateway. Never empty: cash.
List<String> shopPayOptions({
  required List<Map<String, dynamic>> server,
  required bool cashOnly,
  required bool online,
}) {
  final on = {
    for (final m in server)
      if (m['available'] == true) '${m['key']}',
  };
  final out = [
    for (final k in const [
      ShopPay.online,
      ShopPay.cardOnDelivery,
      ShopPay.cash,
    ])
      if ((server.isEmpty || on.contains(k)) &&
          (cashOnly ? k == ShopPay.cash : (online || k != ShopPay.online)))
        k,
  ];
  return out.isEmpty ? const [ShopPay.cash] : out;
}

class _CheckoutState extends ConsumerState<_Checkout> {
  bool _visitMode = false;
  String? _day;
  String? _slot;
  String? _addressId;
  // Card in the app only where there's a gateway (not the API yet).
  late final bool _online = ref
      .read(shopRepositoryProvider)
      .supportsOnlinePayment;
  // Cash only for now against the API (the owner's decision).
  late final _cashOnly = ref.read(cashOnlyProvider);
  // The server's (`values.shopPaymentMethods`), within the app's own.
  late final _payOptions = [
    for (final k in shopPayOptions(
      server:
          ref
              .read(dashboardConfigProvider)
              .value
              ?.valuesOf('shopPaymentMethods') ??
          const [],
      cashOnly: _cashOnly,
      online: _online,
    ))
      _pays.firstWhere((p) => p.$1 == k),
  ];
  late String _pay = _payOptions.first.$1;
  bool _busy = false;
  String? _err;
  final String _idem = _uid();

  static String _uid() {
    final r = Random();
    return 'sk_${DateTime.now().microsecondsSinceEpoch}_${r.nextInt(1 << 32)}';
  }

  @override
  void initState() {
    super.initState();
    final days = widget.data.delivery.days;
    if (days.isNotEmpty) {
      _day = days.first.day;
      _slot = days.first.firstOpen?.id;
    }
  }

  void _pickDay(String day) {
    final x = widget.data.delivery.dayOf(day);
    setState(() {
      _day = day;
      _slot = x == null ? null : (x.slotOf(_slot) ?? x.firstOpen)?.id;
    });
  }

  Future<AppException?> _place(
    PlaceOrderRequest request,
    void Function(String id) placed,
  ) async {
    final r = await ref.read(shopStoreProvider.notifier).place(request);
    return r.when(
      success: (id) {
        placed(id);
        return null;
      },
      error: (e) => e,
    );
  }

  void _fail(AppException e) {
    Haptics.tap();
    // Offline or too slow: "No internet connection", on screen (QA B #3).
    final offline = e is NoInternetException || e is NetworkTimeoutException;
    final m = offline
        ? localizedAppMessage(context, e.message)
        : context.shopError(e);
    if (offline) AppToast.show(m, icon: AppIcon.warning);
    setState(() {
      _busy = false;
      _err = m;
    });
    if (e.errorCode == 'price_changed') {
      AppToast.show(context.l10n.spEPriceChanged, icon: AppIcon.info);
    }
  }

  void _placed(GoRouter router, String id) {
    Haptics.success();
    resetToShopThen(router, AppRoutes.orderPlacedOf(id));
  }

  void _openPayment(PlaceOrderRequest request, ShopCart q) {
    String? done;
    final router = GoRouter.of(context);
    final name = ref.read(currentUserProvider).value?.name ?? '';
    final bundle = request;
    showSheet<void>(
      context,
      label: context.l10n.securePayment,
      builder: (ctx, close) => ShopPaymentSheet(
        total: q.total,
        count: q.count,
        customerName: name,
        close: () => close(),
        setLocked: (v) {
          final route = ModalRoute.of(ctx);
          if (route is AppSheetRoute) route.locked = v;
        },
        charge: (card) => _place(
          PlaceOrderRequest(
            idempotencyKey: bundle.idempotencyKey,
            delivery: bundle.delivery,
            address: bundle.address,
            payMethod: bundle.payMethod,
            expectTotal: bundle.expectTotal,
            card: card,
          ),
          (id) => done = id,
        ),
        onDone: () {
          if (done != null) _placed(router, done!);
        },
        onFail: (e) {
          close();
          if (mounted) _fail(e);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final del = data.delivery;
    final visit = del.visit;
    final m = _visitMode && visit != null;
    ref.watch(currentUserProvider); // the card sheet's name
    final addresses = ref.watch(shopAddressesProvider).value ?? const [];
    final addr =
        addresses.where((a) => a.id == _addressId).firstOrNull ??
        addresses.where((a) => a.isDefault).firstOrNull ??
        addresses.firstOrNull;
    final dsel = del.dayOf(_day) ?? del.days.firstOrNull;
    final ssel = dsel?.slotOf(_slot) ?? dsel?.firstOpen;
    final q = m ? data.visitQuote : data.windowQuote;
    final wfee = data.windowQuote.fee;
    // The server's fee for a delivery with the visit.
    final vfee = data.visitQuote.fee;
    final DeliveryChoice? delivery = m
        ? VisitChoice(bookingId: visit.bookingId)
        : ssel != null
        ? WindowChoice(day: dsel!.day, slot: ssel.id)
        : null;
    final ready = delivery != null && (m || addr != null);

    void place() {
      // A second tap while the first is being placed does nothing (the
      // server's idempotency key covers a retry anyway).
      if (_busy) return;
      setState(() => _err = null);
      if (!ready) {
        setState(() {
          _err = !m && addr == null ? l.spENoAddress : l.spEWindowClosed;
        });
        return;
      }
      final request = PlaceOrderRequest(
        idempotencyKey: _idem,
        delivery: delivery,
        address: m ? null : addr,
        payMethod: _pay,
        expectTotal: q.total,
      );
      if (_pay == ShopPay.online) {
        _openPayment(request, q);
        return;
      }
      setState(() => _busy = true);
      final router = GoRouter.of(context);
      () async {
        String? id;
        final e = await _place(request, (v) => id = v);
        if (e != null) {
          if (mounted) _fail(e);
        } else if (id != null) {
          _placed(router, id!);
        }
      }();
    }

    final tiny = type.tiny.copyWith(color: CustomColors.ink3);
    final where = addr == null
        ? l.spPickAddress
        : '${context.addrLabel(addr)} · ${context.addrLine(addr)}';
    final payNote = _pay == ShopPay.online
        ? l.spPayOnlineB
        : _pay == ShopPay.cash
        ? l.spPayCashB
        : m
        ? l.spPayCardVisitB
        : l.spPayCardB;

    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(title: l.spCheckout, scrolled: scrolled, titleAlways: true),
          AppScroll(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (data.cart.store case final store?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: StoreLine(
                          store: store,
                          size: 28,
                          prefix: l.msFromShop,
                        ),
                      ),
                    _Label(
                      l.spYourCart,
                      trailing: context.productsLabel(q.count),
                    ),
                    CssBox(
                      color: CustomColors.card,
                      radius: const BorderRadius.all(Radius.circular(20)),
                      shadows: cardShadows,
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < q.lines.length; i++)
                            ShopItemRow(
                              key: ValueKey(q.lines[i].id),
                              category: q.lines[i].product.category,
                              art: q.lines[i].product.art,
                              photo: q.lines[i].product.photo,
                              name: fmt.l(q.lines[i].product.name),
                              size: fmt.l(q.lines[i].product.size),
                              qty: q.lines[i].qty,
                              total: q.lines[i].total,
                              divider: i > 0,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _Label(l.spDelivery),
                    _DeliveryOption(
                      on: !m,
                      title: ssel != null
                          ? context.whenText(ssel.from, ssel.to)
                          : l.spNoWindows,
                      sub: where,
                      fee: wfee != 0 ? fmt.money(wfee) : l.spFree,
                      free: wfee == 0,
                      onTap: () => setState(() => _visitMode = false),
                    ),
                    if (!m && del.days.isNotEmpty) ...[
                      Gaps.y8,
                      _When(
                        options: del,
                        day: dsel!,
                        selected: ssel,
                        onPickDay: _pickDay,
                        onPickSlot: (s) => setState(() => _slot = s),
                      ),
                    ],
                    if (visit != null) ...[
                      Gaps.y8,
                      _DeliveryOption(
                        on: m,
                        title: l.spWithVisit,
                        sub: l.spWithVisitB(
                          fmt.date(visit.from),
                          fmt.time(visit.from),
                        ),
                        fee: vfee != 0 ? fmt.money(vfee) : l.spFree,
                        free: vfee == 0,
                        onTap: () => setState(() => _visitMode = true),
                      ),
                    ],
                    const SizedBox(height: 22),
                    _Label(l.spAddress),
                    if (m)
                      Note(
                        icon: AppIcon.pin,
                        text: l.spVisitAddress(context.addrLine(visit.address)),
                      )
                    else
                      _Addresses(
                        addresses: addresses,
                        selected: addr?.id,
                        onPick: (id) => setState(() => _addressId = id),
                      ),
                    const SizedBox(height: 22),
                    _Label(l.spPayment),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < _payOptions.length; i++) ...[
                          if (i > 0) Gaps.x8,
                          Expanded(
                            child: _PayOption(
                              icon: _payOptions[i].$2,
                              label: _payLabel(context, _payOptions[i].$1),
                              on: _pay == _payOptions[i].$1,
                              onTap: () {
                                Haptics.select();
                                setState(() => _pay = _payOptions[i].$1);
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                    Gaps.y10,
                    Text(payNote, style: tiny),
                    const SizedBox(height: 22),
                    ShopSummary(
                      subtotal: q.subtotal,
                      fee: q.fee,
                      total: q.total,
                    ),
                    if (_err != null) ...[
                      const SizedBox(height: 22),
                      FormError(message: _err),
                    ],
                  ],
                ),
              ),
              Gaps.y24,
            ],
          ),
          BottomBar(
            children: [
              Expanded(
                child: AppButton(
                  block: true,
                  loading: _busy,
                  label: l.spPlace(fmt.money(q.total, exact: true)),
                  onPressed: ready ? place : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _pays = [
    (ShopPay.online, AppIcon.card),
    (ShopPay.cardOnDelivery, AppIcon.card),
    (ShopPay.cash, AppIcon.cash),
  ];

  String _payLabel(BuildContext context, String k) => switch (k) {
    ShopPay.online => context.l10n.spPayOnline,
    ShopPay.cash => context.l10n.spPayCash,
    _ => context.l10n.spPayCard,
  };
}

/// `.sp-lab`.
class _Label extends StatelessWidget {
  const _Label(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              text,
              style: type.displayFont(
                size: 15,
                weight: 650,
                height: type.baseHeight,
                color: CustomColors.ink,
              ),
            ),
          ),
          if (trailing != null) ...[
            Gaps.x10,
            Text(
              trailing!,
              style: type.displayFont(
                size: 12,
                weight: 650,
                height: 1.35,
                color: CustomColors.ink3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// `.radio-dot`.
class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: on ? 7.0 : 1.5),
    duration: const Duration(milliseconds: 200),
    curve: Motion.cssEase,
    builder: (context, spread, _) => CssBox(
      width: 22,
      height: 22,
      radius: pillR,
      shadows: [
        CssShadow.line(on ? CustomColors.ink : CustomColors.ink4, spread),
      ],
    ),
  );
}

const _optOn = [
  CssShadow.line(CustomColors.ink, 1.5),
  CssShadow(y: 8, blur: 22, spread: -14, color: Color(0x801E1914)),
];
const _optOff = [CssShadow.line(CustomColors.line2)];

/// `.sp-dopt`.
class _DeliveryOption extends StatelessWidget {
  const _DeliveryOption({
    required this.on,
    required this.title,
    required this.sub,
    required this.fee,
    required this.free,
    required this.onTap,
  });

  final bool on;
  final String title, sub, fee;
  final bool free;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CssBox(
          color: CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: on ? _optOn : _optOff,
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
          child: Row(
            children: [
              _RadioDot(on: on),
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
                        color: CustomColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: type.bodyFont(
                        size: 12.5,
                        height: 1.35,
                        color: CustomColors.ink3,
                      ),
                    ),
                  ],
                ),
              ),
              Gaps.x12,
              AppPill(
                label: fee,
                background: free ? CustomColors.okSoft : CustomColors.goldSoft,
                foreground: free ? CustomColors.ok : CustomColors.goldInk,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.sp-when`: the day strip and the delivery windows.
class _When extends StatelessWidget {
  const _When({
    required this.options,
    required this.day,
    required this.selected,
    required this.onPickDay,
    required this.onPickSlot,
  });

  final DeliveryOptions options;
  final DeliveryDay day;
  final DeliverySlot? selected;
  final ValueChanged<String> onPickDay;
  final ValueChanged<String> onPickSlot;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayStrip(options: options, value: day.day, onPick: onPickDay),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < day.slots.length; i++) ...[
              if (i > 0) Gaps.x8,
              Expanded(
                child: _SlotCell(
                  slot: day.slots[i],
                  // The day's first open window (the server's times),
                  // for "From 2 PM" on a Friday.
                  opensAt: day.firstOpen?.from,
                  on: selected?.id == day.slots[i].id,
                  onTap: () {
                    final s = day.slots[i];
                    if (s.open) {
                      Haptics.select();
                      onPickSlot(s.id);
                    } else {
                      final opens = day.firstOpen?.from;
                      AppToast.show(
                        s.why == SlotClosed.friday && opens != null
                            ? context.l10n.spWinFriday(context.fmt.time(opens))
                            : context.l10n.spWinClosed,
                        icon: AppIcon.info,
                      );
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

/// `DayStrip`: runs past the gutter to the screen's edges.
class _DayStrip extends StatefulWidget {
  const _DayStrip({
    required this.options,
    required this.value,
    required this.onPick,
  });

  final DeliveryOptions options;
  final String value;
  final ValueChanged<String> onPick;

  @override
  State<_DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<_DayStrip> {
  final _controller = ScrollController();

  @override
  void didUpdateWidget(covariant _DayStrip old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _centre());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // `scrollIntoView({ inline: 'center', block: 'nearest' })`: only the strip.
  void _centre() {
    if (!_controller.hasClients) return;
    final i = widget.options.days.indexWhere((d) => d.day == widget.value);
    if (i < 0) return;
    final p = _controller.position;
    final x = kGutter + i * 66 + 29 - p.viewportDimension / 2;
    _controller.animateTo(
      x.clamp(p.minScrollExtent, p.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Motion.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.options;
    return SizedBox(
      height: 94,
      child: OverflowBox(
        maxWidth: MediaQuery.sizeOf(context).width,
        alignment: Alignment.center,
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 8),
          child: Row(
            children: [
              for (var i = 0; i < options.days.length; i++) ...[
                if (i > 0) Gaps.x8,
                _DayCell(
                  key: ValueKey(options.days[i].day),
                  day: options.days[i],
                  on: options.days[i].day == widget.value,
                  onTap: () {
                    Haptics.select();
                    widget.onPick(options.days[i].day);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.on,
    required this.onTap,
  });

  final DeliveryDay day;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final rtl = context.isRtl;
    final today = fmt.daysFromToday(day.slots.first.from) == 0;
    final week = today
        ? context.l10n.todayShort
        : fmt.weekdayTiny(day.slots.first.from);
    final fgWeek = on ? CustomColors.paper : CustomColors.ink3;
    final fgNum = on ? CustomColors.paper : CustomColors.ink;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        width: 58,
        height: 82,
        color: on ? CustomColors.ink : CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(18)),
        shadows: on
            ? const [
                CssShadow(
                  y: 10,
                  blur: 22,
                  spread: -12,
                  color: Color(0xCC17120E),
                ),
              ]
            : const [CssShadow.line(CustomColors.line2)],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              rtl ? week : week.toUpperCase(),
              style: rtl
                  ? type.bodyFont(
                      size: 11,
                      weight: 600,
                      height: type.baseHeight,
                      color: fgWeek,
                    )
                  : type.bodyFont(
                      size: 11.5,
                      weight: 600,
                      em: 0.04,
                      height: type.baseHeight,
                      color: fgWeek,
                    ),
            ),
            const SizedBox(height: 2),
            Text(
              fmt.dayNum(day.slots.first.from),
              style: type.displayFont(
                size: 23,
                weight: 650,
                em: -0.02,
                height: 1.15,
                color: fgNum,
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 12,
              child: Center(
                child: CssBox(
                  width: 4,
                  height: 4,
                  color: on
                      ? CustomColors.gold
                      : CustomColors.ok.withValues(alpha: 0.7),
                  radius: pillR,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.sp-win`.
class _SlotCell extends StatelessWidget {
  const _SlotCell({
    required this.slot,
    required this.on,
    required this.onTap,
    this.opensAt,
  });

  final DeliverySlot slot;
  final DateTime? opensAt;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final off = !slot.open;
    final bg = on
        ? CustomColors.ink
        : off
        ? CustomColors.paper2
        : CustomColors.card;
    final bColor = on
        ? CustomColors.paper
        : off
        ? CustomColors.ink4
        : CustomColors.ink;
    final sColor = on
        ? CustomColors.gold
        : off
        ? CustomColors.ink4
        : CustomColors.ok;
    final note = slot.open
        ? l.spWinOpen
        : slot.why == SlotClosed.friday && opensAt != null
        ? l.spWinFri(context.fmt.time(opensAt!))
        : l.spWinShut;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        color: bg,
        radius: const BorderRadius.all(Radius.circular(14)),
        shadows: on || off
            ? const []
            : const [CssShadow.line(CustomColors.line2)],
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          children: [
            Text(
              context.slotText(slot.from, slot.to),
              maxLines: 1,
              softWrap: false,
              style: type.bodyFont(
                size: 13,
                weight: 650,
                height: type.baseHeight,
                color: bColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              note,
              style: type.bodyFont(
                size: 11.5,
                weight: 600,
                height: type.baseHeight,
                color: sColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Addresses extends StatelessWidget {
  const _Addresses({
    required this.addresses,
    required this.selected,
    required this.onPick,
  });

  final List<ShopAddress> addresses;
  final String? selected;
  final ValueChanged<String> onPick;

  static AppIcon _icon(ShopAddress a) => a.propertyType == 'villa'
      ? AppIcon.villa
      : a.propertyType == 'office'
      ? AppIcon.office
      : AppIcon.apartment;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < addresses.length; i++) ...[
        if (i > 0) Gaps.y8,
        RadioCard(
          on: selected == addresses[i].id,
          onTap: () => onPick(addresses[i].id),
          icon: _icon(addresses[i]),
          title: context.addrLabel(addresses[i]),
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              context.addrLine(addresses[i]),
              style: context.type.rowSub,
            ),
          ),
        ),
      ],
      Gaps.y8,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppChip(
          add: true,
          icon: AppIcon.plus,
          label: context.l10n.addAddress,
          onTap: () => context.pushTo(AppRoutes.addressForm),
        ),
      ),
    ],
  );
}

/// `.sp-pay`.
class _PayOption extends StatelessWidget {
  const _PayOption({
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: on,
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: CssBox(
        constraints: const BoxConstraints(minHeight: 66),
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(14)),
        shadows: on
            ? const [CssShadow.line(CustomColors.ink, 1.5)]
            : const [CssShadow.line(CustomColors.line2)],
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Ic(
              icon,
              size: 21,
              color: on ? CustomColors.ink : CustomColors.ink2,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              style: context.type.bodyFont(
                size: 12,
                weight: 600,
                height: 1.2,
                color: on ? CustomColors.ink : CustomColors.ink2,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
