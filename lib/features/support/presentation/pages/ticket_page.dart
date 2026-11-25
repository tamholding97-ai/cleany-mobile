import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/photo_picker.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/booking_text.dart';
import '../../../profile/presentation/widgets/profile_parts.dart';
import '../../domain/entities/support_entities.dart';
import '../providers/support_providers.dart';
import '../widgets/ticket_parts.dart';
import '../../../../core/riverpod/pull_refresh.dart';

const _order = ['open', 'in_review', 'resolved'];

/// The prototype's `Ticket`.
class TicketPage extends ConsumerWidget {
  const TicketPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The request types' names (the titles) rebuild the page when in.
    ref.watch(supportRequestTypesProvider);
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final replies = ref.watch(supportRepositoryProvider).supportsReplies;
    final store = ref.watch(supportStoreProvider);
    final list = store.value?.items;
    // The API's request is read on its own: its photos and conversation.
    final detail = replies ? ref.watch(ticketDetailProvider(id)) : null;
    if ((list == null && store.isLoading) ||
        (detail != null && detail.isLoading && !detail.hasValue)) {
      return const PageSkeleton(
        largeTitle: false,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SkeletonCard(leading: 0, lines: 3),
                SizedBox(height: 20),
                SkeletonGroup(rows: 3),
                SizedBox(height: 20),
                SkeletonCard(leading: 34, leadingRadius: 17, lines: 3),
              ],
            ),
          ),
        ],
      );
    }
    if (list == null) {
      return switch (failureOf([store, ?detail])) {
        final e? => LoadFailedScreen(error: e),
        null => const Screen(children: [AppNavBar()]),
      };
    }
    final t = detail?.value ?? list.where((x) => x.id == id).firstOrNull;
    if (t == null) {
      return Screen(
        children: [
          const AppNavBar(),
          Empty(title: l.notFound),
        ],
      );
    }
    final bookings = ref.watch(accountBookingsProvider).value ?? const [];
    final b = bookings.where((x) => x.id == t.bookingId).firstOrNull;
    final idx = _order.indexOf(t.status);
    final note = t.resolution;
    final label = type.bodyFont(size: 15, weight: 650, color: CustomColors.ink);
    return Screen(
      children: [
        AppNavBar(title: t.ref, titleAlways: true),
        AppScroll(
          onRefresh: () => pullRefresh(context, [
            supportStoreProvider.future,
            if (replies) ticketDetailProvider(id).future,
          ]),
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TicketPill(status: t.status),
                    Gaps.y10,
                    BalancedText(ticketTitle(context, t), style: type.h1),
                    Gaps.y4,
                    Text(
                      l.openedOn(fmt.dateYear(t.createdAt)),
                      style: type.small.copyWith(color: CustomColors.ink3),
                    ),
                  ],
                ),
                AppCard(
                  padding: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < _order.length; i++)
                        _Step(
                          status: _order[i],
                          last: i == _order.length - 1,
                          state:
                              i < idx || (i == idx && _order[i] == 'resolved')
                              ? _StepState.done
                              : i == idx
                              ? _StepState.cur
                              : _StepState.wait,
                          reached: i <= idx,
                          at: t.stepOf(_order[i])?.at,
                        ),
                    ],
                  ),
                ),
                if (note != null)
                  Note(
                    icon: AppIcon.checkCircle,
                    tone: NoteTone.ok,
                    text: context.t('res_${note.note}'),
                  ),
                if (t.description.isNotEmpty)
                  AppCard(
                    padding: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.yourMessage, style: label),
                        Gaps.y6,
                        Text(
                          t.description,
                          style: type.body.copyWith(color: CustomColors.ink2),
                        ),
                      ],
                    ),
                  ),
                if (t.photos.isNotEmpty)
                  AppCard(
                    padding: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.yourPhotos, style: label),
                        Gaps.y10,
                        PhotoGrid(photos: t.photos),
                      ],
                    ),
                  ),
                if (t.contactPhone != null)
                  Note(
                    icon: AppIcon.call,
                    text: l.careCallsOn(t.contactPhone!),
                  ),
                // The Cleany Mart order it's about.
                if (t.shopOrderId != null)
                  AppGroup(
                    children: [
                      AppRow(
                        icon: AppIcon.bag,
                        title: l.srAboutOrder,
                        sub: t.shopOrderRef,
                        chevron: true,
                        onTap: () => context.pushTo(
                          AppRoutes.shopOrderOf(t.shopOrderId!),
                        ),
                      ),
                    ],
                  ),
                if (b != null)
                  AppGroup(
                    children: [
                      AppRow(
                        icon: AppIcon.calendar,
                        title: b.visitName(fmt),
                        sub: '${b.ref} · ${fmt.date(b.start)}',
                        chevron: true,
                        onTap: () => context.pushTo(AppRoutes.bookingOf(b.id)),
                      ),
                    ],
                  ),
                if (replies) _Conversation(ticket: t),
              ],
            ),
            const EndSpace(small: true),
          ],
        ),
      ],
    );
  }
}

/// The API's conversation with Cleany, and a box to write back.
class _Conversation extends ConsumerStatefulWidget {
  const _Conversation({required this.ticket});

