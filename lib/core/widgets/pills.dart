import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/custom_text_styles.dart';
import '../theme/design_tokens.dart';
import '../utils/haptics.dart';
import '../utils/i18n.dart';
import 'icons.dart';
import 'press_scale.dart';

const _pillR = BorderRadius.all(Radius.circular(Radii.pill));

(Color bg, Color fg) _statusTone(String status) => switch (status) {
  'pending' => (CustomColors.warnSoft, CustomColors.warn),
  'confirmed' => (CustomColors.goldSoft, CustomColors.goldInk),
  'assigned' => (CustomColors.infoSoft, CustomColors.info),
  'in_progress' => (CustomColors.okSoft, CustomColors.ok),
  'completed' => (CustomColors.paper3, CustomColors.ink2),
  'cancelled' || 'unable' => (CustomColors.errSoft, CustomColors.err),
  'received' => (CustomColors.warnSoft, CustomColors.warn),
  'reviewing' ||
  'visit_approval' ||
  'visit_approved' ||
  'visit_scheduled' ||
  'inspected' => (CustomColors.infoSoft, CustomColors.info),
  'quote_sent' => (CustomColors.goldSoft, CustomColors.goldInk),
  'quote_accepted' => (CustomColors.okSoft, CustomColors.ok),
  'quote_declined' => (CustomColors.paper3, CustomColors.ink3),
  _ => (CustomColors.paper2, CustomColors.ink2),
};

(Color bg, Color fg) _payTone(String status) => switch (status) {
  'paid' || 'collected' => (CustomColors.okSoft, CustomColors.ok),
  'due' => (CustomColors.warnSoft, CustomColors.warn),
  'outstanding' => (CustomColors.errSoft, CustomColors.err),
  'refund_pending' ||
  'partially_refunded' ||
  'refunded' => (CustomColors.infoSoft, CustomColors.info),
  'void' => (CustomColors.paper3, CustomColors.ink3),
  _ => (CustomColors.paper2, CustomColors.ink2),
};

/// `.pill`.
class AppPill extends StatelessWidget {
  const AppPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.dot = false,
    this.live = false,
    this.ring,
  });

  final String label;
  final Color background, foreground;
  final bool dot, live;

  /// `inset 0 0 0 1px`, as on a quotation that's been sent.
  final Color? ring;

  @override
  Widget build(BuildContext context) => CssBox(
    height: 26,
    color: background,
    radius: _pillR,
    shadows: [if (ring != null) CssShadow.line(ring!)],
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: _ShrinkToFit(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[_Dot(color: foreground, live: live), Gaps.x6],
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: context.type
                .bodyFont(
                  size: 12.5,
                  weight: 600,
                  height: context.type.baseHeight,
                )
                .copyWith(color: foreground),
          ),
        ],
      ),
    ),
  );
}

/// On a narrow phone a pill or chip scales down rather than overflowing;
/// at its natural size otherwise.
class _ShrinkToFit extends StatelessWidget {
  const _ShrinkToFit({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    widthFactor: 1,
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}

/// `.pill .dot`, pulsing when `live`.
class _Dot extends StatefulWidget {
  const _Dot({required this.color, required this.live});

  final Color color;
  final bool live;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.live) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = CssBox(
      width: 6,
      height: 6,
      color: widget.color,
      radius: _pillR,
    );
    if (!widget.live) return dot;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        // `pulse-dot`, ease-in-out over each half.
        final t = _c.value;
        final p = Curves.easeInOut.transform(t < 0.5 ? t * 2 : 2 - t * 2);
        final spread = 5 * p;
        return CustomPaint(
          painter: CssShadowPainter(
            [
              CssShadow(
                spread: spread,
                color: widget.color.withValues(alpha: 1 - p),
              ),
            ],
            _pillR,
            outerOnly: true,
          ),
          child: Opacity(opacity: 1 - 0.5 * p, child: dot),
        );
      },
    );
  }
}

/// The prototype's `StatusPill`: `status` as in the API (`in_progress`).
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.status,
    this.live = false,
    this.label,
  });

  final String status;
  final bool live;

  /// The server's own name for a status the app doesn't know.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _statusTone(status);
    return AppPill(
      label: label ?? context.t('st_$status'),
      background: bg,
      foreground: fg,
      dot: true,
      live: live || status == 'in_progress',
      ring: status == 'quote_sent' ? CustomColors.goldLine : null,
    );
  }
}

/// The prototype's `PayPill`.
class PayPill extends StatelessWidget {
  const PayPill({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _payTone(status);
    return AppPill(
      label: context.t('pay_$status'),
      background: bg,
      foreground: fg,
    );
  }
}

/// The prototype's `Money`: tabular, set apart from the sentence around it
/// (`<bdi>`), so `QAR 1,250` never reorders inside Arabic.
class Money extends StatelessWidget {
  const Money(this.value, {super.key, this.exact = false, this.style});

  final num value;
  final bool exact;

  /// Default: the surrounding text style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    return Text(
      context.fmt.money(value, exact: exact),
      style: CustomTextStyles.tabular(base),
      maxLines: 1,
      softWrap: false,
    );
  }
}

/// `AnimatedMoney`: counts up over 420ms with a cubic ease-out.
class AnimatedMoney extends StatelessWidget {
  const AnimatedMoney(this.value, {super.key, this.exact = false, this.style});

