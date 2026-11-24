import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_paginated_list_view.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/shop_entities.dart';
import '../viewmodels/shop_store.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../../../../app/providers/refresh_actions.dart';

/// `ShopOrders`: My orders. The store's newest page, then older pages as
/// the list scrolls ([olderShopOrdersProvider]).
class ShopOrdersPage extends ConsumerWidget {
  const ShopOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: (context) => ShopSkeletons.list(context, context.l10n.spMyOrders),
    builder: (context, data) {
      final l = context.l10n;
      final older = ref.watch(olderShopOrdersProvider).value;
      final newest = {for (final o in data.orders) o.id};
      final list = [
        ...data.orders,
        for (final o in older?.items ?? const <ShopOrder>[])
          if (!newest.contains(o.id)) o,
      ];
      return ScrolledBuilder(
        threshold: 40,
        builder: (context, scrolled) => Screen(
          children: [
            AppNavBar(
              title: l.spMyOrders,
              scrolled: scrolled,
              right: AppIconButton(
                icon: AppIcon.undo,
                label: l.rtMyReturns,
                onPressed: () => context.pushTo(AppRoutes.shopReturns),
              ),
            ),
            AppScroll(
              onRefresh: () => refreshShop(context),
              children: [
                UnderBarTitle(l.spMyOrders, sub: l.spMyOrdersB),
                Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                  child: list.isEmpty
                      ? Empty(
                          icon: AppIcon.bag,
                          title: l.spOrdersNoneT,
                          body: l.spOrdersNoneB,
                          action: AppButton(
                            variant: ButtonVariant.soft,
                            label: l.spBrowse,
                            onPressed: () => context.goTab(AppRoutes.shopTab),
                          ),
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < list.length; i++) ...[
                              if (i > 0) Gaps.y10,
                              OrderRow(
                                key: ValueKey(list[i].id),
                                order: list[i],
                                onOpen: () => context.pushTo(
                                  AppRoutes.shopOrderOf(list[i].id),
                                ),
                              ),
                            ],
                            if (older != null)
                              LoadMoreFooter.of(
                                older,
                                onLoadMore: () => ref
                                    .read(olderShopOrdersProvider.notifier)
                                    .loadMore(),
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
    },
  );
}
