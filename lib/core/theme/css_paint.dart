import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// CSS painting that Flutter's own classes get subtly wrong. Without these
/// the design's gradients and shadows land in the wrong place on anything
/// that isn't square: a CSS `110deg` depends on the box's shape, a CSS blur
/// is a different sigma from a [BoxShadow]'s, and inset shadows don't exist.

/// `linear-gradient(<angle>deg, ...)`, measured as a browser does.
class CssLinearGradient extends LinearGradient {
  const CssLinearGradient({
    required this.angle,
    required super.colors,
    required List<double> super.stops,
  });

  final double angle;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final a = angle * math.pi / 180;
    final s = math.sin(a), c = math.cos(a);
    final half = ((rect.width * s).abs() + (rect.height * c).abs()) / 2;
    final d = Offset(s * half, -c * half);
    return ui.Gradient.linear(rect.center - d, rect.center + d, colors, stops);
  }
}

/// `radial-gradient(...)`, elliptical or circular, sized from the box.
class CssRadialGradient extends RadialGradient {
  /// `radial-gradient(<rx>% <ry>% at <cx>% <cy>%, ...)`.
  const CssRadialGradient.ellipse({
    required this.rx,
    required this.ry,
    this.cx = 0.5,
    this.cy = 0.5,
    required super.colors,
    required List<double> super.stops,
  });

  /// `radial-gradient(circle at <cx>% <cy>%, ...)`: farthest-corner.
  const CssRadialGradient.circle({
    this.cx = 0.5,
    this.cy = 0.5,
    required super.colors,
    required List<double> super.stops,
  }) : rx = null,
       ry = null;

  final double? rx, ry;
  final double cx, cy;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final centre = rect.topLeft + Offset(rect.width * cx, rect.height * cy);
    final double rw, rh;
    if (rx != null) {
      rw = rect.width * rx!;
      rh = rect.height * ry!;
    } else {
      final dx = math.max(cx, 1 - cx) * rect.width;
      final dy = math.max(cy, 1 - cy) * rect.height;
      rw = rh = math.sqrt(dx * dx + dy * dy);
    }
    final m = Matrix4.identity()
      ..translateByDouble(centre.dx, centre.dy, 0, 1)
      ..scaleByDouble(rw, rh, 1, 1);
    return ui.Gradient.radial(
      Offset.zero,
      1,
      colors,
      stops,
      TileMode.clamp,
      Float64List.fromList(m.storage),
    );
  }
}

/// One entry of a CSS `box-shadow` list.
class CssShadow {
  const CssShadow({
    this.x = 0,
    this.y = 0,
    this.blur = 0,
    this.spread = 0,
    required this.color,
    this.inset = false,
  });

  final double x, y, blur, spread;
  final Color color;
  final bool inset;

  /// `inset 0 0 0 <width>px <color>`: an inner hairline.
  const CssShadow.line(this.color, [this.spread = 1])
    : x = 0,
      y = 0,
      blur = 0,
      inset = true;

  CssShadow lerp(CssShadow other, double t) => CssShadow(
    x: ui.lerpDouble(x, other.x, t)!,
    y: ui.lerpDouble(y, other.y, t)!,
    blur: ui.lerpDouble(blur, other.blur, t)!,
    spread: ui.lerpDouble(spread, other.spread, t)!,
    color: Color.lerp(color, other.color, t)!,
    inset: t < 0.5 ? inset : other.inset,
  );
}

/// Paints a shadow list as a browser does: outer shadows outside the box
/// only (so they never show through a glass fill), inset shadows inside it.
class CssShadowPainter extends CustomPainter {
  const CssShadowPainter(
    this.shadows,
    this.radius, {
    this.insetOnly = false,
    this.outerOnly = false,
  });

  final List<CssShadow> shadows;
  final BorderRadius radius;
  final bool insetOnly, outerOnly;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radius.toRRect(Offset.zero & size);
    final border = Path()..addRRect(rrect);
    // Painted back to front: the first in the CSS list ends on top.
    for (final s in shadows.reversed) {
      if (s.color.a == 0) continue;
      final paint = Paint()
        ..color = s.color
        ..isAntiAlias = true;
      if (s.inset) {
        if (outerOnly) continue;
        final inner = rrect.shift(Offset(s.x, s.y)).deflate(s.spread);
        canvas.save();
        canvas.clipRRect(rrect);
        if (s.blur > 0) {
          // Darkens inward from the edge.
          paint.maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            s.blur / 2,
          );
          final hole = Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rrect.outerRect.inflate(s.blur * 2 + s.spread))
            ..addRRect(inner);
          canvas.drawPath(hole, paint);
        } else {
          final ring = Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rrect.outerRect.inflate(1 + s.x.abs() + s.y.abs()))
            ..addRRect(inner);
          canvas.drawPath(ring, paint);
        }
        canvas.restore();
      } else {
        if (insetOnly) continue;
        final shadow = rrect.shift(Offset(s.x, s.y)).inflate(s.spread);
        canvas.save();
        canvas.clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(
              (Offset.zero & size).inflate(
                s.blur * 3 + s.spread.abs() + s.x.abs() + s.y.abs(),
              ),
            )
            ..addPath(border, Offset.zero),
        );
        if (s.blur > 0) {
          paint.maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            s.blur / 2,
          );
        }
        canvas.drawRRect(shadow, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(CssShadowPainter old) =>
      old.shadows != shadows || old.radius != radius;
}

