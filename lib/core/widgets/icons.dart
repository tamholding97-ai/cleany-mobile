import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';

export '../theme/app_icons.dart';

/// The prototype's `Ic`. [flip] mirrors in Arabic (arrows, chevrons);
/// [size] and [color] default to the surrounding [IconTheme], as an SVG
/// at `1em` takes after its text.
class Ic extends StatelessWidget {
  const Ic(this.name, {super.key, this.size, this.color, this.flip = false});

  final AppIcon name;
  final double? size;
  final Color? color;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? CustomColors.ink;
    final data = name.data;
    Widget icon = data == null
        ? Sparkle(size: s, color: c)
        : Icon(data, size: s, color: c);
    if (flip && Directionality.of(context) == TextDirection.rtl) {
      icon = Transform.flip(flipX: true, child: icon);
    }
    return ExcludeSemantics(child: icon);
  }
}

final _sparklePath = (() {
  // `SPARK` from icons.jsx, on its 24 grid.
  return Path()
    ..moveTo(12, 0.6)
    ..cubicTo(12.75, 6.9, 17.1, 11.25, 23.4, 12)
    ..cubicTo(17.1, 12.75, 12.75, 17.1, 12, 23.4)
    ..cubicTo(11.25, 17.1, 6.9, 12.75, 0.6, 12)
    ..cubicTo(6.9, 11.25, 11.25, 6.9, 12, 0.6)
    ..close();
})();

/// The four-point star. Champagne unless given a [color].
class Sparkle extends StatelessWidget {
  const Sparkle({super.key, this.size = 18, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SparklePainter(color));
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    canvas.scale(k);
    final paint = Paint()..isAntiAlias = true;
    if (color != null) {
      paint.color = color!;
    } else {
      // objectBoundingBox: the path's own bounds, as the SVG gradient.
      paint.shader = CustomColors.champSpark.createShader(
        const Rect.fromLTRB(0.6, 0.6, 23.4, 23.4),
      );
    }
    canvas.drawPath(_sparklePath, paint);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

/// The loading mark: `.spark-spin`.
class Spinner extends StatefulWidget {
  const Spinner({super.key, this.size = 22, this.color});

  final double size;
  final Color? color;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      // Two keyframe spans, each eased on its own, as CSS does.
      final t = _c.value;
      final double turn, scale;
      if (t < 0.5) {
        final p = Motion.easeIo.transform(t / 0.5);
        turn = 0.25 * p;
        scale = ui.lerpDouble(0.8, 1.05, p)!;
      } else {
        final p = Motion.easeIo.transform((t - 0.5) / 0.5);
        turn = 0.25 + 0.25 * p;
        scale = ui.lerpDouble(1.05, 0.8, p)!;
      }
      return Transform.rotate(
        angle: turn * 6.283185307179586,
        child: Transform.scale(scale: scale, child: child),
      );
    },
    child: Sparkle(size: widget.size, color: widget.color),
  );
}

enum LogoTone { champ, ink, white }

/// The wordmark. `logo-mask.webp` is an alpha mask the design paints
/// through: champagne, ink or white.
class Logo extends StatelessWidget {
  const Logo({super.key, this.height = 28, this.tone = LogoTone.champ});

  final double height;
  final LogoTone tone;

  static const semantics = 'Cleany';

  /// Drawn at design size; animations (the splash) paint through this.
  static const asset = 'assets/images/logo-mask.webp';

  double get width => (height * 560 / 198).roundToDouble();

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantics,
    image: true,
    child: ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => switch (tone) {
        LogoTone.champ => CustomColors.champ.createShader(bounds),
        LogoTone.ink => const LinearGradient(
          colors: [CustomColors.ink, CustomColors.ink],
        ).createShader(bounds),
        LogoTone.white => const LinearGradient(
          colors: [CustomColors.white, CustomColors.white],
        ).createShader(bounds),
      },
      child: Image.asset(
        asset,
        width: width,
        height: height,
        fit: BoxFit.contain,
        gaplessPlayback: true,
      ),
    ),
  );
}

/// Text painted champagne: `.gold-text`.
class GoldText extends StatelessWidget {
  const GoldText(this.text, {super.key, required this.style, this.textAlign});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (bounds) => CustomColors.champ.createShader(bounds),
    child: Text(
      text,
      textAlign: textAlign,
      style: style.copyWith(color: CustomColors.white),
    ),
  );
}
