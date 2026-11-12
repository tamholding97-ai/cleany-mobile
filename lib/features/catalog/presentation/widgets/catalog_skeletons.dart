import 'package:flutter/widgets.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/skeletons.dart';

/// A `CompanyRow`: the 64 art, the name, tagline and stats.
class SkeletonCompanyRow extends StatelessWidget {
  const SkeletonCompanyRow({super.key});

  @override
  Widget build(BuildContext context) => const SkeletonCard(
    leading: 64,
    leadingRadius: 18,
    lines: 3,
    radius: 22,
    padding: EdgeInsets.all(14),
  );
}

/// A `CompanyCard` of Home's featured rail: 238 wide, its cover on top.
class SkeletonCompanyCard extends StatelessWidget {
  const SkeletonCompanyCard({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 238,
    child: SkeletonSurface(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Skeleton(height: 118, radius: 0),
          Padding(
            padding: EdgeInsets.fromLTRB(14, 20, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLines(lines: 2, height: 12, gap: 8, last: 0.8),
                Gaps.y18,
                Skeleton(width: 120, height: 12, radius: 6),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Home's featured companies while the catalogue loads.
class SkeletonCompanyRail extends StatelessWidget {
  const SkeletonCompanyRail({super.key});

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: NeverScrollableScrollPhysics(),
    padding: EdgeInsets.fromLTRB(kGutter, 4, kGutter, 14),
    child: Row(
      children: [SkeletonCompanyCard(), Gaps.x12, SkeletonCompanyCard()],
    ),
  );
}

/// Home's service slideshow: one 224 slide and its dots.
class SkeletonShow extends StatelessWidget {
  const SkeletonShow({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 4, kGutter, 6),
        child: Skeleton(height: 214, radius: 26),
      ),
      Padding(
        padding: EdgeInsets.only(top: 8),
        child: Skeleton(width: 60, height: 6, radius: 3),
      ),
    ],
  );
}

/// A big service card (`/services`): its 190 photo and the text under it.
class _SkeletonServiceCard extends StatelessWidget {
  const _SkeletonServiceCard();

  @override
  Widget build(BuildContext context) => const SkeletonSurface(
    radius: 26,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Skeleton(height: 190, radius: 0),
        Padding(
          padding: EdgeInsets.all(16),
          child: SkeletonLines(lines: 3, height: 12, first: 0.6, last: 0.4),
        ),
      ],
    ),
  );
}

/// The skeletons of the pages behind `CatalogGate`, shaped like each.
abstract final class CatalogSkeletons {
  static const _top = EdgeInsets.only(top: 16);

  /// `/companies`: the search box, the filter chips, company rows.
  static Widget companies(BuildContext context) => PageSkeleton(
    title: context.l10n.companiesT,
    children: const [
      Padding(padding: EdgeInsets.only(top: 14), child: SkeletonInput()),
      Padding(
        padding: EdgeInsets.only(top: 12),
        child: SkeletonChips(widths: [56, 84, 110]),
      ),
      Padding(
        padding: _top,
        child: SkeletonList(count: 5, item: SkeletonCompanyRow()),
      ),
    ],
  );

  /// `/categories`: the cleaning categories' rows, then a tile grid.
  static Widget categories(BuildContext context) => PageSkeleton(
    title: context.l10n.cleanyServices,
    children: const [
      Padding(
        padding: EdgeInsets.only(top: 18),
        child: SkeletonList(
          count: 4,
          item: SkeletonCard(
            leading: 54,
            leadingRadius: 15,
            padding: EdgeInsets.all(12),
          ),
        ),
      ),
      Padding(padding: EdgeInsets.only(top: 26), child: SkeletonGrid(count: 6)),
    ],
  );

  /// `/categories/:id`: the group's icon and name, its category blocks.
  static Widget category(BuildContext context) => const PageSkeleton(
    largeTitle: false,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 0, kGutter, 14),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Skeleton(width: 64, height: 64, radius: 20),
        ),
      ),
      SkeletonTitle(),
      Padding(
        padding: _top,
        child: SkeletonList(
          count: 3,
          gap: 14,
          item: SkeletonCard(
            leading: 56,
            leadingRadius: 16,
            lines: 3,
            radius: 22,
            padding: EdgeInsets.all(12),
          ),
        ),
      ),
    ],
  );

  /// `/services`: the filter, then the big service cards.
  static Widget services(BuildContext context) => PageSkeleton(
    title: context.l10n.servicesT,
    children: const [
      Padding(padding: EdgeInsets.only(top: 14), child: SkeletonSeg()),
      Padding(
        padding: EdgeInsets.only(top: 18),
        child: SkeletonList(count: 2, gap: 16, item: _SkeletonServiceCard()),
      ),
    ],
  );

  /// A page that opens on a picture [hero] tall (a category, a company,
  /// a service): the heading's lines, then rows.
  static Widget hero(double hero) => PageSkeleton(
    hero: hero,
    children: const [
      Padding(
        padding: EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
        child: SkeletonLines(lines: 3, height: 14, gap: 10, first: 0.7),
      ),
      Padding(padding: EdgeInsets.only(top: 20), child: SkeletonSeg()),
      Padding(padding: _top, child: SkeletonList(count: 3)),
    ],
  );
}
