import 'package:flutter/material.dart';

import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/widgets/media.dart';

/// CSS `color-mix(in srgb, a pct%, b)` for opaque colours.
Color cssMix(Color a, double pct, Color b) => Color.lerp(b, a, pct / 100) ?? a;

/// `color-mix(in srgb, a pct%, transparent)`.
Color cssAlpha(Color a, double pct) => a.withValues(alpha: pct / 100);

/// `.co-tex`: the ripple's soft light over a tile.
class CoTex extends StatelessWidget {
  const CoTex({super.key, this.opacity = 0.55});

  final double opacity;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: BlendLayer(
      mode: BlendMode.softLight,
      opacity: opacity,
      child: const Image(
        image: AssetImage('assets/images/ripple.webp'),
        fit: BoxFit.cover,
      ),
    ),
  );
}

/// A catalogue photo filling its [Stack]: `.ph.fill`.
class FillPhoto extends StatelessWidget {
  const FillPhoto({super.key, required this.src, this.pos});

  final String src;
  final String? pos;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: Photo(src: src, pos: pos),
  );
}

/// `border: 1px solid var(--line)` on a `box-sizing: border-box` element:
/// unlike [CssBox]'s border, it takes up layout space, and the content
/// (a photo, say) sits inside it.
class LineBox extends StatelessWidget {
  const LineBox({
    super.key,
    this.color,
    required this.radius,
    this.shadows = const [],
    this.padding,
    this.clip = false,
    required this.child,
  });

  final Color? color;
  final BorderRadius radius;
  final List<CssShadow> shadows;
  final EdgeInsetsGeometry? padding;
  final bool clip;
  final Widget child;

  @override
  Widget build(BuildContext context) => CssBox(
    color: color,
    radius: radius,
    shadows: shadows,
    clip: clip,
    border: Border.all(color: CustomColors.line),
    padding: const EdgeInsets.all(1).add(padding ?? EdgeInsets.zero),
    child: child,
  );
}
