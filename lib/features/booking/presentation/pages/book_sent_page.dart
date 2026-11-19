import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../bookings/presentation/widgets/bookings_skeletons.dart';
import '../../../../app/providers/refresh_actions.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/riverpod/pull_refresh.dart';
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
import '../../../catalog/domain/entities/catalog.dart';
import '../../../shop/presentation/widgets/shop_banner.dart' show KeepFresh;
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/burst.dart';
import '../widgets/form_parts.dart';
import '../widgets/visit_text.dart';

/// Request received.
class BookSentPage extends ConsumerWidget {
  const BookSentPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bookingDataProvider);
    final b = data?.repo.get(id);
    // A booking that didn't come through the form has nothing to show here.
    // The bookings couldn't load (offline): the shared error.
    if (data == null) return const BookingDetailSkeleton();
    if (b == null || b.form == null) {
      return Screen(dark: true, children: const []);
    }
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final lang = context.lang;
    final sat = MediaQuery.paddingOf(context).top;
    final sab = MediaQuery.paddingOf(context).bottom;
    final co = data.catalog.companyById(b.providerId);
    final est = b.pricing == 'estimate';
    final p = b.form!;
    final st = b.status;
    final timeDone = b.timeSet == true;
    final assigned = const [
      'assigned',
      'in_progress',
      'completed',
    ].contains(st);
    final reviewDone = const [
      'quote_sent',
      'quote_accepted',
      'confirmed',
      'assigned',
      'quote_declined',
    ].contains(st);
    final quoteDone = b.quote != null;
    final when = b.when;
    final whenTxt = when?.immediate == true
        ? BK.L(BK.opt('booking_type', 'immediate'), lang)
        : '${BK.dateText(when?.date, lang)} · '
              '${BK.windowText(when?.date, when?.window, lang)}';
    final names = data.repo
        .teamOf(b)
        .map((e) => fmt.l(e.short))
        .join(l.listSep);
    final steps = est
        ? [
            ('done', l.ssReceived),
            (
              timeDone ? 'done' : 'run',
              timeDone
                  ? l.bfSsTimeDone(fmt.time(b.startAt), fmt.date(b.startAt))
                  : l.bfSsTimeRun,
            ),
            (
              assigned
                  ? 'done'
                  : timeDone
                  ? 'run'
                  : 'wait',
              assigned ? l.ssAssigned(names) : l.bfSsTeam,
            ),
          ]
        : [
            ('done', l.ssReceived),
            (reviewDone ? 'done' : 'run', l.bfSsReview),
            (
              quoteDone
                  ? 'done'
                  : reviewDone
                  ? 'run'
                  : 'wait',
              quoteDone
                  ? l.bfSsQuoteDone(fmt.money(b.quote!.amount, exact: true))
                  : l.bfSsQuoteRun,
            ),
          ];
    final tint = data.catalog.lookOf(b.category)?.tint ?? 0xFF4A3824;
    final tiny = type.tiny.copyWith(color: CustomColors.nightFg2);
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
                // The request just sent, read again (the company may have
                // answered already).
                onRefresh: () => pullRefresh(
                  context,
                  const [],
                  also: [
                    () => data.repo.reload(id),
                    () => refreshBookings(context),
                  ],
                ),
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
                        const BookingBurst(),
                        Eyebrow(l.bfSentE, onDark: true, inline: false),
                        const SizedBox(height: 10),
                        BalancedText(
                          est ? l.bfSentTEst : l.bfSentTQuote,
                          textAlign: TextAlign.center,
                          style: type.display(34, color: CustomColors.nightFg),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 310),
                          child: Text(
                            est
                                ? [
                                    l.bfSentBEst(fmt.l(co.name), whenTxt),
                                    // The server's note (`text.confirm_note`)
                                    // only; none: no sentence of the app's.
                                    if (BK.serverRules &&
                                        BK.textTakes('confirm_note', 'company'))
                                      BK.text('confirm_note', lang, {
                                        'company': fmt.l(co.name),
                                      }),
                                  ].join(' ')
                                : l.bfSentBQuote,
                            textAlign: TextAlign.center,
                            style: type.body.copyWith(
                              color: CustomColors.nightFg2,
                            ),
                          ),
                        ),
                        Gaps.y16,
                        _RefChip(text: b.ref),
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
                          Row(
                            children: [
                              CssBox(
                                width: 46,
                                height: 46,
                                gradient: CssLinearGradient(
                                  angle: 140,
                                  colors: [
                                    Color(tint),
                                    Color.lerp(
                                      const Color(0xFF17120E),
                                      Color(tint),
                                      0.4,
                                    )!,
                                  ],
                                  stops: const [0, 1],
                                ),
                                radius: const BorderRadius.all(
                                  Radius.circular(15),
                                ),
                                alignment: Alignment.center,
                                child: Ic(
                                  AppIcon.fromName(
                                        data.catalog.lookOf(b.category)?.icon,
                                      ) ??
                                      AppIcon.sparkle,
                                  size: 22,
                                  color: CustomColors.white,
                                ),
                              ),
                              Gaps.x12,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      BK.typesText(p, lang),
                                      style: type.bodyFont(
                                        size: type.baseSize,
                                        weight: 600,
                                        height: type.baseHeight,
                                        color: CustomColors.nightFg,
                                      ),
                                    ),
                                    Text(
                                      kitCatName(
                                            context,
                                            data.catalog,
                                            b.category,
                                          ) +
                                          (Catalog.isCleany(co.id)
                                              ? ''
                                              : ' · ${l.byCompany(fmt.l(co.name))}'),
                                      style: tiny,
                                    ),
                                    Text(whenTxt, style: tiny),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 16),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: const BoxDecoration(
                              border: Border.symmetric(
                                horizontal: BorderSide(
                                  color: CustomColors.nightLine,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (i, s) in steps.indexed) ...[
                                  if (i > 0) Gaps.y12,
                                  _Step(state: s.$1, label: s.$2),
                                ],
                              ],
                            ),
                          ),
                          if (est && b.price != null) _pay(context, b),
                        ],
                      ),
                    ),
                  ),
                  Gaps.y16,
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: kGutter),
                    child: KeepFresh(),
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
                        label: l.trackBooking,
                        onPressed: () =>
                            context.replaceTo(AppRoutes.bookingOf(b.id)),
                      ),
                      Gaps.y14,
                      AppButton(
                        block: true,
                        variant: ButtonVariant.ghost,
                        onDark: true,
                        label: l.backHome,
                        onPressed: () => context.resetTo(AppRoutes.homeTab),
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

  Widget _pay(BuildContext context, Booking b) {
    final l = context.l10n;
    final type = context.type;
    final m = b.payMethod;
    return Row(
      children: [
        Ic(
          m == 'cash' ? AppIcon.cash : AppIcon.card,
          size: 20,
          color: CustomColors.gold,
        ),
        Gaps.x10,
        Expanded(
          child: Text(
            m == 'online'
                ? l.paidOnline
                : m == 'cash'
                ? l.payCodHow
                : l.payLaterHow(laterLabel(context, m)),
            style: type.bodyFont(
              size: 14,
              height: type.baseHeight,
              color: CustomColors.nightFg2,
            ),
          ),
        ),
        Gaps.x10,
        Money(
          b.price!.total,
          exact: true,
          style: mono(
            type.bodyFont(
              size: 14,
              weight: 700,
              height: type.baseHeight,
              color: CustomColors.nightFg,
            ),
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.state, required this.label});

  final String state, label;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final done = state == 'done';
    return Row(
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(state),
          tween: Tween(begin: done ? 0.4 : 1, end: 1),
          duration: Duration(milliseconds: done ? 400 : 1),
          curve: Motion.spring,
          builder: (context, s, child) =>
              Transform.scale(scale: s, child: child),
          child: CssBox(
            width: 24,
            height: 24,
            color: done ? null : const Color(0x14F1E9DC),
            gradient: done ? CustomColors.champBtn : null,
            radius: const BorderRadius.all(Radius.circular(12)),
            alignment: Alignment.center,
            child: switch (state) {
              'done' => const Ic(
                AppIcon.checkBold,
                size: 13,
                color: Color(0xFF2A1E12),
              ),
              'run' => const Spinner(size: 14),
              _ => const CssBox(
                width: 5,
                height: 5,
                color: Color(0x4DF1E9DC),
                radius: BorderRadius.all(Radius.circular(2.5)),
              ),
            },
          ),
        ),
        Gaps.x10,
        Expanded(
          child: Text(
            label,
            style: type.bodyFont(
              size: 14.5,
              height: type.baseHeight,
              color: done ? CustomColors.nightFg : CustomColors.nightFg2,
            ),
          ),
        ),
      ],
    );
  }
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
      radius: const BorderRadius.all(Radius.circular(Radii.pill)),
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
