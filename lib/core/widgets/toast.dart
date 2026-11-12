import 'dart:async';

import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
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

/// `ui.toast(text, icon)`: one at a time, gone after 2.3s. Takes no
/// [BuildContext], so a ViewModel can raise one (through `ToastService`).
abstract final class AppToast {
  static OverlayEntry? _entry;

  static void show(String text, {AppIcon icon = AppIcon.checkCircle}) {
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
        text: localizedAppMessage(context, text),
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
    required this.icon,
    required this.onDone,
  });

  final String text;
  final AppIcon icon;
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
    _timer = Timer(const Duration(milliseconds: 2300), _close);
  }

  Future<void> _close() async {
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
    final type = context.type;
    return Positioned(
      left: 20,
      right: 20,
      bottom: media.viewInsets.bottom + media.padding.bottom + 96,
      child: IgnorePointer(
        child: Center(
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
                  child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
                ),
              );
            },
            child: Semantics(
              liveRegion: true,
              child: CssBox(
                color: CustomColors.ink,
                radius: const BorderRadius.all(Radius.circular(Radii.pill)),
                shadows: Shadows.sh3,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 18,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Ic(widget.icon, size: 18, color: CustomColors.gold),
                    Gaps.x10,
                    Flexible(
                      child: Text(
                        widget.text,
                        style: type
                            .bodyFont(
                              size: 14,
                              weight: 500,
                              height: type.baseHeight,
                            )
                            .copyWith(color: CustomColors.paper),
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
