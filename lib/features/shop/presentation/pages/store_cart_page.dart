import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/refresh_actions.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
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
import '../providers/shop_providers.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../widgets/store_parts.dart';

/// Screen 4, the cart with several shops: "Cart · Store · Branch", the
/// items (the old price struck through under an offer, − qty +, 0
/// removes), the payment summary and "Checkout · total".
class StoreCartPage extends ConsumerWidget {
  const StoreCartPage({super.key});

  Future<void> _set(
    BuildContext context,
    WidgetRef ref,
    CartLine line,
    int n,
  ) async {
    Haptics.tap();
    final removed = context.l10n.spRemoved(context.fmt.l(line.product.name));
    final r = await ref.read(shopStoreProvider.notifier).setQty(line.id, n);
    r.when(
      success: (_) {
        if (n == 0) AppToast.show(removed, icon: AppIcon.trash);
      },
      error: (e) {
        if (context.mounted) AppToast.error(context.shopError(e));
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: (context) => ShopSkeletons.list(context, context.l10n.msCartT),
    builder: (context, data) {
      final l = context.l10n;
      final fmt = context.fmt;
      final cart = data.cart;
      final short = cart.lines.any((x) => x.qty > x.left);
      final front = ref.watch(shopStorefrontProvider(cart.store?.id));
      // Closed now (its hours, read against the clock): the basket stays,
      // checkout waits.
      final closed = front != null && !storeOpenAt(front, shopNow(ref));
      final toMin = cart.toMin;
      void go() {
        if (!data.signedIn) {
          ref.read(pendingLinkProvider.notifier).keep(AppRoutes.checkout);
          context.pushTo('${AppRoutes.authGate}?reason=shop');
          return;
        }
        context.pushTo(AppRoutes.checkout);
      }

      return Screen(
        children: [
          AppNavBar(
            title: l.msCartT,
            sub: cart.store == null
                ? null
                : storeAndBranch(context, cart.store!),
            titleAlways: true,
          ),
          AppScroll(
            onRefresh: () => refreshShop(context),
            children: [
              if (cart.lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 30, kGutter, 0),
                  child: Empty(
                    icon: AppIcon.bag,
                    title: l.spCartEmptyT,
                    body: l.msCartEmptyB,
                    action: AppButton(
                      variant: ButtonVariant.soft,
                      label: l.msBrowseStores,
                      onPressed: () => context.goTab(AppRoutes.shopTab),
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
                  child: Column(
                    children: [
                      for (var i = 0; i < cart.lines.length; i++) ...[
                        if (i > 0) Gaps.y10,
                        StoreCartLine(
                          key: ValueKey(cart.lines[i].id),
                          line: cart.lines[i],
                          max: data.catalog.settings.cap(cart.lines[i].left),
                          onChanged: (n) =>
                              _set(context, ref, cart.lines[i], n),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                              : l.msClosedNowOpens(
                                  storeWhen(context, front.opensAt!),
                                ),
                        ),
                        Gaps.y12,
                      ],
                      PaySummary(cart: cart),
                    ],
                  ),
                ),
                const EndSpace(small: true),
              ],
            ],
          ),
          if (cart.lines.isNotEmpty)
            BottomBar(
              children: [
                Expanded(
                  child: TotalButton(
                    label: l.msCheckoutBtn,
                    total: cart.total,
                    onPressed: short || toMin > 0 || closed ? null : go,
                  ),
                ),
              ],
            ),
        ],
      );
    },
  );
}

/// A button with its label and the total: "Checkout · QAR 100.70".
class TotalButton extends StatelessWidget {
  const TotalButton({
    super.key,
    required this.label,
    required this.total,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final num total;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final style = context.type.bodyFont(
      size: 16,
      weight: 650,
      height: 1.2,
      color: onPressed == null ? CustomColors.ink3 : CustomColors.night,
    );
    return AppButton(
      block: true,
      loading: busy,
      onPressed: onPressed,
      // The button sizes its own content: label · total, centred.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: style),
          Text('  ·  ', style: style),
          Money(total, exact: true, style: style),
        ],
      ),
    );
  }
}

/// One cart line: picture, name, size, the price after the offer with
/// the old one struck through, and − qty +.
class StoreCartLine extends StatelessWidget {
  const StoreCartLine({
    super.key,
    required this.line,
    required this.max,
    required this.onChanged,
  });

  final CartLine line;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final p = line.product;
    final off = line.discount > 0;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(20)),
      shadows: cardShadows,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ArtTile(
            category: p.category,
            width: 68,
            height: 68,
            radius: const BorderRadius.all(Radius.circular(14)),
            padding: const EdgeInsets.all(6),
            child: ProductArt(art: p.art, photo: p.photo),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fmt.l(p.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.rowTitle,
                ),
                if (fmt.l(p.size).isNotEmpty)
                  Text(fmt.l(p.size), style: type.rowSub),
                Gaps.y4,
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Money(
                      line.net,
                      exact: true,
                      style: type.bodyFont(
                        size: 15,
                        weight: 700,
                        height: 1.3,
                        color: CustomColors.ink,
                      ),
                    ),
                    if (off)
                      Money(
                        line.total,
                        exact: true,
                        style: type
                            .bodyFont(
                              size: 12.5,
                              height: 1.3,
                              color: CustomColors.ink4,
                            )
                            .copyWith(decoration: TextDecoration.lineThrough),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Gaps.x8,
          QtyStep(
            value: line.qty,
            max: max < line.qty ? line.qty : max,
            small: true,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
