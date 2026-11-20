import 'package:flutter/material.dart';

import '../../../../core/widgets/sheets.dart';
import '../../../../core/utils/app_message.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';

/// `getLang()`.
extension BookingLang on BuildContext {
  String get lang => Localizations.localeOf(this).languageCode;
}

const bfSteps = [
  'customer',
  'service',
  'property',
  'schedule',
  'extras',
  'review',
];

String familyOf(BookingPayload p) => BK.family(BK.get(p, 'category'));

/// The time of day the price is for: the chosen one, or the earliest for
/// Immediate.
({String? day, String? window})? whenOf(
  BookingData data,
  BookingPayload p,
  String providerId,
) {
  if (familyOf(p) != 'facility' && BK.get(p, 'booking_type') == 'immediate') {
    final e = data.repo.earliest(p, providerId);
    return e == null ? null : (day: e.day, window: e.window);
  }
  final date = BK.get(p, 'date') as String?;
  return date == null
      ? null
      : (day: date, window: BK.get(p, 'window') as String?);
}

/// `.field-err`, and where a failed step scrolls to.
class ErrMark extends StatelessWidget {
  const ErrMark({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// `useStep`: check one step; show what's missing and stay, or go on.
mixin StepChecks<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Map<String, String> errs = const {};

  BookingDraft get draft => ref.read(bookingDraftProvider);

  /// The step [check] last looked at.
  String? _checked;

  bool check(String step) {
    _checked = step;
    final e = BK.validateStep(step, draft.p, ref.read(bookingClockProvider)());
    setState(() => errs = e);
    if (e.isEmpty) return true;
    Haptics.tap();
    AppToast.show(context.l10n.bfErrFix, icon: AppIcon.warning);
    final root = context as Element;
    Future<void>.delayed(const Duration(milliseconds: 60), () {
      if (!mounted) return;
      final target = _firstError(root);
      if (target != null && target.mounted) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.5,
          duration: const Duration(milliseconds: 300),
          curve: Motion.ease,
        );
      }
    });
    return false;
  }

  BuildContext? _firstError(Element root) {
    Element? found;
    void visit(Element e) {
      if (found != null) return;
      final w = e.widget;
      if (w is ErrMark && w.active) {
        found = e;
        return;
      }
      e.visitChildElements(visit);
    }

    root.visitChildElements(visit);
    return found;
  }

  /// The worded error for a field, or null. The limits in the words are
  /// the form's rules (the server's in API mode).
  /// A shown error goes as soon as the field is right (QA r2: "Please
  /// fill this in" stayed); no new one appears before the next check.
  String? E(String k) {
    if (errs[k] == null) return null;
    final step = _checked;
    final now = step == null
        ? errs[k]
        : BK.validateStep(step, draft.p, ref.read(bookingClockProvider)())[k];
    return now == null ? null : _worded(k, now);
  }

  String _worded(String k, String code) => context.t('bf_e_$code', {
    'n': switch (code) {
      'far' => BK.hours['days_ahead'],
      'too_many' => BK.maxTypes,
      'short' => BK.limit('description_min'),
      'too_big' => BookingLimits.max[k],
      'too_long' => BookingLimits.lengthOf(k),
      _ => null,
    },
  });
}

/// `.bf-prog`: six bars; the current one has a moving sheen.
class FormProgress extends StatelessWidget {
  const FormProgress({super.key, required this.n});

  final int n;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.bfStep(n),
    child: Row(
      children: [
        for (var i = 0; i < bfSteps.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Expanded(
            child: _ProgBar(on: i < n, cur: i == n - 1),
          ),
        ],
      ],
    ),
  );
}

class _ProgBar extends StatefulWidget {
  const _ProgBar({required this.on, required this.cur});

  final bool on, cur;

  @override
  State<_ProgBar> createState() => _ProgBarState();
}

