import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'media.dart';
import 'screen.dart';

/// Placeholders shaped like the content on its way, built from [Skeleton]
/// at the design's sizes. A screen that waits on the API shows these (or
/// its own arrangement of them) instead of bare paper or a spinner; the
/// nav bar and any title already known stay. A button's `loading:`
/// spinner is an action, not a load, and stays a spinner.

/// Says "Loading…" once for a whole placeholder (each [Skeleton] is
/// silent).
class SkeletonArea extends StatelessWidget {
  const SkeletonArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, label: context.l10n.loading, child: child);
}

/// Lines of text: [lines] bars [height] tall, [gap] apart; the last one
/// [last] of the width, as a paragraph's ragged end.
class SkeletonLines extends StatelessWidget {
  const SkeletonLines({
    super.key,
    this.lines = 2,
    this.height = 12,
    this.gap = 8,
    this.first = 1,
    this.last = 0.6,
  });

  final int lines;
  final double height, gap;

  /// The first and last lines' share of the width.
  final double first, last;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < lines; i++) ...[
        if (i > 0) SizedBox(height: gap),
        FractionallySizedBox(
          widthFactor: i == lines - 1 && lines > 1
              ? last
              : (i == 0 ? first : 1),
          child: Skeleton(height: height, radius: height / 2),
        ),
      ],
    ],
  );
}

/// `.large-title` (and its sub) at the top of a pushed page. With
/// [title] the words are shown, as they're known before the data.
class SkeletonTitle extends StatelessWidget {
  const SkeletonTitle({super.key, this.title, this.sub = true});

  final String? title;
  final bool sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(title!, style: type.largeTitle)
          else
            const FractionallySizedBox(
              widthFactor: 0.55,
              child: Skeleton(height: 34, radius: 12),
            ),
          if (sub) ...[
            Gaps.y10,
            const SkeletonLines(lines: 1, height: 13, first: 0.8),
          ],
        ],
      ),
    );
  }
}

/// `SecHead`: the eyebrow and the section's title.
class SkeletonSecHead extends StatelessWidget {
  const SkeletonSecHead({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(kGutter, 0, kGutter, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(width: 90, height: 10, radius: 5),
        Gaps.y10,
        Skeleton(width: 200, height: 22, radius: 8),
      ],
    ),
  );
}

/// `.row`: a [leading] square (0 for none), a title and a sub line, and
/// a short value at the end when [trail].
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({
    super.key,
    this.leading = 36,
    this.leadingRadius = 11,
    this.lines = 2,
    this.trail = false,
    this.padding = const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
  });

  final double leading, leadingRadius;
  final int lines;
  final bool trail;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        if (leading > 0) ...[
          Skeleton(width: leading, height: leading, radius: leadingRadius),
          Gaps.x12,
        ],
        Expanded(
          child: SkeletonLines(
            lines: lines,
            height: 12,
            gap: 8,
            first: 0.7,
            last: 0.45,
          ),
        ),
        if (trail) ...[
          Gaps.x12,
          const Skeleton(width: 48, height: 14, radius: 7),
        ],
      ],
    ),
  );
}

/// The `.card` / `.group` surface, holding placeholders.
class SkeletonSurface extends StatelessWidget {
  const SkeletonSurface({
    super.key,
    required this.child,
    this.radius = Radii.lg,
    this.padding = EdgeInsets.zero,
    this.height,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double? height;

  @override
  Widget build(BuildContext context) => CssBox(
    height: height,
    color: CustomColors.card,
    radius: BorderRadius.all(Radius.circular(radius)),
    border: Border.all(color: CustomColors.line),
    shadows: Shadows.sh1,
    clip: true,
    // The 1px border takes room, as in CSS.
    padding: padding.add(const EdgeInsets.all(1)),
    child: child,
  );
}

/// `.group`: [rows] rows in one card, divided as the real one.
class SkeletonGroup extends StatelessWidget {
  const SkeletonGroup({
    super.key,
    this.rows = 3,
    this.leading = 36,
    this.lines = 2,
    this.trail = false,
  });

  final int rows;
  final double leading;
  final int lines;
  final bool trail;

  @override
  Widget build(BuildContext context) => SkeletonSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows; i++) ...[
          if (i > 0)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: leading > 0 ? 16 + leading + 12 : 16,
              ),
              child: const SizedBox(
                height: 1,
                child: ColoredBox(color: CustomColors.line),
              ),
            ),
          SkeletonRow(leading: leading, lines: lines, trail: trail),
        ],
      ],
    ),
  );
}

/// A card: a [leading] square (0 for none) beside [lines] lines, or a
/// [child] of its own. [height] fixes it, as a card whose content has a
/// set size.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    this.leading = 42,
    this.leadingRadius = 13,
    this.lines = 2,
    this.padding = const EdgeInsets.symmetric(vertical: 15, horizontal: 17),
    this.radius = 20,
    this.height,
    this.child,
  });

  final double leading, leadingRadius;
  final int lines;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double? height;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SkeletonSurface(
    radius: radius,
    padding: padding,
    height: height,
    child:
        child ??
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading > 0) ...[
              Skeleton(width: leading, height: leading, radius: leadingRadius),
              Gaps.x12,
            ],
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: leading > 0 ? 3 : 0),
                child: SkeletonLines(
                  lines: lines,
                  height: 12,
                  first: 0.75,
                  last: 0.5,
                ),
              ),
            ),
          ],
        ),
  );
}

