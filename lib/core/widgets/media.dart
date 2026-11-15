import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'app_image.dart';
import 'icons.dart';

/// `object-position: 52% 30%` as an [Alignment].
/// One the API sends that can't be read is the centre.
Alignment photoPos(String? pos) {
  if (pos == null) return Alignment.center;
  final parts = pos.trim().split(RegExp(r'\s+'));
  double a(int i) {
    final v = i < parts.length
        ? double.tryParse(parts[i].replaceAll('%', ''))
        : null;
    return v == null ? 0 : ((v / 100 - 0.5) * 2).clamp(-1.0, 1.0);
  }

  return Alignment(a(0), a(1));
}

/// `.ph`: a cover image with a hairline. [src] is a prototype image name
/// (`svc-deep`), a `http(s)` URL or an asset path.
class Photo extends StatelessWidget {
  const Photo({
    super.key,
    required this.src,
    this.pos,
    this.width,
    this.height,
    this.radius = BorderRadius.zero,
    this.child,
  });

  final String src;
  final String? pos;
  final double? width, height;
  final BorderRadius radius;
  final Widget? child;

  String get _path => src.contains('/') ? src : 'assets/images/$src.webp';

  @override
  Widget build(BuildContext context) => CssBox(
    width: width,
    height: height,
    color: CustomColors.paper3,
    radius: radius,
    clip: true,
    child: Stack(
      fit: StackFit.expand,
      children: [
        // No picture (the API has none): the paper background only.
        if (src.isEmpty)
          const SizedBox.shrink()
        else if (src.startsWith('http'))
          AppImage(src, width: width, height: height, alignment: photoPos(pos))
        else
          Image.asset(
            _path,
            fit: BoxFit.cover,
            alignment: photoPos(pos),
            gaplessPlayback: true,
          ),
        CustomPaint(
          foregroundPainter: CssShadowPainter(
            const [CssShadow.line(Color(0x0F1E1914))],
            radius,
            insetOnly: true,
          ),
        ),
        ?child,
      ],
    ),
  );
}

/// `.thumb`: 56 or 44 square, for a list row.
class Thumb extends StatelessWidget {
  const Thumb({super.key, required this.src, this.pos, this.small = false});

  final String src;
  final String? pos;
  final bool small;

  @override
  Widget build(BuildContext context) => Photo(
    src: src,
    pos: pos,
    width: small ? 44 : 56,
    height: small ? 44 : 56,
    radius: BorderRadius.all(Radius.circular(small ? 13 : 16)),
  );
}

/// The avatars' colours (`initials` on a tone): an index picks one.
const avatarTones = [
  Color(0xFFB98D4E),
  Color(0xFF7C8B6B),
  Color(0xFF6E7FA0),
  Color(0xFFA0716E),
  Color(0xFF8A7A9E),
  Color(0xFF5F8E8A),
];

/// `initials`: up to two words' first letters.
String initialsOf(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .take(2)
    .map((w) => w.characters.first)
    .join()
    .toUpperCase();

/// The prototype's `Avatar`.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.name,
    this.tone,
    this.large = false,
    this.small = false,
    this.gold = false,
  });

  final String name;
  final Color? tone;
  final bool large;

  /// `.avatar.sm`.
  final bool small;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final bg = gold
        ? null
        : tone ?? avatarTones[name.length % avatarTones.length];
    final size = large ? 64.0 : (small ? 30.0 : 40.0);
    return ExcludeSemantics(
      child: CssBox(
        width: size,
        height: size,
        color: bg,
        gradient: gold ? CustomColors.champBtn : null,
        radius: const BorderRadius.all(Radius.circular(Radii.pill)),
        shadows: const [CssShadow(spread: 2, color: CustomColors.card)],
        alignment: Alignment.center,
        child: Text(
          initialsOf(name),
          style: context.type.bodyFont(
            size: large ? 22 : (small ? 11 : 14),
            weight: 700,
            em: 0.02,
            color: gold ? const Color(0xFF2A1E12) : CustomColors.white,
          ),
        ),
      ),
    );
  }
}

/// `.avatars`: overlapped by 10.
class Avatars extends StatelessWidget {
  const Avatars({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < children.length; i++)
        if (i == 0)
          children[i]
        else
          Transform.translate(
            offset: Offset((context.isRtl ? 10.0 : -10.0) * i, 0),
            child: children[i],
          ),
    ],
  );
}

