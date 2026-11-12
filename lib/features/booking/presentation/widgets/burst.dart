import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/icons.dart';

/// `.burst`: the star and its eight sparks.
class BookingBurst extends StatefulWidget {
  const BookingBurst({super.key});

  @override
  State<BookingBurst> createState() => _BookingBurstState();
}

class _BookingBurstState extends State<BookingBurst>
    with SingleTickerProviderStateMixin {
  static const _total = 1540.0; // the last spark: 120 + 7 × 30 + 1200 ms
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _total.round()),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _at(double ms) => (_c.value * _total - ms).clamp(0, double.infinity);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SizedBox(
      width: 140,
      height: 140,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final m = Motion.spring.transform((_at(0) / 1000).clamp(0, 1));
          return Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: m.clamp(0, 1),
                child: Transform.scale(
                  scale: m,
                  child: Transform.rotate(
                    angle: (1 - m) * (-120 * pi / 180),
                    child: const _BurstStar(),
                  ),
                ),
              ),
              for (var i = 0; i < 8; i++) _bit(i),
            ],
          );
        },
      ),
    ),
  );

  Widget _bit(int i) {
    final t = (_at(120 + i * 30.0) / 1200).clamp(0.0, 1.0);
    final e = Motion.ease.transform(t);
    final opacity = t < 0.45 ? t / 0.45 : 1 - 0.15 * ((t - 0.45) / 0.55);
    final size = i.isOdd ? 12.0 : 16.0;
    final a = i * 45 * pi / 180;
    return Positioned(
      left: 70 - 8,
      top: 70 - 8,
      child: Opacity(
        opacity: t == 0 ? 0 : opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: a,
          child: Transform.translate(
            offset: Offset(0, -66 * e),
            child: Transform.scale(
              scale: e,
              child: Sparkle(size: size),
            ),
          ),
        ),
      ),
    );
  }
}

/// `filter: drop-shadow(0 8px 24px rgba(225, 201, 154, .5))`.
class _BurstStar extends StatelessWidget {
  const _BurstStar();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Transform.translate(
        offset: const Offset(0, 8),
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: const Sparkle(size: 86, color: Color(0x80E1C99A)),
        ),
      ),
      const Sparkle(size: 86),
    ],
  );
}
