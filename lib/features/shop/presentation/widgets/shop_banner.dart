import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/boot_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/shop_entities.dart';
import '../viewmodels/shop_store.dart';
import 'product_art.dart';
import 'shop_parts.dart';

/// Home's "Meet Cleany Shop" banner: opens the Shop tab.
class ShopBanner extends StatelessWidget {
  const ShopBanner({super.key});

  static const _mask = [
    Color(0x00000000),
    Color(0x59000000),
    Color(0xD9000000),
    Color(0xFF000000),
  ];
  static const _stops = [0.0, 0.24, 0.46, 0.62];

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final rtl = context.isRtl;
    return PressScale(
      scale: 0.99,
      onTap: () => context.goTab(AppRoutes.shopTab),
      child: CssBox(
        height: 196,
        color: CustomColors.night,
        radius: const BorderRadius.all(Radius.circular(24)),
        shadows: const [
          CssShadow(spread: 1, color: Color(0x47C9A86A)),
          CssShadow(y: 16, blur: 34, spread: -20, color: Color(0xBF17120E)),
        ],
        clip: true,
        child: Stack(
          children: [
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              width: 0.58 * (MediaQuery.sizeOf(context).width - 2 * kGutter),
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) =>
                    (rtl
                            ? const LinearGradient(
                                begin: Alignment.centerRight,
                                end: Alignment.centerLeft,
                                colors: _mask,
                                stops: _stops,
                              )
                            : const LinearGradient(
                                colors: _mask,
                                stops: _stops,
                              ))
                        .createShader(r),
                child: const Photo(src: 'prod-shelf', pos: '58% 46%'),
              ),
            ),
            FractionallySizedBox(
              widthFactor: 0.6,
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 18),
                child: // A fixed-height banner: its words grow up to 1.1 (no overflow at 1.3).
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      rtl
                          ? Eyebrow(l.spBannerE, onDark: true, inline: false)
                          : _BannerEyebrow(l.spBannerE),
                      const SizedBox(height: 7),
                      Text(
                        l.spBannerT1,
                        style: type.displayFont(
                          size: 24,
                          weight: 650,
                          em: -0.02,
                          height: 1.04,
                          color: CustomColors.white,
                        ),
                      ),
                      GoldText(
                        l.shopT,
                        style: type.displayFont(
                          size: 24,
                          weight: 650,
                          em: -0.02,
                          height: 1.04,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        l.shopSub,
                        style: type.bodyFont(
                          size: 13,
                          height: 1.35,
                          color: CustomColors.nightFg2,
                        ),
                      ),
                      const SizedBox(height: 11),
                      CssBox(
                        height: 36,
                        gradient: CustomColors.champBtn,
                        radius: pillR,
                        shadows: const [
                          CssShadow(
                            y: 10,
                            blur: 22,
                            spread: -14,
                            color: Color(0xE6C9A86A),
                          ),
                          CssShadow(
                            y: 1,
                            color: Color(0x80FFFFFF),
                            inset: true,
                          ),
                        ],
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l.spShopNow,
                              style: type.bodyFont(
                                size: 13.5,
                                weight: 650,
                                height: type.baseHeight,
                                color: const Color(0xFF2A1F12),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Ic(
                              AppIcon.arrow,
                              size: 13.5,
                              color: Color(0xFF2A1F12),
                              flip: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.sp-banner .eyebrow` (10.5px; Arabic keeps `.eyebrow`'s own size).
class _BannerEyebrow extends StatelessWidget {
  const _BannerEyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: 0.7,
          child: Container(width: 18, height: 1, color: CustomColors.gold),
        ),
        Gaps.x10,
        Flexible(
          child: Text(
            type.upper(text),
            style: type.eyebrow.size(10.5).copyWith(color: CustomColors.gold),
          ),
        ),
      ],
    );
  }
}

/// "Keep it fresh between visits", after a booking request.
class KeepFresh extends ConsumerWidget {
  const KeepFresh({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(shopStoreProvider).value;
    if (data == null || !ref.watch(shopEnabledProvider)) {
      return const SizedBox.shrink();
    }
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final picks = [
      for (final p in data.catalog.products)
        if (p.team) p,
    ];
    // No product the server marks `usedByTeam`: no card.
    if (picks.isEmpty) return const SizedBox.shrink();
    return CssBox(
      color: CustomColors.paper,
      radius: const BorderRadius.all(Radius.circular(24)),
      padding: const EdgeInsets.all(16),
      shadows: const [
        CssShadow(spread: 1, color: Color(0x73C9A86A)),
        CssShadow(spread: 6, color: Color(0x1FC9A86A)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(l.shopT),
          const SizedBox(height: 8),
          Text(
            l.spFreshT,
            style: type.displayFont(
              size: 19,
              weight: 650,
              em: -0.015,
              height: 1.15,
              color: CustomColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.spFreshB,
            style: type.bodyFont(
              size: 13,
              height: 1.4,
              color: CustomColors.ink3,
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < picks.length; i++) ...[
                  if (i > 0) Gaps.x8,
                  Expanded(
                    child: _FreshCell(p: picks[i], fmt: fmt),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            block: true,
            variant: ButtonVariant.ink,
            iconEnd: AppIcon.arrow,
            label: l.spFreshGo,
            onPressed: () => context.goTab(AppRoutes.shopTab),
          ),
        ],
      ),
    );
  }
}

class _FreshCell extends StatelessWidget {
  const _FreshCell({required this.p, required this.fmt});

  final ShopProduct p;
  final Fmt fmt;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return PressScale(
      scale: 1,
      onTap: () => context.pushTo(AppRoutes.productOf(p.id)),
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(16)),
        shadows: const [CssShadow.line(CustomColors.line)],
        clip: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ArtTile(
              category: p.category,
              height: 74,
              child: ProductArt(art: p.art, photo: p.photo),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 7, 8, 0),
              child: Text(
                fmt.l(p.name),
                style: type.bodyFont(
                  size: 11.5,
                  weight: 600,
                  height: 1.2,
                  color: CustomColors.ink,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 3, 8, 8),
              child: Money(
                p.price,
                exact: true,
                style: type.displayFont(
                  size: 12,
                  weight: 650,
                  height: type.baseHeight,
                  color: CustomColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
