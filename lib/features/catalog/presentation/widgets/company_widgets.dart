import 'package:flutter/material.dart';

import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/catalog_entities.dart';
import 'catalog_paint.dart';

const _markIcon = {
  'sun': AppIcon.sunFill,
  'cloud': AppIcon.cloud,
  'star': AppIcon.starFour,
  'wind': AppIcon.wind,
  'waves': AppIcon.waves,
  'tree': AppIcon.tree,
  'bug': AppIcon.bug,
  'buildings': AppIcon.buildings,
  'couch': AppIcon.couch,
  'plant': AppIcon.plant,
  'bird': AppIcon.bird,
};

CoMark coMarkOf(Company p, double size, {BorderRadius? radius}) => CoMark(
  mark: p.mark,
  color: Color(p.color),
  color2: Color(p.color2),
  size: size,
  radius: radius,
  logo: p.logo,
);

/// A company's cover picture: the API's photo URL, or a prototype image
/// name (`co-cleany`).
Widget coCoverImage(Company p) => AppImage(
  p.coverImg!.startsWith('http')
      ? p.coverImg!
      : 'assets/images/${p.coverImg}.webp',
  alignment: photoPos(p.coverPos),
);

/// A company's cover. `.co-photo` when it has one; otherwise its colours,
/// the ripple and its mark as [glyph].
class CoCover extends StatelessWidget {
  const CoCover({super.key, required this.company, required this.glyph});

  final Company company;

  /// The placed `.co-glyph`, for companies without a photo.
  final Widget glyph;

  @override
  Widget build(BuildContext context) => company.hasCover
      ? Positioned.fill(child: coCoverImage(company))
      : Positioned.fill(
          child: Stack(fit: StackFit.expand, children: [const CoTex(), glyph]),
        );
}

/// `.co-glyph`'s mark as a shape. Cleany's sparkle stays gold at its opacity.
Widget coGlyph(Company p, double size, Color color) {
  if (p.mark == 'cleany') {
    return Opacity(opacity: 0.6, child: Sparkle(size: size));
  }
  return Ic(_markIcon[p.mark] ?? AppIcon.store, size: size, color: color);
}

/// `.co-card`: a featured company in the rail.
class CompanyCard extends StatelessWidget {
  const CompanyCard({
    super.key,
    required this.company,
    required this.stats,
    required this.onOpen,
    this.delayMs = 0,
  });

