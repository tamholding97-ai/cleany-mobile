import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/shop_entities.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_parts.dart';
import '../widgets/shop_text.dart';

/// `OrderPlaced`: the dark confirmation.
class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ShopGate(
    nav: false,
    builder: (context, data) {
      final o = data.orderOf(id);
      if (o == null) return const Screen(dark: true, children: []);
      return _Placed(order: o);
    },
  );
}

class _Placed extends StatelessWidget {
  const _Placed({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final sat = MediaQuery.paddingOf(context).top;
    final sab = MediaQuery.paddingOf(context).bottom;
    final sub = o.isVisit
        ? l.spPlacedBVisit(fmt.date(o.delivery.from), fmt.time(o.delivery.from))
        : l.spPlacedB(context.orderWhen(o, inside: true));
    return Screen(
      dark: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: CssRadialGradient.ellipse(
                rx: 1.3,
                ry: 0.7,
                cx: 0.5,
                cy: 0,
                colors: [Color(0xFF2C2219), Color(0xFF17120E)],
                stops: [0, 0.55],
              ),
            ),
          ),
          // `.succ-glow`.
          Positioned(
            top: 30,
            left: MediaQuery.sizeOf(context).width / 2 - 220,
            width: 440,
            height: 440,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: CssRadialGradient.circle(
                    colors: [Color(0x3DE1C99A), Color(0x00E1C99A)],
                    stops: [0, 0.62],
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppScroll(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      kGutter,
                      sat + 30,
                      kGutter,
                      22,
                    ),
                    child: Column(
                      children: [
                        const _Burst(),
                        Eyebrow(
                          o.store == null ? l.shopT : fmt.l(o.store!.name),
                          onDark: true,
                          inline: false,
                        ),
                        const SizedBox(height: 10),
                        BalancedText(
                          l.spPlacedT,
                          textAlign: TextAlign.center,
                          style: type.display(34, color: CustomColors.nightFg),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 310),
                          child: Text(
                            sub,
                            textAlign: TextAlign.center,
                            style: type.body.copyWith(
                              color: CustomColors.nightFg2,
                            ),
                          ),
                        ),
                        Gaps.y16,
                        _RefChip(text: o.ref),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kGutter),
                    child: CssBox(
                      color: const Color(0x0FF1E9DC),
                      radius: const BorderRadius.all(Radius.circular(24)),
                      shadows: const [CssShadow.line(Color(0x1AF1E9DC))],
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final x in o.items)
                                _PlacedItem(key: ValueKey(x.id), item: x),
                            ],
                          ),
                          Gaps.y14,
                          _PayLine(order: o),
                        ],
                      ),
                    ),
                  ),
                  Gaps.y20,
                ],
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: CssLinearGradient(
                    angle: 0,
                    colors: [Color(0xFF17120E), Color(0x0017120E)],
                    stops: [0.72, 1],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(kGutter, 22, kGutter, 12 + sab),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppButton(
                        block: true,
                        iconEnd: AppIcon.arrow,
                        label: l.spTrackOrder,
                        onPressed: () =>
                            context.replaceTo(AppRoutes.shopOrderOf(o.id)),
                      ),
                      Gaps.y14,
                      AppButton(
                        block: true,
                        variant: ButtonVariant.ghost,
                        onDark: true,
                        label: l.spKeepShopping,
                        onPressed: () => context.goTab(AppRoutes.shopTab),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayLine extends StatelessWidget {
  const _PayLine({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final l = context.l10n;
    final type = context.type;
    final text = o.payment.status == 'paid'
        ? l.paidOnline
        : o.payment.method == ShopPay.cash
        ? l.spPayCashDue
        : l.spPayCardDue;
    return Row(
      children: [
        Ic(
          o.payment.method == ShopPay.cash ? AppIcon.cash : AppIcon.card,
          size: 20,
          color: CustomColors.gold,
        ),
        Gaps.x10,
        Expanded(
          child: Text(
            text,
            style: type.bodyFont(
              size: 14,
              height: type.baseHeight,
              color: CustomColors.nightFg2,
            ),
          ),
        ),
        Gaps.x10,
        Money(
          o.total,
          exact: true,
          style: type.bodyFont(
            size: 14,
            weight: 700,
            height: type.baseHeight,
            color: CustomColors.nightFg,
          ),
        ),
      ],
    );
  }
}

class _PlacedItem extends StatelessWidget {
  const _PlacedItem({super.key, required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ArtTile(
        category: item.category,
        width: 44,
        height: 44,
        radius: const BorderRadius.all(Radius.circular(12)),
        child: ProductArt(art: item.art, photo: item.photo),
      ),
      Gaps.y4,
      Text(
        '×${item.qty}',
        style: context.type.tiny.copyWith(color: CustomColors.nightFg2),
      ),
    ],
  );
}

/// `.ref-chip`: tap to copy.
class _RefChip extends StatelessWidget {
  const _RefChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => PressScale(
    scale: 1,
    onTap: () async {
      final copied = context.l10n.copied;
      await Clipboard.setData(ClipboardData(text: text));
      AppToast.show(copied, icon: AppIcon.copy);
    },
    child: CssBox(
      height: 38,
      color: const Color(0x14F1E9DC),
      radius: pillR,
      shadows: const [CssShadow.line(Color(0x29F1E9DC))],
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: mono(
              context.type.bodyFont(
                size: 15,
                em: 0.04,
                height: context.type.baseHeight,
                color: CustomColors.nightFg,
              ),
            ),
          ),
          Gaps.x8,
          const Ic(AppIcon.copy, size: 15, color: CustomColors.nightFg),
        ],
      ),
    ),
  );
}

