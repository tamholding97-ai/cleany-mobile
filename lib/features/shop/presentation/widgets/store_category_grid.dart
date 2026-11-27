import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/entities/shop_entities.dart';
import 'product_art.dart';
import 'shop_parts.dart';

/// "Shop by categories" on the store page: always two rows of four. Up
/// to [kStaticCategoryMax] categories: a static grid. More: pages of 4×2
/// swiped sideways (the first page at the reading start, so on the right
/// in Arabic), with dots under them: the current one a gold pill.
///
/// Each tile is the category's own picture (`photo` from GET /shop); none:
/// the Cleany placeholder against the API (the app's drawings only in the
/// sample). Lays itself out edge to edge (it carries its own gutter).
class StoreCategoryGrid extends StatelessWidget {
  const StoreCategoryGrid({
    super.key,
    required this.categories,
    required this.onOpen,
  });

  final List<ShopCategory> categories;
  final ValueChanged<String> onOpen;

  static const kStaticCategoryMax = 8;
  static const perPage = 8;
  static const _gap = 10.0;
  static const _runGap = 14.0;

  /// A tile's height: the square, the gap, two lines of name.
  static double tileHeight(BuildContext context, double w) =>
      w + 6 + 12.5 * 1.25 * 2 * MediaQuery.textScalerOf(context).scale(1);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final inner = box.maxWidth - kGutter * 2;
      final w = (inner - _gap * 3) / 4;
      if (categories.length <= kStaticCategoryMax) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: kGutter),
          child: _Page(categories: categories, width: w, onOpen: onOpen),
        );
      }
      return _PagedGrid(categories: categories, width: w, onOpen: onOpen);
    },
  );
}

/// Up to eight tiles, four to a row.
class _Page extends StatelessWidget {
  const _Page({
    required this.categories,
    required this.width,
    required this.onOpen,
  });

  final List<ShopCategory> categories;
  final double width;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: StoreCategoryGrid._gap,
    runSpacing: StoreCategoryGrid._runGap,
    children: [
      for (final c in categories)
        _CategoryTile(category: c, width: width, onOpen: onOpen),
    ],
  );
}

class _PagedGrid extends StatefulWidget {
  const _PagedGrid({
    required this.categories,
    required this.width,
    required this.onOpen,
  });

  final List<ShopCategory> categories;
  final double width;
  final ValueChanged<String> onOpen;

  @override
  State<_PagedGrid> createState() => _PagedGridState();
}

class _PagedGridState extends State<_PagedGrid> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = widget.categories;
    const n = StoreCategoryGrid.perPage;
    final count = (cats.length / n).ceil();
    final h =
        StoreCategoryGrid.tileHeight(context, widget.width) * 2 +
        StoreCategoryGrid._runGap;
    return Column(
      children: [
        SizedBox(
          height: h,
          child: PageView.builder(
            key: const Key('store-cats-pages'),
            controller: _pages,
            itemCount: count,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: kGutter),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: _Page(
                  categories: cats.skip(i * n).take(n).toList(),
                  width: widget.width,
                  onOpen: widget.onOpen,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Dots(count: count, current: _page),
      ],
    );
  }
}

/// The pages' dots: the current one an elongated gold pill.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count, current;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      key: const Key('store-cats-dots'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            key: ValueKey('dot-$i'),
            duration: const Duration(milliseconds: 250),
            curve: Motion.ease,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == current ? CustomColors.gold : CustomColors.ink4,
              borderRadius: const BorderRadius.all(Radius.circular(3)),
            ),
          ),
      ],
    ),
  );
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    required this.category,
    required this.width,
    required this.onOpen,
  });

  final ShopCategory category;
  final double width;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = category;
    final api = ref.watch(useApiProvider);
    final photo = c.photo;
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: context.fmt.l(c.name),
        child: PressScale(
          scale: 0.95,
          onTap: () => onOpen(c.key),
          child: Column(
            children: [
              ArtTile(
                category: c.key,
                width: width,
                height: width,
                radius: const BorderRadius.all(Radius.circular(18)),
                shadows: cardShadows,
                child: photo != null
                    ? AppImage(photo, fit: BoxFit.cover)
                    // The API's picture only: none, the placeholder.
                    : api
                    ? const CleanyImagePlaceholder(pulse: false)
                    : Padding(
                        padding: const EdgeInsets.all(4),
                        child: SceneArt(categoryKey: c.key),
                      ),
              ),
              Gaps.y6,
              // Two lines kept for every tile so the rows line up.
              SizedBox(
                height:
                    12.5 * 1.25 * 2 * MediaQuery.textScalerOf(context).scale(1),
                child: Text(
                  context.fmt.l(c.name),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.bodyFont(
                    size: 12.5,
                    weight: 550,
                    height: 1.25,
                    color: CustomColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
