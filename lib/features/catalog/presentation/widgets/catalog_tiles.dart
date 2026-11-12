import 'package:flutter/material.dart';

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
import 'company_widgets.dart';

AppIcon appIconOf(String? name) =>
    AppIcon.fromName(name ?? 'sparkle') ?? AppIcon.sparkle;

/// `.mt-card-tile` / `.bf-cat-tile`: a category without a photo.
class TintTile extends StatelessWidget {
  const TintTile({
    super.key,
    required this.icon,
    required this.tint,
    required this.size,
    this.radius = BorderRadius.zero,
    this.fontSize = 34,
  });

  final String icon;
  final Color tint;
  final double? size;
  final BorderRadius radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) => CssBox(
    width: size,
    height: size,
    radius: radius,
    clip: true,
    gradient: CssLinearGradient(
      angle: 140,
      colors: [tint, cssMix(tint, 45, const Color(0xFF17120E))],
      stops: const [0, 1],
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const CoTex(),
        Center(
          child: Ic(
            appIconOf(icon),
            size: fontSize,
            color: const Color(0xF0FFFFFF),
          ),
        ),
      ],
    ),
  );
}

/// `.cleany-strip`.
class CleanyStrip extends StatelessWidget {
  const CleanyStrip({
    super.key,
    required this.onOpen,
    required this.leading,
    this.overline,
    required this.title,
    this.titleIsTop = false,
    this.sub,
    this.trail,
  });

  final VoidCallback onOpen;
  final Widget leading;
  final String? overline, sub;
  final String title;

  /// `row-title` first, as Companies' strip; otherwise `overline` first.
  final bool titleIsTop;
  final Widget? trail;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return PressScale(
      scale: 0.985,
      onTap: onOpen,
      child: CssBox(
        color: CustomColors.paper2,
        radius: BorderRadius.circular(22),
        shadows: const [CssShadow.line(CustomColors.line)],
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!titleIsTop && overline != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(overline!, style: type.rowSub),
                    ),
                  Text(title, style: type.rowTitle),
                  if (titleIsTop && sub != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(sub!, style: type.rowSub),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            trail ??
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

/// `CleanyRow`.
class CleanyRow extends StatelessWidget {
  const CleanyRow({super.key, required this.catalog, required this.onOpen});

  final Catalog catalog;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = catalog.cleany;
    final st = catalog.statsOf('cleany');
    return CleanyStrip(
      onOpen: onOpen,
      leading: coMarkOf(p, 40),
      overline: context.l10n.providedBy,
      title: context.fmt.l(p.name),
      trail: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Rating(value: st.rating),
          Gaps.x6,
          const Ic(
            AppIcon.chev,
            size: 16,
            color: CustomColors.ink4,
            flip: true,
          ),
        ],
      ),
    );
  }
}

/// `.cat-ic`.
class CatIc extends StatelessWidget {
  const CatIc({
    super.key,
    required this.icon,
    required this.tint,
    this.size = 60,
    this.radius = 20,
    this.fontSize = 27,
    this.bottom = 0,
  });

  final String icon;
  final Color tint;
  final double size, radius, fontSize, bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: CssBox(
      width: size,
      height: size,
      radius: BorderRadius.circular(radius),
      color: cssMix(tint, 12, CustomColors.card),
      shadows: [CssShadow.line(cssAlpha(tint, 16))],
      alignment: Alignment.center,
      child: Ic(appIconOf(icon), size: fontSize, color: tint),
    ),
  );
}
