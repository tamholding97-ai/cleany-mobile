import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../../catalog/domain/entities/kit_entities.dart';
import '../../../catalog/domain/services/kit_windows.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../catalog/presentation/widgets/catalog_paint.dart';

String nextFreeTimesLabel(BuildContext context) => context.l10n.naPopE;

const _winIcon = {
  'morning': AppIcon.sun,
  'afternoon': AppIcon.sunset,
  'evening': AppIcon.moon,
};

/// The prototype's `NextFreeTimes`.
class NextFreeTimesSheet extends StatefulWidget {
  const NextFreeTimesSheet({
    super.key,
    required this.catalog,
    required this.slots,
    required this.aheadDays,
    required this.onClose,
    required this.onBook,
  });

  final Catalog catalog;
  final List<FreeWindow> slots;
  final int aheadDays;
  final VoidCallback onClose;
  final ValueChanged<FreeWindow> onBook;

  @override
  State<NextFreeTimesSheet> createState() => _NextFreeTimesSheetState();
}

class _NextFreeTimesSheetState extends State<NextFreeTimesSheet> {
  int _sel = 0;

  /// The catalogue's `confirmationNote`, else the server form's
  /// `confirm_note` naming the company (the pop-up's times are Cleany's);
  /// neither: empty (never the app's own sentence).
  String _confirmNote(BuildContext context) {
    final fmt = context.fmt;
    final own = fmt.l(widget.catalog.confirmNote);
    if (own.isNotEmpty) return own;
    if (!BK.serverRules || !BK.textTakes('confirm_note', 'company')) {
      return '';
    }
    return BK.text('confirm_note', fmt.isAr ? 'ar' : 'en', {
      'company': fmt.l(widget.catalog.cleany.name),
    });
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final fmt = context.fmt;
    final ar = fmt.isAr;
    final catalog = widget.catalog;
    final first = widget.slots.first;
    final c = catalog.kitCat(first.category);
    final ty = catalog.typeOf(first.type);
    final look = catalog.lookOf(first.category);
    final tint = look == null ? const Color(0xFF4A3824) : Color(look.tint);
    final windows = KitWindows(catalog.windows, catalog.hours);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.naPopE, onClose: widget.onClose),
        SheetBody(
          gap: 14,
          children: [
            Row(
              children: [
                _GtkPh(look: look, tint: tint),
                Gaps.x14,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.naPopT(
                          ty != null ? fmt.l(ty.type.name) : fmt.l(c?.name),
                        ),
                        style: type.h3.size(19).copyWith(height: 1.2),
                      ),
                      Text(
                        l.naPopB(widget.aheadDays),
                        style: type.tiny.copyWith(color: CustomColors.ink3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, x) in widget.slots.indexed) ...[
                  if (i > 0) Gaps.y8,
                  _Slot(
                    slot: x,
                    on: _sel == i,
                    title: context.relDay(KitWindows.dayNoon(x.day)),
                    sub: windows.text(x.day, x.window, ar),
                    offer: x.promo && catalog.policy.morningPct != null
                        ? l.naPopOffer(catalog.policy.morningPct!)
                        : null,
                    onTap: () {
                      Haptics.select();
                      setState(() => _sel = i);
                    },
                  ),
                ],
              ],
            ),
            // `booking.policy.confirmationNote`, else the form's
            // `text.confirm_note` (with the company); none: not shown.
            if (_confirmNote(context) case final note when note.isNotEmpty)
              Text(note, style: type.tiny.copyWith(color: CustomColors.ink3)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton(
                  label: l.naPopBook,
                  block: true,
                  iconEnd: AppIcon.arrow,
                  onPressed: () => widget.onBook(widget.slots[_sel]),
                ),
                Gaps.y8,
                AppButton(
                  label: l.bfNotNow,
                  block: true,
                  variant: ButtonVariant.ghost,
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _GtkPh extends StatelessWidget {
  const _GtkPh({required this.look, required this.tint});

  final CatLook? look;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final img = look?.img;
    const r = BorderRadius.all(Radius.circular(18));
    if (img != null) {
      return Photo(src: img, pos: look?.pos, width: 64, height: 64, radius: r);
    }
    return CssBox(
      width: 64,
      height: 64,
      radius: r,
      clip: true,
      gradient: CssLinearGradient(
        angle: 140,
        colors: [tint, cssMix(tint, 45, const Color(0xFF17120E))],
        stops: const [0, 1],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CoTex(),
          Center(
            child: Ic(
              AppIcon.fromName(look?.icon ?? 'sparkle') ?? AppIcon.sparkle,
              size: 26,
              color: const Color(0xF0FFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.slot,
    required this.on,
    required this.title,
    required this.sub,
    required this.offer,
    required this.onTap,
  });

  final FreeWindow slot;
  final bool on;
  final String title, sub;
  final String? offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final bg = on
        ? cssMix(CustomColors.goldSoft, 55, CustomColors.card)
        : CustomColors.card;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CssBox(
          color: bg,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: [
            on
                ? const CssShadow.line(CustomColors.gold, 1.5)
                : const CssShadow.line(CustomColors.line2),
          ],
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          child: Row(
            children: [
              CssBox(
                width: 38,
                height: 38,
                color: CustomColors.paper2,
                radius: const BorderRadius.all(Radius.circular(12)),
                alignment: Alignment.center,
                child: Ic(
                  _winIcon[slot.window] ?? AppIcon.sun,
                  size: 20,
                  color: CustomColors.goldInk,
                ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: type.rowTitle),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(sub, style: type.rowSub),
                    ),
                  ],
                ),
              ),
              if (offer != null) ...[
                Gaps.x12,
                CssBox(
                  height: 22,
                  gradient: CustomColors.champBtn,
                  radius: BorderRadius.circular(Radii.pill),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  child: Text(
                    offer!,
                    style: type.bodyFont(
                      size: 11,
                      weight: 700,
                      height: 1,
                      color: const Color(0xFF2A1E12),
                    ),
                  ),
                ),
              ],
              Gaps.x12,
              CssBox(
                width: 22,
                height: 22,
                radius: BorderRadius.circular(Radii.pill),
                shadows: [
                  on
                      ? const CssShadow.line(CustomColors.ink, 7)
                      : const CssShadow.line(CustomColors.ink4, 1.5),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
