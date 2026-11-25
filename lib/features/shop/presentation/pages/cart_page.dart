import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/shop_entities.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../providers/shop_providers.dart';
import '../widgets/shop_parts.dart';
import '../widgets/store_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../../../../app/providers/refresh_actions.dart';

/// `Cart`.
class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  Future<void> _set(
    BuildContext context,
    WidgetRef ref,
    CartLine line,
    int n,
  ) async {
    final removed = context.l10n.spRemoved(context.fmt.l(line.product.name));
    final r = await ref.read(shopStoreProvider.notifier).setQty(line.id, n);
    r.when(
      success: (_) {
        if (n == 0) AppToast.show(removed, icon: AppIcon.trash);
      },
      error: (e) {
        if (context.mounted) {
          AppToast.error(context.shopError(e));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: (context) => ShopSkeletons.list(context, context.l10n.spCart),
    builder: (context, data) {
      final l = context.l10n;
      final type = context.type;
      final fmt = context.fmt;
      final cart = data.cart;
      final short = cart.lines.where((x) => x.qty > x.left).isNotEmpty;
      // Several shops: the basket's shop, its minimum and its hours.
      final front = ref.watch(shopStorefrontProvider(cart.store?.id));
      final closed = front != null && !front.open;
      final toMin = cart.toMin;
      void go() {
        if (!data.signedIn) {
          ref.read(pendingLinkProvider.notifier).keep(AppRoutes.checkout);
          context.pushTo('${AppRoutes.authGate}?reason=shop');
          return;
        }
        context.pushTo(AppRoutes.checkout);
      }

      return ScrolledBuilder(
        threshold: 40,
        builder: (context, scrolled) => Screen(
          children: [
            AppNavBar(title: l.spCart, scrolled: scrolled),
            AppScroll(
              onRefresh: () => refreshShop(context),
              children: [
                UnderBarTitle(
                  l.spCart,
                  sub: cart.count > 0
                      ? context.productsLabel(cart.count)
                      : null,
                ),
                if (cart.store case final store? when cart.lines.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StoreLine(
                        store: store,
                        size: 28,
                        prefix: l.msFromShop,
                      ),
                    ),
                  ),
                if (cart.lines.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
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
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    child: Column(
                      children: [
                        for (var i = 0; i < cart.lines.length; i++) ...[
                          if (i > 0) Gaps.y10,
                          _Line(
                            key: ValueKey(cart.lines[i].id),
                            line: cart.lines[i],
                            settings: data.catalog.settings,
                            onChanged: (n) =>
                                _set(context, ref, cart.lines[i], n),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    // The free-delivery bar only with the server's amount.
                    child: cart.toFree > 0 && (cart.freeOver ?? 0) > 0
                        ? _FreeBar(cart: cart)
                        : cart.toFree > 0
                        ? const SizedBox.shrink()
                        : Note(
                            icon: AppIcon.truck,
                            tone: NoteTone.ok,
                            text: l.spFreeYes,
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // A large order (the server's words): more time
                        // to get it ready.
                        if (cart.largeOrder case final big?) ...[
                          Note(icon: AppIcon.clock, text: big),
                          Gaps.y12,
                        ],
                        if (toMin > 0) ...[
                          Note(
                            icon: AppIcon.bag,
                            tone: NoteTone.warn,
                            text: l.msAddMore(fmt.money(toMin)),
                          ),
                          Gaps.y12,
                        ],
                        if (closed) ...[
                          Note(
                            icon: AppIcon.moon,
                            tone: NoteTone.warn,
                            text: front.opensAt == null
                                ? l.msClosedNoteNoTime(fmt.l(front.name))
                                : l.msClosedNote(
                                    fmt.l(front.name),
                                    storeOpensText(context, front.opensAt!),
                                  ),
                          ),
                          Gaps.y12,
                        ],
                        ShopSummary(
                          subtotal: cart.subtotal,
                          fee: cart.fee,
                          total: cart.total,
                        ),
                        if (cart.baseFee case final fee?)
                          if (cart.freeOver case final over? when over > 0) ...[
                            Gaps.y10,
                            Text(
                              l.spFeeNote(fmt.money(fee), fmt.money(over)),
                              style: type.tiny.copyWith(
                                color: CustomColors.ink3,
                              ),
                            ),
                          ],
                      ],
                    ),
                  ),
                  Gaps.y24,
                ],
              ],
            ),
            if (cart.lines.isNotEmpty)
              BottomBar(
                children: [
                  BottomBarSummary(
                    label: l.total,
                    child: Money(cart.total, exact: true),
                  ),
                  AppButton(
                    iconEnd: AppIcon.arrow,
                    label: l.spCheckout,
                    onPressed: short || toMin > 0 || closed ? null : go,
                  ),
                ],
              ),
          ],
        ),
      );
    },
  );
}

class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.line,
    required this.settings,
    required this.onChanged,
  });

  final CartLine line;
  final ShopSettings settings;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final p = line.product;
    final tiny = type.tiny.copyWith(color: CustomColors.ink3);
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(20)),
      shadows: cardShadows,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.pushTo(AppRoutes.productOf(line.id)),
            child: ArtTile(
              category: p.category,
              width: 76,
              height: 76,
              radius: const BorderRadius.all(Radius.circular(14)),
              child: ProductArt(art: p.art, photo: p.photo),
            ),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fmt.l(p.name),
                  style: type.bodyFont(
                    size: 14.5,
                    weight: 600,
                    height: 1.25,
                    color: CustomColors.ink,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${fmt.l(p.size)} · ', style: tiny),
                    Money(line.price, exact: true, style: tiny),
                  ],
                ),
                if (line.qty > line.left)
                  Text(
                    line.left > 0 ? l.spELeft(line.left) : l.spEOut,
                    style: type.tiny.copyWith(color: CustomColors.err),
                  ),
                Gaps.y8,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    QtyStep(
                      small: true,
                      value: line.qty,
                      min: 0,
                      max: _maxOf(settings, line),
                      onChanged: onChanged,
                    ),
                    Gaps.x10,
                    Money(
                      line.total,
                      exact: true,
                      style: type.displayFont(
                        size: 15,
                        weight: 650,
                        height: type.baseHeight,
                        color: CustomColors.ink,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The stock and the shop's own limit per product (the server's
  /// `settings.maxPerProduct`), never below what's in the cart.
  int _maxOf(ShopSettings settings, CartLine x) {
    final cap = settings.cap(x.left);
    return cap > x.qty ? cap : x.qty;
  }
}

/// `.sp-free` with `.sp-bar`.
class _FreeBar extends StatelessWidget {
  const _FreeBar({required this.cart});

  final ShopCart cart;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.goldSoft,
    radius: const BorderRadius.all(Radius.circular(16)),
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Ic(AppIcon.truck, size: 18, color: CustomColors.goldInk),
            Gaps.x8,
            Expanded(
              child: Text(
                context.l10n.spToFree(
                  context.fmt.money(cart.toFree, exact: true),
                ),
                style: context.type.bodyFont(
                  size: 13.5,
                  weight: 600,
                  height: context.type.baseHeight,
                  color: CustomColors.goldInk,
                ),
              ),
            ),
          ],
        ),
        Gaps.y10,
        ShopProgressBar(
          value: (cart.subtotal / (cart.freeOver ?? 1)).clamp(0.0, 1.0),
        ),
      ],
    ),
  );
}
