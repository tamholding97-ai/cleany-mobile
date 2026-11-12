import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/custom_text_styles.dart';
import '../theme/design_tokens.dart';
import '../utils/haptics.dart';
import 'icons.dart';

/// `.bottom-bar`: a total and the main action, under a screen's scroll.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.children, this.plain = false});

  final List<Widget> children;

  /// `.plain`: no surface of its own.
  final bool plain;

  static const _shadows = [
    CssShadow(y: -1, color: CustomColors.line),
    CssShadow(y: -12, blur: 30, spread: -18, color: Color(0x401E1914)),
  ];

  @override
  Widget build(BuildContext context) {
    final sab = MediaQuery.paddingOf(context).bottom;
    final row = Padding(
      padding: EdgeInsets.fromLTRB(kGutter, 12, kGutter, 12 + sab),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Gaps.x14,
            children[i],
          ],
        ],
      ),
    );
    if (plain) return row;
    return CssBox(
      shadows: _shadows,
      child: Glass(
        blur: 18,
        saturate: 1.4,
        child: ColoredBox(color: const Color(0xF0FFFDFA), child: row),
      ),
    );
  }
}

/// `.bb-sum`: goes in a [BottomBar]; fills the space the action leaves.
class BottomBarSummary extends StatelessWidget {
  const BottomBarSummary({super.key, this.label, this.value, this.child})
    : assert((value == null) != (child == null));

  final String? label;
  final String? value;

  /// Instead of [value]: an [AnimatedMoney], for example.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Text(label!, style: type.tiny.copyWith(color: CustomColors.ink3)),
          DefaultTextStyle(
            style: CustomTextStyles.tabular(
              type
                  .displayFont(size: 21, em: -0.02, height: 1.15)
                  .copyWith(color: CustomColors.ink),
            ),
            maxLines: 1,
            softWrap: false,
            child: child ?? Text(value!),
          ),
        ],
      ),
    );
  }
}

class TabItem {
  const TabItem({
    required this.icon,
    required this.iconOn,
    required this.label,
    this.dot = false,
    this.badge,
  });

  final AppIcon icon;
  final AppIcon iconOn;
  final String label;

  /// `.tab-dot`: not looked at yet.
  final bool dot;

  /// `.badge`.
  final int? badge;
}

/// `.tabbar.five` (or `.four` when the Shop is off): fades and rises to
/// the bottom edge. Lives over the content, so screens leave [EndSpace].
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
    this.visible = true,
  });

  final List<TabItem> items;
  final int index;
  final ValueChanged<int> onTap;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final five = items.length >= 5;
    final sab = MediaQuery.paddingOf(context).bottom;
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.1),
      duration: const Duration(milliseconds: 350),
      curve: Motion.ease,
      child: IgnorePointer(
        ignoring: !visible,
        child: CssBox(
          shadows: const [CssShadow(y: -1, color: CustomColors.line)],
          child: Glass(
            blur: 22,
            saturate: 1.6,
            child: ColoredBox(
              color: const Color(0xDBFAF7F2),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  five ? 4 : 10,
                  8,
                  five ? 4 : 10,
                  sab + 6,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _Tab(
                          item: items[i],
                          on: i == index,
                          five: five,
                          onTap: () => onTap(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.on,
    required this.five,
    required this.onTap,
  });

  final TabItem item;
  final bool on, five;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final rtl = context.isRtl;
    final color = on ? CustomColors.ink : CustomColors.ink4;
    final fontSize = five ? (rtl ? 11.0 : 10.5) : 11.0;
    return Semantics(
      button: true,
      selected: on,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Haptics.select();
          onTap();
        },
        child: LayoutBuilder(
          builder: (context, c) {
            // `.badge` / `.tab-dot` sit past the centre of the tab.
            final mid = c.maxWidth / 2;
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(top: -8, child: _TabMark(on: on)),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 2),
                  child: Column(
                    children: [
                      AnimatedSlide(
                        offset: on
                            ? Offset(0, -1 / (five ? 25 : 26))
                            : Offset.zero,
                        duration: const Duration(milliseconds: 300),
                        curve: Motion.spring,
                        child: Ic(
                          on ? item.iconOn : item.icon,
                          size: five ? 25 : 26,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: type
                            .bodyFont(
                              size: fontSize,
                              weight: 600,
                              em: 0.01,
                              height: type.baseHeight,
                            )
                            .copyWith(color: color),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.dot && !on)
                  PositionedDirectional(
                    top: 3,
                    start: mid + 7,
                    child: const CssBox(
                      width: 9,
                      height: 9,
                      color: CustomColors.err,
                      radius: BorderRadius.all(Radius.circular(Radii.pill)),
                      shadows: [
                        CssShadow(spread: 2, color: CustomColors.paper),
                      ],
                    ),
                  ),
                if ((item.badge ?? 0) > 0)
                  PositionedDirectional(
                    top: 0,
                    start: mid + 6,
                    child: BadgeCount(count: item.badge!),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TabMark extends StatelessWidget {
  const _TabMark({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: on ? 1.0 : 0.3),
    duration: const Duration(milliseconds: 350),
    curve: Motion.spring,
    builder: (context, x, child) => Transform.scale(
      scaleX: x,
      child: AnimatedOpacity(
        opacity: on ? 1 : 0,
        duration: const Duration(milliseconds: 250),
        child: child,
      ),
    ),
    child: const SizedBox(
      width: 22,
      height: 3,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: CustomColors.champ,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(3)),
        ),
      ),
    ),
  );
}

/// `.badge`: pops in.
class BadgeCount extends StatelessWidget {
  const BadgeCount({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.4, end: 1),
    duration: const Duration(milliseconds: 350),
    curve: Motion.spring,
    builder: (context, s, child) => Transform.scale(scale: s, child: child),
    child: CssBox(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      color: CustomColors.err,
      radius: const BorderRadius.all(Radius.circular(9)),
      shadows: const [CssShadow(spread: 2, color: CustomColors.paper)],
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: context.type
            .bodyFont(size: 11, weight: 700)
            .copyWith(color: CustomColors.white),
      ),
    ),
  );
}
