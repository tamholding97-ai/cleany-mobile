import 'package:flutter/material.dart';

/// A section whose height changes as its data arrives (a placeholder
/// becoming the real list, an empty section filling in): it grows or
/// shrinks smoothly instead of jumping and pushing everything below, and
/// repaints on its own.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      // Its own layer: its animations (shimmer, slideshow) repaint only
      // it, not the whole page.
      child: RepaintBoundary(child: child),
    );
  }
}

/// Content that fades (and rises a few pixels) in the first time it's
/// shown — e.g. a section's loaded data replacing its placeholder.
class FadeIn extends StatelessWidget {
  const FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, 6 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// [FadeIn] for a sliver (a list's loaded items replacing its
/// placeholder): fades in the first time it's shown.
class SliverFadeIn extends StatelessWidget {
  const SliverFadeIn({super.key, required this.sliver});

  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return sliver;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      // Read by screen readers throughout, even while still faint.
      builder: (context, t, child) => SliverOpacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        sliver: child,
      ),
      child: sliver,
    );
  }
}
