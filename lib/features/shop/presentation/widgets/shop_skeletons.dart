import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';

/// Product cards two to a row (`ProductGrid`), at the gutter.
class SkeletonProductGrid extends StatelessWidget {
  const SkeletonProductGrid({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonGrid(
    count: count,
    columns: 2,
    gap: 12,
    tile: const SkeletonProductCard(),
  );
}

/// A product rail (`ProductRail`): 156-wide cards, running off the edge.
class SkeletonProductRail extends StatelessWidget {
  const SkeletonProductRail({super.key});

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: NeverScrollableScrollPhysics(),
    padding: EdgeInsets.fromLTRB(kGutter, 4, kGutter, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 156, child: SkeletonProductCard()),
        Gaps.x12,
        SizedBox(width: 156, child: SkeletonProductCard()),
        Gaps.x12,
        SizedBox(width: 156, child: SkeletonProductCard()),
      ],
    ),
  );
}

/// The skeletons of the pages behind `ShopGate`, shaped like each.
abstract final class ShopSkeletons {
  /// The Shop tab: its heading, the search pill, the promotion, the
  /// category tiles, the best sellers and the products.
  static Widget home(BuildContext context) {
    final l = context.l10n;
    return Screen(
      children: [
        AppNavBar(back: false, title: l.shopT),
        AppScroll(
          children: [
            SkeletonArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: SkeletonLines(
                            lines: 2,
                            height: 18,
                            gap: 10,
                            first: 0.45,
                            last: 0.7,
                          ),
                        ),
                        Gaps.x12,
                        Skeleton(width: 44, height: 44, radius: Radii.pill),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: SkeletonInput(height: 50),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: Skeleton(height: 112, radius: 22),
                  ),
                  const SizedBox(height: 24),
                  const SkeletonGrid(
                    count: 6,
                    gap: 10,
                    tile: Skeleton(height: 114, radius: 18),
                  ),
                  const SizedBox(height: 26),
                  const SkeletonSecHead(),
                  const SkeletonProductRail(),
                ],
              ),
            ),
            const EndSpace(),
          ],
        ),
      ],
    );
  }

  /// A page of products (a category, the best sellers, search).
  static Widget products(BuildContext context) => const PageSkeleton(
    children: [
      Padding(
        padding: EdgeInsets.only(top: 16),
        child: SkeletonProductGrid(count: 6),
      ),
    ],
  );

  /// A product: its art, then its name, price and description.
  static Widget product(BuildContext context) => PageSkeleton(
    hero: MediaQuery.paddingOf(context).top + 312,
    children: const [
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FractionallySizedBox(
              widthFactor: 0.7,
              child: Skeleton(height: 26, radius: 9),
            ),
            Gaps.y12,
            Skeleton(width: 90, height: 18, radius: 8),
            Gaps.y18,
            SkeletonLines(lines: 4, height: 13, gap: 9),
          ],
        ),
      ),
    ],
  );

  /// A list page (the cart, the orders, an order): its title in the bar,
  /// then rows.
  static Widget list(BuildContext context, String title) => PageSkeleton(
    navTitle: title,
    children: const [
      Padding(
        padding: EdgeInsets.only(top: 8),
        child: SkeletonList(
          count: 3,
          gap: 8,
          item: SkeletonCard(leading: 46, leadingRadius: 12),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
        child: SkeletonGroup(rows: 3, leading: 0, lines: 1, trail: true),
      ),
    ],
  );

  /// One shop card: the cover, the logo over its edge, three lines.
  static Widget storeCard() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Skeleton(height: 132, radius: 22),
      Padding(
        padding: EdgeInsetsDirectional.fromSTEB(14, 12, 14, 0),
        child: SkeletonLines(
          lines: 3,
          height: 13,
          gap: 9,
          first: 0.5,
          last: 0.8,
        ),
      ),
    ],
  );

  /// The shop list: its title, the search, the chips, the featured row
  /// and the cards.
  static Widget stores(BuildContext context) {
    final l = context.l10n;
    return Screen(
      children: [
        AppNavBar(back: false, title: l.msListT),
        AppScroll(
          children: [
            SkeletonArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                    child: SkeletonLines(
                      lines: 2,
                      height: 18,
                      gap: 10,
                      first: 0.4,
                      last: 0.75,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: SkeletonInput(height: 50),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: SkeletonChips(),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
                    child: Skeleton(height: 150, radius: 22),
                  ),
                  for (var i = 0; i < 2; i++)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        18,
                        kGutter,
                        0,
                      ),
                      child: storeCard(),
                    ),
                ],
              ),
            ),
            const EndSpace(),
          ],
        ),
      ],
    );
  }

  /// One shop's page: its cover, its card, the tabs and the products.
  static Widget store(BuildContext context) {
    final sat = MediaQuery.paddingOf(context).top;
    return Screen(
      children: [
        Expanded(
          child: Stack(
            children: [
              AppScroll(
                expanded: false,
                children: [
                  SkeletonArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Skeleton(height: sat + 170, radius: 0),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(kGutter, 16, kGutter, 0),
                          child: SkeletonLines(
                            lines: 3,
                            height: 14,
                            gap: 10,
                            first: 0.55,
                            last: 0.85,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 18),
                          child: SkeletonChips(),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 18),
                          child: SkeletonProductGrid(count: 4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const AppNavBar(over: true, glass: true),
            ],
          ),
        ),
      ],
    );
  }
}
