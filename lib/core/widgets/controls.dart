import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import '../utils/haptics.dart';
import 'icons.dart';
import 'press_scale.dart';

const _round = BorderRadius.all(Radius.circular(Radii.pill));

/// The prototype's `Toggle`.
class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.on,
    required this.onChanged,
    this.disabled = false,
    this.label,
  });

  final bool on;
  final ValueChanged<bool> onChanged;
  final bool disabled;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final dir = context.isRtl ? -1.0 : 1.0;
    return Semantics(
      toggled: on,
      label: label,
      enabled: !disabled,
      child: Opacity(
        opacity: disabled ? 0.55 : 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: disabled
              ? null
              : () {
                  Haptics.select();
                  onChanged(!on);
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Motion.cssEase,
            width: 50,
            height: 30,
            decoration: BoxDecoration(
              color: on ? const Color(0xFFB8925A) : CustomColors.paper3,
              borderRadius: _round,
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 3,
                  top: 3,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: on ? 20.0 * dir : 0.0),
                    duration: const Duration(milliseconds: 300),
                    curve: Motion.spring,
                    builder: (context, x, child) =>
                        Transform.translate(offset: Offset(x, 0), child: child),
                    child: const CssBox(
                      width: 24,
                      height: 24,
                      color: CustomColors.white,
                      radius: _round,
                      shadows: [
                        CssShadow(y: 2, blur: 6, color: Color(0x401E1914)),
                      ],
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

/// The prototype's `RadioCard`.
class RadioCard extends StatelessWidget {
  const RadioCard({
    super.key,
    required this.on,
    required this.onTap,
    this.icon,
    required this.title,
    this.sub,
    this.trail,
    this.child,
  });

  final bool on;
  final VoidCallback onTap;
  final AppIcon? icon;
  final String title;
  final String? sub;
  final Widget? trail;
  final Widget? child;

  static const _onShadow = [
    CssShadow.line(CustomColors.ink, 1.5),
    CssShadow(y: 8, blur: 22, spread: -14, color: Color(0x801E1914)),
  ];
  static const _offShadow = [CssShadow.line(CustomColors.line2)];

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CssBox(
          color: CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: on ? _onShadow : _offShadow,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (icon != null) ...[
                CssBox(
                  width: 42,
                  height: 42,
                  color: CustomColors.paper2,
                  radius: const BorderRadius.all(Radius.circular(13)),
                  alignment: Alignment.center,
                  child: Ic(icon!, size: 22, color: CustomColors.ink2),
                ),
                Gaps.x14,
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: type.rowTitle),
                    if (sub != null) Text(sub!, style: type.rowSub),
                    ?child,
                  ],
                ),
              ),
              if (trail != null) ...[Gaps.x14, trail!],
              Gaps.x14,
              TweenAnimationBuilder<double>(
                tween: Tween(end: on ? 7.0 : 1.5),
                duration: const Duration(milliseconds: 200),
                curve: Motion.cssEase,
                builder: (context, spread, _) => CssBox(
                  width: 22,
                  height: 22,
                  radius: _round,
                  shadows: [
                    CssShadow.line(
                      Color.lerp(
                        CustomColors.ink4,
                        CustomColors.ink,
                        ((spread - 1.5) / 5.5).clamp(0, 1),
                      )!,
                      spread,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The prototype's `Stepper`.
class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.label,
    this.sub,
  });

  final int value, min, max;
  final ValueChanged<int> onChanged;
  final String label;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _StepButton(
          icon: AppIcon.minus,
          label: l.decrease,
          enabled: value > min,
          onTap: () => onChanged(value - 1),
        ),
        Gaps.x12,
        Expanded(
          child: Column(
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: type
                    .displayFont(size: 30, weight: 650, em: -0.03, height: 1.05)
                    .copyWith(color: CustomColors.ink),
              ),
              if (sub != null)
                Text(
                  sub!,
                  textAlign: TextAlign.center,
                  style: type.bodyFont(
                    size: 13,
                    height: type.baseHeight,
                    color: CustomColors.ink3,
                  ),
                ),
            ],
          ),
        ),
        Gaps.x12,
        _StepButton(
          icon: AppIcon.plus,
          label: l.increase,
          enabled: value < max,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: enabled ? 1 : 0.35,
    duration: const Duration(milliseconds: 200),
    child: PressScale(
      scale: 0.9,
      haptic: false,
      semanticLabel: label,
      onTap: enabled ? onTap : null,
      child: CssBox(
        width: 48,
        height: 48,
        color: CustomColors.card,
        radius: _round,
        shadows: const [CssShadow.line(CustomColors.line2)],
        alignment: Alignment.center,
        child: Ic(icon, size: 22, color: CustomColors.ink),
      ),
    ),
  );
}

/// The prototype's `Stars`: filled up to [value], the rest greyed.
class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.size = 15});

  final num value;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.starsLabel(value),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++) ...[
          if (i > 1) const SizedBox(width: 2),
          Ic(
            AppIcon.star,
            size: size,
            color: i > value ? CustomColors.ink4 : const Color(0xFFC79A4C),
          ),
        ],
      ],
    ),
  );
}

/// The prototype's `StarPick`.
class StarPick extends StatelessWidget {
  const StarPick({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 1; i <= 5; i++) ...[
        if (i > 1) Gaps.x10,
        PressScale(
          scale: 0.85,
          duration: const Duration(milliseconds: 250),
          curve: Motion.spring,
          haptic: false,
          semanticLabel: context.l10n.starsLabel(i),
          onTap: () {
            Haptics.tap();
            onChanged(i);
          },
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(
              end: i <= value ? const Color(0xFFC99D50) : CustomColors.paper3,
            ),
            duration: const Duration(milliseconds: 200),
            builder: (context, color, _) => Icon(
              AppIcon.star.data,
              size: 40,
              color: color,
              shadows: i <= value
                  ? const [
                      // `drop-shadow(0 4px 10px ...)`: a sigma of 5.
                      Shadow(
                        offset: Offset(0, 4),
                        blurRadius: 7.8,
                        color: Color(0x73C99D50),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ],
    ],
  );
}
