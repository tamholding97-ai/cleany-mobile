import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/custom_text_styles.dart';
import '../theme/design_tokens.dart';
import 'buttons.dart';
import 'icons.dart';

/// `useBar`: which way the status bar's icons go on a screen.
/// [light] is dark icons on paper; [hero] and [dark] are light icons, over
/// a dark header or a dark screen.
enum StatusBarTone { light, hero, dark }

/// A page: the prototype's `Screen`. Children stack as `.screen`'s flex
/// column: a [AppNavBar], then an [AppScroll], then a [BottomBar].
class Screen extends StatelessWidget {
  const Screen({
    super.key,
    this.children,
    this.child,
    this.dark = false,
    this.bar,
    this.background,
    this.resizeToAvoidBottomInset = true,
  }) : assert((children == null) != (child == null));

  final List<Widget>? children;

  /// Instead of [children], for a layout of its own (a [Stack]).
  final Widget? child;
  final bool dark;
  final StatusBarTone? bar;
  final Color? background;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final tone = bar ?? (dark ? StatusBarTone.dark : StatusBarTone.light);
    final content =
        child ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children!,
        );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: switch (tone) {
        StatusBarTone.light => SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: const Color(0x00000000),
        ),
        _ => SystemUiOverlayStyle.light.copyWith(
          statusBarColor: const Color(0x00000000),
        ),
      },
      child: Scaffold(
        backgroundColor:
            background ?? (dark ? CustomColors.night : CustomColors.paper),
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        body: DefaultTextStyle.merge(
          style: dark
              ? const TextStyle(color: CustomColors.nightFg)
              : const TextStyle(color: CustomColors.ink),
          child: content,
        ),
      ),
    );
  }
}

/// Whether the content under the bar has scrolled away: `useScrolled`.
class ScrolledBuilder extends StatefulWidget {
  const ScrolledBuilder({
    super.key,
    this.threshold = 16,
    required this.builder,
  });

  final double threshold;
  final Widget Function(BuildContext context, bool scrolled) builder;

  @override
  State<ScrolledBuilder> createState() => _ScrolledBuilderState();
}

class _ScrolledBuilderState extends State<ScrolledBuilder> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    final s = n.metrics.pixels > widget.threshold;
    if (s != _scrolled) setState(() => _scrolled = s);
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.builder(context, _scrolled),
      );
}

/// One tab's signals to its [AppScroll]: tapping the current tab rises to
/// the top; coming back to the tab starts at the top (the prototype
/// rebuilds a tab on every switch).
class TabSignal extends ChangeNotifier {
  bool _animate = false;

  void reselect() {
    _animate = true;
    notifyListeners();
  }

  void reset() {
    _animate = false;
    notifyListeners();
  }
}

class TabScrollSignal extends InheritedWidget {
  const TabScrollSignal({
    super.key,
    required this.signal,
    required super.child,
  });

  final TabSignal signal;

  static TabSignal? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabScrollSignal>()?.signal;

  @override
  bool updateShouldNotify(TabScrollSignal old) => old.signal != signal;
}

/// The prototype's `Scroll`: fills the column, no scrollbar, rises to the
/// top when its tab is tapped again.
class AppScroll extends StatefulWidget {
  const AppScroll({
    super.key,
    this.children,
    this.slivers,
    this.controller,
    this.padding,
    this.expanded = true,
    this.onRefresh,
  }) : assert((children == null) != (slivers == null));

  final List<Widget>? children;
  final List<Widget>? slivers;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;

  /// False when it isn't directly in a [Column].
  final bool expanded;

  /// Pull to refresh: reads the screen's data again (the content stays while
  /// it does). Every screen showing API data sets it; forms don't.
  final Future<void> Function()? onRefresh;

  @override
  State<AppScroll> createState() => _AppScrollState();
}

