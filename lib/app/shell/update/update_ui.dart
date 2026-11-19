import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/custom_colors.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/utils/safe_launch.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/icons.dart';
import '../../../core/widgets/sheets.dart';
import '../../providers/app_version_provider.dart';

// The update screens (after TAM Elite's `app_update`, in Cleany's design):
// the forced "Update required" page and the optional update sheet share
// the emblem, the version pill and the benefits card.

/// The Cleany wordmark on a night tile inside fine champagne halo rings,
/// with a gold "download" badge at its corner.
class UpdateEmblem extends StatelessWidget {
  const UpdateEmblem({super.key, this.size = 188});

  /// The outer ring's width; the rest scales with it.
  final double size;

  @override
  Widget build(BuildContext context) {
    final k = size / 188;
    final tile = 92 * k;
    final badge = 32 * k;
    Widget ring(double d, double alpha) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: CustomColors.gold.withValues(alpha: alpha)),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    CustomColors.white.withValues(alpha: 0.9),
                    CustomColors.goldSoft.withValues(alpha: 0.45),
                    CustomColors.goldSoft.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.55, 1],
                ),
              ),
            ),
            ring(size, 0.22),
            ring(150 * k, 0.38),
            ring(118 * k, 0.55),
            Container(
              width: tile,
              height: tile,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: CustomColors.night,
                borderRadius: BorderRadius.circular(26 * k),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x6619130F),
                    blurRadius: 34,
                    offset: Offset(0, 16),
                    spreadRadius: -12,
                  ),
                ],
              ),
              child: Logo(height: 22 * k),
            ),
            PositionedDirectional(
              end: (size - tile - badge) / 2,
              bottom: (size - tile - badge) / 2,
              child: Container(
                width: badge,
                height: badge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [CustomColors.gold, CustomColors.goldInk],
                  ),
                  border: Border.all(color: CustomColors.paper, width: 2.5),
                ),
                child: Icon(
                  Icons.arrow_downward_rounded,
                  size: 16 * k,
                  color: CustomColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "NEW VERSION · v1.0.6" in a fine champagne pill.
class UpdateEyebrow extends StatelessWidget {
  const UpdateEyebrow({super.key, required this.label, this.version});

  final String label;
  final String? version;

  @override
  Widget build(BuildContext context) {
    // Spaced capitals in English; Arabic letters stay joined.
    final latin = !context.isRtl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: CustomColors.card,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: CustomColors.goldLine),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Sparkle(size: 12),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              [
                latin ? label.toUpperCase() : label,
                if (version case final v?) 'v$v',
              ].join(' · '),
              textAlign: TextAlign.center,
              style: context.type.tiny.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: latin ? 1.4 : 0,
                color: CustomColors.goldInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the update brings, on a card.
class UpdateBenefits extends StatelessWidget {
  const UpdateBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (AppIcon.calCheck, l.updateBenefitBooking),
      (AppIcon.lightning, l.updateBenefitSpeed),
      (AppIcon.shield, l.updateBenefitSecurity),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: CustomColors.card,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: CustomColors.line),
      ),
      child: Column(
        children: [
          for (final (i, (icon, label)) in items.indexed) ...[
            if (i > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 48,
                color: CustomColors.line,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: CustomColors.goldSoft,
                    ),
                    child: Ic(icon, size: 17, color: CustomColors.goldInk),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: context.type.rowTitle.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Ic(AppIcon.check, size: 18, color: CustomColors.ok),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Covers the whole app while this build is below the minimum version:
/// there's no way past it except updating.
class UpdateRequiredPage extends StatelessWidget {
  const UpdateRequiredPage({super.key, required this.status});

  final AppVersionStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final storeUrl = status.storeUrl;
    final message = status.message;
    return PopScope(
      canPop: false,
      child: Material(
        color: CustomColors.paper,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: IntrinsicHeight(
                      child: _Entrance(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(),
                            const SizedBox(height: 40),
                            const Center(child: UpdateEmblem()),
                            Gaps.y24,
                            Center(
                              child: UpdateEyebrow(
                                label: l.updateEyebrow,
                                version: status.latestVersion,
                              ),
                            ),
                            Gaps.y12,
                            Text(
                              l.updateRequiredT,
                              textAlign: TextAlign.center,
                              style: type.h1,
                            ),
                            Gaps.y8,
                            Text(
                              (message?.isNotEmpty ?? false)
                                  ? message!
                                  : l.updateRequiredB,
                              textAlign: TextAlign.center,
                              style: type.body.copyWith(
                                color: CustomColors.ink2,
                              ),
                            ),
                            Gaps.y24,
                            const UpdateBenefits(),
                            const Spacer(),
                            Gaps.y24,
                            AppButton(
                              block: true,
                              variant: ButtonVariant.ink,
                              label: l.updateNow,
                              // Nowhere to send them until the server says.
                              onPressed: storeUrl == null
                                  ? null
                                  : () => safeLaunch(storeUrl),
                            ),
                            Gaps.y12,
                            Text(
                              l.updateFreeNote,
                              textAlign: TextAlign.center,
                              style: type.small.copyWith(
                                color: CustomColors.ink3,
                              ),
                            ),
                            Gaps.y20,
                          ],
                        ),
                      ),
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

/// A newer version is out but this one still works: Update / Later.
Future<void> showOptionalUpdate(BuildContext context, AppVersionStatus status) {
  final storeUrl = status.storeUrl;
  if (storeUrl == null) return Future.value();
  return showSheet<void>(
    context,
    label: context.l10n.updateT,
    builder: (context, close) =>
        OptionalUpdateSheet(status: status, onClose: close),
  );
}

class OptionalUpdateSheet extends StatelessWidget {
  const OptionalUpdateSheet({
    super.key,
    required this.status,
    required this.onClose,
  });

  final AppVersionStatus status;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final message = status.message;
    return SheetBody(
      children: [
        const Center(child: UpdateEmblem(size: 140)),
        Gaps.y14,
        Center(
          child: UpdateEyebrow(
            label: l.updateEyebrow,
            version: status.latestVersion,
          ),
        ),
        Gaps.y12,
        Text(l.updateT, textAlign: TextAlign.center, style: type.h2),
        Gaps.y8,
        Text(
          (message?.isNotEmpty ?? false) ? message! : l.updateAvailableB,
          textAlign: TextAlign.center,
          style: type.body.copyWith(color: CustomColors.ink2),
        ),
        Gaps.y20,
        AppButton(
          block: true,
          variant: ButtonVariant.ink,
          label: l.updateNow,
          onPressed: () {
            onClose();
            safeLaunch(status.storeUrl);
          },
        ),
        Gaps.y10,
        AppButton(
          block: true,
          variant: ButtonVariant.soft,
          label: l.updateLater,
          onPressed: onClose,
        ),
      ],
    );
  }
}

/// Fades the page in, rising a little — once, so it settles.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Over the whole app (MaterialApp's builder, above every route and
/// sheet): the "Update required" page once [forced] is set.
class ForceUpdateLayer extends StatelessWidget {
  const ForceUpdateLayer({
    super.key,
    required this.forced,
    required this.child,
  });

  final AppVersionStatus? forced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = forced;
    return Stack(
      children: [
        // The app below can't take a tap or be read out.
        Positioned.fill(
          child: ExcludeSemantics(
            excluding: f != null,
            child: AbsorbPointer(absorbing: f != null, child: child),
          ),
        ),
        if (f != null) Positioned.fill(child: UpdateRequiredPage(status: f)),
      ],
    );
  }
}
