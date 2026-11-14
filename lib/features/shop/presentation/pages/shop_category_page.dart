import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../providers/shop_providers.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_skeletons.dart';
import '../widgets/shop_text.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../../../../app/providers/refresh_actions.dart';

/// `ShopCategory`: a category, the best sellers, or everything. Its
/// products are read from the server when it opens (`GET /shop?category=`).
class ShopCategoryPage extends ConsumerWidget {
  const ShopCategoryPage({super.key, required this.categoryKey});

  final String categoryKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ShopGate(
    skeleton: ShopSkeletons.products,
    builder: (context, data) {
      final k = categoryKey;
      final products = ref.watch(shopCategoryProductsProvider(k));
      final l = context.l10n;
      final fmt = context.fmt;
      final type = context.type;
      final c = data.catalog.categoryOf(k);
      final list = products.value;
      final title = c != null
          ? fmt.l(c.name)
          : k == 'best'
          ? l.spBest
          : l.spAll;
      return ScrolledBuilder(
        threshold: 120,
        builder: (context, scrolled) => Screen(
          children: [
            AppNavBar(
              title: title,
              scrolled: scrolled,
              right: CartButton(count: data.cart.count),
            ),
            AppScroll(
              onRefresh: () => pullRefresh(
                context,
                [shopCategoryProductsProvider(k).future],
                also: [() => refreshShop(context)],
              ),
              children: [
                if (c != null)
                  Pad(
                    child: CssBox(
                      radius: const BorderRadius.all(Radius.circular(24)),
                      clip: true,
                      gradient: tintOf(k, cy: 0.6),
                      shadows: const [CssShadow.line(CustomColors.line)],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 168,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: SceneArt(categoryKey: k),
                            ),
                          ),
                          DecoratedBox(
                            decoration: const BoxDecoration(
                              gradient: CssLinearGradient(
                                angle: 180,
                                colors: [Color(0x00FFFDFA), Color(0xD1FFFDFA)],
                                stops: [0, 0.3],
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                12,
                                18,
                                18,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BalancedText(
                                    fmt.l(c.name),
                                    style: context.isRtl
                                        ? type.h1
                                        : type.h1.size(26),
                                  ),
                                  Gaps.y6,
                                  Text(
                                    fmt.l(c.desc),
                                    style: type.bodyFont(
                                      size: 14.5,
                                      height: type.baseHeight,
                                      color: CustomColors.ink2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  UnderBarTitle(title),
                if (list != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: Text(
                      context.productsLabel(list.length),
                      style: type.tiny.copyWith(color: CustomColors.ink3),
                    ),
                  ),
                  Gaps.y10,
                  ProductGrid(
                    products: list,
                    onOpen: (p) => context.pushTo(AppRoutes.productOf(p.id)),
                  ),
                ] else if (products.hasError && !products.isLoading)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: AppError(
                      error: products.error,
                      onRetry: () =>
                          ref.invalidate(shopCategoryProductsProvider(k)),
                    ),
                  )
                else ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(kGutter, 18, kGutter, 10),
                    child: SkeletonLines(lines: 1, height: 11, first: 0.25),
                  ),
                  const SkeletonProductGrid(),
                ],
                const EndSpace(small: true),
              ],
            ),
          ],
        ),
      );
    },
  );
}