  final num value;
  final bool exact;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value.toDouble()),
    duration: const Duration(milliseconds: 420),
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => Money(
      (v * 100).round() / 100,
      exact: exact || value != value.roundToDouble(),
      style: style,
    ),
  );
}

/// `.chip`; [add] is `.chip.add`.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.on = false,
    this.icon,
    this.add = false,
    this.compact = false,
    this.onTap,
  });

  final String label;
  final bool on;
  final AppIcon? icon;
  final bool add;

  /// `.cat-block-types .chip`: 32 high, 13px.
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fg = on
        ? CustomColors.paper
        : add
        ? CustomColors.goldInk
        : CustomColors.ink;
    final bg = on
        ? CustomColors.ink
        : add
        ? const Color(0x00FFFDFA)
        : CustomColors.card;
    return Semantics(
      selected: on,
      child: PressScale(
        scale: 0.96,
        haptic: false,
        onTap: () {
          Haptics.select();
          onTap?.call();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: compact ? 32 : 36,
          padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: _pillR,
            border: on
                ? null
                : Border.all(
                    color: add ? CustomColors.goldLine : CustomColors.line2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
          ),
          child: _ShrinkToFit(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Ic(icon!, size: 16, color: fg), Gaps.x6],
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: type
                      .bodyFont(
                        size: compact ? 13 : 14,
                        weight: 500,
                        // Chrome sets this text about 1% tighter; at 13px that
                        // decides whether two chips share a row.
                        em: compact && !context.isRtl ? -0.012 : 0,
                        height: type.baseHeight,
                      )
                      .copyWith(color: fg),
                  child: Text(label, maxLines: 1, softWrap: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `.chips` / `.chips.scroll-x`. Scrolling chips run past the gutter to
/// the screen's edges and need [bleed] when already inside a padded block.
class ChipsRow extends StatelessWidget {
  const ChipsRow({
    super.key,
    required this.children,
    this.scroll = false,
    this.bleed = true,
  });

  final List<Widget> children;
  final bool scroll;
  final bool bleed;

  @override
  Widget build(BuildContext context) {
    if (!scroll) {
      return Wrap(spacing: 8, runSpacing: 8, children: children);
    }
    final view = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: kGutter),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Gaps.x8,
            children[i],
          ],
        ],
      ),
    );
    return bleed
        ? Transform.translate(
            offset: Offset.zero,
            child: OverflowBox(
              alignment: Alignment.center,
              maxWidth: MediaQuery.sizeOf(context).width,
              child: view,
            ),
          )
        : view;
  }
}

class SegOption<T> {
  const SegOption({required this.value, required this.label, this.count});

  final T value;
  final String label;
  final int? count;
}

/// The prototype's `Seg`: equal columns, a sliding card behind the current.
class Seg<T> extends StatelessWidget {
  const Seg({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.dark = false,
  });

  final List<SegOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final idx = options
        .indexWhere((o) => o.value == value)
        .clamp(0, options.length);
    return CssBox(
      color: dark ? const Color(0x14F1E9DC) : CustomColors.paper2,
      radius: _pillR,
      shadows: [
        CssShadow.line(dark ? CustomColors.nightLine : CustomColors.line),
      ],
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: 38,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth / options.length;
            return Stack(
              fit: StackFit.expand,
              children: [
                AnimatedPositionedDirectional(
                  duration: const Duration(milliseconds: 350),
                  curve: Motion.spring,
                  top: 0,
                  bottom: 0,
                  start: idx * w,
                  width: w,
                  child: CssBox(
                    color: dark ? null : CustomColors.card,
                    gradient: dark ? CustomColors.champBtn : null,
                    radius: _pillR,
                    shadows: const [
                      CssShadow(y: 1, blur: 2, color: Color(0x1A1E1914)),
                      CssShadow(
                        y: 4,
                        blur: 12,
                        spread: -4,
                        color: Color(0x2E1E1914),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    for (final o in options)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Haptics.select();
                            onChanged(o.value);
                          },
                          child: _ShrinkToFit(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 250),
                                  style: type
                                      .bodyFont(
                                        size: 14,
                                        weight: 600,
                                        height: type.baseHeight,
                                      )
                                      .copyWith(
                                        color: o.value == value
                                            ? CustomColors.ink
                                            : (dark
                                                  ? CustomColors.nightFg2
                                                  : CustomColors.ink3),
                                      ),
                                  child: Text(
                                    o.label,
                                    maxLines: 1,
                                    softWrap: false,
                                  ),
                                ),
                                if (o.count != null && o.count != 0) ...[
                                  Gaps.x6,
                                  _SegCount(o.count!),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SegCount extends StatelessWidget {
  const _SegCount(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => CssBox(
    constraints: const BoxConstraints(minWidth: 18),
    height: 18,
    color: CustomColors.paper3,
    radius: const BorderRadius.all(Radius.circular(9)),
    padding: const EdgeInsets.symmetric(horizontal: 5),
    alignment: Alignment.center,
    child: Text(
      '$count',
      style: context.type
          .bodyFont(size: 11.5, weight: 600)
          .copyWith(color: CustomColors.ink2),
    ),
  );
}