class _AppScrollState extends State<AppScroll> {
  ScrollController? _own;
  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());
  TabSignal? _signal;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = TabScrollSignal.maybeOf(context);
    if (!identical(next, _signal)) {
      _signal?.removeListener(_toTop);
      next?.addListener(_toTop);
      _signal = next;
    }
  }

  void _toTop() {
    if (!_controller.hasClients) return;
    if (_signal!._animate) {
      _controller.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Motion.ease,
      );
    } else {
      _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _signal?.removeListener(_toTop);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slivers =
        widget.slivers ??
        [
          SliverPadding(
            padding: widget.padding ?? EdgeInsets.zero,
            sliver: SliverList.list(children: widget.children!),
          ),
        ];
    Widget view = CustomScrollView(
      controller: _controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: slivers,
    );
    final refresh = widget.onRefresh;
    if (refresh != null) {
      view = RefreshIndicator(
        color: CustomColors.goldInk,
        backgroundColor: CustomColors.card,
        onRefresh: refresh,
        child: view,
      );
    }
    return widget.expanded ? Expanded(child: view) : view;
  }
}

/// `.navbar`. [over] floats it over the content: it then must be the
/// direct child of a [Stack]. Pass [scrolled] from a [ScrolledBuilder].
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    this.title,
    this.sub,
    this.back = true,
    this.onBack,
    this.right,
    this.over = false,
    this.dark = false,
    this.scrolled = false,
    this.titleAlways = false,
    this.glass = false,
  });

  final String? title;
  final String? sub;
  final bool back;
  final VoidCallback? onBack;
  final Widget? right;
  final bool over;
  final bool dark;
  final bool scrolled;
  final bool titleAlways;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final sat = MediaQuery.paddingOf(context).top;
    final type = context.type;
    final nb = titleAlways || scrolled;
    final fg = dark ? CustomColors.nightFg : CustomColors.ink;
    final rightIsLink = right is LinkButton;

    final Widget? backBtn = back
        ? AppIconButton(
            icon: AppIcon.back,
            flip: true,
            label: context.l10n.back,
            variant: dark
                ? IconButtonVariant.onDark
                : (glass && !scrolled
                      ? IconButtonVariant.glass
                      : IconButtonVariant.plain),
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          )
        : null;

    final bar = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Motion.cssEase,
      height: sat + 54,
      padding: EdgeInsets.only(top: sat),
      color: scrolled
          ? (dark ? const Color(0xD117120E) : const Color(0xE0FAF7F2))
          : (dark ? const Color(0x0017120E) : const Color(0x00FAF7F2)),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Center(child: backBtn ?? const SizedBox.shrink()),
          ),
          Expanded(
            child: AnimatedSlide(
              offset: nb ? Offset.zero : const Offset(0, 0.14),
              duration: const Duration(milliseconds: 250),
              curve: Motion.ease,
              child: AnimatedOpacity(
                opacity: nb ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                // The bar is 54 high: a title and a line under it fit up to
                // text 1.15 (Arabic's taller lines included).
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.15,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type
                              .bodyFont(
                                size: 16,
                                weight: 600,
                                height: type.baseHeight,
                              )
                              .copyWith(color: fg),
                        ),
                      if (sub != null)
                        Text(
                          sub!,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.bodyFont(
                            size: 11.5,
                            weight: 500,
                            height: type.baseHeight,
                            color: CustomColors.ink3,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: rightIsLink
                ? OverflowBox(
                    maxWidth: double.infinity,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 14),
                      child: right,
                    ),
                  )
                : Center(child: right ?? const SizedBox.shrink()),
          ),
        ],
      ),
    );

    Widget result = CustomPaint(
      foregroundPainter: _BottomLine(
        scrolled
            ? (dark ? CustomColors.nightLine : CustomColors.line)
            : const Color(0x00000000),
      ),
      child: Glass(blur: 20, saturate: 1.5, enabled: scrolled, child: bar),
    );
    if (over) {
      result = PositionedDirectional(start: 0, end: 0, top: 0, child: result);
    }
    return result;
  }
}

