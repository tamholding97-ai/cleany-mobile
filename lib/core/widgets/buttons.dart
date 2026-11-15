import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/custom_text_styles.dart';
import '../theme/design_tokens.dart';
import 'icons.dart';
import 'press_scale.dart';

enum ButtonVariant { gold, ink, ghost, soft, danger }

/// `lg` is the prototype's default (no size class).
enum ButtonSize { lg, md, sm }

/// The prototype's `Button`.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.label,
    this.child,
    this.variant = ButtonVariant.gold,
    this.size = ButtonSize.lg,
    this.block = false,
    this.icon,
    this.iconEnd,
    this.loading = false,
    this.onDark = false,
    required this.onPressed,
  });

  final String? label;

  /// Instead of [label], for a label with a sparkle inside it.
  final Widget? child;
  final ButtonVariant variant;
  final ButtonSize size;

  /// `btn-block`: the full width.
  final bool block;
  final AppIcon? icon;
  final AppIcon? iconEnd;
  final bool loading;

  /// `.btn-ghost.on-dark`.
  final bool onDark;

  /// Null shows it disabled.
  final VoidCallback? onPressed;

  double get _height => switch (size) {
    ButtonSize.lg => 54,
    ButtonSize.md => 46,
    ButtonSize.sm => 38,
  };
  double get _padding => switch (size) {
    ButtonSize.lg => 24,
    ButtonSize.md => 20,
    ButtonSize.sm => 16,
  };
  double get _fontSize => switch (size) {
    ButtonSize.lg => 16,
    ButtonSize.md => 15,
    ButtonSize.sm => 14,
  };
  double get _gap => size == ButtonSize.sm ? 6 : 10;
  double get _iconSize => size == ButtonSize.sm ? 17 : 20;

  @override
  Widget build(BuildContext context) {
    var (
      Color? fill,
      Gradient? gradient,
      Color fg,
      List<CssShadow> shadows,
    ) = switch (variant) {
      ButtonVariant.gold => (
        null,
        CustomColors.champBtn,
        const Color(0xFF22180F),
        _goldShadows,
      ),
      ButtonVariant.ink => (
        CustomColors.ink,
        null,
        CustomColors.paper,
        _inkShadows,
      ),
      ButtonVariant.ghost => (
        null,
        null,
        onDark ? CustomColors.nightFg : CustomColors.ink,
        onDark ? _ghostOnDark : _ghost,
      ),
      ButtonVariant.soft => (
        CustomColors.paper2,
        null,
        CustomColors.ink,
        const <CssShadow>[],
      ),
      ButtonVariant.danger => (
        CustomColors.errSoft,
        null,
        CustomColors.err,
        const <CssShadow>[],
      ),
    };

    // Disabled: a flat, readable paper button (not the faded gold, whose
    // label fell under 2:1 and hid what to do).
    final off = onPressed == null && !loading && !onDark;
    if (off) {
      fill = CustomColors.paper3;
      gradient = null;
      fg = CustomColors.ink3;
      shadows = const <CssShadow>[];
    }
    final style = context.type
        .bodyFont(size: _fontSize, weight: 600, em: -0.005)
        .copyWith(color: fg);
    final text = child != null || label != null
        ? DefaultTextStyle(
            style: style,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            child: child ?? Text(label!),
          )
        : null;
    final content = IconTheme(
      data: IconThemeData(size: _iconSize, color: fg),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) Ic(icon!),
          if (icon != null && text != null) SizedBox(width: _gap),
          ?text,
          if (iconEnd != null && text != null) SizedBox(width: _gap),
          if (iconEnd != null)
            Ic(
              iconEnd!,
              flip: iconEnd == AppIcon.arrow || iconEnd == AppIcon.chev,
            ),
        ],
      ),
    );

    final disabled = onPressed == null;
    final body = CssBox(
      height: _height,
      color: fill,
      gradient: gradient,
      radius: const BorderRadius.all(Radius.circular(Radii.pill)),
      shadows: shadows,
      clip: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _padding),
            child: Visibility(
              visible: !loading,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              // A long label on a narrow phone shrinks to fit.
              child: FittedBox(fit: BoxFit.scaleDown, child: content),
            ),
          ),
          if (variant == ButtonVariant.gold && !off)
            const Positioned.fill(child: _Sheen()),
          if (loading)
            Spinner(
              size: 22,
              color:
                  variant == ButtonVariant.gold ||
                      variant == ButtonVariant.soft ||
                      variant == ButtonVariant.ghost
                  ? const Color(0xFF2A1E12)
                  : const Color(0xFFF1DFB8),
            ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: !disabled,
      child: AnimatedOpacity(
        opacity: disabled && !off ? 0.42 : 1,
        duration: const Duration(milliseconds: 200),
        child: PressScale(
          scale: 0.975,
          duration: const Duration(milliseconds: 160),
          curve: Motion.ease,
          onTap: disabled || loading ? null : onPressed,
          child: block ? SizedBox(width: double.infinity, child: body) : body,
        ),
      ),
    );
  }

  static const _goldShadows = [
    CssShadow(y: 1, color: Color(0x8CFFFFFF), inset: true),
    CssShadow(y: -1, color: Color(0x40785828), inset: true),
    CssShadow(y: 10, blur: 26, spread: -12, color: Color(0xE694713E)),
  ];
  static const _inkShadows = [
    CssShadow(y: 10, blur: 24, spread: -14, color: Color(0xE617120E)),
  ];
  static const _ghost = [CssShadow.line(CustomColors.line2)];
  static const _ghostOnDark = [CssShadow.line(Color(0x47F1E9DC))];
}

