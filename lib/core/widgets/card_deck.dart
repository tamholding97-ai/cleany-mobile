import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'press_scale.dart';

/// A deck of cards, one behind another: the front card is the usual card;
/// the next one or two peek behind it (smaller, lower, fainter). A swipe
/// either way throws the front card out (past ~30% of the width or a
/// fling) and it goes to the back; let go early and it springs back. Dots
/// under it (the active one a gold pill) and an optional "See all". One
/// card: just the card, no dots.
///
/// Home's next visits and the Shop's orders use it.
class CardDeck extends StatefulWidget {
  const CardDeck({
    super.key,
    required this.count,
    required this.card,
    this.semanticsLabel,
    this.onSeeAll,
    this.radius = 26,
    this.keyPrefix = 'deck',
  });

  final int count;

  /// The card for item [index]; [front]: it's the front one.
  final Widget Function(BuildContext context, int index, bool front) card;

  /// What a screen reader says for the front card [index].
  final String Function(int index)? semanticsLabel;

  /// "See all" next to the dots; null: none.
  final VoidCallback? onSeeAll;

  /// The cards' corner radius (the ones behind are drawn to match).
  final double radius;

  /// Keys of the dots: `$keyPrefix-dot-$i`.
  final String keyPrefix;

  /// How far below the front card the deck reaches (the cards behind).
  static const peek = 20.0;

  @override
  State<CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<CardDeck>
    with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  int _front = 0;
  double _dx = 0;
  double _width = 1;
  Animation<double>? _run;

  @override
  void didUpdateWidget(CardDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_front >= widget.count) _front = 0;
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  int get _n => widget.count;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  /// 0..1: how far the next card has come forward.
  double get _progress => (_dx.abs() / (_width * 0.3)).clamp(0.0, 1.0);

  void _animateTo(double to, {VoidCallback? then}) {
    _anim.stop();
    final from = _dx;
    _run?.removeListener(_tick);
    _run = Tween(begin: from, end: to).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic),
    )..addListener(_tick);
    _anim.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      then?.call();
    });
  }

  void _tick() => setState(() => _dx = _run!.value);

  void _step(int by) {
    if (_n < 2) return;
    setState(() {
      _front = (_front + by) % _n;
      if (_front < 0) _front += _n;
      _dx = 0;
    });
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_still) {
      _dx += d.delta.dx;
      return;
    }
    _anim.stop();
    setState(() => _dx += d.delta.dx);
  }

  void _onEnd(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond.dx;
    final out = _dx.abs() > _width * 0.3 || v.abs() > 700;
    if (_still) {
      _dx = 0;
      if (out) _step(1);
      return;
    }
    if (!out) {
      _animateTo(0);
      return;
    }
    final sign = (_dx != 0 ? _dx : v).sign;
    _animateTo(sign * _width * 1.25, then: () => _step(1));
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.count;
    if (n < 2) {
      return n == 0 ? const SizedBox.shrink() : widget.card(context, 0, true);
    }
    final l = context.l10n;
    Widget card(int i) => KeyedSubtree(
      key: ValueKey('${widget.keyPrefix}-card-$i'),
      child: widget.card(context, i, i == _front),
    );
    final p = _progress;
    // Behind the front: depth 1 and 2 come forward with the swipe.
    final behind = [
      for (var depth = math.min(2, n - 1); depth >= 1; depth--)
        _Behind(
          depth: depth - p,
          radius: widget.radius,
          child: card((_front + depth) % n),
        ),
    ];
    final angle = (_dx / _width).clamp(-1.0, 1.0) * (4 * math.pi / 180);
    Widget front = card(_front);
    if (_still) {
      front = AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: front,
      );
    } else {
      front = Transform.translate(
        offset: Offset(_dx, 0),
        child: Transform.rotate(angle: angle, child: front),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            _width = c.maxWidth;
            return Semantics(
              label: widget.semanticsLabel?.call(_front),
              onIncrease: () => _step(1),
              onDecrease: () => _step(-1),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: (_) => _anim.stop(),
                onHorizontalDragUpdate: _onUpdate,
                onHorizontalDragEnd: _onEnd,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ...behind,
                    // The front card sets the deck's height (+ the peek).
                    Padding(
                      padding: const EdgeInsets.only(bottom: CardDeck.peek),
                      child: front,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        Gaps.y10,
        _Dots(
          n: n,
          active: _front,
          keyPrefix: widget.keyPrefix,
          seeAll: widget.onSeeAll == null ? null : l.seeAll,
          onSeeAll: widget.onSeeAll,
        ),
      ],
    );
  }
}

/// A card behind the front one, at [depth] (1 or 2; fractional while it
/// moves forward): smaller, lower and fainter, its bottom edge showing.
class _Behind extends StatelessWidget {
  const _Behind({
    required this.depth,
    required this.radius,
    required this.child,
  });

  final double depth, radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = depth.clamp(0.0, 2.0);
    // 1 → 0.94 / +10 / 0.85; 2 → 0.88 / +20 / 0.6.
    final scale = 1 - 0.06 * d;
    final dy = 10 * d;
    final opacity = d <= 1 ? 1 - 0.15 * d : 0.85 - 0.25 * (d - 1);
    return Positioned.fill(
      bottom: CardDeck.peek,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, dy),
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: CustomColors.card,
                    borderRadius: BorderRadius.circular(radius),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x401E1914),
                        blurRadius: 30,
                        offset: Offset(0, 12),
                        spreadRadius: -18,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The dots under the deck (the active one a gold pill) and "See all".
class _Dots extends StatelessWidget {
  const _Dots({
    required this.n,
    required this.active,
    required this.keyPrefix,
    required this.seeAll,
    required this.onSeeAll,
  });

  final int n, active;
  final String keyPrefix;
  final String? seeAll;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Spacer(),
      for (var i = 0; i < n; i++)
        AnimatedContainer(
          key: ValueKey('$keyPrefix-dot-$i'),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == active ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == active ? CustomColors.gold : CustomColors.line2,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: seeAll == null
              ? const SizedBox.shrink()
              : PressScale(
                  scale: 0.96,
                  onTap: onSeeAll,
                  semanticLabel: seeAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      seeAll!,
                      style: context.type.bodyFont(
                        size: 13,
                        weight: 600,
                        color: CustomColors.goldInk,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    ],
  );
}
