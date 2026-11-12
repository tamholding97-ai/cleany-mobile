import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../providers/boot_provider.dart';

/// `ui/reveal.js`: the first screen settling in as the splash opens.
/// The whole-app zoom is [RevealFrame]; a screen's photo is [RevealMedia]
/// (`data-reveal-media`) and its parts [Reveal] (`data-reveal`).
class _Reveal extends ConsumerStatefulWidget {
  const _Reveal({
    required this.builder,
    required this.duration,
    required this.delay,
  });

  final Widget Function(BuildContext context, double t) builder;
  final Duration duration, delay;

  @override
  ConsumerState<_Reveal> createState() => _RevealState();
}

class _RevealState extends ConsumerState<_Reveal>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: widget.duration);
  // Only the screen under the splash: anything built later just shows.
  late final bool _first = ref.read(bootProvider) != BootPhase.done;

  void _start() {
    Future<void>.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void initState() {
    super.initState();
    if (!_first) {
      _c.value = 1;
    } else if (ref.read(bootProvider) == BootPhase.reveal) {
      _start();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(bootProvider, (_, next) {
      if (_first && next == BootPhase.reveal) _start();
    });
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) =>
          widget.builder(context, Motion.reveal.transform(_c.value)),
    );
  }
}

/// `layer.animate(scale(1.06))`.
class RevealFrame extends StatelessWidget {
  const RevealFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _Reveal(
    duration: const Duration(milliseconds: 1500),
    delay: Duration.zero,
    builder: (context, t) =>
        Transform.scale(scale: 1.06 - 0.06 * t, child: child),
  );
}

/// `data-reveal-media`: the photo drifts in from 1.14.
class RevealMedia extends StatelessWidget {
  const RevealMedia({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: _Reveal(
      duration: const Duration(milliseconds: 2300),
      delay: Duration.zero,
      builder: (context, t) =>
          Transform.scale(scale: 1.14 - 0.14 * t, child: child),
    ),
  );
}

/// `data-reveal`: rises in, [index] places it in the stagger.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Reveal(
    duration: const Duration(milliseconds: 1000),
    delay: Duration(milliseconds: 340 + index * 85),
    builder: (context, t) => Opacity(
      opacity: t,
      alwaysIncludeSemantics: true,
      child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
    ),
  );
}
