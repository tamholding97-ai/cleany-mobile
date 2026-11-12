import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/css_paint.dart';
import '../../core/theme/design_tokens.dart';
import 'app_routes.dart';

/// How a page arrives, from the prototype's navigator: [push] slides in
/// (`push-in`), [fade] rises in (`fade-up`, a replaced or reset screen).
enum NavTransition { push, fade }

/// A page with the design's transitions: pushes slide in over a shifted,
/// dimmed page, pops slide out, and the screen's edge swipes back, all
/// mirrored in Arabic. Every feature route uses this.
class AppPage<T> extends Page<T> {
  const AppPage({
    required this.child,
    this.transition = NavTransition.push,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  final Widget child;
  final NavTransition transition;

  @override
  Route<T> createRoute(BuildContext context) =>
      _AppPageRoute<T>(this, NavRequest._take() ?? transition);
}

/// The next new route's transition: a page's own [NavTransition] is how
/// it was pushed, but [AppNav.replaceTo] asks for a fade for just this once.
abstract final class NavRequest {
  static NavTransition? _next;

  static NavTransition? _take() {
    final t = _next;
    _next = null;
    return t;
  }

  static void fadeNext() => _next = NavTransition.fade;
}

class _AppPageRoute<T> extends PageRoute<T> {
  _AppPageRoute(AppPage<T> page, this.kind) : super(settings: page);

  final NavTransition kind;

  AppPage<T> get _page => settings as AppPage<T>;

  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get maintainState => true;
  @override
  bool get opaque => true;

  @override
  Duration get transitionDuration =>
      kind == NavTransition.push ? Motion.pushIn : Motion.fadeUp;

  @override
  Duration get reverseTransitionDuration => Motion.popOut;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is _AppPageRoute && nextRoute.kind == NavTransition.push;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: _page.child,
  );

  // Eased each way on its own, as the CSS `push-in` and `pop-out` are.
  CurvedAnimation? _primary, _secondary;

  @override
  void dispose() {
    _primary?.dispose();
    _secondary?.dispose();
    super.dispose();
  }

  AnimationController get gestureController => controller!;

  bool get _gestureActive => navigator?.userGestureInProgress ?? false;

  bool get _canSwipeBack =>
      !isFirst &&
      popDisposition != RoutePopDisposition.doNotPop &&
      !willHandlePopInternally;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final primary = _primary ??= CurvedAnimation(
      parent: animation,
      curve: Motion.ease,
      reverseCurve: Motion.easeIo.flipped,
    );
    final secondary = _secondary ??= CurvedAnimation(
      parent: secondaryAnimation,
      curve: Motion.ease,
      reverseCurve: Motion.easeIo.flipped,
    );
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;

    return AnimatedBuilder(
      animation: Listenable.merge([primary, secondary]),
      builder: (context, child) {
        final gesture = _gestureActive;
        final p = gesture ? animation.value : primary.value;
        final s = gesture ? secondaryAnimation.value : secondary.value;
        final width = MediaQuery.sizeOf(context).width;
        final forward = animation.status != AnimationStatus.reverse;
        final fadingIn = kind == NavTransition.fade && forward && !gesture;

        // One tree for every frame: a changing wrapper would rebuild the
        // page underneath, ending an edge swipe in the middle.
        final fading = fadingIn && p < 1;
        final dx = (1 - p) * width * dir - s * width * 0.26 * dir;
        return Opacity(
          opacity: fading ? p : 1,
          child: Transform.translate(
            offset: fading ? Offset(0, 10 * (1 - p)) : Offset(dx, 0),
            child: CustomPaint(
              painter: !fading && p < 1
                  ? const CssShadowPainter(
                      [CssShadow(blur: 44, color: Color(0x3317120E))],
                      BorderRadius.zero,
                      outerOnly: true,
                    )
                  : null,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  child!,
                  // brightness(.96).
                  if (s > 0)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: Color.fromRGBO(0, 0, 0, 0.04 * s),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
      child: _EdgeSwipe(
        enabled: () => _canSwipeBack,
        route: this,
        child: child,
      ),
    );
  }
}

/// The prototype's edge swipe: 26px from the start edge, back past a
/// third of the width or on a quick flick.
class _EdgeSwipe extends StatefulWidget {
  const _EdgeSwipe({
    required this.enabled,
    required this.route,
    required this.child,
  });

  final bool Function() enabled;
  final _AppPageRoute<dynamic> route;
  final Widget child;

  @override
  State<_EdgeSwipe> createState() => _EdgeSwipeState();
}

class _EdgeSwipeState extends State<_EdgeSwipe> {
  bool _active = false;
  double _dx = 0;
  DateTime _start = DateTime.now();

  AnimationController get _controller => widget.route.gestureController;

  void _onStart(DragStartDetails d) {
    if (!widget.enabled() || widget.route.navigator == null) return;
    _active = true;
    _dx = 0;
    _start = DateTime.now();
    widget.route.navigator!.didStartUserGesture();
  }

  void _onUpdate(DragUpdateDetails d) {
    if (!_active) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _dx = (_dx + (d.primaryDelta ?? 0) * (rtl ? -1 : 1)).clamp(
      0.0,
      double.infinity,
    );
    final w = context.size?.width ?? 1;
    _controller.value = 1 - (_dx / w).clamp(0.0, 1.0);
  }

  void _onEnd(DragEndDetails d) {
    if (!_active) return;
    _active = false;
    final nav = widget.route.navigator!;
    final w = context.size?.width ?? 1;
    final ms = DateTime.now().difference(_start).inMilliseconds;
    final go = _dx > w * 0.34 || _dx / (ms < 1 ? 1 : ms) > 0.55;
    const curve = Cubic(0.2, 0.8, 0.2, 1);
    const duration = Duration(milliseconds: 280);
    if (go) {
      nav.pop();
      if (_controller.isAnimating) {
        _controller.animateBack(0, duration: duration, curve: curve);
      }
    } else {
      _controller.animateTo(1, duration: duration, curve: curve);
    }
    if (_controller.isAnimating) {
      late AnimationStatusListener listener;
      listener = (status) {
        nav.didStopUserGesture();
        _controller.removeStatusListener(listener);
      };
      _controller.addStatusListener(listener);
    } else {
      nav.didStopUserGesture();
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      PositionedDirectional(
        start: 0,
        top: 0,
        bottom: 0,
        width: 26,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: _onStart,
          onHorizontalDragUpdate: _onUpdate,
          onHorizontalDragEnd: _onEnd,
          onHorizontalDragCancel: () => _onEnd(DragEndDetails()),
        ),
      ),
    ],
  );
}

/// The prototype's `nav` on top of go_router.
extension AppNav on BuildContext {
  static DateTime _busyUntil = DateTime.fromMillisecondsSinceEpoch(0);

  /// `nav.push`. Ignored while the last push is still sliding in, so a
  /// double tap opens one page.
  void pushTo(String location, {Object? extra}) {
    final now = DateTime.now();
    if (now.isBefore(_busyUntil)) return;
    _busyUntil = now.add(const Duration(milliseconds: 450));
    GoRouter.of(this).push(location, extra: extra);
  }

  /// `nav.pop`.
  void back<T>([T? result]) => Navigator.of(this).maybePop<T>(result);

  /// `nav.replace`: this screen swaps for another with a soft rise.
  void replaceTo(String location, {Object? extra}) {
    NavRequest.fadeNext();
    GoRouter.of(this).pushReplacement(location, extra: extra);
  }

  /// `nav.reset`: a fresh stack (after sign-in, at the end of a flow).
  void resetTo(String location, {Object? extra}) {
    NavRequest.fadeNext();
    GoRouter.of(this).go(location, extra: extra);
  }

  /// `nav.tab`.
  void goTab(String tabPath) => GoRouter.of(this).go(tabPath);

  /// Pops to the first page at [path]: `nav.popTo`.
  void popToPath(String path) {
    final router = GoRouter.of(this);
    while (router.canPop() && topPathOf(router) != path) {
      router.pop();
    }
  }
}

/// The path of the page on top. `currentConfiguration.uri` stays on the
/// base location after a push: pushed pages keep their own match list.
String topPathOf(GoRouter router) {
  String top(RouteMatchList list) {
    // No such page (the 404): nothing matched.
    if (list.matches.isEmpty) return list.uri.path;
    RouteMatchBase match = list.matches.last;
    while (match is ShellRouteMatch) {
      match = match.matches.last;
    }
    return match is ImperativeRouteMatch ? top(match.matches) : list.uri.path;
  }

  return top(router.routerDelegate.currentConfiguration);
}

/// The tab roots, in tab-bar order.
const tabPaths = [
  AppRoutes.homeTab,
  AppRoutes.bookingsTab,
  AppRoutes.shopTab,
  AppRoutes.searchTab,
  AppRoutes.profileTab,
];
