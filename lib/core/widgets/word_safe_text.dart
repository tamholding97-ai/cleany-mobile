import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Text that never breaks inside a word: when the widest word doesn't fit
/// the width (a long name at 360 dp with large text: "Resident ial"), the
/// size steps down just enough for it to fit, and at most [maxLines] lines
/// show.
class WordSafeText extends StatelessWidget {
  const WordSafeText(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
    this.textAlign,
    this.maxWidth,
  });

  /// The room it has, when the caller knows it: needed inside an
  /// `IntrinsicHeight` (no `LayoutBuilder` there).
  final double? maxWidth;

  final String text;
  final TextStyle style;
  final int maxLines;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => maxWidth != null
      ? _fit(context, maxWidth!)
      : LayoutBuilder(builder: (context, c) => _fit(context, c.maxWidth));

  /// The size every one of [texts] fits [width] at, word by word: the
  /// smallest any of them needs, so a set of tiles reads as one (QA A8).
  static double fitSize(
    BuildContext context,
    Iterable<String> texts,
    TextStyle style,
    double width,
  ) {
    var size = style.fontSize ?? 14;
    for (final t in texts) {
      size = math.min(size, _sizeFor(context, t, style, width));
    }
    return size;
  }

  static double _sizeFor(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    var widest = 0.0;
    for (final w in text.split(RegExp(r'\s+'))) {
      if (w.isEmpty) continue;
      final tp = TextPainter(
        text: TextSpan(text: w, style: style),
        textDirection: dir,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, tp.width);
    }
    final room = width.isFinite ? width : widest;
    final k = widest > room && widest > 0 ? room / widest : 1.0;
    return (style.fontSize ?? 14) * k;
  }

  Widget _fit(BuildContext context, double width) {
    {
      final size = _sizeFor(context, text, style, width);
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: style.copyWith(fontSize: size),
      );
    }
  }
}
