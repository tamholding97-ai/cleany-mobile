import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../widgets/store_parts.dart';
import 'store_cart_page.dart';

const _r20 = BorderRadius.all(Radius.circular(20));
const _shadows = [...Shadows.sh1, CssShadow.line(CustomColors.line)];

/// Screen 6, checkout with several shops: the address (map, full
/// address, Change), "Arriving in 20–40 mins", Pay with (cash only until
/// the card gateway comes), the payment summary and "Place order · total".
class StoreCheckoutPage extends ConsumerStatefulWidget {
  const StoreCheckoutPage({super.key});

  @override
  ConsumerState<StoreCheckoutPage> createState() => _StoreCheckoutPageState();
}

class _StoreCheckoutPageState extends ConsumerState<StoreCheckoutPage> {
  final String _idem =
      'sk_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 32)}';
  bool _busy = false;
  String? _err;

  Future<void> _place(ShopCart cart, ShopAddress address) async {
    if (_busy) return;
    Haptics.tap();
    setState(() {
      _busy = true;
      _err = null;
    });
    final router = GoRouter.of(context);
    final r = await ref
        .read(shopStoreProvider.notifier)
        .place(
          PlaceOrderRequest(
            idempotencyKey: _idem,
            delivery: const AsapChoice(),
            address: address,
            payMethod: ShopPay.cash,
            expectTotal: cart.total,
          ),
        );
    if (!mounted) return;
    r.when(
      success: (id) {
        Haptics.success();
        resetToShopThen(router, AppRoutes.orderPlacedOf(id));
      },
      error: (e) {
        final offline =
            e is NoInternetException || e is NetworkTimeoutException;
        final m = offline
            ? localizedAppMessage(context, e.message)
            : context.shopError(e);
        AppToast.error(m);
        setState(() {
          _busy = false;
          _err = m;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) => ShopGate(
    skeleton: (context) => ShopSkeletons.list(context, context.l10n.spCheckout),
    builder: (context, data) {
      final l = context.l10n;
      final type = context.type;
      final cart = data.cart;
      final address = ref.watch(shopDeliveryAddressProvider);
      final store = ref.watch(shopStorefrontProvider(cart.store?.id));
      // The server's "now": can it deliver as soon as possible, and when.
      final now = data.delivery.now;
      final ready =
          cart.lines.isNotEmpty &&
          address != null &&
          cart.toMin <= 0 &&
          (now?.available ?? true) &&
          (store == null || storeOpenAt(store, shopNow(ref)));
      final closedNow = store != null && !storeOpenAt(store, shopNow(ref));
      final why = now == null || now.available
          ? null
          : switch (now.why) {
              'closed' => l.msNowClosed,
              'not_delivered_here' => l.msNowNotHere,
              _ => l.msNowNotOffered,
            };
      return Screen(
        children: [
          AppNavBar(title: l.spCheckout, titleAlways: true),
          AppScroll(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AddressCard(address: address),
                    Gaps.y12,
                    if (closedNow) ...[
                      Note(
                        icon: AppIcon.moon,
                        tone: NoteTone.warn,
                        text: store.opensAt == null
                            ? l.msClosed
                            : l.msClosedNowOpens(
                                storeWhen(context, store.opensAt!),
                              ),
                      ),
                      Gaps.y12,
                    ] else if (why != null) ...[
                      Note(icon: AppIcon.info, tone: NoteTone.warn, text: why),
                      Gaps.y12,
                    ],
                    if ((now?.etaMin ?? store?.etaMin) != null &&
                        (now?.etaMax ?? store?.etaMax) != null) ...[
                      CssBox(
                        color: CustomColors.card,
                        radius: _r20,
                        shadows: _shadows,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            const CssBox(
                              width: 44,
                              height: 44,
                              color: CustomColors.goldSoft,
                              radius: BorderRadius.all(Radius.circular(13)),
                              alignment: Alignment.center,
                              child: Ic(
                                AppIcon.truck,
                                size: 22,
                                color: CustomColors.goldInk,
                              ),
                            ),
                            Gaps.x12,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.msDelivery, style: type.rowSub),
                                  Text(
                                    l.msArriving(
                                      (now?.etaMin ?? store?.etaMin)!,
                                      (now?.etaMax ?? store?.etaMax)!,
                                    ),
                                    style: type.bodyFont(
                                      size: 15.5,
                                      weight: 650,
                                      height: 1.3,
                                      color: CustomColors.ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Gaps.y12,
                    ],
                    CssBox(
                      color: CustomColors.card,
                      radius: _r20,
                      shadows: _shadows,
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l.msPayWith, style: type.h3),
                          Gaps.y10,
                          // Cash only until the card gateway comes.
                          RadioCard(
                            on: true,
                            icon: AppIcon.cash,
                            title: l.msCash,
                            sub: l.msCashSub,
                            onTap: () {},
                          ),
                        ],
                      ),
                    ),
                    Gaps.y12,
                    PaySummary(cart: cart),
                    if (_err != null) ...[Gaps.y12, FormError(message: _err)],
                  ],
                ),
              ),
              const EndSpace(small: true),
            ],
          ),
          BottomBar(
            children: [
              Expanded(
                child: TotalButton(
                  label: l.msPlaceOrder,
                  total: cart.total,
                  busy: _busy,
                  onPressed: ready ? () => _place(cart, address) : null,
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

/// The address: a drawn map with its pin, "Deliver to · Home", the full
/// address, and Change.
class _AddressCard extends ConsumerWidget {
  const _AddressCard({required this.address});

  final ShopAddress? address;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final a = address;
    final unit = a == null
        ? ''
        : [
            if (a.unit.isNotEmpty) a.unit,
            if (a.building.isNotEmpty) a.building,
            if (a.street.isNotEmpty) a.street,
            if (a.zone.isNotEmpty) a.zone,
          ].join(' · ');
    return CssBox(
      color: CustomColors.card,
      radius: _r20,
      clip: true,
      shadows: _shadows,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 120, child: MapPinArt()),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a == null
                            ? l.msDeliverTo
                            : l.msDeliverToKind(context.addrLabel(a)),
                        style: type.rowSub,
                      ),
                      Gaps.y4,
                      Text(
                        a == null ? l.msSetAddress : context.addrLine(a),
                        style: type.bodyFont(
                          size: 15,
                          weight: 650,
                          height: 1.35,
                          color: CustomColors.ink,
                        ),
                      ),
                      if (unit.isNotEmpty) Text(unit, style: type.rowSub),
                    ],
                  ),
                ),
                Gaps.x10,
                AppButton(
                  size: ButtonSize.sm,
                  variant: ButtonVariant.soft,
                  label: l.msChange,
                  onPressed: () => showDeliverToSheet(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
