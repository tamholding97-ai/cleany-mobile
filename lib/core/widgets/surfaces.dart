import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/custom_text_styles.dart';
import '../theme/design_tokens.dart';
import 'icons.dart';

/// `.card` (`pad-16` / `pad-20`).
class AppCard extends StatelessWidget {
  const AppCard({super.key, this.padding, required this.child});

  final double? padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(Radii.lg)),
    border: Border.all(color: CustomColors.line),
    shadows: Shadows.sh1,
    // The 1px border takes room, as in CSS.
    padding: EdgeInsets.all((padding ?? 0) + 1),
    child: child,
  );
}

/// `.group`: rows in one rounded card, with the divider between them.
class AppGroup extends StatelessWidget {
  const AppGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(Radii.lg)),
    border: Border.all(color: CustomColors.line),
    shadows: Shadows.sh1,
    clip: true,
    // The 1px border takes room, as in CSS.
    padding: const EdgeInsets.all(1),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++)
          _RowSeparator(
            show: i > 0,
            hasIcon: _hasIcon(children, i),
            child: children[i],
          ),
      ],
    ),
  );

  // `.row + .row::before`: from past the icon, or the full width if either
  // of the two rows has none.
  static bool _hasIcon(List<Widget> rows, int i) {
    bool icon(Widget w) => w is AppRow && w.icon != null;
    return i > 0 && icon(rows[i]) && icon(rows[i - 1]);
  }
}

class _RowSeparator extends StatelessWidget {
  const _RowSeparator({
    required this.show,
    required this.hasIcon,
    required this.child,
  });

  final bool show, hasIcon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      if (show)
        PositionedDirectional(
          top: 0,
          start: hasIcon ? 66 : 16,
          end: 0,
          child: const SizedBox(
            height: 1,
            child: ColoredBox(color: CustomColors.line),
          ),
        ),
    ],
  );
}

/// `.group-label`.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Text(type.upper(text), style: type.groupLabel),
    );
  }
}

enum IconTone { plain, gold, err }

/// The prototype's `Row`.
class AppRow extends StatefulWidget {
  const AppRow({
    super.key,
    this.icon,
    this.iconTone = IconTone.plain,
    required this.title,
    this.sub,
    this.subWidget,
    this.trail,
    this.chevron = false,
    this.danger = false,
    this.onTap,
    this.child,
  });

  final AppIcon? icon;
  final IconTone iconTone;
  final String title;
  final String? sub;
  final Widget? subWidget;
  final Widget? trail;
  final bool chevron;
  final bool danger;
  final VoidCallback? onTap;
  final Widget? child;

  @override
  State<AppRow> createState() => _AppRowState();
}

class _AppRowState extends State<AppRow> {
  bool _down = false;

  void _press(bool d) {
    if (_down != d) setState(() => _down = d);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final type = context.type;
    final tone = w.danger ? IconTone.err : w.iconTone;
    final (bg, fg) = switch (tone) {
      IconTone.plain => (CustomColors.paper2, CustomColors.ink2),
      IconTone.gold => (CustomColors.goldSoft, CustomColors.goldInk),
      IconTone.err => (CustomColors.errSoft, CustomColors.err),
    };
    final row = Container(
      constraints: const BoxConstraints(minHeight: 58),
      color: _down ? CustomColors.paper2 : const Color(0x00000000),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          if (w.icon != null) ...[
            CssBox(
              width: 36,
              height: 36,
              color: bg,
              radius: const BorderRadius.all(Radius.circular(11)),
              alignment: Alignment.center,
              child: Ic(w.icon!, size: 19, color: fg),
            ),
            Gaps.x14,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.title,
                  style: type.rowTitle.copyWith(
                    color: w.danger ? CustomColors.err : null,
                  ),
                ),
                if (w.sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(w.sub!, style: type.rowSub),
                  ),
                ?w.subWidget,
                ?w.child,
              ],
            ),
          ),
          if (w.trail != null || w.chevron) ...[
            Gaps.x14,
            DefaultTextStyle.merge(
              style: type.bodyFont(size: 14, color: CustomColors.ink3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?w.trail,
                  if (w.trail != null && w.chevron) Gaps.x6,
                  if (w.chevron)
                    const Ic(
                      AppIcon.chev,
                      size: 16,
                      color: CustomColors.ink4,
                      flip: true,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    if (w.onTap == null) return row;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: w.onTap,
        child: row,
      ),
    );
  }
}

/// `.divider`.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    width: double.infinity,
    child: ColoredBox(color: CustomColors.line),
  );
}

enum KvKind { plain, total, discount }

/// The prototype's `KV`.
class KV extends StatelessWidget {
  const KV({
    super.key,
    required this.k,
    this.v,
    this.child,
    this.kind = KvKind.plain,
  }) : assert((v == null) != (child == null));

  final String k;
  final String? v;
  final Widget? child;
  final KvKind kind;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final isTotal = kind == KvKind.total;
    final kStyle = type
        .bodyFont(size: 14.5, height: type.baseHeight)
        .copyWith(color: isTotal ? CustomColors.ink : CustomColors.ink3);
    final vStyle = isTotal
        ? type
              .displayFont(
                size: 24,
                em: -0.02,
                height: type.baseHeight,
                tabular: true,
              )
              .copyWith(color: CustomColors.ink)
        : type
              .bodyFont(
                size: 14.5,
                weight: 500,
                height: type.baseHeight,
                tabular: true,
              )
              .copyWith(
                color: kind == KvKind.discount
                    ? CustomColors.ok
                    : CustomColors.ink,
              );
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: isTotal
          ? CrossAxisAlignment.baseline
          : CrossAxisAlignment.start,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(k, style: isTotal ? kStyle.weight(600) : kStyle),
        Gaps.x16,
        Flexible(
          child: DefaultTextStyle(
            style: vStyle,
            textAlign: TextAlign.end,
            child: child ?? Text(v!),
          ),
        ),
      ],
    );
    if (!isTotal) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: row,
      );
    }
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(top: 15, bottom: 7),
      child: CustomPaint(
        foregroundPainter: const _DashedTop(),
        child: Padding(padding: const EdgeInsets.only(top: 0), child: row),
      ),
    );
  }
}

/// `border-top: 1px dashed`.
class _DashedTop extends CustomPainter {
  const _DashedTop();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = CustomColors.line2
      ..strokeWidth = 1;
    const y = -14.5;
    for (double x = 0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(x + 3, y), p);
    }
  }

  @override
  bool shouldRepaint(_DashedTop old) => false;
}

/// A pressable area with the design's `.row:active` fill, for custom
/// content that behaves like a row.
class FillPress extends StatefulWidget {
  const FillPress({
    super.key,
    required this.child,
    required this.onTap,
    this.fill = CustomColors.paper2,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color fill;

  @override
  State<FillPress> createState() => _FillPressState();
}

class _FillPressState extends State<FillPress> {
  bool _down = false;

  void _press(bool d) {
    if (_down != d) setState(() => _down = d);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => _press(true),
    onTapUp: (_) => _press(false),
    onTapCancel: () => _press(false),
    onTap: widget.onTap,
    child: ColoredBox(
      color: _down ? widget.fill : const Color(0x00000000),
      child: widget.child,
    ),
  );
}

/// Directional padding at the gutter: `.pad`.
class Pad extends StatelessWidget {
  const Pad({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: kGutter),
    child: child,
  );
}

/// `.mono` shorthand for a raw number string in a style.
Text monoText(String text, TextStyle style) =>
    Text(text, style: CustomTextStyles.tabular(style));