  final Ticket ticket;

  @override
  ConsumerState<_Conversation> createState() => _ConversationState();
}

class _ConversationState extends ConsumerState<_Conversation> {
  final _body = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _body.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(supportStoreProvider.notifier)
        .reply(widget.ticket.id, text);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) => _body.clear(),
      error: (e) =>
          setState(() => _err = localizedAppMessage(context, e.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final t = widget.ticket;
    final label = type.bodyFont(size: 15, weight: 650, color: CustomColors.ink);
    return AppCard(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.tkConversation, style: label),
          for (final m in t.messages) ...[
            Gaps.y10,
            Text(
              '${m.fromCleany ? l.tkFromCleany : l.tkFromYou}'
              '\u00a0· ${context.ago(m.at)}',
              style: type.tiny.copyWith(
                color: m.fromCleany ? CustomColors.goldInk : CustomColors.ink3,
              ),
            ),
            Gaps.y4,
            Text(m.body, style: type.body.copyWith(color: CustomColors.ink2)),
          ],
          if (t.messages.isEmpty) ...[
            Gaps.y6,
            Text(
              l.tkNoMessages,
              style: type.small.copyWith(color: CustomColors.ink3),
            ),
          ],
          Gaps.y14,
          AppTextArea(
            controller: _body,
            placeholder: l.tkReplyPh,
            rows: 3,
            // The API's `limits.reply.max` (2000), not the field's 400.
            maxLength: ref.watch(supportLimitsProvider).value?.replyMax,
          ),
          if (_err != null) ...[Gaps.y8, FormError(message: _err)],
          if (!t.isOpen) ...[
            Gaps.y8,
            Text(
              l.tkReplyReopens,
              style: type.tiny.copyWith(color: CustomColors.ink3),
            ),
          ],
          Gaps.y10,
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppButton(
              size: ButtonSize.sm,
              icon: AppIcon.send,
              label: l.tkReplySend,
              loading: _busy,
              onPressed: _send,
            ),
          ),
        ],
      ),
    );
  }
}

enum _StepState { done, cur, wait }

/// One `.tl li`: the connecting line sits behind the dot.
class _Step extends StatelessWidget {
  const _Step({
    required this.status,
    required this.last,
    required this.state,
    required this.reached,
    this.at,
  });

  final String status;
  final bool last, reached;
  final _StepState state;
  final DateTime? at;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final wait = state == _StepState.wait;
    return Stack(
      children: [
        if (!last)
          PositionedDirectional(
            top: 28,
            bottom: 2,
            start: 12,
            width: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: state == _StepState.done
                    ? CustomColors.gold
                    : CustomColors.paper3,
                borderRadius: const BorderRadius.all(Radius.circular(1)),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: last ? 0 : 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Dot(state: state, reached: reached),
              Gaps.x14,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t('tk_$status'),
                      style: wait
                          ? type.body
                                .weight(500)
                                .copyWith(color: CustomColors.ink3)
                          : type.body.weight(600),
                    ),
                    Text(
                      at != null
                          ? context.ago(at!)
                          : context.t('tk_desc_$status'),
                      style: type.tiny.copyWith(color: CustomColors.ink3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// `.tl-dot`; the current step's ring is `@keyframes ring`.
class _Dot extends StatefulWidget {
  const _Dot({required this.state, required this.reached});

  final _StepState state;
  final bool reached;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  bool get _cur => widget.state == _StepState.cur;

  @override
  void initState() {
    super.initState();
    if (_cur) _ring.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Dot old) {
    super.didUpdateWidget(old);
    if (_cur && !_ring.isAnimating) _ring.repeat(reverse: true);
    if (!_cur && _ring.isAnimating) _ring.stop();
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  Widget _body({Color? color, Gradient? gradient, List<CssShadow>? shadows}) =>
      CssBox(
        width: 26,
        height: 26,
        color: color,
        gradient: gradient,
        radius: const BorderRadius.all(Radius.circular(13)),
        shadows: shadows ?? const [],
        alignment: Alignment.center,
        child: widget.reached
            ? Ic(
                AppIcon.checkBold,
                size: 13,
                color: widget.state == _StepState.done
                    ? const Color(0xFF2A1E12)
                    : CustomColors.ink4,
              )
            : Opacity(
                opacity: .5,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: CustomColors.ink4,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
      );

  @override
  Widget build(BuildContext context) {
    switch (widget.state) {
      case _StepState.wait:
        return _body(color: CustomColors.paper2);
      case _StepState.done:
        return _body(gradient: CustomColors.champBtn);
      case _StepState.cur:
        return AnimatedBuilder(
          animation: _ring,
          builder: (context, _) {
            final v = Motion.easeIo.transform(_ring.value);
            return _body(
              color: CustomColors.ink,
              shadows: [
                CssShadow(
                  spread: 5 + 4 * v,
                  color: Color.lerp(
                    const Color(0x40C9A86A),
                    const Color(0x14C9A86A),
                    v,
                  )!,
                ),
              ],
            );
          },
        );
    }
  }
}
