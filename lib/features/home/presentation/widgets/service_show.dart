import 'dart:async';

import 'package:flutter/material.dart';

import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/press_scale.dart';

class ShowSlide {
  const ShowSlide({
    required this.isCleaning,
    required this.id,
    required this.name,
    required this.img,
    this.pos,
    this.rate,
  });

  final bool isCleaning;
  final String id;
  final Bilingual name;
  final String img;
  final String? pos;
  final int? rate;
}

/// `ServiceShow`: Cleany's cleaning and maintenance services in one
/// slideshow: swipe it, or let it move on by itself (it waits while
/// touched, while off screen and when the phone asks for reduced motion).
class ServiceShow extends StatefulWidget {
  const ServiceShow({super.key, required this.slides, required this.onOpen});

  final List<ShowSlide> slides;
  final ValueChanged<ShowSlide> onOpen;

  @override
  State<ServiceShow> createState() => _ServiceShowState();
}

class _ServiceShowState extends State<ServiceShow> {
  static const _advance = Duration(milliseconds: 4800);
  static const _holdFor = Duration(seconds: 8);

  late final _page = PageController(viewportFraction: _fraction);
  static const double _fraction = (390 - 2 * kGutter + 12) / 390;
  Timer? _timer;
  int _cur = 0;
  DateTime _pauseUntil = DateTime.fromMillisecondsSinceEpoch(0);

  void _hold() => _pauseUntil = DateTime.now().add(_holdFor);

  void _go(int n) {
    final k = n % widget.slides.length;
    if (!_page.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _page.jumpToPage(k);
    } else {
      _page.animateToPage(
        k,
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _tick(Timer _) {
    if (!mounted || !_page.hasClients) return;
    if (DateTime.now().isBefore(_pauseUntil)) return;
    if (!TickerMode.valuesOf(context).enabled) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      final top = box.localToGlobal(Offset.zero).dy;
      if (top + box.size.height < 0 || top > context.screenHeight) return;
    }
    _go(_cur + 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(_advance, _tick);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _hold(),
    behavior: HitTestBehavior.translucent,
    child: Column(
      children: [
        SizedBox(
          height: 224,
          child: PageView.builder(
            controller: _page,
            clipBehavior: Clip.hardEdge,
            itemCount: widget.slides.length,
            onPageChanged: (i) => setState(() => _cur = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
              child: _Slide(
                slide: widget.slides[i],
                index: i,
                total: widget.slides.length,
                onTap: () => widget.onOpen(widget.slides[i]),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.slides.length; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Semantics(
                  button: true,
                  selected: i == _cur,
                  label: context.l10n.showSlide(i + 1, widget.slides.length),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      _hold();
                      _go(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Motion.ease,
                      width: i == _cur ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _cur
                            ? CustomColors.goldInk
                            : CustomColors.paper3,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.slide,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final ShowSlide slide;
  final int index, total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final rtl = context.isRtl;
    final x = slide;
    return PressScale(
      scale: 0.985,
      duration: const Duration(milliseconds: 200),
      curve: Motion.ease,
      onTap: onTap,
      semanticLabel: '${fmt.l(x.name)} · ${l.showSlide(index + 1, total)}',
      child: CssBox(
        radius: BorderRadius.circular(26),
        shadows: Shadows.sh2,
        clip: true,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Photo(src: x.img, pos: x.pos),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: x.isCleaning
                    ? const CssLinearGradient(
                        angle: 180,
                        colors: [
                          Color(0x1A0F0B08),
                          Color(0x000F0B08),
                          Color(0xDB0F0B08),
                        ],
                        stops: [0, 0.34, 1],
                      )
                    : const CssLinearGradient(
                        angle: 180,
                        colors: [
                          Color(0x1F0F0B08),
                          Color(0x000F0B08),
                          Color(0xE0121A22),
                        ],
                        stops: [0, 0.34, 1],
                      ),
              ),
            ),
            PositionedDirectional(
              top: 14,
              start: 14,
              child: Glass(
                blur: 10,
                radius: BorderRadius.circular(Radii.pill),
                child: CssBox(
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  color: const Color(0x7517120E),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Ic(
                        x.isCleaning ? AppIcon.broom : AppIcon.wrench,
                        size: 14,
                        color: CustomColors.gold,
                      ),
                      Gaps.x6,
                      Text(
                        x.isCleaning ? l.showCleaning : l.showMaint,
                        style: type.bodyFont(
                          size: 12,
                          weight: 650,
                          height: type.baseHeight,
                          color: CustomColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 18,
              end: 112,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    fmt.l(x.name),
                    style: type.displayFont(
                      size: rtl ? 22 : 24,
                      weight: 700,
                      em: rtl ? 0 : -0.02,
                      height: rtl ? 1.3 : 1.08,
                      color: CustomColors.white,
                    ),
                  ),
                  Gaps.y4,
                  Text(
                    x.isCleaning
                        // No price from the API: nothing of the app's own.
                        ? ((x.rate ?? 0) > 0
                              ? l.fromRate(fmt.money(x.rate!))
                              : '')
                        : quoteFlowText(context, l.showQuote),
                    style: type.bodyFont(
                      size: 13,
                      color: const Color(0xD1FFFFFF),
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              end: 16,
              bottom: 18,
              child: CssBox(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                radius: BorderRadius.circular(Radii.pill),
                gradient: CustomColors.champBtn,
                shadows: const [
                  CssShadow(
                    y: 8,
                    blur: 20,
                    spread: -10,
                    color: Color(0x99000000),
                  ),
                ],
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.showBook,
                      style: type.bodyFont(
                        size: 14,
                        weight: 650,
                        height: type.baseHeight,
                        color: const Color(0xFF22180F),
                      ),
                    ),
                    Gaps.x6,
                    const Ic(
                      AppIcon.arrow,
                      size: 18,
                      color: Color(0xFF22180F),
                      flip: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
