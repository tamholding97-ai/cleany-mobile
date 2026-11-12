import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../domain/kit/booking_areas.dart';

const _w = 340.0;
const _h = 246.0;

const areaPos = <String, (double, double)>{
  'khor': (118, 16),
  'lusail': (198, 40),
  'pearl': (289, 102),
  'westbay': (206, 118),
  'gharrafa': (116, 70),
  'educity': (58, 108),
  'rayyan': (48, 152),
  'sadd': (138, 150),
  'msheireb': (176, 178),
  'waab': (92, 192),
  'oldairport': (204, 214),
  'wakrah': (228, 234),
};

/// The area nearest a point on the map, 0..1 each way.
String nearestArea(double x, double y) {
  String? best;
  var bd = double.infinity;
  for (final e in areaPos.entries) {
    final dx = e.value.$1 - x * _w;
    final dy = e.value.$2 - y * _h;
    final d = dx * dx + dy * dy;
    if (d < bd) {
      bd = d;
      best = e.key;
    }
  }
  return best!;
}

/// The pin for an area, when the area was chosen from the list.
({double x, double y}) pinOfArea(String id) {
  final p = areaPos[id]!;
  return (x: p.$1 / _w, y: (p.$2 - 7) / _h);
}

/// The illustrated map of Doha for the optional address pin.
class DohaMap extends StatelessWidget {
  const DohaMap({super.key, this.pin, this.onPin, this.highlight});

  final ({double x, double y})? pin;
  final ValueChanged<({double x, double y})>? onPin;
  final String? highlight;

