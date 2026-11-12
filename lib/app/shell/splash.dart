import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/theme/css_paint.dart';
import '../../core/theme/custom_colors.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/icons.dart';
import '../providers/auth_session_provider.dart';
import '../providers/boot_provider.dart';
import '../providers/guest_session_provider.dart';

/// The loading screen, over the first screen until it's ready: not sooner
/// than 2s (the logo animation completes), not later than 3.6s. Then it
/// opens like an iris while the app underneath lights up.
class SplashGate extends ConsumerStatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends ConsumerState<SplashGate>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);

  /// The clock every keyframe below reads, in ms since the splash started.
  final _t = ValueNotifier<double>(0);
  double? _outAt;
  bool _precached = false;

  void _onTick(Duration elapsed) => _t.value = elapsed.inMicroseconds / 1000;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    _boot();
  }

  Future<void> _boot() async {
    final reduce = MediaQuery.disableAnimationsOf(context);
    // The first photos, so the screen underneath is painted when it opens.
    final photos = [
      for (final name in const ['ob-1', 'ob-2', 'ob-3', 'ripple', 'logo-mask'])
        precacheImage(
          AssetImage('assets/images/$name.webp'),
          context,
        ).catchError((Object _) {}),
    ];
    final ready = Future.wait([
      Future<void>.delayed(Duration(milliseconds: reduce ? 500 : 2050)),
      ...photos,
      ref.read(authSessionProvider.future).catchError((Object _) => false),
      ref.read(guestSessionProvider.future).catchError((Object _) => false),
    ]);
    await Future.any([
      ready,
      Future<void>.delayed(const Duration(milliseconds: 3600)),
    ]);
    if (!mounted) return;
    _outAt = _t.value;
    ref.read(bootProvider.notifier).set(BootPhase.reveal);
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    ref.read(bootProvider.notifier).set(BootPhase.done);
    _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = ref.watch(bootProvider) == BootPhase.done;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!done)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _outAt != null,
              child: ValueListenableBuilder<double>(
                valueListenable: _t,
                builder: (context, t, _) => _Scrim(t: t, outAt: _outAt),
              ),
            ),
          ),
        if (!done)
          Positioned.fill(
            child: ValueListenableBuilder<double>(
              valueListenable: _t,
              builder: (context, t, _) => _Splash(t: t, outAt: _outAt),
            ),
          ),
      ],
    );
  }
}

/// Progress of a keyframe span at [t], [delay] and [dur] in ms.
double _seg(double t, double delay, double dur, [Curve curve = Curves.linear]) {
  final p = ((t - delay) / dur).clamp(0.0, 1.0);
  return curve.transform(p);
}

/// Alternating `ease-in-out infinite alternate` from [delay]; 0 before it.
double _alt(double t, double delay, double dur) {
  if (t < delay) return 0;
  final n = (t - delay) / dur;
  final i = n.floor();
  final f = n - i;
  return Curves.easeInOut.transform(i.isEven ? f : 1 - f);
}

/// `.boot-scrim`.
class _Scrim extends StatelessWidget {
  const _Scrim({required this.t, this.outAt});

  final double t;
  final double? outAt;

  @override
  Widget build(BuildContext context) {
    final o = outAt == null
        ? 0.8
        : 0.8 * (1 - _seg(t, outAt! + 200, 1150, const Cubic(0.4, 0, 0.2, 1)));
    return ColoredBox(color: Color(0xFF120D0A).withValues(alpha: o));
  }
}

class _Splash extends StatelessWidget {
  const _Splash({required this.t, this.outAt});

  final double t;
  final double? outAt;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final out = outAt;
    final rtl = context.isRtl;