/// `box-shadow` + background + radius, the way CSS stacks them: outer
/// shadows, then the fill, then inset shadows, then the content.
class CssBox extends StatelessWidget {
  const CssBox({
    super.key,
    this.width,
    this.height,
    this.constraints,
    this.color,
    this.gradient,
    this.radius = BorderRadius.zero,
    this.shadows = const [],
    this.padding,
    this.alignment,
    this.clip = false,
    this.border,
    this.child,
  });

  final double? width, height;
  final BoxConstraints? constraints;
  final Color? color;
  final Gradient? gradient;
  final BorderRadius radius;
  final List<CssShadow> shadows;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry? alignment;

  /// `overflow: hidden`, for content that must follow the corners.
  final bool clip;
  final BoxBorder? border;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    Widget? content = child;
    if (alignment != null && content != null) {
      content = Align(alignment: alignment!, child: content);
    }
    if (padding != null) content = Padding(padding: padding!, child: content);
    // The same widgets whatever the shadows (both painters always there,
    // painting nothing when there's none of their kind): a box whose
    // shadows change (an input's focus ring gains an outer one) must never
    // rebuild its child from scratch. When it did, the TextField inside was
    // disposed and made again on focus: its keyboard connection closed (the
    // keyboard hid) and the new, focused one had none (typing went nowhere).
    content = CustomPaint(
      painter: CssShadowPainter(shadows, radius, insetOnly: true),
      child: content,
    );
    content = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: radius,
        border: border,
      ),
      child: content,
    );
    if (clip) content = ClipRRect(borderRadius: radius, child: content);
    content = CustomPaint(
      painter: CssShadowPainter(shadows, radius, outerOnly: true),
      child: content,
    );
    if (width != null || height != null || constraints != null) {
      content = ConstrainedBox(
        constraints: (constraints ?? const BoxConstraints()).enforce(
          BoxConstraints.tightFor(width: width, height: height),
        ),
        child: content,
      );
    }
    return content;
  }
}

/// The `backdrop-filter: blur(<b>px) saturate(<s>)` of the design's glass.
ui.ImageFilter cssBackdrop(double blur, [double saturate = 1]) {
  final b = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur);
  if (saturate == 1) return b;
  final s = saturate;
  return ui.ImageFilter.compose(
    outer: ColorFilter.matrix(<double>[
      0.213 + 0.787 * s,
      0.715 - 0.715 * s,
      0.072 - 0.072 * s,
      0,
      0,
      0.213 - 0.213 * s,
      0.715 + 0.285 * s,
      0.072 - 0.072 * s,
      0,
      0,
      0.213 - 0.213 * s,
      0.715 - 0.715 * s,
      0.072 + 0.928 * s,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
    inner: b,
  );
}

/// [cssBackdrop] applied behind [child], clipped to [radius].
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.blur,
    this.saturate = 1,
    this.radius = BorderRadius.zero,
    this.enabled = true,
    required this.child,
  });

  final double blur, saturate;
  final BorderRadius radius;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final filter = BackdropFilter(
      filter: cssBackdrop(blur, saturate),
      child: child,
    );
    return radius == BorderRadius.zero
        ? ClipRect(child: filter)
        : ClipRRect(borderRadius: radius, child: filter);
  }
}

/// Composites [child] with a `mix-blend-mode` (the ripple texture is
/// `soft-light`), at an optional [opacity]. Flutter has no widget for it.
class BlendLayer extends SingleChildRenderObjectWidget {
  const BlendLayer({
    super.key,
    required this.mode,
    this.opacity = 1,
    super.child,
  });

  final BlendMode mode;
  final double opacity;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderBlendLayer(mode, opacity);

  @override
  void updateRenderObject(BuildContext context, RenderBlendLayer renderObject) {
    renderObject
      ..mode = mode
      ..opacity = opacity;
  }
}

class RenderBlendLayer extends RenderProxyBox {
  RenderBlendLayer(this._mode, this._opacity);

  BlendMode _mode;
  double _opacity;

  set mode(BlendMode v) {
    if (v == _mode) return;
    _mode = v;
    markNeedsPaint();
  }

  set opacity(double v) {
    if (v == _opacity) return;
    _opacity = v;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.saveLayer(
      offset & size,
      Paint()
        ..blendMode = _mode
        ..color = Color.fromRGBO(255, 255, 255, _opacity),
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}