/// The prototype's `Rating`: star, 4.9, (1,240).
/// Shows nothing while there's no rating ([value] 0).
class Rating extends StatelessWidget {
  const Rating({super.key, required this.value, this.count});

  final double value;
  final int? count;

  @override
  Widget build(BuildContext context) {
    // No rating yet (the API has no reviews so far): nothing, not "0.0".
    if (value <= 0) return const SizedBox.shrink();
    final type = context.type;
    final base = type.bodyFont(
      size: 12.5,
      height: type.baseHeight,
      color: CustomColors.ink3,
      tabular: true,
    );
    return Semantics(
      label: context.l10n.starsLabel(value),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Ic(AppIcon.star, size: 13, color: Color(0xFFC39A52)),
          Gaps.x4,
          Text(
            value.toStringAsFixed(1),
            style: type.bodyFont(
              size: 12.5,
              weight: 650,
              height: type.baseHeight,
              color: CustomColors.ink,
              tabular: true,
            ),
          ),
          if (count != null) ...[
            Gaps.x4,
            Text('(${context.fmtInt(count!)})', style: base),
          ],
        ],
      ),
    );
  }
}

extension on BuildContext {
  String fmtInt(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
}

/// The prototype's `Empty`.
class Empty extends StatelessWidget {
  const Empty({
    super.key,
    this.icon = AppIcon.sparkle,
    required this.title,
    this.body,
    this.action,
  });

  final AppIcon icon;
  final String title;
  final String? body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CssBox(
            width: 84,
            height: 84,
            color: CustomColors.card,
            radius: const BorderRadius.all(Radius.circular(28)),
            shadows: const [...Shadows.sh1, CssShadow.line(CustomColors.line)],
            alignment: Alignment.center,
            child: icon == AppIcon.sparkle
                ? const Sparkle(size: 34)
                : Ic(icon, size: 34, color: CustomColors.goldInk),
          ),
          const SizedBox(height: 18),
          Text(title, textAlign: TextAlign.center, style: type.h2),
          if (body != null) ...[
            Gaps.y10,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                body!,
                textAlign: TextAlign.center,
                style: type.body.copyWith(color: CustomColors.ink3),
              ),
            ),
          ],
          if (action != null) ...[Gaps.y20, action!],
        ],
      ),
    );
  }
}

/// `.co-mark`.
class CoMark extends StatelessWidget {
  const CoMark({
    super.key,
    required this.mark,
    required this.color,
    required this.color2,
    this.size = 44,
    this.radius,
    this.logo,
  });

  /// `.co-row-mark`'s own corner; default 30% of [size].
  final BorderRadius? radius;

  /// The company's logo URL from the API, drawn over the mark (which
  /// stays while it loads, and when there is none).
  final String? logo;

  /// The prototype's `p.mark`: `cleany`, or a brand glyph name.
  final String mark;
  final Color color, color2;
  final double size;

  static const _markIcon = {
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

  @override
  Widget build(BuildContext context) {
    final cleany = mark == 'cleany';
    final glyph = cleany
        ? Sparkle(size: (size * 0.52).roundToDouble())
        : Ic(
            _markIcon[mark] ?? AppIcon.store,
            size: (size * 0.5).roundToDouble(),
            color: CustomColors.white,
          );
    return CssBox(
      width: size,
      height: size,
      radius: radius ?? BorderRadius.circular(size * 0.3),
      gradient: cleany
          ? const CssRadialGradient.circle(
              cx: 0.3,
              cy: 0.25,
              colors: [Color(0xFF4A3824), Color(0xFF17120E)],
              stops: [0, 0.72],
            )
          : CssLinearGradient(
              angle: 140,
              colors: [color, color2],
              stops: const [0, 1],
            ),
      shadows: [
        CssShadow.line(
          cleany ? const Color(0x59C9A86A) : const Color(0x29FFFFFF),
        ),
      ],
      alignment: Alignment.center,
      clip: logo != null,
      child: logo == null
          ? glyph
          : AppImage(
              logo!,
              width: size,
              height: size,
              placeholderBuilder: (_) => Center(child: glyph),
              errorBuilder: (_, _) => Center(child: glyph),
            ),
    );
  }
}

/// `SvcVisual`: a service's photo, or its tile when there's no photo or
/// the provider isn't Cleany (the photos show Cleany's uniform).
class SvcVisual extends StatelessWidget {
  const SvcVisual({
    super.key,
    this.img,
    this.pos,
    this.icon,
    this.tint,
    this.companyColor,
    this.companyColor2,
    this.isCleany = true,
    this.radius = BorderRadius.zero,
    this.width,
    this.height,
  });

