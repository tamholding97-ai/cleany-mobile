import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/refresh_actions.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/skeletons.dart';
import '../providers/shop_providers.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/store_parts.dart';

/// The server's orders (GET /shop `sort`): `recommended` sends none (the
/// shop's own, "featured").
const shopSorts = [
  'recommended',
  'best_sellers',
  'price_asc',
  'price_desc',
  'name',
  'newest',
];

String shopSortLabel(BuildContext context, String sort) {
  final l = context.l10n;
  return switch (sort) {
    'price_asc' => l.msSortPriceAsc,
    'price_desc' => l.msSortPriceDesc,
    'name' => l.msSortName,
    'best_sellers' => l.msSortBestSellers,
    'newest' => l.msSortNewest,
    _ => l.msSortRecommended,
  };
}

/// Screen 3, one category of a store: back, its name, "Store · Branch"
/// and a search of this category; "Sort by"; the products two to a row;
/// the cart bar once there is a basket.
class StoreCategoryPage extends ConsumerStatefulWidget {
  const StoreCategoryPage({super.key, required this.categoryKey});

  final String categoryKey;

  @override
  ConsumerState<StoreCategoryPage> createState() => _StoreCategoryPageState();
}

class _StoreCategoryPageState extends ConsumerState<StoreCategoryPage> {
  String _sort = 'recommended';

  Future<void> _pickSort() async {
    final l = context.l10n;
    final picked = await showSheet<String>(
      context,
      label: l.msSortBy,
      builder: (context, close) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHead(title: l.msSortBy, onClose: () => close()),
          SheetBody(
            gap: 8,
            children: [
              for (final s in shopSorts)
                RadioCard(
                  on: s == _sort,
                  title: shopSortLabel(context, s),
                  onTap: () => close(s),
                ),
            ],
          ),
        ],
      ),
    );
    if (picked != null && mounted) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) => ShopGate(
    skeleton: ShopSkeletons.products,
    builder: (context, data) {
      final k = widget.categoryKey;
      final key = (category: k, sort: _sort);
      final products = ref.watch(shopSortedProductsProvider(key));
      final l = context.l10n;
      final fmt = context.fmt;
      final type = context.type;
      final c = data.catalog.categoryOf(k);
      final store = ref.watch(
        shopStorefrontProvider(ref.watch(shopCurrentStoreProvider)),
      );
      final title = c != null
          ? fmt.l(c.name)
          : k == 'best'
          ? l.msBestNear
          : l.spAll;
      final sab = MediaQuery.paddingOf(context).bottom;
      final list = products.value;
      return Screen(
        children: [
          AppNavBar(
            title: title,
            sub: store == null ? null : storeAndBranch(context, store.ref),
            titleAlways: true,
            right: AppIconButton(
              icon: AppIcon.search,
              label: l.msSearchIn(title),
              onPressed: () => context.pushTo(
                '${AppRoutes.shopFindIn(store?.id)}'
                '${store == null ? '?' : '&'}category=$k',
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AppScroll(
                  expanded: false,
                  onRefresh: () => pullRefresh(
                    context,
                    [shopSortedProductsProvider(key).future],
                    also: [() => refreshShop(context)],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        4,
                        kGutter,
                        10,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Semantics(
                          button: true,
                          label:
                              '${l.msSortBy}: ${shopSortLabel(context, _sort)}',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _pickSort,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Ic(
                                    AppIcon.sort,
                                    size: 18,
                                    color: CustomColors.ink,
                                  ),
                                  Gaps.x6,
                                  Text(
                                    _sort == 'recommended'
                                        ? l.msSortBy
                                        : shopSortLabel(context, _sort),
                                    style: type.bodyFont(
                                      size: 14,
                                      weight: 650,
                                      height: 1.3,
                                      color: CustomColors.ink,
                                    ),
                                  ),
                                  Gaps.x4,
                                  const Ic(
                                    AppIcon.caretDown,
                                    size: 14,
                                    color: CustomColors.ink3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (list == null &&
                        products.hasError &&
                        !products.isLoading)
                      AppError(
                        error: products.error,
                        onRetry: () =>
                            ref.invalidate(shopSortedProductsProvider(key)),
                      )
                    else if (list == null)
                      const SkeletonArea(child: SkeletonProductGrid(count: 6))
                    else if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          kGutter,
                          20,
                          kGutter,
                          0,
                        ),
                        child: Empty(icon: AppIcon.bag, title: l.msNoMatchT),
                      )
                    else
                      ProductGrid(
                        products: list,
                        onOpen: (p) =>
                            context.pushTo(AppRoutes.productOf(p.id)),
                      ),
                    const EndSpace(small: true),
                    if (data.cart.count > 0) const SizedBox(height: 72),
                  ],
                ),
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  bottom: sab + 12,
                  child: const StoreCartBar(),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