class _BottomLine extends CustomPainter {
  const _BottomLine(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height, size.width, 1),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BottomLine old) => old.color != color;
}

/// `.large-title`.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.title, {super.key, this.sub});

  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final sat = MediaQuery.paddingOf(context).top;
    final type = context.type;
    return Padding(
      padding: EdgeInsets.fromLTRB(kGutter, sat + 18, kGutter, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: type.largeTitle),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                sub!,
                style: type.body.copyWith(color: CustomColors.ink3),
              ),
            ),
        ],
      ),
    );
  }
}

/// `.eyebrow`: a short rule, then uppercase tracked text.
///
/// It's `inline-flex`: in a plain block its line box sets it a little lower
/// ([inline], measured in the prototype); a flex parent doesn't.
class Eyebrow extends StatelessWidget {
  const Eyebrow(
    this.text, {
    super.key,
    this.onDark = false,
    this.inline = true,
  });

  final String text;
  final bool onDark;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final color = onDark ? CustomColors.gold : CustomColors.goldInk;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: 0.7,
          child: Container(width: 18, height: 1, color: color),
        ),
        Gaps.x10,
        // Whole words, two lines at most (QA r5: three lines at 1.3).
        Flexible(
          child: Text(
            type.upper(text),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.eyebrow.copyWith(color: color),
          ),
        ),
      ],
    );
    if (!inline) return row;
    return Padding(
      padding: EdgeInsets.only(top: context.isRtl ? 6.1 : 7.2),
      child: row,
    );
  }
}

/// `.sec-head`.
class SecHead extends StatelessWidget {
  const SecHead({
    super.key,
    this.eyebrow,
    this.title,
    this.action,
    this.onAction,
  });

  final String? eyebrow;
  final String? title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) Eyebrow(eyebrow!),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: BalancedText(title!, style: context.type.h2),
                ),
            ],
          ),
        ),
        if (action != null) ...[
          Gaps.x12,
          LinkButton(
            label: action!,
            iconEnd: AppIcon.chev,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}

/// `text-wrap: balance`, for `.display`, `.h1` and `.h2`: the same number
/// of lines at the narrowest width that still fits them.
class BalancedText extends StatelessWidget {
  const BalancedText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final maxWidth = constraints.maxWidth;
      if (maxWidth == double.infinity) {
        return Text(text, style: style, textAlign: textAlign);
      }
      final span = TextSpan(text: text, style: style);
      final direction = Directionality.of(context);
      final scaler = MediaQuery.textScalerOf(context);
      TextPainter layout(double width) =>
          TextPainter(text: span, textDirection: direction, textScaler: scaler)
            ..layout(maxWidth: width);
      final full = layout(maxWidth);
      final lines = full.computeLineMetrics().length;
      full.dispose();
      var width = maxWidth;
      if (lines > 1) {
        var lo = maxWidth / 2;
        var hi = maxWidth;
        while (hi - lo > 1) {
          final mid = (lo + hi) / 2;
          final p = layout(mid);
          final fits = p.computeLineMetrics().length <= lines;
          p.dispose();
          if (fits) {
            hi = mid;
          } else {
            lo = mid;
          }
        }
        width = hi.ceilToDouble();
      }
      return Align(
        alignment: switch (textAlign) {
          TextAlign.center => Alignment.center,
          _ => AlignmentDirectional.centerStart,
        },
        widthFactor: 1,
        child: SizedBox(
          width: width,
          child: Text(text, style: style, textAlign: textAlign),
        ),
      );
    },
  );
}

/// `.end-space` / `.end-space-sm`: under a tab bar, or at a page's end.
class EndSpace extends StatelessWidget {
  const EndSpace({super.key, this.small = false});

  final bool small;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.paddingOf(context).bottom + (small ? 40 : 120),
  );
}

/// `.mono`, for a number inside a sentence.
TextStyle mono(TextStyle style) => CustomTextStyles.tabular(style);