  final String? img;
  final String? pos;
  final AppIcon? icon;
  final Color? tint;
  final Color? companyColor, companyColor2;
  final bool isCleany;
  final BorderRadius radius;
  final double? width, height;

  @override
  Widget build(BuildContext context) {
    if (isCleany && img != null) {
      return Photo(
        src: img!,
        pos: pos,
        radius: radius,
        width: width,
        height: height,
      );
    }
    final c1 = isCleany ? tint ?? const Color(0xFF4A3824) : companyColor!;
    final c2 = isCleany ? const Color(0xFF2A1E14) : companyColor2!;
    return CssBox(
      width: width,
      height: height,
      radius: radius,
      clip: true,
      gradient: CssLinearGradient(
        angle: 140,
        colors: [c1, c2],
        stops: const [0, 1],
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final glyph = (c.biggest.shortestSide * 0.44).clamp(24.0, 400.0);
          return Stack(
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
                child: Ic(
                  icon ?? AppIcon.sparkle,
                  size: glyph,
                  color: const Color(0xEBFFFFFF),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The prototype's `Progress`.
class Progress extends StatelessWidget {
  const Progress({super.key, required this.step, this.total = 3, this.labels});

  final int step, total;
  final List<String>? labels;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.stepOf(step, total),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) Gaps.x6,
          Expanded(child: _segment(context, i)),
        ],
      ],
    ),
  );

  Widget _segment(BuildContext context, int i) {
    final type = context.type;
    final on = i < step;
    final cur = i == step - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: on && !cur
                ? CustomColors.ink
                : (cur ? null : CustomColors.paper3),
            gradient: cur ? CustomColors.champ : null,
          ),
        ),
        if (labels != null) ...[
          Gaps.y6,
          Text(
            labels![i],
            style: type.bodyFont(
              size: 11.5,
              weight: 600,
              height: type.baseHeight,
              color: on ? CustomColors.ink : CustomColors.ink4,
            ),
          ),
        ],
      ],
    );
  }
}

/// `.skeleton`: a shimmering placeholder. Every one on screen shimmers in
/// step (they share one clock); with reduced motion
/// (`MediaQuery.disableAnimations`) it stays still. The building blocks
/// shaped like the content are in `skeletons.dart`.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height, this.radius = 10});

  final double? width, height;
  final double radius;

  /// One cycle of the sweep: `animation: shimmer 1.4s linear infinite`.
  static const period = Duration(milliseconds: 1400);

  /// The shared clock: a skeleton built later starts mid-sweep, in step.
  static final _clock = Stopwatch()..start();

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Skeleton.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      final ms = Skeleton.period.inMilliseconds;
      _c.value = (Skeleton._clock.elapsedMilliseconds % ms) / ms;
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: ClipRRect(
          borderRadius: r,
          child: still
              ? const ColoredBox(color: CustomColors.paper2)
              : RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) => CustomPaint(
                      size: Size.infinite,
                      painter: _ShimmerPainter(_c.value),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  const _ShimmerPainter(this.t);

  final double t;

  static const _g = CssLinearGradient(
    angle: 100,
    colors: [CustomColors.paper2, Color(0xFFF9F4EA), CustomColors.paper2],
    stops: [0.3, 0.5, 0.7],
  );

  @override
  void paint(Canvas canvas, Size size) {
    // The gradient is 300% wide and moves one full tile per cycle.
    final w = size.width * 3;
    final x = t * w;
    for (final dx in [x, x - w]) {
      final r = Rect.fromLTWH(dx, 0, w, size.height);
      if (r.overlaps(Offset.zero & size)) {
        canvas.drawRect(r, Paint()..shader = _g.createShader(r));
      }
    }
  }

  @override
  bool shouldRepaint(_ShimmerPainter old) => old.t != t;
}

/// Fades one child up: `animation: fade-up .34s var(--ease)`.
class FadeUp extends StatelessWidget {
  const FadeUp({
    super.key,
    this.duration = Motion.fadeUp,
    this.delay = Duration.zero,
    this.distance = 10,
    required this.child,
  });

  final Duration duration, delay;
  final double distance;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final total = duration + delay;
    final from = total.inMicroseconds == 0
        ? 0.0
        : delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (context, v, child) {
        final t = v <= from
            ? 0.0
            : Motion.ease.transform((v - from) / (1 - from));
        return Opacity(
          opacity: t,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, distance * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
