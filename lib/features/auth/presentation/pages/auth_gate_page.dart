import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/providers/payment_methods_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../widgets/auth_layout.dart';

/// The names of the ways to pay the server lists as `available` (cash only
/// while [cashOnlyProvider] is on); none: the gate makes no payment claim.
List<String> gatePayNames(
  List<Map<String, dynamic>> methods, {
  required bool cashOnly,
}) => [
  for (final m in methods)
    if (m['available'] == true &&
        (!cashOnly || m['key'] == 'cash') &&
        '${m['name'] ?? ''}'.trim().isNotEmpty)
      '${m['name']}'.trim(),
];

const _reasons = [
  'book',
  'request',
  'bookings',
  'notifications',
  'profile',
  'address',
  'cancel',
  'shop',
];

/// The prototype's `AuthGate`: guests can browse everything, and this opens
/// when something needs an account. Leaving drops the saved place, so a
/// later sign-in starts at Home.
class AuthGatePage extends ConsumerWidget {
  const AuthGatePage({super.key, this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final r = _reasons.contains(reason) ? reason! : 'book';
    final signedIn = ref.watch(authSessionProvider).value ?? false;
    final pay = gatePayNames(
      ref
              .watch(dashboardConfigProvider)
              .value
              ?.valuesOf(
                r == 'shop' ? 'shopPaymentMethods' : 'paymentMethods',
              ) ??
          const [],
      cashOnly: ref.watch(cashOnlyProvider),
    );
    final items = [
      ...r == 'shop' ? [l.gateShop1, l.gateShop2] : [l.gate1, l.gate2],
      if (pay.isNotEmpty) l.gatePay(pay.join(', ')),
    ];
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) ref.read(pendingLinkProvider.notifier).take();
      },
      child: Screen(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AuthRipple(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppNavBar(),
                AppScroll(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        kGutter,
                        6,
                        kGutter,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 24,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FadeUp(
                              duration: const Duration(milliseconds: 450),
                              child: _GateArt(icon: gateIcon(r)),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              Eyebrow(l.gateE, inline: false),
                              BalancedText(
                                context.t('gate_t_$r'),
                                style: type.h1.size(30),
                              ),
                              Text(
                                l.gateB,
                                style: type
                                    .bodyFont(size: 15.5)
                                    .copyWith(color: CustomColors.ink3),
                              ),
                            ],
                          ),
                          _GateList(items: items),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              AppButton(
                                block: true,
                                label: l.createAccount,
                                iconEnd: AppIcon.arrow,
                                onPressed: signedIn
                                    ? null
                                    : () => context.pushTo(AppRoutes.signUp),
                              ),
                              AppButton(
                                block: true,
                                variant: ButtonVariant.ghost,
                                label: l.signIn,
                                onPressed: signedIn
                                    ? null
                                    : () => context.pushTo(AppRoutes.signIn),
                              ),
                            ],
                          ),
                          Center(
                            child: LinkButton(
                              label: l.keepBrowsing,
                              onPressed: () => context.back<void>(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const EndSpace(small: true),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GateArt extends StatelessWidget {
  const _GateArt({required this.icon});

  final AppIcon icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 84,
    height: 84,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        const CssBox(
          width: 84,
          height: 84,
          radius: BorderRadius.all(Radius.circular(28)),
          gradient: CssRadialGradient.ellipse(
            rx: 1.3,
            ry: 1.2,
            cx: 1,
            cy: 0,
            colors: [Color(0xFF4A3824), Color(0xFF1D1610)],
            stops: [0, 0.62],
          ),
          shadows: [
            CssShadow(y: 18, blur: 36, spread: -18, color: Color(0xB317120E)),
          ],
          alignment: Alignment.center,
          child: Sparkle(size: 44),
        ),
        PositionedDirectional(
          bottom: -10,
          end: -10,
          child: CssBox(
            width: 38,
            height: 38,
            radius: const BorderRadius.all(Radius.circular(13)),
            gradient: CustomColors.champBtn,
            shadows: const [CssShadow(spread: 3, color: CustomColors.paper)],
            alignment: Alignment.center,
            child: Ic(icon, size: 19, color: const Color(0xFF2A1E12)),
          ),
        ),
      ],
    ),
  );
}

class _GateList extends StatelessWidget {
  const _GateList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(20)),
    shadows: const [CssShadow.line(CustomColors.line)],
    // `padding: 14px 16px` inside a 1px border.
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 17),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        for (final item in items)
          Row(
            spacing: 10,
            children: [
              const Ic(AppIcon.check, size: 17, color: CustomColors.ok),
              Expanded(
                child: Text(
                  item,
                  style: context.type.bodyFont(
                    size: 14.5,
                    color: CustomColors.ink,
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
  );
}
