import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../widgets/form_parts.dart';
import '../widgets/visit_text.dart';

/// What `/pay-later` is opened with.
class PayLaterArgs {
  const PayLaterArgs({
    this.total,
    this.current,
    this.onPick,
    this.methods = payLaterMethods,
  });

  /// Null while the price is a quotation.
  final num? total;
  final String? current;
  final ValueChanged<String>? onPick;

  /// Which of [payLaterMethods] are offered (a pay link needs the card
  /// gateway).
  final List<String> methods;
}

/// Nothing is charged now; choose how to pay once the team is done.
class PayLaterPage extends StatefulWidget {
  const PayLaterPage({super.key, this.args = const PayLaterArgs()});

  final PayLaterArgs args;

  @override
  State<PayLaterPage> createState() => _PayLaterPageState();
}

class _PayLaterPageState extends State<PayLaterPage> {
  late String _m = widget.args.methods.contains(widget.args.current)
      ? widget.args.current!
      : 'card_on_site';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final total = widget.args.total;
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(title: l.payLater, scrolled: scrolled),
          AppScroll(
            children: [
              LargeTitleFlush(l.payLaterT, sub: l.payLaterSub),
              Gaps.y18,
              Pad(child: _DueCard(total: total)),
              const SizedBox(height: 26),
              Pad(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BkLabelRow(left: Text(l.plChooseT)),
                    ),
                    for (final (i, k) in widget.args.methods.indexed) ...[
                      if (i > 0) Gaps.y10,
                      FadeUp(
                        duration: const Duration(milliseconds: 450),
                        delay: Duration(milliseconds: i * 60),
                        child: RadioCard(
                          on: _m == k,
                          onTap: () => setState(() => _m = k),
                          icon: k == 'pay_link' ? AppIcon.link : AppIcon.card,
                          title: laterLabel(context, k),
                          sub: k == 'pay_link' ? l.plLinkB : l.plCardB,
                        ),
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(2, 12, 2, 0),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Ic(
                                AppIcon.cash,
                                size: 12.5,
                                color: CustomColors.ink3,
                              ),
                            ),
                            TextSpan(text: ' ${l.plCodHint}'),
                          ],
                        ),
                        style: type.tiny.copyWith(color: CustomColors.ink3),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              Pad(
                child: AppCard(
                  padding: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BkLabelRow(left: Text(l.plHow)),
                      ),
                      _HowStep(n: 1, text: l.plHow1),
                      Gaps.y12,
                      _HowStep(n: 2, text: l.plHow2),
                      Gaps.y12,
                      // The policy's hours (`booking.policy`), none if not
                      // sent (A-11).
                      Consumer(
                        builder: (context, ref, _) => _HowStep(
                          n: 3,
                          text: switch (ref
                              .watch(catalogProvider)
                              .value
                              ?.policy
                              .rescheduleMinHours) {
                            final h? => l.plHow3(h),
                            null => l.plHow3Any,
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
          BottomBar(
            children: [
              BottomBarSummary(
                label: laterLabel(context, _m),
                child: total != null
                    ? Money(total, exact: true)
                    : Text(l.bfQuote),
              ),
              AppButton(
                variant: ButtonVariant.ink,
                iconEnd: AppIcon.arrow,
                label: l.plContinue,
                onPressed: () {
                  widget.args.onPick?.call(_m);
                  context.back();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.total});

  final num? total;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return CssBox(
      gradient: const CssRadialGradient.ellipse(
        rx: 1.3,
        ry: 1.2,
        cx: 1,
        cy: 0,
        colors: [Color(0xFF4A3824), Color(0xFF1D1610)],
        stops: [0, 0.62],
      ),
      radius: const BorderRadius.all(Radius.circular(26)),
      shadows: const [
        CssShadow(y: 22, blur: 44, spread: -26, color: Color(0xBF17120E)),
      ],
      clip: true,
      child: Stack(
        children: [
          const Positioned.fill(
            child: BlendLayer(
              mode: BlendMode.softLight,
              opacity: 0.35,
              child: Image(
                image: AssetImage('assets/images/ripple.webp'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Eyebrow(l.plDueLabel, onDark: true, inline: false),
                    ),
                    Gaps.x10,
                    CssBox(
                      height: 26,
                      gradient: CustomColors.champBtn,
                      radius: const BorderRadius.all(
                        Radius.circular(Radii.pill),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Ic(
                            AppIcon.check,
                            size: 13,
                            color: Color(0xFF2A1E12),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            l.plNothingNow,
                            style: type.bodyFont(
                              size: 12,
                              weight: 650,
                              height: type.baseHeight,
                              color: const Color(0xFF2A1E12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Gaps.y16,
                total != null
                    ? Money(
                        total!,
                        exact: true,
                        style: type.displayFont(
                          size: 38,
                          weight: 700,
                          em: -0.02,
                          color: CustomColors.nightFg,
                        ),
                      )
                    : Text(
                        l.bfQuote,
                        style: type.displayFont(
                          size: 38,
                          weight: 700,
                          em: -0.02,
                          color: CustomColors.goldInk,
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  const _HowStep({required this.n, required this.text});

  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CssBox(
          width: 24,
          height: 24,
          color: CustomColors.goldSoft,
          radius: const BorderRadius.all(Radius.circular(12)),
          alignment: Alignment.center,
          child: Text(
            '$n',
            style: type.bodyFont(
              size: 12,
              weight: 700,
              height: type.baseHeight,
              color: CustomColors.goldInk,
            ),
          ),
        ),
        Gaps.x12,
        Expanded(
          child: Text(
            text,
            style: type.bodyFont(
              size: 14,
              height: 1.45,
              color: CustomColors.ink2,
            ),
          ),
        ),
      ],
    );
  }
}
