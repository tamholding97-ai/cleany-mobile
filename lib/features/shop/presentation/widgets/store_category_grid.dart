import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/entities/shop_entities.dart';
import 'product_art.dart';
import 'shop_parts.dart';

/// "Shop by categories" on the store page. Up to [kStaticCategoryMax]
/// categories: a static grid, four to a row. More: a horizontally scrolling
/// grid of two rows, the next column peeking at the edge, with a slim track
/// under it whose gold part follows the scroll (RTL scrolls from the right).
///
/// Lays itself out edge to edge (it carries its own side gutter).
class StoreCategoryGrid extends StatelessWidget {
  const StoreCategoryGrid({
    super.key,
    required this.categories,
    required this.onOpen,
  });

  final List<ShopCategory> categories;
  final ValueChanged<String> onOpen;

  static const kStaticCategoryMax = 6;
  static const _gap = 10.0;
  static const _runGap = 14.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final inner = box.maxWidth - kGutter * 2;
      if (categories.length <= kStaticCategoryMax) {
        final w = (inner - _gap * 3) / 4;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: kGutter),
          child: Wrap(
            spacing: _gap,
            runSpacing: _runGap,
            children: [
              for (final c in categories)
                _CategoryTile(category: c, width: w, onOpen: onOpen),
            ],
          ),
        );
      }
      // Three columns and about 40% of the fourth fit before the edge, so even
      // 7 or 8 categories (four columns) scroll; the tiles are a bit larger
      // than the static grid's.
      final w = (inner + kGutter - _gap * 3) / 3.4;
      return _ScrollingGrid(categories: categories, width: w, onOpen: onOpen);
    },
  );
}

class _ScrollingGrid extends StatefulWidget {
  const _ScrollingGrid({
    required this.categories,
    required this.width,
    required this.onOpen,
  });

  final List<ShopCategory> categories;
  final double width;
  final ValueChanged<String> onOpen;

  @override
  State<_ScrollingGrid> createState() => _ScrollingGridState();
}

class _ScrollingGridState extends State<_ScrollingGrid> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = widget.categories;
    final columns = (cats.length / 2).ceil();
    return Column(
      children: [
        SingleChildScrollView(
          key: const Key('store-cats-scroll'),
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: kGutter),
          physics: const BouncingScrollPhysics(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var col = 0; col < columns; col++) ...[
                if (col > 0) const SizedBox(width: StoreCategoryGrid._gap),
                Column(
                  children: [
                    _CategoryTile(
                      category: cats[col * 2],
                      width: widget.width,
                      onOpen: widget.onOpen,
                    ),
                    const SizedBox(height: StoreCategoryGrid._runGap),
                    if (col * 2 + 1 < cats.length)
                      _CategoryTile(
                        category: cats[col * 2 + 1],
                        width: widget.width,
                        onOpen: widget.onOpen,
                      )
                    else
                      SizedBox(width: widget.width),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        _ScrollTrack(controller: _scroll),
      ],
    );
  }
}

/// A slim rounded track, the gold thumb sized to what is visible and moved
/// with the scroll; it starts at the reading start (the right in Arabic).
class _ScrollTrack extends StatelessWidget {
  const _ScrollTrack({required this.controller});

  final ScrollController controller;

  static const _trackW = 44.0;
  static const _h = 4.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        var frac = 0.0;
        var share = 0.5;
        if (controller.hasClients && controller.position.hasContentDimensions) {
          final p = controller.position;
          final total = p.maxScrollExtent + p.viewportDimension;
          if (total > 0) share = (p.viewportDimension / total).clamp(0.2, 1.0);
          if (p.maxScrollExtent > 0) {
            frac = (p.pixels / p.maxScrollExtent).clamp(0.0, 1.0);
          }
        }
        final thumb = math.max(12.0, _trackW * share);
        return Container(
          key: const Key('store-cats-indicator'),
          width: _trackW,
          height: _h,
          decoration: const BoxDecoration(
            color: CustomColors.paper3,
            borderRadius: BorderRadius.all(Radius.circular(_h)),
          ),
          child: Align(
            alignment: AlignmentDirectional(frac * 2 - 1, 0),
            child: Container(
              width: thumb,
              height: _h,
              decoration: const BoxDecoration(
                color: CustomColors.gold,
                borderRadius: BorderRadius.all(Radius.circular(_h)),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.width,
    required this.onOpen,
  });

  final ShopCategory category;
  final double width;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = category;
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
                child: c.photo != null
                    ? AppImage(c.photo!, fit: BoxFit.cover)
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