  final Company company;
  final CompanyStats stats;
  final VoidCallback onOpen;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final rtl = context.isRtl;
    final from = company.fromRate;
    final promo = company.promo;
    final fresh = company.badges.contains('fresh');
    return FadeUp(
      duration: const Duration(milliseconds: 500),
      delay: Duration(milliseconds: delayMs),
      child: PressScale(
        scale: 0.975,
        duration: const Duration(milliseconds: 200),
        curve: Motion.ease,
        onTap: onOpen,
        semanticLabel: fmt.l(company.name),
        child: SizedBox(
          width: 238,
          child: LineBox(
            color: CustomColors.card,
            radius: BorderRadius.circular(24),
            shadows: Shadows.sh2,
            clip: true,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Rounded like the card's top (24 minus its 1 px
                    // line): the cover never shows square corners (owner,
                    // 19 Nov).
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(23),
                      ),
                      child: SizedBox(
                        height: 118,
                        child: _CardCover(
                          company: company,
                          promo: promo?.pct,
                          fresh: fresh,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 32, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            fmt.l(company.name),
                            style: type.displayFont(
                              size: rtl ? 15 : 16,
                              weight: 650,
                              em: rtl ? 0 : -0.01,
                              height: rtl ? 1.4 : 1.2,
                              color: CustomColors.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            fmt.l(company.tagline),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: type.bodyFont(
                              size: 12.5,
                              color: CustomColors.ink3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const SizedBox(
                            height: 1,
                            width: double.infinity,
                            child: ColoredBox(color: CustomColors.line),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Rating(value: stats.rating, count: stats.reviews),
                              Gaps.x8,
                              // Shrinks with an ellipsis at 360 dp / text
                              // 1.3, never past the edge.
                              Flexible(
                                child: Text(
                                  from != null
                                      ? l.fromRate(fmt.money(from))
                                      : (inspectionLabel(
                                              context,
                                              catalogSiteVisitFee(context),
                                            ) ??
                                            l.freeInspection),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: type.bodyFont(
                                    size: 12.5,
                                    weight: 650,
                                    color: CustomColors.goldInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                PositionedDirectional(
                  top: 94,
                  start: 14,
                  child: CssBox(
                    radius: BorderRadius.circular(46 * 0.3),
                    shadows: const [
                      CssShadow(spread: 3, color: CustomColors.card),
                      CssShadow(
                        y: 8,
                        blur: 16,
                        spread: -8,
                        color: Color(0x8017120E),
                      ),
                    ],
                    child: coMarkOf(company, 46),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardCover extends StatelessWidget {
  const _CardCover({
    required this.company,
    required this.promo,
    required this.fresh,
  });

  final Company company;
  final int? promo;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final c1 = Color(company.color);
    final has = company.hasCover;
    final shades = [
      const CssLinearGradient(
        angle: 180,
        colors: [Color(0x4D0F0B08), Color(0x000F0B08)],
        stops: [0, 0.36],
      ),
      has
          ? CssLinearGradient(
              angle: 0,
              colors: [cssAlpha(c1, 72), c1.withValues(alpha: 0)],
              stops: const [0, 0.52],
            )
          : const CssLinearGradient(
              angle: 0,
              colors: [Color(0x570F0B08), Color(0x000F0B08)],
              stops: [0, 0.5],
            ),
    ];
    return CssBox(
      gradient: CssLinearGradient(
        angle: 135,
        colors: [c1, Color(company.color2)],
        stops: const [0, 1],
      ),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          CoCover(
            company: company,
            glyph: PositionedDirectional(
              top: -22,
              end: -16,
              child: coGlyph(company, 124, const Color(0x2BFFFFFF)),
            ),
          ),
          for (final g in shades)
            IgnorePointer(
              child: DecoratedBox(decoration: BoxDecoration(gradient: g)),
            ),
          if (promo != null) _OfferPill(text: '−$promo%', fresh: false),
          if (fresh) _OfferPill(text: context.l10n.kNews, fresh: true),
          const IgnorePointer(
            child: CssBox(
              shadows: [
                CssShadow(y: -1, color: Color(0x0FFFFFFF), inset: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferPill extends StatelessWidget {
  const _OfferPill({required this.text, required this.fresh});

  final String text;
  final bool fresh;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: 10,
    start: 10,
    child: CssBox(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      radius: BorderRadius.circular(Radii.pill),
      color: fresh ? const Color(0xEBFAF7F2) : null,
      gradient: fresh ? null : CustomColors.champBtn,
      alignment: Alignment.center,
      child: Text(
        text,
        style: context.type.bodyFont(
          size: 12,
          weight: 700,
          height: 1,
          color: fresh ? CustomColors.ink : const Color(0xFF2A1E12),
        ),
      ),
    ),
  );
}

/// `.co-row`: a company in a list.
class CompanyRow extends StatelessWidget {
  const CompanyRow({
    super.key,
    required this.company,
    required this.stats,
    required this.onOpen,
    this.sub,
  });

  final Company company;
  final CompanyStats stats;
  final VoidCallback onOpen;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final from = company.fromRate;
    return PressScale(
      scale: 0.985,
      onTap: onOpen,
      semanticLabel: fmt.l(company.name),
      child: LineBox(
        color: CustomColors.card,
        radius: BorderRadius.circular(22),
        shadows: Shadows.sh1,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _RowArt(company: company),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(fmt.l(company.name), style: type.rowTitle),
                      ),
                      Gaps.x6,
                      Catalog.isCleany(company.id)
                          ? const Sparkle(size: 13)
                          : const Ic(
                              AppIcon.sealFill,
                              size: 15,
                              color: CustomColors.gold,
                            ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      sub ?? fmt.l(company.tagline),
                      style: type.rowSub,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Rating(value: stats.rating, count: stats.reviews),
                      Text(
                        from != null
                            ? l.fromRate(fmt.money(from))
                            : (inspectionLabel(
                                    context,
                                    catalogSiteVisitFee(context),
                                  ) ??
                                  l.freeInspection),
                        style: type.bodyFont(
                          size: 12.5,
                          color: CustomColors.ink3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Gaps.x14,
            const Ic(
              AppIcon.chev,
              size: 16,
              color: CustomColors.ink4,
              flip: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _RowArt extends StatelessWidget {
  const _RowArt({required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    final c1 = Color(company.color);
    final has = company.hasCover;
    return CssBox(
      width: 64,
      height: 64,
      radius: BorderRadius.circular(18),
      clip: true,
      gradient: CssLinearGradient(
        angle: 135,
        colors: [c1, Color(company.color2)],
        stops: const [0, 1],
      ),
      shadows: const [CssShadow.line(Color(0x141E1914))],
      child: Stack(
        fit: StackFit.expand,
        children: [
          CoCover(
            company: company,
            glyph: Center(child: coGlyph(company, 30, const Color(0xE0FFFFFF))),
          ),
          if (has)
            PositionedDirectional(
              end: 4,
              bottom: 4,
              child: CssBox(
                radius: BorderRadius.circular(8),
                shadows: const [
                  CssShadow(spread: 2, color: Color(0xE6FFFFFF)),
                  CssShadow(
                    y: 4,
                    blur: 10,
                    spread: -4,
                    color: Color(0x9917120E),
                  ),
                ],
                child: coMarkOf(company, 24, radius: BorderRadius.circular(8)),
              ),
            ),
        ],
      ),
    );
  }
}
