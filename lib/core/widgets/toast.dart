import 'dart:async';

import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import '../network/network_exception.dart';
import '../utils/app_message.dart';
import '../utils/haptics.dart';
import 'icons.dart';

/// The top layer: over every page, sheet and dialog, in `MaterialApp.builder`.
/// Toasts and banners go here so a sheet is never in front of them.
class AppOverlayLayer extends StatelessWidget {
  const AppOverlayLayer({super.key, required this.child});

  final Widget child;

  static final GlobalKey<OverlayState> overlayKey = GlobalKey<OverlayState>();

  @override
  Widget build(BuildContext context) => Overlay(
    key: overlayKey,
    initialEntries: [OverlayEntry(builder: (_) => child, maintainState: true)],
  );
}

enum ToastType { success, error, warning, info }

/// Feedback after an action: a dark card at the bottom with a status
/// badge, a title (Done · Error · Heads up · Good to know), the message,
/// a close button and a bar that runs down while it's up (the same toast
/// as Tam Elite's `CustomToastMessage`, in Cleany's colours). One at a
/// time, gone after 4 s. Takes no [BuildContext], so a ViewModel can raise
/// one (through `ToastService`).
abstract final class AppToast {
  static OverlayEntry? _entry;

  /// How many toasts have been asked for, so a failed write's toast can
  /// give way to the one its screen shows ([errorUnlessShown]).
  static int _asked = 0;

  static const duration = Duration(seconds: 4);

  static void success(String text) => _show(text, ToastType.success);
  static void error(String text) => _show(text, ToastType.error);
  static void warning(String text) => _show(text, ToastType.warning);
  static void info(String text) => _show(text, ToastType.info);

  /// The prototype's `ui.toast(text, icon)`: the icon says which kind it
  /// is (`warning` an error, `alert` a warning, `info` …), any other icon
  /// a success that keeps its own icon.
  static void show(String text, {AppIcon icon = AppIcon.checkCircle}) {
    final type = switch (icon) {
      AppIcon.warning || AppIcon.xcircle => ToastType.error,
      AppIcon.alert => ToastType.warning,
      AppIcon.info || AppIcon.lock => ToastType.info,
      _ => ToastType.success,
    };
    _show(text, type, icon: icon);
  }

  /// A failed write's message (owner, 17 Nov: every failed write shows a
  /// toast), unless its screen shows a toast of its own right after: then
  /// only the screen's (no two toasts for one failure).
  static void errorUnlessShown(
    String text, {
    Duration wait = const Duration(milliseconds: 350),
  }) {
    final at = _asked;
    Timer(wait, () {
      if (_asked == at) error(text);
    });
  }

  /// [errorUnlessShown] for a failed call, in the words the screens use
  /// for it ([apiErrorText]): the same text as the screen's own message.
  static void failedUnlessShown(
    AppException e, {
    Duration wait = const Duration(milliseconds: 350),
  }) {
    final at = _asked;
    Timer(wait, () {
      if (_asked == at) {
        _show(e.message, ToastType.error, resolve: (c) => apiErrorText(c, e));
      }
    });
  }

  static void _show(
    String text,
    ToastType type, {
    AppIcon? icon,
    String Function(BuildContext context)? resolve,
  }) {
    _asked++;
    OverlayState? overlay;
    try {
      overlay = AppOverlayLayer.overlayKey.currentState;
    } catch (_) {
      return; // No Flutter binding at all (a pure-Dart unit test).
    }
    if (overlay == null) return;
    _entry?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _Toast(
        key: UniqueKey(),
        text: resolve?.call(context) ?? localizedAppMessage(context, text),
        type: type,
        icon: icon,
        onDone: () {
          if (identical(_entry, entry)) _entry = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }
}

class _Toast extends StatefulWidget {
  const _Toast({
    super.key,
    required this.text,
    required this.type,
    required this.onDone,
    this.icon,
  });

  final String text;
  final ToastType type;
  final AppIcon? icon;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
    reverseDuration: const Duration(milliseconds: 250),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _c.forward();
    _timer = Timer(AppToast.duration, _close);
  }

  Future<void> _close() async {
    _timer?.cancel();
    if (!mounted) return;
    await _c.reverse();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final l = context.l10n;
    final type = context.type;
    final (color, icon, title) = switch (widget.type) {
      ToastType.success => (
        CustomColors.ok,
        AppIcon.checkBold,
        l.toastSuccessTitle,
      ),
      ToastType.error => (CustomColors.err, AppIcon.warning, l.toastErrorTitle),
      ToastType.warning => (
        CustomColors.warn,
        AppIcon.alert,
        l.toastWarningTitle,
      ),
      ToastType.info => (CustomColors.info, AppIcon.info, l.toastInfoTitle),
    };
    // Lifted: the muted status colours read too dark on the night card.
    final accent = Color.lerp(color, CustomColors.white, 0.3)!;
    final badgeIcon =
        widget.type == ToastType.success &&
            widget.icon != null &&
            widget.icon != AppIcon.checkCircle
        ? widget.icon!
        : icon;
    // Above the tab bar, and above the keyboard when it's up.
    final bottom = media.viewInsets.bottom > 0
        ? media.viewInsets.bottom + 14
        : media.padding.bottom + 96;
    return Positioned(
      left: 16,
      right: 16,
      bottom: bottom,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final forward = _c.status != AnimationStatus.reverse;
              final t = forward
                  ? Motion.spring.transform(_c.value)
                  : Motion.ease.transform(_c.value);
              return Opacity(
                opacity: t.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, 16 * (1 - t)),
                  child: child,
                ),
              );
            },
            child: Semantics(
              liveRegion: true,
              child: CssBox(
                gradient: const CssLinearGradient(
                  angle: 135,
                  colors: [CustomColors.night, Color(0xFF2E241D)],
                  stops: [0, 1],
                ),
                radius: const BorderRadius.all(Radius.circular(Radii.lg)),
                border: Border.all(color: const Color(0x1FFFFFFF)),
                shadows: Shadows.sh3,
                clip: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        14,
                        14,
                        6,
                        14,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [accent, color],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.45),
                                  blurRadius: 14,
                                  spreadRadius: -2,
                                ),
                              ],
                            ),
                            child: Ic(
                              badgeIcon,
                              size: 18,
                              color: CustomColors.white,
                            ),
                          ),
                          Gaps.x12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: type
                                      .bodyFont(
                                        size: 13.5,
                                        weight: 700,
                                        height: type.baseHeight,
                                      )
                                      .copyWith(color: CustomColors.nightFg),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.text,
                                  style: type
                                      .bodyFont(
                                        size: 13,
                                        height: type.baseHeight,
                                      )
                                      .copyWith(color: CustomColors.nightFg2),
                                ),
                              ],
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: l.close,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _close,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Ic(
                                  AppIcon.close,
                                  size: 17,
                                  color: CustomColors.nightFg2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Time left, drawn from the start edge.
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 1, end: 0),
                      duration: AppToast.duration,
                      builder: (context, value, _) => Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: value,
                          child: Container(height: 3, color: accent),
                        ),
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

