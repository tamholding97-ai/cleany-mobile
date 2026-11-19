import 'package:flutter/material.dart';

import '../../../../core/widgets/word_safe_text.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/entities/catalog.dart';
import 'catalog_paint.dart';

/// `.kc-grid`: the booking categories, three to a row.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.catalog,
    required this.keys,
    required this.onOpen,
  });

  final Catalog catalog;
  final List<String> keys;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final rows = <List<String>>[];
    for (var i = 0; i < keys.length; i += 3) {
      rows.add(keys.sublist(i, i + 3 > keys.length ? keys.length : i + 3));
    }
    final indexOf = {for (final (i, k) in keys.indexed) k: i};
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kGutter),
      // Measured here, outside the rows' IntrinsicHeight: each name's room
      // (three tiles, two gaps of 10, the tile's 12 + 12 padding).
      child: LayoutBuilder(
        builder: (context, box) {
          final textWidth = (box.maxWidth - 20) / 3 - 26;
          // One size for every tile's name: the smallest any needs (QA A8:
          // each fitted on its own, mixed sizes).
          final nameSize = WordSafeText.fitSize(
            context,
            [
              for (final k in keys)
                switch (catalog.kitCat(k)) {
                  final c? => context.fmt.l(c.name),
                  null => k,
                },
            ],
            _nameStyle(context),
            textWidth,
          );
          return Column(
            children: [
              for (final (ri, row) in rows.indexed) ...[
                if (ri > 0) Gaps.y10,
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < 3; i++) ...[
                        if (i > 0) Gaps.x10,
                        Expanded(
                          child: i < row.length
                              ? _KcTile(
                                  catalog: catalog,
                                  k: row[i],
                                  delayMs: indexOf[row[i]]! * 35,
                                  textWidth: textWidth,
                                  nameSize: nameSize,
                                  onTap: () => onOpen(row[i]),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

TextStyle _nameStyle(BuildContext context) => context.type.bodyFont(
  size: 13,
  weight: 650,
  height: 1.25,
  color: CustomColors.ink,
);

class _KcTile extends StatelessWidget {
  const _KcTile({
    required this.catalog,
    required this.k,
    required this.delayMs,
    required this.onTap,
    required this.textWidth,
    required this.nameSize,
  });

  final double nameSize;
  final Catalog catalog;
  final String k;
  final int delayMs;
  final double textWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final look = catalog.lookOf(k);
    final c = catalog.kitCat(k);
    // The API's photo (every category has one now): the design's photo
    // tile. None: the icon card below.
    final photo = look?.tile ?? look?.img;
    if (photo != null && photo.isNotEmpty) {
      return _PhotoTile(
        src: photo,
        pos: look?.pos,
        name: c == null ? k : context.fmt.l(c.name),
        sub: providersLine(context, catalog, k),
        delayMs: delayMs,
        textWidth: textWidth,
        nameSize: nameSize,
        onTap: onTap,
      );
    }
    final tint = look == null ? const Color(0xFFB38446) : Color(look.tint);
    final icon = look?.icon ?? 'sparkle';
    return FadeUp(
      duration: const Duration(milliseconds: 450),
      delay: Duration(milliseconds: delayMs),
      child: PressScale(
        scale: 0.96,
        onTap: onTap,
        child: LineBox(
          color: CustomColors.card,
          radius: BorderRadius.circular(20),
          shadows: Shadows.sh1,
          padding: const EdgeInsets.fromLTRB(12, 13, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CssBox(
                width: 40,
                height: 40,
                radius: BorderRadius.circular(13),
                color: cssMix(tint, 13, CustomColors.card),
                shadows: [CssShadow.line(cssAlpha(tint, 18))],
                alignment: Alignment.center,
                child: icon == 'sparkle'
                    ? const Sparkle(size: 20)
                    : Ic(
                        AppIcon.fromName(icon) ?? AppIcon.sparkle,
                        size: 21,
                        color: tint,
                      ),
              ),
              Gaps.y8,
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 13 * 2.5),
                // Whole words on up to two lines (QA r5: "Resident ial").
                child: WordSafeText(
                  c == null ? k : context.fmt.l(c.name),
                  maxWidth: textWidth,
                  style: _nameStyle(context).copyWith(fontSize: nameSize),
                ),
              ),
              Gaps.y8,
              Text(
                providersLine(context, catalog, k),
                // Down by the same factor as the name, so it never ends up
                // bigger than the title (QA, text 1.3).
                style: type.bodyFont(
                  size: 11 * nameSize / 13,
                  height: 1.3,
                  color: CustomColors.ink3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Cleany and 5 companies": the companies offering the category, as the
/// catalogue lists them (`categories[].providers`), else as its companies
/// do.
String providersLine(BuildContext context, Catalog catalog, String k) =>
    context.l10n.catsNCo(
      catalog.kitCat(k)?.partnerCount ?? catalog.partnersOf(k).length,
      '',
    );

/// A category as the design draws it: its photo edge to edge, rounded,
/// a dark fade at the bottom, the name in white and who offers it under
/// it. The photo is framed on the API's `photoPosition`; a shimmer while it
/// loads.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.src,
    required this.pos,
    required this.name,
    required this.sub,
    required this.delayMs,
    required this.textWidth,
    required this.nameSize,
    required this.onTap,
  });

  final String src, name, sub;
  final String? pos;
  final int delayMs;
  final double textWidth, nameSize;
  final VoidCallback onTap;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return FadeUp(
      duration: const Duration(milliseconds: 450),
      delay: Duration(milliseconds: delayMs),
      child: PressScale(
        scale: 0.96,
        onTap: onTap,
        child: Semantics(
          button: true,
          label: '$name, $sub',
          excludeSemantics: true,
          child: CssBox(
            radius: _radius,
            shadows: Shadows.sh1,
            clip: true,
            color: CustomColors.night,
            // Three to a row: a little taller than wide; more when the
            // text needs it (font 1.3).
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: textWidth * 1.45 + 26),
              child: Stack(
                alignment: AlignmentDirectional.bottomStart,
                children: [
                  Positioned.fill(
                    child: Photo(src: src, pos: pos, radius: _radius),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.35, 1],
                          colors: [Color(0x00120E0B), Color(0xD9120E0B)],
                        ),
                      ),
                    ),
                  ),
                  // Not positioned: the text sets the height when it needs
                  // more than the photo's (font 1.3).
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WordSafeText(
                          name,
                          maxWidth: textWidth + 6,
                          style: _nameStyle(context).copyWith(
                            fontSize: nameSize,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Gaps.y4,
                        Text(
                          sub,
                          maxLines: 2,
                          style: type.bodyFont(
                            size: 11 * nameSize / 13,
                            height: 1.3,
                            color: const Color(0xD9FFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