class _ProgBarState extends State<_ProgBar>
    with SingleTickerProviderStateMixin {
  // `bf-sheen 2.4s var(--ease) .4s infinite`.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.cur) {
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _c.repeat();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.cur) {
      return CssBox(
        height: 4,
        color: widget.on ? CustomColors.ink : CustomColors.paper3,
        radius: const BorderRadius.all(Radius.circular(2)),
      );
    }
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(2)),
      child: SizedBox(
        height: 4,
        child: LayoutBuilder(
          builder: (context, c) => Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: CssLinearGradient(
                    angle: 90,
                    colors: [CustomColors.goldInk, CustomColors.gold],
                    stops: [0, 1],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _c,
                builder: (context, child) {
                  final t = (_c.value / 0.6).clamp(0.0, 1.0);
                  final x = -1 + 2 * Motion.ease.transform(t);
                  return Transform.translate(
                    offset: Offset(x * c.maxWidth, 0),
                    child: child,
                  );
                },
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: CssLinearGradient(
                      angle: 90,
                      colors: [
                        Color(0x00FFFFFF),
                        Color(0xB3FFFFFF),
                        Color(0x00FFFFFF),
                      ],
                      stops: [0, 0.5, 1],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The running price on the bottom bar.
class BarPrice extends StatelessWidget {
  const BarPrice({super.key, required this.data, required this.draft});

  final BookingData data;
  final BookingDraft draft;

  ({String label, Widget value}) _parts(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final p = draft.p;
    final q = type.displayFont(
      size: 18,
      weight: 700,
      em: -0.02,
      height: 1.15,
      color: CustomColors.goldInk,
    );
    if (BK.typesIn(p).isEmpty) {
      return (label: l.bfPrice, value: Text('—', style: q));
    }
    final when = whenOf(data, p, draft.providerId);
    final pr = data.repo.price(
      p,
      draft.providerId,
      day: when?.day,
      window: when?.window,
    );
    if (pr.price != null && pr.pricing == 'estimate') {
      return (
        label: BK.text('est_total', context.lang),
        value: AnimatedMoney(pr.price!.total, exact: true),
      );
    }
    if (pr.pending) {
      return (
        label: BK.text('est_total', context.lang),
        value: Text('…', style: q),
      );
    }
    // The server couldn't price it: say why (its own words).
    if (pr.error case final why?) {
      return (
        label: BK.text('est_total', context.lang),
        value: Text(
          localizedAppMessage(context, why),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: q.copyWith(color: CustomColors.err, fontSize: 12.5),
        ),
      );
    }
    return (label: l.bfPrice, value: Text(l.bfQuote, style: q));
  }

  @override
  Widget build(BuildContext context) {
    final x = _parts(context);
    return BottomBarSummary(label: x.label, child: x.value);
  }
}

/// The last step's bar: the total over a full-width button.
class _StackBar extends StatelessWidget {
  const _StackBar({
    required this.data,
    required this.draft,
    required this.button,
  });

  final BookingData data;
  final BookingDraft draft;
  final Widget button;

  static const _shadows = [
    CssShadow(y: -1, color: CustomColors.line),
    CssShadow(y: -12, blur: 30, spread: -18, color: Color(0x401E1914)),
  ];

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final sab = MediaQuery.paddingOf(context).bottom;
    final x = BarPrice(data: data, draft: draft)._parts(context);
    return CssBox(
      shadows: _shadows,
      child: Glass(
        blur: 18,
        saturate: 1.4,
        child: ColoredBox(
          color: const Color(0xF0FFFDFA),
          child: Padding(
            padding: EdgeInsets.fromLTRB(kGutter, 10, kGutter, 12 + sab),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      x.label,
                      style: type.tiny.copyWith(color: CustomColors.ink3),
                    ),
                    Gaps.x12,
                    DefaultTextStyle(
                      style: CustomTextStyles.tabular(
                        type.displayFont(
                          size: 19,
                          weight: 700,
                          em: -0.02,
                          height: 1.15,
                          color: CustomColors.ink,
                        ),
                      ),
                      maxLines: 1,
                      softWrap: false,
                      child: x.value,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                button,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Step [n] of the form while the catalogue and the bookings load: the
/// frame, the progress and the step's name as they will be, the fields
/// as placeholders.
class FormShellSkeleton extends ConsumerWidget {
  const FormShellSkeleton({super.key, required this.n});

  final int n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // What the form waits on failed (offline): the shared error, not a
    // skeleton for ever.
    final failed = bookingLoadError(ref);
    final l = context.l10n;
    final type = context.type;
    // No form yet (API mode before /booking/form): no step name.
    final step = BK.steps.elementAtOrNull(n - 1);
    return Screen(
      children: [
        AppNavBar(title: l.bfTitle, sub: l.bfStep(n), titleAlways: true),
        AppScroll(
          children: [
            Pad(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormProgress(n: n),
                    Gaps.y18,
                    Text(BK.L(step, context.lang), style: type.h1.size(26)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            if (failed != null)
              LoadFailed(error: failed, padding: EdgeInsets.zero)
            else
              const SkeletonArea(
                child: Pad(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Skeleton(width: 120, height: 12, radius: 6),
                      Gaps.y10,
                      SkeletonCard(leading: 40, lines: 2, radius: 18),
                      Gaps.y8,
                      SkeletonCard(leading: 40, lines: 2, radius: 18),
                      Gaps.y24,
                      Skeleton(width: 150, height: 12, radius: 6),
                      Gaps.y10,
                      Skeleton(height: 54, radius: Radii.md),
                      Gaps.y16,
                      Skeleton(height: 54, radius: Radii.md),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// `FormShell`: the frame of every step.
class FormShell extends ConsumerWidget {
  const FormShell({
    super.key,
    required this.n,
    required this.onNext,
    required this.children,
    this.nextLabel,
    this.nextIcon,
    this.busy = false,
    this.variant = ButtonVariant.ink,
    this.busyNote,
  });

  final int n;
  final VoidCallback onNext;
  final List<Widget> children;
  final String? nextLabel;
  final AppIcon? nextIcon;
  final bool busy;
  final ButtonVariant variant;

  /// Over the last step's button while it works ("Sending photos 2 of 4").
  final String? busyNote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = _screen(context, ref);
    if (n != 1) return screen;
    // Leaving the form from its first step with answers given: ask first
    // (QA r2). Going back between steps keeps everything.
    final draft = ref.watch(bookingDraftProvider);
    return PopScope(
      canPop: !draft.touched,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final l = context.l10n;
        final leave = await showConfirm(
          context,
          title: l.bfDiscardT,
          message: l.bfDiscardB,
          confirmLabel: l.bfDiscard,
          cancelLabel: l.bfKeepEditing,
          destructive: true,
        );
        if (!leave || !context.mounted) return;
        draft.touched = false;
        Navigator.of(context).pop();
      },
      child: screen,
    );
  }

  Widget _screen(BuildContext context, WidgetRef ref) {
    final data = ref.watch(bookingDataProvider);
    final draft = ref.watch(bookingDraftProvider);
    if (data == null) return FormShellSkeleton(n: n);
    final l = context.l10n;
    final type = context.type;
    final co = data.catalog.companyById(draft.providerId);
    // No form yet (API mode before /booking/form): no step name.
    final step = BK.steps.elementAtOrNull(n - 1);
    final last = n == 6;
    final AppButton action = AppButton(
      variant: variant,
      block: last,
      loading: busy,
      icon: nextIcon,
      iconEnd: nextIcon == null ? AppIcon.arrow : null,
      label: nextLabel ?? l.continueLabel,
      onPressed: onNext,
    );
    final note = busyNote;
    final Widget button = note == null
        ? action
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  note,
                  textAlign: TextAlign.center,
                  style: type.tiny.copyWith(color: CustomColors.ink3),
                ),
              ),
              action,
            ],
          );
    return ScrolledBuilder(
      threshold: 8,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(
            title: Catalog.isCleany(co.id)
                ? l.bfTitle
                : l.bfTitleCo(context.fmt.l(co.name)),
            sub: l.bfStep(n),
            titleAlways: true,
            scrolled: scrolled,
          ),
          AppScroll(
            children: [
              Pad(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FormProgress(n: n),
                      Gaps.y18,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              n.toString().padLeft(2, '0'),
                              style: CustomTextStyles.tabular(
                                type.displayFont(
                                  size: 30,
                                  weight: 700,
                                  em: -0.03,
                                  height: 1,
                                  color: CustomColors.gold,
                                ),
                              ),
                            ),
                          ),
                          Gaps.x14,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BalancedText(
                                  BK.L(step, context.lang),
                                  style: context.isRtl
                                      ? type.h1.size(26)
                                      : type.h1.size(26).copyWith(height: 1.12),
                                ),
                                Gaps.y4,
                                Text(
                                  BK.L(step, context.lang, 'sub'),
                                  style: type.bodyFont(
                                    size: 14,
                                    height: type.baseHeight,
                                    color: CustomColors.ink3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Pad(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      if (i > 0) Gaps.y16,
                      children[i],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
          if (last)
            _StackBar(data: data, draft: draft, button: button)
          else
            BottomBar(
              children: [
                BarPrice(data: data, draft: draft),
                button,
              ],
            ),
        ],
      ),
    );
  }
}

/// `.bf-body > section`: fades up as a step opens.
class BfSection extends StatelessWidget {
  const BfSection({
    super.key,
    required this.child,
    this.gap = 0,
    this.children,
  });

  final Widget? child;
  final double gap;
  final List<Widget>? children;

  const BfSection.stack({super.key, required this.gap, required this.children})
    : child = null;

  /// An `ErrLine` with no error isn't in the page, so it takes no gap.
  List<Widget> get _shown => [
    for (final c in children!)
      if (c is! ErrLine || c.message != null) c,
  ];

  @override
  Widget build(BuildContext context) => FadeUp(
    duration: const Duration(milliseconds: 400),
    child:
        child ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _shown.length; i++) ...[
              if (i > 0)
                SizedBox(
                  height:
                      gap -
                      (_shown[i] is TinyMuted
                          ? (_shown[i] as TinyMuted).pull
                          : 0),
                ),
              _shown[i],
            ],
          ],
        ),
  );
}

/// `.card.pad-20`, with its children `stack` at [gap].
class BfCard extends StatelessWidget {
  const BfCard({super.key, required this.gap, required this.children});

  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FadeUp(
    duration: const Duration(milliseconds: 400),
    child: AppCard(
      padding: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    ),
  );
}

/// `.bk-label.bf-label`.
class BfLabel extends StatelessWidget {
  const BfLabel(this.text, {super.key, this.req = true, this.sub});

  final String text;
  final bool req;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final title = Text.rich(
      TextSpan(
        text: text,
        children: [
          // The owner's rule: a red * on every required field.
          if (req)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: CustomColors.err),
            ),
          // "Optional" as one piece: it moves to the next line whole, never
          // a hanging "·".
          if (!req)
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: Text(
                  context.l10n.optional,
                  style: type.bodyFont(
                    size: 13,
                    weight: 500,
                    height: type.baseHeight,
                    color: CustomColors.ink4,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    // An optional field's hint goes under its name (the workers' "If you
    // know how many you need" wrapped around "Optional" on the side).
    if (!req && sub != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BkLabelRow(left: title),
            Gaps.y4,
            Text(
              sub!,
              style: type.bodyFont(
                size: 13,
                height: type.baseHeight,
                color: CustomColors.ink3,
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: BkLabelRow(left: title, right: sub),
    );
  }
}

/// `.bk-label`: bold on the start, muted on the end, on one baseline.
class BkLabelRow extends StatelessWidget {
  const BkLabelRow({super.key, required this.left, this.right});

  final Widget left;
  final String? right;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: DefaultTextStyle(
            style: type.bodyFont(
              size: 15,
              weight: 650,
              height: type.baseHeight,
              color: CustomColors.ink,
            ),
            child: left,
          ),
        ),
        if (right != null) ...[
          Gaps.x12,
          // Sized to its text, as a flex item: the label keeps what's left.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.56,
            ),
            child: Text(
              right!,
              textAlign: TextAlign.end,
              style: type.bodyFont(
                size: 13,
                weight: 500,
                height: type.baseHeight,
                color: CustomColors.ink3,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// `.lbl-s`.
class LblS extends StatelessWidget {
  const LblS(this.text, {super.key, this.req = true});

  final String text;
  final bool req;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              text: text,
              children: [
                // Required: the red star, as every field label has.
                if (req)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: CustomColors.err),
                  ),
              ],
            ),
            style: type.bodyFont(
              size: 13,
              weight: 600,
              height: type.baseHeight,
              color: CustomColors.ink2,
            ),
          ),
        ),
        if (!req) ...[
          Gaps.x6,
          Text(
            context.l10n.optional,
            style: type.bodyFont(
              size: 13,
              weight: 500,
              height: type.baseHeight,
              color: CustomColors.ink4,
            ),
          ),
        ],
      ],
    );
  }
}

/// `.large-title` straight under a nav bar (`padding-top: 0`).
class LargeTitleFlush extends StatelessWidget {
  const LargeTitleFlush(this.title, {super.key, this.sub});

  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: type.largeTitle),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                sub!,
                style: type.body.copyWith(color: CustomColors.ink3),
              ),
            ),
        ],
      ),
    );
  }
}

/// `.row-sub`: 2px under its title.
class RowSub extends StatelessWidget {
  const RowSub(this.text, {super.key, this.mono = false});

  final String text;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final style = context.type.rowSub;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(text, style: mono ? CustomTextStyles.tabular(style) : style),
    );
  }
}

