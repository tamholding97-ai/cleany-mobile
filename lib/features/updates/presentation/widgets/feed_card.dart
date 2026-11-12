import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';
import '../../domain/entities/inbox_entities.dart';

const _kindIcon = {
  'offer': AppIcon.tag,
  'news': AppIcon.news,
  'tip': AppIcon.bulb,
};

const _ctaLabel = {
  'company': 'cta_company',
  'category': 'cta_category',
  'book': 'cta_book',
  'url': 'cta_url',
};

/// `FeedCard`.
class FeedCard extends StatelessWidget {
  const FeedCard({
    super.key,
    required this.item,
    required this.at,
    required this.isNew,
    required this.company,
    required this.onOpen,
    this.linkPhoto,
  });

  final FeedItem item;

  /// The linked category's photo from the API, for an item with none of
  /// its own.
  final ({String img, String? pos})? linkPhoto;
  final DateTime at;
  final bool isNew;
  final Company? company;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fmt = context.fmt;
    final p = company;
    final offer = item.kind == 'offer';
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(24)),
      border: Border.all(color: CustomColors.line),
      shadows: Shadows.sh1,
      clip: true,
      padding: const EdgeInsets.all(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            child: Semantics(
              button: true,
              label: fmt.l(item.title),
              child: SizedBox(
                height: 150,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.img != null)
                      Photo(src: item.img!, pos: item.pos)
                    else if (linkPhoto case final x?)
                      Photo(src: x.img, pos: x.pos)
                    else
                      _FeedArt(company: p),
                    PositionedDirectional(
                      top: 12,
                      start: 12,
                      child: _KindPill(kind: item.kind, offer: offer),
                    ),
                    if (isNew)
                      PositionedDirectional(
                        top: 12,
                        end: 12,
                        child: Container(
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: CustomColors.err,
                            borderRadius: BorderRadius.all(
                              Radius.circular(Radii.pill),
                            ),
                          ),
                          child: Text(
                            context.l10n.newBadge,
                            style: type.bodyFont(
                              size: 11,
                              weight: 700,
                              color: CustomColors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // `.feed` is also a flex column with `gap: 8px` (the first rule).
          Gaps.y8,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (p != null)
                      CoMark(
                        mark: p.mark,
                        color: Color(p.color),
                        color2: Color(p.color2),
                        logo: p.logo,
                        size: 20,
                      )
                    else
                      const Sparkle(size: 14),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        p != null ? fmt.l(p.name) : 'Cleany',
                        style: type.bodyFont(
                          size: 12.5,
                          weight: 600,
                          color: CustomColors.ink2,
                        ),
                      ),
                    ),
                  ],
                ),
                Gaps.y6,
                Text(
                  fmt.l(item.title),
                  style: type.h3.size(18).copyWith(height: 1.25),
                ),
                Gaps.y6,
                Text(
                  fmt.l(item.body),
                  style: type.small.copyWith(color: CustomColors.ink2),
                ),
                const SizedBox(height: 6 + 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.ago(at),
                      style: type.tiny.copyWith(color: CustomColors.ink3),
                    ),
                    Gaps.x10,
                    if (item.ctaKind != 'none')
                      AppButton(
                        size: ButtonSize.sm,
                        variant: offer
                            ? ButtonVariant.gold
                            : ButtonVariant.soft,
                        iconEnd: AppIcon.arrow,
                        label: context.t(_ctaLabel[item.ctaKind] ?? 'cta_book'),
                        onPressed: onOpen,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KindPill extends StatelessWidget {
  const _KindPill({required this.kind, required this.offer});

  final String kind;
  final bool offer;

  @override
  Widget build(BuildContext context) {
    final fg = offer ? const Color(0xFF2A1E12) : CustomColors.ink;
    return CssBox(
      height: 26,
      color: offer ? null : const Color(0xEBFAF7F2),
      gradient: offer ? CustomColors.champBtn : null,
      radius: const BorderRadius.all(Radius.circular(Radii.pill)),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Ic(_kindIcon[kind] ?? AppIcon.tag, size: 12, color: fg),
          const SizedBox(width: 5),
          Text(
            context.t('k_$kind'),
            style: context.type.bodyFont(size: 12, weight: 700, color: fg),
          ),
        ],
      ),
    );
  }
}

/// `.feed-art`: a card with no photo.
class _FeedArt extends StatelessWidget {
  const _FeedArt({required this.company});

  final Company? company;

  @override
  Widget build(BuildContext context) {
    final p = company;
    return CssBox(
      gradient: p != null
          ? CssLinearGradient(
              angle: 140,
              colors: [Color(p.color), Color(p.color2)],
              stops: const [0, 1],
            )
          : const CssRadialGradient.ellipse(
              rx: 1.2,
              ry: 1.4,
              cx: 1,
              cy: 0,
              colors: [Color(0xFF3D2E20), CustomColors.night],
              stops: [0, .65],
            ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const BlendLayer(
            mode: BlendMode.softLight,
            opacity: 0.55,
            child: Image(
              image: AssetImage('assets/images/ripple.webp'),
              fit: BoxFit.cover,
            ),
          ),
          Center(
            child: p != null
                ? CssBox(
                    radius: const BorderRadius.all(Radius.circular(19)),
                    shadows: const [
                      CssShadow(spread: 4, color: Color(0x24FFFFFF)),
                      CssShadow(
                        y: 16,
                        blur: 30,
                        spread: -12,
                        color: Color(0x80000000),
                      ),
                    ],
                    child: CoMark(
                      mark: p.mark,
                      color: Color(p.color),
                      color2: Color(p.color2),
                      logo: p.logo,
                      size: 64,
                    ),
                  )
                : const Sparkle(size: 64),
          ),
        ],
      ),
    );
  }
}