/// [count] of [item] (a [SkeletonCard] by default), [gap] apart, at the
/// gutter unless [padding] says otherwise.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.count = 4,
    this.gap = 10,
    this.item,
    this.padding = const EdgeInsets.symmetric(horizontal: kGutter),
  });

  final int count;
  final double gap;
  final Widget? item;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) SizedBox(height: gap),
          item ?? const SkeletonCard(),
        ],
      ],
    ),
  );
}

/// A category tile (`.kc`): its icon, a two-line name and a count.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({super.key});

  @override
  Widget build(BuildContext context) => const SkeletonSurface(
    radius: 20,
    padding: EdgeInsets.fromLTRB(11, 12, 11, 11),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(width: 40, height: 40, radius: 13),
        Gaps.y8,
        SkeletonLines(lines: 2, height: 11, gap: 5, last: 0.6),
        Gaps.y8,
        FractionallySizedBox(
          widthFactor: 0.5,
          child: Skeleton(height: 9, radius: 5),
        ),
      ],
    ),
  );
}

/// Tiles in rows of [columns], [gap] apart, at the gutter: the category
/// grid's place.
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({
    super.key,
    this.count = 6,
    this.columns = 3,
    this.gap = 10,
    this.tile,
    this.padding = const EdgeInsets.symmetric(horizontal: kGutter),
  });

  final int count, columns;
  final double gap;
  final Widget? tile;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Column(
      children: [
        for (var r = 0; r < count; r += columns) ...[
          if (r > 0) SizedBox(height: gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = r; i < r + columns; i++) ...[
                if (i > r) SizedBox(width: gap),
                Expanded(
                  child: i < count
                      ? tile ?? const SkeletonTile()
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    ),
  );
}

/// A shop product card (`.sp-card`): the 124 art, the name, a sub line,
/// the price and the round add button.
class SkeletonProductCard extends StatelessWidget {
  const SkeletonProductCard({super.key});

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(20)),
    shadows: const [...Shadows.sh1, CssShadow.line(CustomColors.line)],
    clip: true,
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Skeleton(height: 124, radius: 0),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SkeletonLines(lines: 2, height: 11, gap: 6, last: 0.55),
              Gaps.y8,
              FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 0.4,
                child: Skeleton(height: 9, radius: 5),
              ),
              Gaps.y12,
              Row(
                children: [
                  Skeleton(width: 54, height: 14, radius: 7),
                  Spacer(),
                  Skeleton(width: 34, height: 34, radius: Radii.pill),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A row of chips (`.chips`), at the gutter.
class SkeletonChips extends StatelessWidget {
  const SkeletonChips({
    super.key,
    this.widths = const [64, 92, 78, 104],
    this.height = 36,
    this.padding = const EdgeInsets.symmetric(horizontal: kGutter),
  });

  final List<double> widths;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: ClipRect(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final w in widths)
            Skeleton(width: w, height: height, radius: Radii.pill),
        ],
      ),
    ),
  );
}

/// `.input` (54 tall; the search box 52), while the page behind it loads.
class SkeletonInput extends StatelessWidget {
  const SkeletonInput({super.key, this.height = 54});

  final double height;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: kGutter),
    child: Skeleton(height: height, radius: Radii.md),
  );
}

/// `Seg`: the segmented control's 46.
class SkeletonSeg extends StatelessWidget {
  const SkeletonSeg({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: kGutter),
    child: Skeleton(height: 46, radius: 14),
  );
}

/// A whole page while its data loads: the nav bar (with [navTitle] shown
/// when the real page always shows its own), the large title ([title]'s
/// words when known; none when [largeTitle] is false), then [children]
/// (a few rows by default). [hero] is a page that opens on a picture
/// that tall, under a floating bar. [tab] is a tab root: no back button.
class PageSkeleton extends StatelessWidget {
  const PageSkeleton({
    super.key,
    this.title,
    this.navTitle,
    this.largeTitle = true,
    this.sub = true,
    this.hero,
    this.tab = false,
    this.children,
  });

  final String? title, navTitle;
  final bool largeTitle, sub;
  final double? hero;
  final bool tab;
  final List<Widget>? children;

  static const List<Widget> _rows = [
    Padding(
      padding: EdgeInsets.fromLTRB(kGutter, 18, kGutter, 0),
      child: SkeletonGroup(rows: 4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final body = children ?? _rows;
    if (hero != null) {
      return Screen(
        child: SkeletonArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppScroll(
                    children: [
                      Skeleton(height: hero, radius: 0),
                      ...body,
                      const EndSpace(small: true),
                    ],
                  ),
                ],
              ),
              const AppNavBar(over: true, glass: true),
            ],
          ),
        ),
      );
    }
    return Screen(
      children: [
        AppNavBar(
          back: !tab,
          title: navTitle ?? title,
          titleAlways: navTitle != null,
        ),
        AppScroll(
          children: [
            SkeletonArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (largeTitle && navTitle == null)
                    SkeletonTitle(title: title, sub: sub),
                  ...body,
                ],
              ),
            ),
            EndSpace(small: !tab),
          ],
        ),
      ],
    );
  }
}