/// `.burst`: the star and its eight sparks.
class _Burst extends StatefulWidget {
  const _Burst();

  @override
  State<_Burst> createState() => _BurstState();
}

class _BurstState extends State<_Burst> with SingleTickerProviderStateMixin {
  static const _total = 1540.0; // the last spark: 120 + 7 × 30 + 1200 ms
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _total.round()),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _at(double ms) => (_c.value * _total - ms).clamp(0, double.infinity);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: SizedBox(
      width: 140,
      height: 140,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final m = Motion.spring.transform((_at(0) / 1000).clamp(0, 1));
          return Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: m.clamp(0, 1),
                child: Transform.scale(
                  scale: m,
                  child: Transform.rotate(
                    angle: (1 - m) * (-120 * pi / 180),
                    child: const _BurstStar(),
                  ),
                ),
              ),
              for (var i = 0; i < 8; i++) _bit(i),
            ],
          );
        },
      ),
    ),
  );

  Widget _bit(int i) {
    final t = (_at(120 + i * 30.0) / 1200).clamp(0.0, 1.0);
    final e = Motion.ease.transform(t);
    final opacity = t < 0.45 ? t / 0.45 : 1 - 0.15 * ((t - 0.45) / 0.55);
    final size = i.isOdd ? 12.0 : 16.0;
    final a = i * 45 * pi / 180;
    return Positioned(
      left: 70 - 8,
      top: 70 - 8,
      child: Opacity(
        opacity: t == 0 ? 0 : opacity.clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: a,
          child: Transform.translate(
            offset: Offset(0, -66 * e),
            child: Transform.scale(
              scale: e,
              child: Sparkle(size: size),
            ),
          ),
        ),
      ),
    );
  }
}

/// `filter: drop-shadow(0 8px 24px rgba(225, 201, 154, .5))`.
class _BurstStar extends StatelessWidget {
  const _BurstStar();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Transform.translate(
        offset: const Offset(0, 8),
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: const Sparkle(size: 86, color: Color(0x80E1C99A)),
        ),
      ),
      const Sparkle(size: 86),
    ],
  );
}
