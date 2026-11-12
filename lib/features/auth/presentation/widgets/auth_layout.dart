import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';

/// `.auth-ripple`: the texture fading out under the top of auth screens.
class AuthRipple extends StatelessWidget {
  const AuthRipple({super.key});

  @override
  Widget build(BuildContext context) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    height: 320,
    child: IgnorePointer(
      child: Opacity(
        opacity: 0.5,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
            stops: [0, 0.2, 1],
          ).createShader(rect),
          child: Image.asset(
            'assets/images/ripple.webp',
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        ),
      ),
    ),
  );
}

/// The prototype's `AuthLayout`.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    this.sub,
    required this.child,
    this.footer,
    this.back = true,
  });

  /// False on a step that can't be gone back from (the sign-up's mobile).
  final bool back;
  final String title;
  final String? sub;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Screen(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AuthRipple(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppNavBar(back: back),
              AppScroll(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(kGutter, 6, kGutter, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 24,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            const Sparkle(size: 26),
                            BalancedText(title, style: type.h1.size(32)),
                            if (sub != null)
                              Text(
                                sub!,
                                style: type
                                    .bodyFont(size: 15.5)
                                    .copyWith(color: CustomColors.ink3),
                              ),
                          ],
                        ),
                        child,
                      ],
                    ),
                  ),
                  if (footer != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        28,
                        kGutter,
                        0,
                      ),
                      child: footer,
                    ),
                  const EndSpace(small: true),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// `.auth-foot`'s line: a muted sentence, then an inline `.link-btn`.
class AuthFoot extends StatelessWidget {
  const AuthFoot({
    super.key,
    required this.text,
    required this.link,
    required this.onPressed,
  });

  final String text, link;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Text.rich(
      TextSpan(
        style: type
            .bodyFont(size: type.baseSize)
            .copyWith(color: CustomColors.ink3),
        children: [
          TextSpan(text: '$text '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: LinkButton(label: link, onPressed: onPressed),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// `.or`: a line, the word, a line.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: CustomColors.line2)),
    );
    return Row(
      spacing: 12,
      children: [
        line,
        Text(
          label,
          style: context.type.bodyFont(size: 13, color: CustomColors.ink4),
        ),
        line,
      ],
    );
  }
}

/// `.gate-art`'s corner icon, per reason: the prototype's map.
AppIcon gateIcon(String reason) => switch (reason) {
  'request' => AppIcon.chat,
  'bookings' => AppIcon.bookings,
  'notifications' => AppIcon.bell,
  'profile' => AppIcon.user,
  'address' => AppIcon.pin,
  'cancel' => AppIcon.calX,
  'shop' => AppIcon.bag,
  _ => AppIcon.calPlus,
};