    Widget splash = ColoredBox(
      color: const Color(0xFF120D0A),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: CssRadialGradient.ellipse(
                rx: 1.2,
                ry: 0.8,
                cy: 0.44,
                colors: [
                  Color(0xFF2E231A),
                  Color(0xFF19130F),
                  Color(0xFF0D0A07),
                ],
                stops: [0, 0.56, 1],
              ),
            ),
          ),
          _silk(size),
          _aura(
            size,
            cx: 0.5,
            cy: 0.46,
            box: 440,
            color: const Color(0xFFE1C99A),
            alpha: 0.26,
            end: 0.62,
            inDelay: 0,
            inDur: 1400,
            motion: _Motion.breathe,
          ),
          _aura(
            size,
            cx: 0.16,
            cy: 0.84,
            box: 560,
            color: const Color(0xFFBF9B5F),
            alpha: 0.17,
            end: 0.6,
            inDelay: 300,
            inDur: 2000,
            motion: _Motion.orbit,
          ),
          Center(
            child: Transform.translate(
              offset: Offset(0, -size.width * 0.02),
              child: _center(rtl),
            ),
          ),
        ],
      ),
    );

    if (out != null) {
      const c = Cubic(0.6, 0, 0.2, 1);
      final vmax = math.max(size.width, size.height);
      final p = _seg(t, out + 50, 1000, c);
      final iris = ui.lerpDouble(-110, 0.8 * vmax, p)!;
      final centre = Offset(size.width * 0.5, size.height * 0.47);
      final o = 1 - _seg(t, out + 780, 400, Curves.ease);
      splash = Opacity(
        opacity: o,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => _irisShader(centre, iris, r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              splash,
              CustomPaint(painter: _IrisGlow(centre, iris)),
            ],
          ),
        ),
      );
    }
    return splash;
  }

  ui.Shader _irisShader(Offset c, double iris, Rect r) {
    final far = r.longestSide * 1.6;
    final a = (iris / far).clamp(0.0, 1.0);
    final b = ((iris + 110) / far).clamp(a, 1.0);
    return ui.Gradient.radial(
      c,
      far,
      const [
        Color(0x00000000),
        Color(0x00000000),
        Color(0xFF000000),
        Color(0xFF000000),
      ],
      [0, a, b == a ? (a + 0.0001).clamp(0, 1) : b, 1],
    );
  }

  Widget _silk(Size size) {
    final o = 0.5 * _seg(t, 100, 1800, Motion.ease);
    final p = _alt(t, 0, 14000);
    final s = ui.lerpDouble(1.02, 1.14, p)!;
    final tx = ui.lerpDouble(-0.015, 0.015, p)!;
    final ty = ui.lerpDouble(-0.01, 0.015, p)!;
    final rot = ui.lerpDouble(-1, 1.5, p)! * math.pi / 180;
    return Positioned(
      left: -size.width * 0.14,
      right: -size.width * 0.14,
      top: -size.height * 0.14,
      bottom: -size.height * 0.14,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..translateByDouble(
            tx * size.width * 1.28,
            ty * size.height * 1.28,
            0,
            1,
          )
          ..scaleByDouble(s, s, 1, 1)
          ..rotateZ(rot),
        child: BlendLayer(
          mode: BlendMode.softLight,
          opacity: o,
          child: Image.asset(
            'assets/images/ripple.webp',
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }

  Widget _aura(
    Size size, {
    required double cx,
    required double cy,
    required double box,
    required Color color,
    required double alpha,
    required double end,
    required double inDelay,
    required double inDur,
    required _Motion motion,
  }) {
    final inP = _seg(t, inDelay, inDur, Motion.ease);
    var scale = 0.6 + 0.4 * inP;
    var opacity = inP;
    var dx = 0.0, dy = 0.0;
    if (motion == _Motion.breathe && t >= 1400) {
      final n = ((t - 1400) % 4800) / 4800;
      final p = Curves.easeInOut.transform(n < 0.5 ? n * 2 : 2 - n * 2);
      scale *= 1 + 0.08 * p;
      opacity *= 1 - 0.15 * p;
    }
    if (motion == _Motion.orbit) {
      final p = _alt(t, 2300, 11000);
      dx = 0.4 * box * p;
      dy = -0.28 * box * p;
      scale *= 1 + 0.15 * p;
    }
    return Positioned(
      left: size.width * cx - box / 2 + dx,
      top: size.height * cy - box / 2 + dy,
      width: box,
      height: box,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0, 1),
          child: Transform.scale(
            scale: scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.71,
                  colors: [
                    color.withValues(alpha: alpha),
                    color.withValues(alpha: 0),
                  ],
                  stops: [0, end],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _center(bool rtl) {
    final out = outAt;
    final logoH = 60.0;
    final logoW = (logoH * 560 / 198).roundToDouble();
    const inCurve = Cubic(0.22, 1, 0.36, 1);
    final lp = _seg(t, 150, 1200, inCurve);
    final shine = _seg(t, 1050, 1350, const Cubic(0.45, 0.05, 0.25, 1));
    final bandDx = -1.8 * logoW * (1 - shine);

    final logo = Stack(
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (b) => CustomColors.champ.createShader(b),
          child: Image.asset(
            Logo.asset,
            width: logoW,
            height: logoH,
            fit: BoxFit.contain,
            gaplessPlayback: true,
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (b) => const CssLinearGradient(
            angle: 100,
            colors: [Color(0x00FFF9EC), Color(0xF2FFF9EC), Color(0x00FFF9EC)],
            stops: [0.38, 0.5, 0.62],
          ).createShader(Rect.fromLTWH(bandDx, 0, 2.8 * logoW, logoH)),
          child: Image.asset(
            Logo.asset,
            width: logoW,
            height: logoH,
            fit: BoxFit.contain,
            gaplessPlayback: true,
          ),
        ),
      ],
    );

    Widget revealedLogo = ImageFiltered(
      imageFilter: ui.ImageFilter.blur(
        sigmaX: 6 * (1 - lp) + 0.0001,
        sigmaY: 6 * (1 - lp) + 0.0001,
      ),
      child: ClipRect(
        clipper: _LeftClip(lp),
        child: Opacity(
          opacity: (0.3 + 0.7 * lp).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - lp)),
            child: logo,
          ),
        ),
      ),
    );

    // spark-pop, then twinkle.
    final popP = _seg(t, 950, 750, Motion.spring);
    var sparkScale = popP;
    var sparkTurn = -120 * (1 - popP);
    var sparkOpacity = popP.clamp(0.0, 1.0);
    if (t >= 1700) {
      final n = ((t - 1700) % 2600) / 2600;
      final p = Curves.easeInOut.transform(n < 0.5 ? n * 2 : 2 - n * 2);
      sparkTurn = 90 * p;
      sparkScale = 1 - 0.22 * p;
      sparkOpacity = 1 - 0.3 * p;
    }

    final tagP = _seg(t, 1000, 1000, Motion.ease);
    final tagFrom = rtl ? 0.0 : 0.6;
    final tagEm = rtl ? 0.0 : ui.lerpDouble(tagFrom, 0.26, tagP)!;

    final lineFade = _seg(t, 400, 600, Motion.ease);
    final loadP = _seg(t, 350, 1700, const Cubic(0.65, 0, 0.35, 1));
    var lineScale = 0.88 * loadP;
    if (out != null) {
      lineScale = ui.lerpDouble(0.88, 1, _seg(t, out, 300, Motion.ease))!;
    }

    Widget center = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              revealedLogo,
              Positioned(
                top: -14,
                right: -22,
                child: Opacity(
                  opacity: sparkOpacity,
                  child: Transform.rotate(
                    angle: sparkTurn * math.pi / 180,
                    child: Transform.scale(
                      scale: sparkScale,
                      child: const Sparkle(size: 26),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Builder(
          builder: (context) {
            final type = context.type;
            final style = rtl
                ? type.bodyFont(size: 15, color: CustomColors.nightFg2)
                : type.bodyFont(
                    size: 12,
                    em: tagEm,
                    color: CustomColors.nightFg2,
                  );
            return Opacity(
              opacity: tagP,
              child: Transform.translate(
                offset: Offset(0, (rtl ? 10 : 6) * (1 - tagP)),
                child: Text(type.upper(context.l10n.tagline), style: style),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Opacity(
          opacity: lineFade,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Container(
              width: 132,
              height: 2,
              color: const Color(0x1FF1E9DC),
              child: Transform.scale(
                scaleX: lineScale,
                alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
                child: const DecoratedBox(
                  decoration: BoxDecoration(gradient: CustomColors.champ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (out != null) {
      final p = _seg(t, out, 500, const Cubic(0.4, 0, 0.2, 1));
      center = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(
          sigmaX: 3 * p + 0.0001,
          sigmaY: 3 * p + 0.0001,
        ),
        child: Opacity(
          opacity: 1 - p,
          child: Transform.translate(
            offset: Offset(0, -8 * p),
            child: Transform.scale(scale: 1 + 0.08 * p, child: center),
          ),
        ),
      );
    }
    return center;
  }
}

enum _Motion { breathe, orbit }

class _LeftClip extends CustomClipper<Rect> {
  _LeftClip(this.p);

  final double p;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(-24, -24, (size.width + 48) * p, size.height + 48);

  @override
  bool shouldReclip(_LeftClip old) => old.p != p;
}

/// `.splash.out.iris::after`: the bright rim of the opening.
class _IrisGlow extends CustomPainter {
  _IrisGlow(this.centre, this.iris);

  final Offset centre;
  final double iris;

  @override
  void paint(Canvas canvas, Size size) {
    final far = size.longestSide * 1.6;
    double s(double v) => (v / far).clamp(0.0, 1.0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          centre,
          far,
          const [
            Color(0x00E1C99A),
            Color(0x00E1C99A),
            Color(0x52E1C99A),
            Color(0x00E1C99A),
            Color(0x00E1C99A),
          ],
          [0, s(iris), s(iris + 28), s(iris + 96), 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_IrisGlow old) => old.iris != iris;
}
