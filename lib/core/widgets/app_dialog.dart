import 'dart:ui';

import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/custom_colors.dart';
import 'buttons.dart';
import 'icons.dart';
import 'press_scale.dart';

/// A centred alert, as Tam Elite's `CustomAlertDialog`: a blurred
/// backdrop, a card that eases in with a slight scale, a glowing icon
/// badge, a centred title and message, and full-width stacked actions
/// (confirm on top, cancel below; the same order on iOS and Android).
/// [destructive] turns the badge and the confirm button red. Resolves
/// true only when confirmed.
Future<bool> showAppDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  AppIcon? icon,
  bool destructive = false,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: CustomColors.night.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => _DialogCard(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel ?? context.l10n.cancel,
      icon: icon,
      destructive: destructive,
    ),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 6 * animation.value,
          sigmaY: 6 * animation.value,
        ),
        child: FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
  return result ?? false;
}

class _DialogCard extends StatelessWidget {
  const _DialogCard({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.icon,
    required this.destructive,
  });

  final String title, message, confirmLabel, cancelLabel;
  final AppIcon? icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final tone = destructive ? CustomColors.err : CustomColors.goldInk;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: CustomColors.card,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: CustomColors.night.withValues(alpha: 0.28),
                        blurRadius: 40,
                        spreadRadius: -10,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (icon != null) ...[
                        Center(
                          child: _Badge(tone: tone, icon: icon!),
                        ),
                        const SizedBox(height: 18),
                      ],
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: type.h3.copyWith(color: CustomColors.ink),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: type.small.copyWith(color: CustomColors.ink2),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        block: true,
                        label: confirmLabel,
                        variant: destructive
                            ? ButtonVariant.danger
                            : ButtonVariant.ink,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        block: true,
                        label: cancelLabel,
                        variant: ButtonVariant.soft,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: 12,
                  end: 12,
                  child: Semantics(
                    button: true,
                    label: context.l10n.close,
                    child: PressScale(
                      onTap: () => Navigator.of(context).pop(false),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: CustomColors.paper2,
                          shape: BoxShape.circle,
                        ),
                        child: const Ic(
                          AppIcon.close,
                          size: 16,
                          color: CustomColors.ink,
                        ),
                      ),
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

/// A soft halo around a tinted disc holding the icon.
class _Badge extends StatelessWidget {
  const _Badge({required this.tone, required this.icon});

  final Color tone;
  final AppIcon icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: tone.withValues(alpha: 0.07),
    ),
    alignment: Alignment.center,
    child: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tone.withValues(alpha: 0.14),
        border: Border.all(color: tone.withValues(alpha: 0.22)),
      ),
      alignment: Alignment.center,
      child: Ic(icon, size: 26, color: tone),
    ),
  );
}