/// `.tiny.muted` with a leading margin, as the prototype's inline `style`s.
class TinyMuted extends StatelessWidget {
  const TinyMuted(
    this.text, {
    super.key,
    this.margin = EdgeInsets.zero,
    this.pull = 0,
  });

  final String text;
  final EdgeInsetsGeometry margin;

  /// A negative top margin, taken from the gap above in a [BfSection].
  final double pull;

  @override
  Widget build(BuildContext context) => Padding(
    padding: margin,
    child: Text(
      text,
      style: context.type.tiny.copyWith(color: CustomColors.ink3),
    ),
  );
}

/// `ErrLine`.
class ErrLine extends StatelessWidget {
  const ErrLine(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final type = context.type;
    return ErrMark(
      active: true,
      child: FadeUp(
        duration: const Duration(milliseconds: 250),
        child: Transform.translate(
          offset: const Offset(0, -2),
          child: Row(
            children: [
              const Ic(AppIcon.warning, size: 13, color: CustomColors.err),
              Gaps.x6,
              Flexible(
                child: Text(
                  message!,
                  style: type.bodyFont(
                    size: 13,
                    weight: 500,
                    height: type.baseHeight,
                    color: CustomColors.err,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `Chip` inside the form: 33 high and 13.5px where [small]
/// (`.bf .card .chips .chip`).
class BfChip extends StatelessWidget {
  const BfChip({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
    this.icon,
    this.small = false,
  });

  final String label;
  final bool on, small;
  final VoidCallback onTap;
  final AppIcon? icon;

  static const _r = BorderRadius.all(Radius.circular(Radii.pill));

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fg = on ? CustomColors.paper : CustomColors.ink;
    return Semantics(
      selected: on,
      child: PressScale(
        scale: 0.96,
        haptic: false,
        onTap: () {
          Haptics.select();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: small ? 33 : 36,
          padding: EdgeInsets.symmetric(horizontal: small ? 12 : 14),
          decoration: BoxDecoration(
            color: on ? CustomColors.ink : CustomColors.card,
            borderRadius: _r,
            border: on
                ? null
                : Border.all(
                    color: CustomColors.line2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Ic(icon!, size: 16, color: fg), Gaps.x6],
              // Never wider than the line (a long note at a large font).
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: type
                      .bodyFont(
                        size: small ? 13.5 : 14,
                        weight: 500,
                        height: type.baseHeight,
                      )
                      .copyWith(color: fg),
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `OptChips`: the kit's options as chips.
class OptChips extends StatelessWidget {
  const OptChips({
    super.key,
    required this.list,
    required this.value,
    required this.onChanged,
    this.multi = false,
    this.icons = const {},
    this.small = false,
  });

  final String list;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final bool multi, small;
  final Map<String, AppIcon> icons;

  @override
  Widget build(BuildContext context) {
    final sel = multi ? [...((value as List?) ?? const [])] : const [];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in BK.opts(list))
          () {
            final k = o['k'] as String;
            final on = multi ? sel.contains(k) : value == k;
            return BfChip(
              label: BK.L(o, context.lang),
              on: on,
              small: small,
              icon: icons[k],
              onTap: () => onChanged(
                multi
                    ? (on
                          ? [...sel.where((x) => x != k)]
                          : <dynamic>[...sel, k])
                    : k,
              ),
            );
          }(),
      ],
    );
  }
}

/// A two-up `RadioCard` (`.bf-duo .radio-card`): icon over title, the dot in
/// the corner.
class DuoCard extends StatelessWidget {
  const DuoCard({
    super.key,
    required this.on,
    required this.onTap,
    required this.icon,
    required this.title,
    this.sub,
  });

  final bool on;
  final VoidCallback onTap;
  final AppIcon icon;
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CssBox(
          color: on
              ? Color.lerp(CustomColors.card, CustomColors.goldSoft, 0.45)
              : CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: on
              ? const [
                  CssShadow.line(CustomColors.ink, 1.5),
                  CssShadow(
                    y: 8,
                    blur: 22,
                    spread: -14,
                    color: Color(0x801E1914),
                  ),
                ]
              : const [CssShadow.line(CustomColors.line2)],
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 15),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CssBox(
                    width: 36,
                    height: 36,
                    color: CustomColors.paper2,
                    radius: const BorderRadius.all(Radius.circular(11)),
                    alignment: Alignment.center,
                    child: Ic(icon, size: 19, color: CustomColors.ink2),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: Text(title, style: type.rowTitle.size(14.5)),
                  ),
                  if (sub != null) Text(sub!, style: type.rowSub.size(12.5)),
                ],
              ),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: on ? 6.0 : 1.5),
                  duration: const Duration(milliseconds: 200),
                  curve: Motion.cssEase,
                  builder: (context, spread, _) => CssBox(
                    width: 20,
                    height: 20,
                    radius: const BorderRadius.all(Radius.circular(10)),
                    shadows: [
                      CssShadow.line(
                        Color.lerp(
                          CustomColors.ink4,
                          CustomColors.ink,
                          ((spread - 1.5) / 4.5).clamp(0, 1),
                        )!,
                        spread,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.bf-duo`: two equal cards.
class DuoRow extends StatelessWidget {
  const DuoRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: children[0]),
        const SizedBox(width: 10),
        Expanded(child: children[1]),
      ],
    ),
  );
}

/// A controlled text input: the value lives in the draft, as in React.
class BoundInput extends StatefulWidget {
  const BoundInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.icon,
    this.prefix,
    this.placeholder,
    this.error = false,
    this.trailing,
    this.keyboardType,
    this.autofillHints,
    this.formatters,
    this.ltr = false,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final AppIcon? icon;
  final String? prefix, placeholder;
  final bool error, ltr;
  final Widget? trailing;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? formatters;

  @override
  State<BoundInput> createState() => _BoundInputState();
}

class _BoundInputState extends State<BoundInput> {
  late final _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(BoundInput old) {
    super.didUpdateWidget(old);
    if (_c.text != widget.value) _c.text = widget.value;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextInput(
    controller: _c,
    icon: widget.icon,
    prefix: widget.prefix,
    placeholder: widget.placeholder,
    error: widget.error,
    trailing: widget.trailing,
    keyboardType: widget.keyboardType,
    autofillHints: widget.autofillHints,
    inputFormatters: widget.formatters,
    ltr: widget.ltr,
    onChanged: widget.onChanged,
  );
}

class BoundArea extends StatefulWidget {
  const BoundArea({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.rows = 3,
    this.maxLength = 400,
    this.error = false,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final int rows;
  final int? maxLength;
  final bool error;

  @override
  State<BoundArea> createState() => _BoundAreaState();
}

class _BoundAreaState extends State<BoundArea> {
  late final _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(BoundArea old) {
    super.didUpdateWidget(old);
    if (_c.text != widget.value) _c.text = widget.value;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextArea(
    controller: _c,
    placeholder: widget.placeholder,
    rows: widget.rows,
    maxLength: widget.maxLength,
    error: widget.error,
    onChanged: widget.onChanged,
  );
}

/// `button.input`: looks like a field, opens a picker.
class PickerInput extends StatelessWidget {
  const PickerInput({
    super.key,
    required this.text,
    required this.muted,
    required this.error,
    required this.onTap,
  });

  final String text;
  final bool muted, error;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return PressScale(
      scale: 1,
      haptic: false,
      onTap: onTap,
      child: CssBox(
        height: 54,
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(15)),
        shadows: [
          CssShadow.line(error ? CustomColors.err : CustomColors.line2),
        ],
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.bodyFont(
                  size: 16,
                  height: type.baseHeight,
                  color: muted ? CustomColors.ink3 : CustomColors.ink,
                ),
              ),
            ),
            Gaps.x10,
            const Ic(AppIcon.caretDown, size: 20, color: CustomColors.ink3),
          ],
        ),
      ),
    );
  }
}

/// `.bf-check` with its label (`.bf-save`, `.bf-consent`).
class CheckBoxMark extends StatelessWidget {
  const CheckBoxMark({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: on ? 1.05 : 1,
    duration: const Duration(milliseconds: 250),
    curve: Motion.spring,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? CustomColors.ink : CustomColors.card,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        border: on
            ? null
            : Border.all(
                color: CustomColors.line2,
                width: 1.5,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
      ),
      child: on
          ? const Ic(AppIcon.checkBold, size: 14, color: CustomColors.paper)
          : null,
    ),
  );
}

/// `.row-ic` (`gold`).
class RowIc extends StatelessWidget {
  const RowIc({
    super.key,
    required this.child,
    this.gold = false,
    this.size = 36,
    this.radius = 11,
  });

  final Widget child;
  final bool gold;
  final double size, radius;

  @override
  Widget build(BuildContext context) => CssBox(
    width: size,
    height: size,
    color: gold ? CustomColors.goldSoft : CustomColors.paper2,
    radius: BorderRadius.all(Radius.circular(radius)),
    alignment: Alignment.center,
    child: IconTheme.merge(
      data: IconThemeData(
        size: 19,
        color: gold ? CustomColors.goldInk : CustomColors.ink2,
      ),
      child: child,
    ),
  );
}

/// `.bf-cat-tile`: a category with no photo.
class CatTile extends StatelessWidget {
  const CatTile({
    super.key,
    required this.tint,
    required this.icon,
    required this.iconSize,
    this.radius = BorderRadius.zero,
    this.width,
    this.height,
  });

  final int? tint;
  final String? icon;
  final double iconSize;
  final BorderRadius radius;
  final double? width, height;

  static Color _mix(int? tint, double keep) {
    final t = Color(tint ?? 0xFF4A3824);
    return Color.lerp(const Color(0xFF17120E), t, keep)!;
  }

  @override
  Widget build(BuildContext context) => CssBox(
    width: width,
    height: height,
    radius: radius,
    clip: true,
    gradient: CssLinearGradient(
      angle: 140,
      colors: [Color(tint ?? 0xFF4A3824), _mix(tint, 0.45)],
      stops: const [0, 1],
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const BlendLayer(
          mode: BlendMode.softLight,
          opacity: 0.55,
          child: Image(
            image: AssetImage('assets/images/ripple.webp'),
            fit: BoxFit.cover,
          ),
        ),
        Center(
          child: Ic(
            AppIcon.fromName(icon) ?? AppIcon.sparkle,
            size: iconSize,
            color: const Color(0xF0FFFFFF),
          ),
        ),
      ],
    ),
  );
}

/// A category's photo, or its tile when it has none.
class CatPicture extends StatelessWidget {
  const CatPicture({
    super.key,
    required this.category,
    required this.iconSize,
    this.radius = BorderRadius.zero,
    this.width,
    this.height,
  });

  final String category;
  final double iconSize;
  final BorderRadius radius;
  final double? width, height;

  @override
  Widget build(BuildContext context) {
    final look = catLookOf(context, category);
    if (look?.img != null) {
      return Photo(
        src: look!.img!,
        pos: look.pos,
        radius: radius,
        width: width,
        height: height,
      );
    }
    return CatTile(
      tint: look?.tint,
      icon: look?.icon,
      iconSize: iconSize,
      radius: radius,
      width: width,
      height: height,
    );
  }
}

/// `chips.addChip`: put a phrase into free text, or take it out.
String toggleChipText(String cur, String text) {
  if (cur.contains(text)) {
    return cur
        .replaceFirst(text, '')
        .replaceAll(RegExp(r'^[\s·]+|[\s·]+$'), '')
        .replaceAll(' · · ', ' · ');
  }
  return cur.isNotEmpty ? '$cur · $text' : text;
}

/// `numOr`.
num numOr(Object? v, num d0) {
  if (v == null || v == '') return d0;
  return num.tryParse('$v') ?? d0;
}

/// Keeps a number field at or under [most]: a keystroke that would go
/// over it is ignored (the form's `limits.fields` max).
class AtMostFormatter extends TextInputFormatter {
  const AtMostFormatter(this.most);

  final num most;

  /// Null when there's no limit.
  static AtMostFormatter? of(num? most) =>
      most == null ? null : AtMostFormatter(most);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final v = num.tryParse(latinDigits(newValue.text));
    return v != null && v > most ? oldValue : newValue;
  }
}