/// `.btn-gold::after`: the sheen, every 5.5s after the first 1.2s.
class _Sheen extends StatefulWidget {
  const _Sheen();

  @override
  State<_Sheen> createState() => _SheenState();
}

class _SheenState extends State<_Sheen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted && !_c.isAnimating) _c.repeat();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          if (t <= 0.7) return const SizedBox.shrink();
          final p = Motion.easeIo.transform((t - 0.7) / 0.3);
          return FractionalTranslation(
            translation: Offset(-1.2 + 2.4 * p, 0),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: CssLinearGradient(
                  angle: 100,
                  colors: [
                    Color(0x00FFFFFF),
                    Color(0x8CFFFFFF),
                    Color(0x00FFFFFF),
                  ],
                  stops: [0.3, 0.48, 0.66],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

enum IconButtonVariant { plain, glass, soft, onDark }

/// The prototype's `IconButton`: 40 round, `.92` when pressed. [children]
/// are badges laid over the corner.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.variant = IconButtonVariant.plain,
    this.flip = false,
    this.size = 40,
    this.iconSize = 22,
    this.color,
    this.children = const [],
    required this.onPressed,
  });

  final AppIcon icon;
  final String label;
  final IconButtonVariant variant;
  final bool flip;
  final double size, iconSize;
  final Color? color;
  final List<Widget> children;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(Radii.pill));
    final fg =
        color ??
        (variant == IconButtonVariant.onDark
            ? CustomColors.nightFg
            : CustomColors.ink);
    final (Color? fill, List<CssShadow> shadows) = switch (variant) {
      IconButtonVariant.plain => (null, const <CssShadow>[]),
      IconButtonVariant.soft => (CustomColors.paper2, const <CssShadow>[]),
      IconButtonVariant.onDark => (
        const Color(0x17F1E9DC),
        const <CssShadow>[],
      ),
      IconButtonVariant.glass => (
        const Color(0xC7FAF7F2),
        const [CssShadow(y: 2, blur: 10, spread: -4, color: Color(0x4D17120E))],
      ),
    };
    Widget body = CssBox(
      width: size,
      height: size,
      color: fill,
      radius: radius,
      shadows: shadows,
      alignment: Alignment.center,
      child: Ic(icon, size: iconSize, color: fg, flip: flip),
    );
    if (variant == IconButtonVariant.glass) {
      body = Glass(blur: 14, saturate: 1.6, radius: radius, child: body);
    }
    return PressScale(
      scale: 0.92,
      onTap: onPressed,
      haptic: false,
      semanticLabel: label,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(clipBehavior: Clip.none, children: [body, ...children]),
      ),
    );
  }
}

/// `.link-btn`.
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    this.iconEnd,
    this.flipIcon = true,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
    this.gap = 4,
    required this.onPressed,
  });

  final String label;
  final AppIcon? iconEnd;
  final bool flipIcon;

  /// `.ink`, `.danger`, or a screen's own: gold by default.
  final Color? color;
  final double? fontSize, fontWeight;
  final EdgeInsetsGeometry padding;
  final double gap;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    var style = context.type.linkBtn;
    if (fontSize != null) style = style.size(fontSize!);
    if (fontWeight != null) style = style.weight(fontWeight!);
    if (color != null) style = style.copyWith(color: color);
    return PressScale(
      scale: 1,
      haptic: false,
      onTap: onPressed,
      child: Padding(
        padding: padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: style, maxLines: 1, softWrap: false),
            if (iconEnd != null) ...[
              SizedBox(width: gap),
              Ic(
                iconEnd!,
                size: style.fontSize,
                color: style.color,
                flip: flipIcon,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