  void _tap(Offset local, Size size) {
    if (onPin == null) return;
    final sx = local.dx / size.width * _w;
    final sy = local.dy / size.height * _h;
    final x = sx.clamp(12.0, _w - 12.0) / _w;
    final y = sy.clamp(34.0, _h - 6.0) / _h;
    onPin!((x: x, y: y));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final labels = {
      for (final id in areaPos.keys)
        id: '${id == 'khor' ? '↑ ' : ''}${fmt.l(serviceAreaById(id)?.name)}',
    };
    final base = type.bodyFont(
      size: 8.5,
      weight: 600,
      color: const Color(0xFF8A7E72),
    );
    final on = type.bodyFont(
      size: 9.5,
      weight: 700,
      color: const Color(0xFF5D461F),
    );
    return Semantics(
      button: onPin != null,
      label: l.mapLabel,
      child: AspectRatio(
        aspectRatio: _w / _h,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: CssBox(
            radius: const BorderRadius.all(Radius.circular(22)),
            clip: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  builder: (context, c) => GestureDetector(
                    onTapUp: (d) => _tap(d.localPosition, c.biggest),
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(pin),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 500),
                      curve: Motion.spring,
                      builder: (context, t, _) => CustomPaint(
                        size: Size.infinite,
                        painter: _MapPainter(
                          pin: pin,
                          pinT: t,
                          highlight: highlight,
                          labels: labels,
                          base: base,
                          on: on,
                          direction: Directionality.of(context),
                        ),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    foregroundPainter: CssShadowPainter(
                      [...Shadows.sh1, const CssShadow.line(CustomColors.line)],
                      const BorderRadius.all(Radius.circular(22)),
                      insetOnly: true,
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 10,
                  bottom: 10,
                  child: CssBox(
                    color: const Color(0xEBFAF7F2),
                    radius: const BorderRadius.all(Radius.circular(Radii.pill)),
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 10,
                    ),
                    child: Text(
                      pin != null ? l.mapMovePin : l.mapTap,
                      style: type.bodyFont(
                        size: 11.5,
                        weight: 600,
                        height: type.baseHeight,
                        color: CustomColors.ink2,
                      ),
                    ),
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

/// `M`, `H`, `L`, `C` and `Z`, absolute: all the map's shapes need.
Path _path(String d) {
  final p = Path();
  final tokens = RegExp(r'[MHLCZ]|-?\d*\.?\d+')
      .allMatches(d)
      .map((m) => m[0]!)
      .toList();
  var i = 0;
  var x = 0.0, y = 0.0;
  double n() => double.parse(tokens[i++]);
  var cmd = '';
  while (i < tokens.length) {
    if (RegExp('[MHLCZ]').hasMatch(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        x = n();
        y = n();
        p.moveTo(x, y);
      case 'L':
        x = n();
        y = n();
        p.lineTo(x, y);
      case 'H':
        x = n();
        p.lineTo(x, y);
      case 'C':
        final a = n(), b = n(), c = n(), e = n();
        x = n();
        y = n();
        p.cubicTo(a, b, c, e, x, y);
      case 'Z':
        p.close();
    }
  }
  return p;
}

const _water = Color(0xFFDFE8E9);
const _land = Color(0xFFF1EBE0);

final _mainland = _path(
  'M0 0H240C236 14 231 28 229 44C228 56 238 66 230 80C224 92 232 100 228 110'
  'C236 116 248 122 246 130C238 138 218 140 204 146C192 152 186 162 192 174'
  'C200 186 222 190 238 198C250 206 252 220 258 232L262 246H0Z',
);
final _island = _path(
  'M262 64C270 50 296 46 308 58C320 70 316 90 304 98C292 106 272 104 264 94'
  'C258 86 256 74 262 64Z',
);
final _lagoon = _path(
  'M276 72C282 64 296 64 300 72C304 80 298 90 290 90C282 90 272 82 276 72Z',
);
final _causeway = _path('M236 70L262 72');
final _roads = <(Path, double, double)>[
  (_path('M226 0C222 40 220 70 214 100C208 130 196 150 186 170'), 3.2, 1),
  (_path('M0 40C60 52 110 70 150 100C176 120 186 140 190 160'), 2.6, 1),
  (_path('M0 150C60 150 110 152 160 160C190 166 214 186 230 210'), 2.4, 1),
  (_path('M120 230C130 200 150 178 182 168'), 2, 1),
  (_path('M90 246C110 214 150 196 196 192'), 2, 1),
  (_path('M60 110C96 120 128 132 150 150'), 1.6, 0.8),
];
final _corniche = _path(
  'M204 146C192 152 186 162 192 174C200 186 222 190 238 198',
);

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.pin,
    required this.pinT,
    required this.highlight,
    required this.labels,
    required this.base,
    required this.on,
    required this.direction,
  });

  final ({double x, double y})? pin;
  final double pinT;
  final String? highlight;
  final Map<String, String> labels;
  final TextStyle base, on;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _w, size.height / _h);
    final fill = Paint()..style = PaintingStyle.fill;
    canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h), fill..color = _water);
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = const Color(0xFFC9D6D8).withValues(alpha: 0.7);
    for (double y = 0; y < _h; y += 8) {
      for (double x = 0; x < _w; x += 14) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y + 4)
            ..quadraticBezierTo(x + 3.5, y + 1, x + 7, y + 4)
            ..quadraticBezierTo(x + 10.5, y + 7, x + 14, y + 4),
          wave,
        );
      }
    }
    fill.color = _land;
    canvas.drawPath(_mainland, fill);
    canvas.drawPath(_island, fill);
    canvas.drawPath(_lagoon, Paint()..color = _water);
    canvas.drawPath(
      _causeway,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _land,
    );
    for (final (p, w, a) in _roads) {
      canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: a),
      );
    }
    _dash(canvas);
    for (final e in areaPos.entries) {
      final isOn = highlight == e.key;
      final (x, y) = e.value;
      canvas.drawCircle(
        Offset(x, y - 7),
        isOn ? 3.2 : 2,
        Paint()
          ..color = isOn ? const Color(0xFF80612F) : const Color(0xFFA99C8C),
      );
      final tp = TextPainter(
        text: TextSpan(text: labels[e.key], style: isOn ? on : base),
        textDirection: direction,
      )..layout();
      final baseline = tp.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      tp.paint(canvas, Offset(x - tp.width / 2, y + 3 - baseline));
    }
    if (pin != null) _pin(canvas, pin!);
    canvas.restore();
  }

  void _dash(Canvas canvas) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = CustomColors.gold.withValues(alpha: 0.7);
    for (final m in _corniche.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 2), paint);
        d += 5;
      }
    }
  }

  void _pin(Canvas canvas, ({double x, double y}) p) {
    canvas.save();
    canvas.translate(p.x * _w, p.y * _h);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 1), width: 12, height: 4.8),
      Paint()..color = const Color(0xFF17120E).withValues(alpha: 0.22),
    );
    canvas.translate(0, -16 * (1 - pinT));
    final body = Path()
      ..moveTo(0, 0)
      ..cubicTo(-1, -7, -11, -12, -11, -21)
      ..arcToPoint(
        const Offset(11, -21),
        radius: const Radius.circular(11),
        largeArc: false,
        clockwise: true,
      )
      ..cubicTo(11, -12, 1, -7, 0, 0)
      ..close();
    final alpha = pinT.clamp(0.0, 1.0);
    canvas.drawPath(
      body.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0xFF17120E).withValues(alpha: 0.35 * alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
    canvas.drawPath(
      body,
      Paint()..color = const Color(0xFF1E1914).withValues(alpha: alpha),
    );
    const r = Rect.fromLTRB(-5.2, -26.2, 5.2, -15.8);
    canvas.drawOval(r, Paint()..shader = CustomColors.champ.createShader(r));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.pin != pin ||
      old.pinT != pinT ||
      old.highlight != highlight ||
      old.labels != labels;
}
