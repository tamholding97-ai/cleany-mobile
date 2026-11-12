import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/custom_colors.dart';
import 'icons.dart';

/// Full-screen blocking loader, shown/hidden by
/// `core/services/screen_loader_service.dart`. Prefer a widget-local
/// `AppButton(loading: state.isLoading)` where a button already exists.
///
/// The backdrop of a sheet with the sparkle turning over it; it fades in
/// after a short delay, so quick actions never flash it.
class AppLoadingOverlay extends StatefulWidget {
  const AppLoadingOverlay({super.key});

  /// How long an action runs before the loader appears.
  static const appearAfter = Duration(milliseconds: 150);

  @override
  State<AppLoadingOverlay> createState() => _AppLoadingOverlayState();
}

class _AppLoadingOverlayState extends State<AppLoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(AppLoadingOverlay.appearAfter, () {
      if (mounted) _fade.forward();
    });
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Blocks every tap underneath from the very first frame, even
          // before the loader has faded in.
          const ModalBarrier(dismissible: false),
          FadeTransition(
            opacity: _fade,
            child: const ColoredBox(
              color: Color(0x6B17120E),
              child: Center(child: Spinner(size: 34, color: CustomColors.gold)),
            ),
          ),
        ],
      ),
    );
  }
}