/// `ui.banner(...)`: a push notification inside the app. Tap to open,
/// swipe up to dismiss, gone by itself after 5.2s.
abstract final class AppBanner {
  static OverlayEntry? _entry;
  static _BannerState? _state;

  static void show({
    required String title,
    required String body,
    VoidCallback? onTap,
  }) {
    OverlayState? overlay;
    try {
      overlay = AppOverlayLayer.overlayKey.currentState;
    } catch (_) {
      return;
    }
    if (overlay == null) return;
    _entry?.remove();
    Haptics.success();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _Banner(
        key: UniqueKey(),
        title: title,
        body: body,
        onTap: onTap,
        onDone: () {
          if (identical(_entry, entry)) _entry = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  static void dismiss() => _state?._close();
}

class _Banner extends StatefulWidget {
  const _Banner({
    super.key,
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDone,
  });

  final String title;
  final String body;
  final VoidCallback? onTap;
  final VoidCallback onDone;

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
    reverseDuration: const Duration(milliseconds: 300),
  );
  Timer? _timer;
  double _dragY = 0;

  @override
  void initState() {
    super.initState();
    AppBanner._state = this;
    _c.forward();
    _timer = Timer(const Duration(milliseconds: 5200), _close);
  }

  Future<void> _close() async {
    _timer?.cancel();
    if (!mounted) return;
    await _c.reverse();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    if (identical(AppBanner._state, this)) AppBanner._state = null;
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _onUpdate(DragUpdateDetails d) {
    setState(() {
      _dragY = (_dragY + d.delta.dy).clamp(double.negativeInfinity, 0.0);
    });
  }

  void _onEnd(DragEndDetails d) {
    if (_dragY < -28) {
      _close();
    } else {
      setState(() => _dragY = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sat = MediaQuery.paddingOf(context).top;
    final type = context.type;
    final l = context.l10n;
    return Positioned(
      top: sat + 8,
      left: 10,
      right: 10,
      child: LayoutBuilder(
        builder: (context, c) {
          return AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final forward = _c.status != AnimationStatus.reverse;
              final t = forward
                  ? Motion.spring.transform(_c.value)
                  : Motion.easeIo.flipped.transform(_c.value);
              return FractionalTranslation(
                translation: Offset(0, (-1) * (1 - t)),
                child: Transform.translate(
                  offset: Offset(0, -40 * (1 - t) + _dragY),
                  child: child,
                ),
              );
            },
            child: GestureDetector(
              onVerticalDragUpdate: _onUpdate,
              onVerticalDragEnd: _onEnd,
              onTap: () {
                _close();
                widget.onTap?.call();
              },
              child: CssBox(
                shadows: const [
                  CssShadow(
                    y: 18,
                    blur: 44,
                    spread: -16,
                    color: Color(0x7317120E),
                  ),
                  CssShadow.line(Color(0x99FFFFFF)),
                ],
                radius: const BorderRadius.all(Radius.circular(Radii.lg)),
                child: Glass(
                  blur: 26,
                  saturate: 1.8,
                  radius: const BorderRadius.all(Radius.circular(Radii.lg)),
                  child: CssBox(
                    color: const Color(0xD6FCF9F4),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/icons/icon-64.png',
                              width: 38,
                              height: 38,
                            ),
                          ),
                          Gaps.x12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'CLEANY',
                                      style: type.bodyFont(
                                        size: 12.5,
                                        height: type.baseHeight,
                                        color: CustomColors.ink3,
                                      ),
                                    ),
                                    Text(
                                      l.now,
                                      style: type.bodyFont(
                                        size: 12.5,
                                        height: type.baseHeight,
                                        color: CustomColors.ink3,
                                      ),
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 1),
                                  child: Text(
                                    widget.title,
                                    style: type
                                        .bodyFont(
                                          size: 14.5,
                                          weight: 600,
                                          height: 1.3,
                                        )
                                        .copyWith(color: CustomColors.ink),
                                  ),
                                ),
                                Text(
                                  widget.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.bodyFont(
                                    size: 14,
                                    height: 1.38,
                                    color: CustomColors.ink2,
                                  ),
                                ),
                              ],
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
        },
      ),
    );
  }
}
