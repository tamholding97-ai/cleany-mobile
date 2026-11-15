import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'buttons.dart';
import 'icons.dart';

const _sheetR = BorderRadius.vertical(top: Radius.circular(Radii.xl));

/// The prototype's `ui.sheet(({ close }) => ..., opts)`. Build with
/// [SheetHead] and [SheetBody]. Always on the root navigator, so it covers
/// the tab bar. [locked] can't be swiped or tapped away.
Future<T?> showSheet<T>(
  BuildContext context, {
  required Widget Function(
    BuildContext context,
    void Function([T? result]) close,
  )
  builder,
  bool tall = false,
  bool dark = false,
  bool locked = false,
  String? label,
}) => Navigator.of(context, rootNavigator: true).push<T>(
  AppSheetRoute<T>(
    builder: builder,
    tall: tall,
    dark: dark,
    locked: locked,
    label: label,
  ),
);

/// `ui.isOpen()`: one pop-up never covers another.
bool isSheetOpen(BuildContext context) {
  var open = false;
  Navigator.of(context, rootNavigator: true).popUntil((route) {
    if (route is AppSheetRoute && route.isActive) open = true;
    return true;
  });
  return open;
}

/// `ui.closeAll()`.
void closeAllSheets(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).popUntil((route) => route is! AppSheetRoute);

class AppSheetRoute<T> extends PopupRoute<T> {
  AppSheetRoute({
    required this.builder,
    required this.tall,
    required this.dark,
    required this.locked,
    this.label,
  });

  final Widget Function(BuildContext, void Function([T?])) builder;
  final bool tall, dark;

  /// `lock(v)`: can change while it is open (a payment in progress).
  bool locked;
  final String? label;

  @override
  Color? get barrierColor => null;

  /// [locked]: the system Back doesn't close it either (the updated
  /// terms stayed pending and came back at every start, QA).
  @override
  RoutePopDisposition get popDisposition =>
      locked ? RoutePopDisposition.doNotPop : super.popDisposition;

  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => Motion.sheetUp;
  @override
  Duration get reverseTransitionDuration => Motion.sheetDown;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _SheetFrame<T>(route: this);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;

  void _dismiss([T? result]) {
    if (isActive && isCurrent) navigator?.pop(result);
  }
}

class _SheetFrame<T> extends StatefulWidget {
  const _SheetFrame({required this.route});

  final AppSheetRoute<T> route;

  @override
  State<_SheetFrame<T>> createState() => _SheetFrameState<T>();
}

