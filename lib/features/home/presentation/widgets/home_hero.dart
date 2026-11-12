import 'package:flutter/material.dart';

import '../../../../app/shell/reveal.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../domain/entities/upcoming_visit.dart';

/// `.home-hero`: photo, ripple, header row, address pill, greeting, search
/// and checks.
class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.signedIn,
    this.known = true,
    required this.address,
    required this.firstName,
    required this.greeting,
    required this.unread,
    required this.shopOn,
    required this.onNotifications,
    required this.onContact,
    required this.onAddress,
    required this.onSignIn,
    required this.onSearch,
  });

  final bool signedIn;

  /// False before it's settled who is here: the pill keeps its place, empty.
  final bool known;
  final HomeAddress? address;
  final String firstName;
  final String greeting;
  final int unread;
  final bool shopOn;
  final VoidCallback onNotifications, onContact, onAddress, onSignIn, onSearch;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sat = MediaQuery.paddingOf(context).top;
    final rtl = context.isRtl;
    final type = context.type;
    final title = type.display(rtl ? 33 : 40, color: CustomColors.white);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
      child: ColoredBox(
        color: CustomColors.night,
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: rtl ? Alignment.centerLeft : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: 0.72,
                  heightFactor: 1,
                  child: Opacity(
                    opacity: 0.55,
                    child: RevealMedia(
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (rect) => CssLinearGradient(
                          angle: rtl ? 90 : 270,
                          colors: const [Color(0xFF000000), Color(0x00000000)],
                          stops: const [0.25, 0.96],
                        ).createShader(rect),
                        child: Image.asset(
                          'assets/images/header-still.webp',
                          fit: BoxFit.cover,
                          alignment: const Alignment(0.2, -0.2),
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: BlendLayer(
                mode: BlendMode.softLight,
                opacity: 0.22,
                child: Image(
                  image: AssetImage('assets/images/ripple.webp'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(kGutter, sat + 8, kGutter, 66),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Reveal(
                    index: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Logo(height: 30),
                        Row(
                          children: [
                            AppIconButton(
                              icon: AppIcon.bell,
                              variant: IconButtonVariant.onDark,
                              label: unread > 0
                                  ? l.notificationsUnread(unread)
                                  : l.notificationsT,
                              onPressed: onNotifications,
                              children: [
                                if (unread > 0) _HdrBadge(count: unread),
                              ],
                            ),
                            Gaps.x8,
                            AppIconButton(
                              icon: AppIcon.headset,
                              variant: IconButtonVariant.onDark,
                              label: l.hotline,
                              onPressed: onContact,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Gaps.y16,
                  Reveal(
                    index: 1,
                    child: !known
                        ? const SizedBox(height: 38)
                        : signedIn
                        ? _AddrPill(
                            lead: AppIcon.pinFill,
                            bold: address?.label,
                            rest: address?.line,
                            plain: l.addAddress,
                            trail: AppIcon.caretDown,
                            onTap: onAddress,
                          )
                        : _AddrPill(
                            lead: AppIcon.user,
                            bold: l.guestPill,
                            rest: l.guestPillB,
                            plain: '',
                            trail: AppIcon.arrow,
                            guest: true,
                            onTap: onSignIn,
                          ),
                  ),
                  Gaps.y16,
                  Reveal(
                    index: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow(
                            '$greeting${firstName.isEmpty ? '' : '${l.comma} $firstName'}',
                            onDark: true,
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 310),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 12, 0, 2),
                              child: _HeroTitle(
                                first: l.hero1,
                                gold: l.hero2,
                                style: title,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Gaps.y16,
                  Reveal(
                    index: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: PressScale(
                        scale: 0.985,
                        onTap: onSearch,
                        haptic: false,
                        semanticLabel: shopOn ? l.heroSearchShop : l.heroSearch,
                        child: CssBox(
                          height: 56,
                          color: const Color(0xF5FFFDFA),
                          radius: BorderRadius.circular(18),
                          shadows: const [
                            CssShadow(
                              y: 14,
                              blur: 30,
                              spread: -18,
                              color: Color(0xB3000000),
                            ),
                            CssShadow.line(Color(0x80FFFFFF)),
                          ],
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              const Ic(
                                AppIcon.search,
                                size: 21,
                                color: CustomColors.goldInk,
                              ),
                              Gaps.x12,
                              Expanded(
                                child: Text(
                                  shopOn ? l.heroSearchShop : l.heroSearch,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.bodyFont(
                                    size: 15,
                                    color: CustomColors.ink3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gaps.y16,
                  Reveal(
                    index: 4,
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        for (final t in [l.chk1, l.chk2, l.chk3])
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Ic(
                                AppIcon.check,
                                size: 14,
                                color: CustomColors.gold,
                              ),
                              Gaps.x6,
                              Text(
                                t,
                                style: type.bodyFont(
                                  size: 12.5,
                                  color: CustomColors.nightFg2,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroTitle extends StatelessWidget {
  const _HeroTitle({
    required this.first,
    required this.gold,
    required this.style,
  });

  final String first, gold;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textDirection: Directionality.of(context),
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: '$first '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GoldText(gold, style: style),
          ),
        ],
      ),
    );
  }
}

class _HdrBadge extends StatelessWidget {
  const _HdrBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: 1,
    end: 0,
    child: CssBox(
      constraints: const BoxConstraints(minWidth: 17),
      height: 17,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      color: CustomColors.err,
      radius: BorderRadius.circular(9),
      shadows: const [CssShadow(spread: 2, color: CustomColors.night)],
      alignment: Alignment.center,
      child: Text(
        count > 9 ? '9+' : '$count',
        style: context.type.bodyFont(
          size: 10.5,
          weight: 700,
          height: 1,
          color: CustomColors.white,
        ),
      ),
    ),
  );
}

class _AddrPill extends StatelessWidget {
  const _AddrPill({
    required this.lead,
    required this.bold,
    required this.rest,
    required this.plain,
    required this.trail,
    this.guest = false,
    required this.onTap,
  });

  final AppIcon lead, trail;
  final String? bold, rest;
  final String plain;
  final bool guest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final base = type.bodyFont(size: 13.5, color: CustomColors.nightFg2);
    final b = bold;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: PressScale(
        scale: 1,
        haptic: false,
        onTap: onTap,
        child: Glass(
          blur: 10,
          radius: BorderRadius.circular(Radii.pill),
          child: CssBox(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: const Color(0x1AF1E9DC),
            radius: BorderRadius.circular(Radii.pill),
            shadows: const [CssShadow.line(Color(0x26F1E9DC))],
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Ic(lead, size: 16, color: CustomColors.gold),
                Gaps.x8,
                Flexible(
                  child: Text.rich(
                    b == null
                        ? TextSpan(text: plain, style: base)
                        : TextSpan(
                            style: base,
                            children: [
                              TextSpan(
                                text: b,
                                style: base
                                    .weight(600)
                                    .copyWith(color: CustomColors.nightFg),
                              ),
                              TextSpan(text: ' · $rest'),
                            ],
                          ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Gaps.x8,
                Opacity(
                  opacity: guest ? 0.8 : 1,
                  child: Ic(
                    trail,
                    size: guest ? 14 : 16,
                    color: CustomColors.gold,
                    flip: guest,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
