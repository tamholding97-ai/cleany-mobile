import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/toast.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../profile/domain/entities/account_entities.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/booking_text.dart';
import '../../domain/entities/support_entities.dart';
import '../providers/support_providers.dart';

/// The prototype's `Rate`.
class RatePage extends ConsumerStatefulWidget {
  const RatePage({super.key, required this.id, this.rating});

  final String id;
  final String? rating;

  @override
  ConsumerState<RatePage> createState() => _RatePageState();
}

class _RatePageState extends ConsumerState<RatePage> {
  late int _rating = (int.tryParse(widget.rating ?? '') ?? 0).clamp(0, 5);
  final _tags = <String>{};
  final _comment = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit(AccountBooking b) async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountBookingsSourceProvider)
        .submitReview(
          b.id,
          rating: _rating,
          tags: _tags.toList(),
          comment: _comment.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        ref.invalidate(accountBookingsProvider);
        AppToast.show(l.reviewThanks, icon: AppIcon.star);
        context.back();
      },
      error: (e) => setState(
        () => _err = switch (e.errorCode) {
          'already_reviewed' => l.rvErrAlreadyReviewed,
          'not_completed' => l.rvErrNotCompleted,
          _ => l.errGeneric,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(accountBookingsProvider);
    final catalogAsync = ref.watch(catalogProvider);
    final bookings = bookingsAsync.value;
    final catalog = catalogAsync.value;
    final b = bookings?.where((x) => x.id == widget.id).firstOrNull;
    // Offline: the shared error, not an empty page (QA).
    if (bookings == null || catalog == null) {
      if (failureOf([bookingsAsync, catalogAsync]) case final e?) {
        return LoadFailedScreen(error: e, title: context.l10n.rateClean);
      }
    }
    if ((bookings == null && bookingsAsync.isLoading) ||
        (catalog == null && catalogAsync.isLoading)) {
      return PageSkeleton(
        navTitle: context.l10n.rateClean,
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonCard(leading: 56, leadingRadius: 16),
                SizedBox(height: 20),
                Skeleton(height: 120, radius: Radii.lg),
                SizedBox(height: 16),
                Skeleton(height: 110, radius: Radii.md),
              ],
            ),
          ),
        ],
      );
    }
    if (b == null || catalog == null) {
      return const Screen(children: [AppNavBar()]);
    }
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final company = catalog.companyById(b.providerId);
    final isCleany = b.providerId == 'cleany';
    // The server's tags (`values.reviewTags`, with `positive`).
    final tags = ref.watch(reviewTagsProvider).value ?? const <ReviewTag>[];
    final pool = _rating >= 4
        ? [
            for (final t in tags)
              if (t.positive) t,
          ]
        : _rating > 0
        ? [
            for (final t in tags)
              if (!t.positive) t,
          ]
        : const <ReviewTag>[];
    // "Grace and Maria", not "Grace, Maria".
    final names = joinNames(l, [for (final e in b.team) fmt.l(e.short)]);
    return Screen(
      children: [
        AppNavBar(title: l.rateClean, titleAlways: true),
        AppScroll(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 150,
                    child: Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        SvcVisual(
                          img: b.img,
                          pos: b.pos,
                          icon: AppIcon.fromName(b.icon) ?? AppIcon.broom,
                          tint: b.tint == null ? null : Color(b.tint!),
                          isCleany: isCleany,
                          companyColor: Color(company.color),
                          companyColor2: Color(company.color2),
                          radius: const BorderRadius.all(Radius.circular(26)),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -32,
                          child: Center(child: _RateTeam(booking: b)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30 + 20),
                  Column(
                    children: [
                      BalancedText(
                        l.howDid(names.isEmpty ? l.yourTeam : names),
                        style: type.h1,
                        textAlign: TextAlign.center,
                      ),
                      Gaps.y6,
                      Text(
                        '${b.visitName(fmt)} · ${fmt.date(b.start)}',
                        textAlign: TextAlign.center,
                        style: type.small.copyWith(color: CustomColors.ink3),
                      ),
                    ],
                  ),
                  Gaps.y20,
                  // Each star sits in a text line of its 40px font size,
                  // taller than the star by the language's line height.
                  Padding(
                    padding: EdgeInsets.only(
                      top: 2.5,
                      bottom: 40 * type.baseHeight - 42.5,
                    ),
                    child: StarPick(
                      value: _rating,
                      onChanged: (v) => setState(() {
                        _rating = v;
                        _tags.clear();
                      }),
                    ),
                  ),
                  if (_rating > 0) ...[
                    // `margin-top: -8px` on a 20px gap.
                    Gaps.y12,
                    FadeUp(
                      key: ValueKey(_rating),
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        context.t('rate_word_$_rating'),
                        textAlign: TextAlign.center,
                        style: type
                            .displayFont(size: 20, weight: 650)
                            .copyWith(color: CustomColors.goldInk),
                      ),
                    ),
                  ],
                  if (pool.isNotEmpty) ...[
                    Gaps.y20,
                    Field(
                      label: _rating >= 4 ? l.whatWentWell : l.whatToImprove,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final x in pool)
                            AppChip(
                              label: fmt.l(x.name),
                              on: _tags.contains(x.id),
                              onTap: () => setState(() {
                                if (!_tags.remove(x.id)) _tags.add(x.id);
                              }),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (_rating > 0) ...[
                    Gaps.y20,
                    Field(
                      label: l.writeReview,
                      optional: true,
                      child: AppTextArea(
                        controller: _comment,
                        rows: 4,
                        // `limits.review_comment`; the spec's if not sent.
                        maxLength: BK.limitMax('review_comment') ?? 1000,
                        placeholder: l.writeReviewPh,
                      ),
                    ),
                  ],
                  if (_rating > 0 && _rating <= 2) ...[
                    Gaps.y20,
                    Note(
                      icon: AppIcon.chat,
                      tone: NoteTone.warn,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${l.lowRatingNote} '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: LinkButton(
                                label: l.reportProblem,
                                onPressed: () => context.pushTo(
                                  '${AppRoutes.newTicket}?bookingId=${b.id}',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_err != null) ...[Gaps.y20, FormError(message: _err)],
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
        BottomBar(
          children: [
            Expanded(
              child: AppButton(
                block: true,
                loading: _busy,
                label: l.submitReview,
                onPressed: _rating > 0 ? () => _submit(b) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// `.rate-team`: large avatars ringed in `--paper`, overlapped by 14.
class _RateTeam extends StatelessWidget {
  const _RateTeam({required this.booking});

  final AccountBooking booking;

  @override
  Widget build(BuildContext context) {
    final team = booking.team;
    if (team.isEmpty) return const SizedBox.shrink();
    const size = 64.0, step = 50.0;
    final fmt = context.fmt;
    return SizedBox(
      width: size + step * (team.length - 1),
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < team.length; i++)
            PositionedDirectional(
              start: i * step,
              top: 0,
              child: CssBox(
                width: size,
                height: size,
                color: Color(team[i].tone),
                radius: const BorderRadius.all(Radius.circular(size / 2)),
                shadows: const [
                  CssShadow(spread: 4, color: CustomColors.paper),
                ],
                alignment: Alignment.center,
                child: Text(
                  initialsOf(fmt.l(team[i].name)),
                  style: context.type.bodyFont(
                    size: 22,
                    weight: 700,
                    em: 0.02,
                    color: CustomColors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
