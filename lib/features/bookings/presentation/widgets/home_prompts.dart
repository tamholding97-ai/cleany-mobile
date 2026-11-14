import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/domain/services/booking_engine.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/presentation/widgets/form_parts.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import 'booking_parts.dart';

/// Home's "How was your clean?": the last visit not rated that can still
/// be (the server's `can.review`; the sample's 21 days).
class HomeRatePrompt extends ConsumerWidget {
  const HomeRatePrompt({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bookingDataProvider);
    if (data == null) return const SizedBox.shrink();
    final now = ref.read(bookingClockProvider)();
    final useApi = ref.watch(useApiProvider);
    final list =
        data.repo
            .list()
            .where(
              (b) =>
                  b.status == 'completed' &&
                  b.reviewId == null &&
                  (b.canReview ??
                      (!useApi && now - (b.completedAt ?? b.end) < 21 * kDay)),
            )
            .toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    if (list.isEmpty) return const SizedBox.shrink();
    final b = list.first;
    final l = context.l10n;
    final fmt = context.fmt;
    return Pad(
      child: Padding(
        padding: const EdgeInsets.only(top: 22),
        child: CssBox(
          color: CustomColors.goldSoft,
          radius: const BorderRadius.all(Radius.circular(22)),
          shadows: const [CssShadow.line(Color(0x59C9A86A))],
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              VisitVisual(
                booking: b,
                catalog: data.catalog,
                width: 56,
                height: 56,
                radius: const BorderRadius.all(Radius.circular(16)),
              ),
              Gaps.x14,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.howWas(visitShort(context, data.catalog, b)),
                      style: context.strong,
                    ),
                    Text(
                      '${fmt.date(b.startAt)} · ${teamNames(context, data, b)}',
                      style: context.tinyMuted,
                    ),
                    Gaps.y6,
                    Row(
                      children: [
                        for (var i = 1; i <= 5; i++) ...[
                          if (i > 1) Gaps.x4,
                          PressScale(
                            scale: 0.85,
                            semanticLabel: l.starsLabel(i),
                            onTap: () => context.pushTo(
                              '${AppRoutes.rateOf(b.id)}?rating=$i',
                            ),
                            child: const Ic(
                              AppIcon.starLine,
                              size: 25,
                              color: Color(0xFFB58A48),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home's "Book again": the last two different visits.
class HomeBookAgain extends ConsumerWidget {
  const HomeBookAgain({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bookingDataProvider);
    if (data == null) return const SizedBox.shrink();
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final recent =
        data.repo.list().where((b) => b.status == 'completed').toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    final seen = <String>{};
    final rebook = <Booking>[
      for (final b in recent)
        if (seen.add(visitName(context, data.catalog, b))) b,
    ].take(2).toList();
    if (rebook.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecHead(
            eyebrow: l.recent,
            title: l.bookAgain,
            action: l.history,
            onAction: () => context.goTab(AppRoutes.bookingsTab),
          ),
          Pad(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, b) in rebook.indexed) ...[
                  if (i > 0) Gaps.y8,
                  CssBox(
                    color: CustomColors.card,
                    radius: const BorderRadius.all(Radius.circular(20)),
                    border: Border.all(color: CustomColors.line),
                    shadows: Shadows.sh1,
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: [
                        VisitVisual(
                          booking: b,
                          catalog: data.catalog,
                          width: 56,
                          height: 56,
                          radius: const BorderRadius.all(Radius.circular(16)),
                        ),
                        Gaps.x12,
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                context.pushTo(AppRoutes.bookingOf(b.id)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  visitName(context, data.catalog, b),
                                  style: type.rowTitle,
                                ),
                                RowSub(
                                  '${companyName(context, data, b)} · '
                                  '${hoursText(context, b.hours)} · '
                                  '${fmt.dayMonth(b.startAt)}',
                                ),
                              ],
                            ),
                          ),
                        ),
                        Gaps.x12,
                        AppButton(
                          size: ButtonSize.sm,
                          variant: ButtonVariant.soft,
                          icon: AppIcon.refresh,
                          label: l.rebook,
                          onPressed: () => rebookOf(context, ref, b),
                        ),
                      ],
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
}