class _SheetFrameState<T> extends State<_SheetFrame<T>>
    with SingleTickerProviderStateMixin {
  /// The drag (`transform: translateY(dy)`) sits over the route's slide.
  late final _drag = AnimationController.unbounded(vsync: this);
  double _height = 1;
  DateTime? _dragStart;
  double _dragDy = 0;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _onStart(DragStartDetails d) {
    if (widget.route.locked) return;
    _dragStart = DateTime.now();
    _dragDy = 0;
    _drag.stop();
  }

  void _onUpdate(DragUpdateDetails d) {
    if (_dragStart == null) return;
    _dragDy = (_dragDy + d.delta.dy).clamp(0.0, double.infinity);
    _drag.value = _dragDy;
  }

  void _onEnd(DragEndDetails d) {
    if (_dragStart == null) return;
    final ms = DateTime.now().difference(_dragStart!).inMilliseconds;
    _dragStart = null;
    if (_dragDy > 110 || _dragDy / (ms < 1 ? 1 : ms) > 0.6) {
      widget.route._dismiss();
    } else {
      _drag.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Motion.spring,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final animation = route.animation!;
    final media = MediaQuery.of(context);
    final sat = media.padding.top;
    final maxH = media.size.height - sat - 24;

    final sheet = LayoutBuilder(
      builder: (context, c) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedBuilder(
            animation: Listenable.merge([animation, _drag]),
            builder: (context, child) {
              final forward =
                  animation.status != AnimationStatus.reverse &&
                  animation.status != AnimationStatus.dismissed;
              // Up on the spring, down on ease-io: each direction its own.
              final t = forward
                  ? Motion.spring.transform(animation.value)
                  : Motion.easeIo.flipped.transform(animation.value);
              final y = (1 - t) * _height + _drag.value;
              return Transform.translate(offset: Offset(0, y), child: child);
            },
            child: _MeasureHeight(
              onChange: (h) => _height = h,
              child: _sheetBody(context, sat, maxH),
            ),
          ),
        );
      },
    );

    return Directionality(
      textDirection: Directionality.of(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (!route.locked) route._dismiss();
              },
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, _) {
                  final forward =
                      animation.status != AnimationStatus.reverse &&
                      animation.status != AnimationStatus.dismissed;
                  // `backdrop`: 300ms in, 250ms out, both ease.
                  final v = forward
                      ? Motion.ease.transform(
                          (animation.value / (300 / 460)).clamp(0, 1),
                        )
                      : Motion.ease.transform(
                          (1 - (1 - animation.value) / (250 / 280)).clamp(0, 1),
                        );
                  return ColoredBox(
                    color: Color.fromRGBO(23, 18, 14, 0.42 * v),
                  );
                },
              ),
            ),
          ),
          Positioned.fill(child: sheet),
        ],
      ),
    );
  }

  Widget _sheetBody(BuildContext context, double sat, double maxH) {
    final route = widget.route;
    final media = MediaQuery.of(context);
    final fg = route.dark ? CustomColors.nightFg : CustomColors.ink;
    Widget content = Column(
      mainAxisSize: route.tall ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: _onStart,
          onVerticalDragUpdate: _onUpdate,
          onVerticalDragEnd: _onEnd,
          onVerticalDragCancel: () => _onEnd(DragEndDetails()),
          child: const SizedBox(
            height: 22,
            child: Center(
              child: SizedBox(
                width: 38,
                height: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: CustomColors.line2,
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
        ),
        Flexible(
          fit: route.tall ? FlexFit.tight : FlexFit.loose,
          child: Builder(
            builder: (context) => route.builder(context, route._dismiss),
          ),
        ),
      ],
    );
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      label: route.label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // `.sheet { max-height: calc(100% - sat - 24px) }` caps `.tall` too.
          maxHeight: maxH,
          minHeight: route.tall ? maxH : 0,
          minWidth: double.infinity,
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: Material(
            type: MaterialType.transparency,
            child: DefaultTextStyle(
              style: context.type.body.copyWith(color: fg),
              child: CssBox(
                color: route.dark ? CustomColors.night : CustomColors.paper,
                radius: _sheetR,
                shadows: Shadows.sh3,
                clip: true,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MeasureHeight extends SingleChildRenderObjectWidget {
  const _MeasureHeight({required this.onChange, required super.child});

  final ValueChanged<double> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasure(onChange);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasure r) {
    r.onChange = onChange;
  }
}

class _RenderMeasure extends RenderProxyBox {
  _RenderMeasure(this.onChange);

  ValueChanged<double> onChange;

  @override
  void performLayout() {
    super.performLayout();
    onChange(size.height);
  }
}

/// The prototype's `SheetHead`.
class SheetHead extends StatelessWidget {
  const SheetHead({
    super.key,
    required this.title,
    this.sub,
    this.onClose,
    this.dark = false,
  });

  final String title;
  final String? sub;
  final VoidCallback? onClose;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 2, kGutter, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: type.h2.copyWith(
                    color: dark ? CustomColors.nightFg : CustomColors.ink,
                  ),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      sub!,
                      style: type.small.copyWith(color: CustomColors.ink3),
                    ),
                  ),
              ],
            ),
          ),
          if (onClose != null) ...[
            Gaps.x12,
            AppIconButton(
              icon: AppIcon.close,
              label: context.l10n.close,
              variant: dark ? IconButtonVariant.onDark : IconButtonVariant.soft,
              onPressed: onClose,
            ),
          ],
        ],
      ),
    );
  }
}

/// `.sheet-body`: gutters, the bottom safe area, and a scroll when long.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.children, this.gap = 0});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final sab = MediaQuery.paddingOf(context).bottom;
    return Flexible(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(kGutter, 0, kGutter, sab + 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0 && gap > 0) SizedBox(height: gap),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// A yes/no question, the design's way: a sheet with stacked buttons
/// (`.sheet-body.stack.gap-8`). Resolves true only when confirmed.
Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  AppIcon? icon,
}) async {
  final result = await showSheet<bool>(
    context,
    label: title,
    builder: (context, close) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: title, onClose: () => close(false)),
        SheetBody(
          gap: 8,
          children: [
            if (message != null) ...[
              Text(
                message,
                style: context.type.body.copyWith(color: CustomColors.ink2),
              ),
              Gaps.y10,
            ],
            AppButton(
              block: true,
              label: confirmLabel,
              icon: icon,
              variant: destructive ? ButtonVariant.danger : ButtonVariant.ink,
              onPressed: () => close(true),
            ),
            AppButton(
              block: true,
              label: cancelLabel ?? context.l10n.cancel,
              variant: ButtonVariant.soft,
              onPressed: () => close(false),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
