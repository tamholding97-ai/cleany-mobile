import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/surfaces.dart';
import 'catalog_paint.dart';

/// `.bk-label`.
class BkLabel extends StatelessWidget {
  const BkLabel(this.text, {super.key, this.trail});

  final String text;
  final Widget? trail;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              text,
              style: type.bodyFont(
                size: 15,
                weight: 650,
                color: CustomColors.ink,
              ),
            ),
          ),
          if (trail != null) ...[const SizedBox(width: 12), trail!],
        ],
      ),
    );
  }
}

/// `.sr-row`: a Search result.
class SrRow extends StatelessWidget {
  const SrRow({
    super.key,
    required this.icon,
    this.tint,
    required this.title,
    this.sub,
    required this.onOpen,
  });

  final String icon;
  final Color? tint;
  final String title;
  final String? sub;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final t = tint ?? const Color(0xFFB38446);
    return Semantics(
      button: true,
      child: FillPress(
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            child: Row(
              children: [
                CssBox(
                  width: 38,
                  height: 38,
                  radius: BorderRadius.circular(12),
                  color: cssMix(t, 12, CustomColors.card),
                  alignment: Alignment.center,
                  child: icon == 'sparkle'
                      ? const Sparkle(size: 17)
                      : Ic(
                          AppIcon.fromName(icon) ?? AppIcon.sparkle,
                          size: 19,
                          color: tint ?? CustomColors.goldInk,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: type.rowTitle),
                      if (sub != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(sub!, style: type.rowSub),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Ic(
                  AppIcon.chev,
                  size: 16,
                  color: CustomColors.ink4,
                  flip: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
