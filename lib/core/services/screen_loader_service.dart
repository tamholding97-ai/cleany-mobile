import 'package:flutter/material.dart';

import '../widgets/app_loading_overlay.dart';

/// Shows/hides a full-screen blocking loading overlay from anywhere —
/// including a ViewModel, which has no `BuildContext` of its own — via a
/// global [navigatorKey] (wired into `GoRouter(navigatorKey:)` in
/// `app/router/app_router.dart`) rather than a widget-tree lookup.
///
/// Prefer `AsyncValue.isLoading` feeding a button's `loading:` prop for
/// the common case (see `AppButton`) — this is for actions with no
/// natural loading target, opted into per call via
/// `runAction(showScreenLoader: true)` (`core/riverpod/async_action_mixin.dart`).
class ScreenLoaderService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  OverlayEntry? _entry;

  void show() {
    if (_entry != null) return; // already showing
    OverlayState? overlay;
    try {
      // The outermost overlay — over the whole window, as dialogs are: on
      // a computer the pages' own one is only the box beside the sidebar.
      // None above the pages (a phone): theirs is the whole screen.
      final context = navigatorKey.currentContext;
      overlay =
          (context == null
              ? null
              : Overlay.maybeOf(context, rootOverlay: true)) ??
          navigatorKey.currentState?.overlay;
    } catch (_) {
      // No Flutter binding at all (e.g. a pure-Dart ViewModel unit test) —
      // nothing to show into.
      return;
    }
    if (overlay == null) return;
    final entry = OverlayEntry(builder: (_) => const AppLoadingOverlay());
    _entry = entry;
    overlay.insert(entry);
  }

  void hide() {
    _entry?.remove();
    _entry = null;
  }
}
