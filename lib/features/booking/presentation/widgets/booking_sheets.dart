import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';

import 'package:flutter/services.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_kit.dart';
import 'form_parts.dart';
import 'visit_text.dart';

class _GtkRow {
  const _GtkRow(this.icon, this.title, this.body);

  final AppIcon? icon;
  final String title, body;
}

/// `goodToKnow`: one tip for the category, how it's priced, the time of
/// day, who does it and the change rules.
List<_GtkRow> _goodToKnow(
  BuildContext context,
  Catalog catalog,
  String category,
  String providerId,
) {
  final c = BK.cat(category);
  if (c == null) return const [];
  final l = context.l10n;
  final fmt = context.fmt;
  final co = catalog.companyById(providerId);
  final company = fmt.l(co.name);
  final cleany = Catalog.isCleany(providerId);
  final fam = c['family'];
  final from = fam == 'cleaning' ? catalog.catFrom(category, providerId) : null;
  // api_rem C39/C71: no hours or fee in the catalogue yet (null in API
  // mode); each booking's policy has its own.
  final hours = catalog.policy.rescheduleMinHours;
  final freeHours = catalog.policy.freeCancelHours;
  final pct = catalog.policy.lateCancelFeePct;
  // Who does it: only the company's own badges (the API's names), no
  // claim of the app's.
  final badges = [
    for (final k in co.badges)
      if (catalog.badges[k] case final b?) fmt.l(b.label),
  ].where((s) => s.trim().isNotEmpty).toList();
  return [
    if (fam == 'cleaning' && from != null) ...[
      _GtkRow(null, l.gtkEstT, l.gtkEstB(fmt.money(from))),
      _GtkRow(
        AppIcon.spray,
        l.gtkMatT,
        // The company's own price (the API's), else the form's.
        switch (co.materialsRate ?? BK.materialsRate) {
          final rate? => l.gtkMatB(fmt.money(rate)),
          null => l.gtkSuppliesBNoRate,
        },
      ),
    ] else if (fam == 'facility')
      _GtkRow(AppIcon.buildings, l.gtkSurveyT, l.gtkSurveyB)
    else ...[
      // "A free inspection, then a quotation": the API says nothing of a
      // free inspection, so only the sample says it (QA B #19); the
      // category's own tips (the API's) are above.
      if (!BK.serverRules) _GtkRow(AppIcon.seal, l.gtkQuoteT, l.gtkQuoteB),
      // Photos only where they can be sent (the sample; no upload in the
      // API yet).
      if (BK.photoLimit case final n?)
        _GtkRow(AppIcon.camera, l.gtkPhotosT, l.gtkPhotosB(n)),
    ],
    _GtkRow(AppIcon.calendar, l.gtkTimeT, l.gtkTimeB(company)),
    if (badges.isNotEmpty)
      _GtkRow(
        cleany ? AppIcon.shield : AppIcon.sealFill,
        l.gtkPartnerT(company),
        badges.join(' · '),
      ),
    if (cleany)
      _GtkRow(
        AppIcon.refresh,
        l.gtkCancelT,
        hours != null ? l.gtkCancelB(hours) : l.gtkCancelBNoHours,
      )
    else
      _GtkRow(
        AppIcon.refresh,
        l.gtkPartnerCancelT,
        hours != null && freeHours != null && pct != null
            ? l.gtkPartnerCancelB(hours, freeHours, pct)
            : l.gtkPartnerCancelBNoHours,
      ),
  ];
}

/// `GoodToKnowSheet`: shown before the form opens.
class GoodToKnowSheet extends StatelessWidget {
  const GoodToKnowSheet({
    super.key,
    required this.catalog,
    required this.category,
    required this.types,
    required this.providerId,
    required this.close,
    required this.onContinue,
  });

  final Catalog catalog;
  final String category, providerId;
  final List<String> types;
  final VoidCallback close, onContinue;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final co = catalog.companyById(providerId);
    final one = types.length == 1 ? BK.typeOf(types.first) : null;
    final rows = _goodToKnow(context, catalog, category, providerId);
    final by = Catalog.isCleany(co.id)
        ? l.byCleany
        : l.byCompany(fmt.l(co.name));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.goodToKnow, onClose: close),
        SheetBody(
          gap: 14,
          children: [
            Row(
              children: [
                CatPicture(
                  category: category,
                  width: 64,
                  height: 64,
                  iconSize: 26,
                  radius: const BorderRadius.all(Radius.circular(18)),
                ),
                Gaps.x14,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        one != null
                            ? kitTypeName(context, catalog, types.first)
                            : kitCatName(context, catalog, category),
                        style: type.h3.copyWith(height: 1.2),
                      ),
                      Text(
                        one != null
                            ? '${kitCatName(context, catalog, category)} · $by'
                            : by,
                        style: type.tiny.copyWith(color: CustomColors.ink3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // The category's own tips (the API's); none: no note.
            if (catalog.kitCat(category)?.tips case final tips?)
              if (tips.isNotEmpty)
                Note(
                  icon: AppIcon.bulb,
                  tone: NoteTone.gold,
                  text: tips.join('\n'),
                )
              else
                const SizedBox.shrink()
            else
              Note(
                icon: AppIcon.bulb,
                tone: NoteTone.gold,
                text: context.t('gtk_tip_$category'),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < rows.length; i++)
                  Container(
                    padding: EdgeInsets.only(top: i == 0 ? 2 : 10, bottom: 10),
                    decoration: i == 0
                        ? null
                        : const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: CustomColors.line),
                            ),
                          ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RowIc(
                          gold: true,
                          size: 34,
                          child: rows[i].icon == null
                              ? const Sparkle(size: 16)
                              : Ic(
                                  rows[i].icon!,
                                  size: 17,
                                  color: CustomColors.goldInk,
                                ),
                        ),
                        Gaps.x12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rows[i].title,
                                style: type.rowTitle.size(14.5),
                              ),
                              RowSub(rows[i].body),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    block: true,
                    iconEnd: AppIcon.arrow,
                    label: l.gtkContinue,
                    onPressed: onContinue,
                  ),
                  Gaps.y8,
                  AppButton(
                    block: true,
                    variant: ButtonVariant.ghost,
                    label: l.bfNotNow,
                    onPressed: close,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String paymentErrorText(BuildContext context, AppException e) {
  final k = 'co_err_${e.errorCode}';
  final s = context.t(k);
  return s == k ? context.l10n.errGeneric : s;
}

/// `PaymentSheet`: the card form, then the three steps while it goes
/// through.
class BookingPaymentSheet extends StatefulWidget {
  const BookingPaymentSheet({
    super.key,
    required this.total,
    required this.customerName,
    required this.close,
    required this.onDone,
    this.authorize,
    this.verify,
    this.charge,
    this.onFail,
    this.title,
    this.sub,
    this.failCodes = const ['slot_taken'],
  }) : assert((charge == null) != (authorize == null));

  final num total;
  final String customerName;
  final VoidCallback close;

  /// Paying what's already due: one call.
  final Future<ApiResult<void>> Function(CardDetails card)? charge;

  /// Paying at checkout: authorize, then verified by the server.
  final Future<ApiResult<void>> Function(CardDetails card)? authorize;
  final Future<ApiResult<void>> Function()? verify;

  /// Runs once the card went through; an error shows on the form.
  final Future<AppException?> Function() onDone;
  final void Function(AppException error)? onFail;
  final String? title, sub;
  final List<String> failCodes;

  @override
  State<BookingPaymentSheet> createState() => _BookingPaymentSheetState();
}

class _BookingPaymentSheetState extends State<BookingPaymentSheet> {
  final _num = TextEditingController();
  final _exp = TextEditingController();
  final _cvc = TextEditingController();
  late final _name = TextEditingController(text: widget.customerName);
  String _stage = 'form';
  String? _err;

  @override
  void initState() {
    super.initState();
    for (final c in [_num, _exp, _cvc, _name]) {
      c.addListener(_changed);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _num.dispose();
    _exp.dispose();
    _cvc.dispose();
    _name.dispose();
    super.dispose();
  }

  String get _digits => _num.text.replaceAll(RegExp(r'\D'), '');
  String get _brand => _digits.startsWith('4')
      ? 'VISA'
      : RegExp(r'^5[1-5]').hasMatch(_digits)
      ? 'MASTERCARD'
      : '';
  bool get _valid =>
      _digits.length == 16 &&
      RegExp(r'^\d{2}/\d{2}$').hasMatch(_exp.text) &&
      RegExp(r'^\d{3,4}$').hasMatch(_cvc.text);

  void _setLocked(bool v) {
    final route = ModalRoute.of(context);
    if (route is AppSheetRoute) route.locked = v;
  }

  void _demo(String number) {
    _num.text = fmtCardNumber(number);
    _exp.text = '12/28';
    _cvc.text = '123';
  }

  Future<void> _pay() async {
    setState(() {
      _err = null;
      _stage = 'auth';
    });
    _setLocked(true);
    final card = CardDetails(number: _digits);
    AppException? error;
    if (widget.charge != null) {
      final tick = Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _stage = 'verify');
      });
      error = _errorOf(await widget.charge!(card));
      tick.cancel();
    } else {
      error = _errorOf(await widget.authorize!(card));
      if (error == null) {
        if (!mounted) return;
        setState(() => _stage = 'verify');
        error = _errorOf(await widget.verify!());
      }
    }
    if (error == null) {
      if (!mounted) return;
      setState(() => _stage = 'book');
      error = await widget.onDone();
    }
    if (!mounted) return;
    if (error != null) {
      final failure = error;
      _setLocked(false);
      setState(() {
        _stage = 'form';
        _err = paymentErrorText(context, failure);
      });
      Haptics.tap();
      if (widget.failCodes.contains(failure.errorCode)) {
        widget.onFail?.call(failure);
      }
      return;
    }
    setState(() => _stage = 'done');
  }

  AppException? _errorOf(ApiResult<void> r) =>
      r.when(success: (_) => null, error: (e) => e);

  @override
  Widget build(BuildContext context) =>
      _stage == 'form' ? _form() : _progress();

  Widget _progress() {
    final l = context.l10n;
    final type = context.type;
    const order = ['auth', 'verify', 'book', 'done'];
    final cur = order.indexOf(_stage);
    final steps = [
      ('auth', l.payStepAuth),
      ('verify', l.payStepVerify),
      ('book', widget.charge != null ? l.payStepRecord : l.payStepBook),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        kGutter,
        10,
        kGutter,
        MediaQuery.paddingOf(context).bottom + 30,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Money(
              widget.total,
              exact: true,
              style: type.displayFont(
                size: 34,
                weight: 700,
                em: -0.03,
                color: CustomColors.ink,
              ),
            ),
          ),
          Gaps.y18,
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) Gaps.y12,
            _PayStep(
              label: steps[i].$2,
              state: cur > order.indexOf(steps[i].$1)
                  ? 2
                  : cur == order.indexOf(steps[i].$1)
                  ? 1
                  : 0,
            ),
          ],
          const SizedBox(height: 22),
          Text(
            l.payVerifyNote,
            textAlign: TextAlign.center,
            style: type.tiny.copyWith(color: CustomColors.ink3),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    final l = context.l10n;
    final type = context.type;
    final preview = _num.text.isEmpty
        ? '•••• •••• •••• ••••'
        : _num.text.padRight(19, '•');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(
          title: widget.title ?? l.securePayment,
          sub: widget.sub ?? l.securePaymentSub,
          onClose: widget.close,
        ),
        SheetBody(
          gap: 16,
          children: [
            _CardPreview(
              brand: _brand,
              number: preview,
              name: _name.text.isEmpty ? l.nameOnCard : _name.text,
              expiry: _exp.text.isEmpty ? 'MM/YY' : _exp.text,
            ),
            Field(
              label: l.cardNumber,
              required: true,
              child: AppTextInput(
                controller: _num,
                icon: AppIcon.card,
                ltr: true,
                placeholder: '1234 5678 9012 3456',
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.creditCardNumber],
                inputFormatters: [_CardFormatter()],
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Field(
                    label: l.expiry,
                    required: true,
                    child: AppTextInput(
                      controller: _exp,
                      ltr: true,
                      placeholder: 'MM/YY',
                      keyboardType: TextInputType.number,
                      autofillHints: const [
                        AutofillHints.creditCardExpirationDate,
                      ],
                      inputFormatters: [_ExpFormatter()],
                    ),
                  ),
                ),
                Gaps.x12,
                Expanded(
                  child: Field(
                    label: 'CVC',
                    required: true,
                    child: AppTextInput(
                      controller: _cvc,
                      ltr: true,
                      placeholder: '123',
                      keyboardType: TextInputType.number,
                      autofillHints: const [
                        AutofillHints.creditCardSecurityCode,
                      ],
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Field(
              label: l.nameOnCard,
              required: true,
              child: AppTextInput(
                controller: _name,
                autofillHints: const [AutofillHints.creditCardName],
              ),
            ),
            if (_err != null) FormError(message: _err),
            AppButton(
              block: true,
              icon: AppIcon.lock,
              label: l.payAmount(context.fmt.money(widget.total, exact: true)),
              onPressed: _valid ? _pay : null,
            ),
            // The sample's test cards: never shown against the API.
            if (ProviderScope.containerOf(
              context,
              listen: false,
            ).read(appConfigProvider).useSampleData)
              Note(
                icon: AppIcon.sparkle,
                tone: NoteTone.gold,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.demoCard),
                    Gaps.y8,
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        AppChip(
                          label: l.demoCardOk,
                          onTap: () => _demo('4242424242424242'),
                        ),
                        AppChip(
                          label: l.demoCardDecline,
                          onTap: () => _demo('4000000000000002'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            Text.rich(
              TextSpan(
                children: [
                  const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Ic(
                      AppIcon.shield,
                      size: 12,
                      color: CustomColors.ink3,
                    ),
                  ),
                  TextSpan(text: ' ${l.cardSafety}'),
                ],
              ),
              textAlign: TextAlign.center,
              style: type.tiny.copyWith(color: CustomColors.ink3),
            ),
          ],
        ),
      ],
    );
  }
}

/// `.pay-step`. [state]: 0 waiting, 1 running, 2 done.
class _PayStep extends StatelessWidget {
  const _PayStep({required this.label, required this.state});

  final String label;
  final int state;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(16)),
    shadows: const [CssShadow.line(CustomColors.line)],
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    child: Row(
      children: [
        SizedBox(
          width: 26,
          height: 26,
          child: switch (state) {
            2 => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 350),
              curve: Motion.spring,
              builder: (context, s, child) =>
                  Transform.scale(scale: s, child: child),
              child: const CssBox(
                color: CustomColors.ok,
                radius: BorderRadius.all(Radius.circular(13)),
                alignment: Alignment.center,
                child: Ic(
                  AppIcon.checkBold,
                  size: 15,
                  color: CustomColors.white,
                ),
              ),
            ),
            1 => const CssBox(
              color: CustomColors.paper2,
              radius: BorderRadius.all(Radius.circular(13)),
              alignment: Alignment.center,
              child: Spinner(size: 18),
            ),
            _ => const CssBox(
              color: CustomColors.paper2,
              radius: BorderRadius.all(Radius.circular(13)),
              alignment: Alignment.center,
              child: CssBox(
                width: 6,
                height: 6,
                color: CustomColors.ink4,
                radius: BorderRadius.all(Radius.circular(3)),
              ),
            ),
          },
        ),
        Gaps.x12,
        Expanded(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: context.type.bodyFont(
              size: context.type.baseSize,
              weight: 500,
              height: context.type.baseHeight,
              color: state == 0 ? CustomColors.ink4 : CustomColors.ink,
            ),
            child: Text(label),
          ),
        ),
      ],
    ),
  );
}

/// `.card-preview`: always left to right.
class _CardPreview extends StatelessWidget {
  const _CardPreview({
    required this.brand,
    required this.number,
    required this.name,
    required this.expiry,
  });

  final String brand, number, name, expiry;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final small = type.bodyFont(
      size: 12,
      em: 0.12,
      height: type.baseHeight,
      color: CustomColors.nightFg2,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: CssBox(
        height: 172,
        gradient: const CssRadialGradient.ellipse(
          rx: 1.2,
          ry: 1.2,
          cx: 1,
          cy: 0,
          colors: [Color(0xFF3C2F23), Color(0xFF17120E)],
          stops: [0, 0.62],
        ),
        radius: const BorderRadius.all(Radius.circular(22)),
        shadows: Shadows.sh2,
        clip: true,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const BlendLayer(
              mode: BlendMode.softLight,
              opacity: 0.25,
              child: Image(
                image: AssetImage('assets/images/ripple.webp'),
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Sparkle(size: 22),
                      Text(
                        brand,
                        style: type.bodyFont(
                          size: 13,
                          weight: 800,
                          em: 0.12,
                          height: type.baseHeight,
                          color: CustomColors.gold,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    number,
                    maxLines: 1,
                    softWrap: false,
                    style: mono(
                      type.bodyFont(
                        size: 21,
                        em: 0.08,
                        height: type.baseHeight,
                        color: CustomColors.nightFg,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          name.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: small,
                        ),
                      ),
                      Text(
                        expiry,
                        style: mono(
                          type.bodyFont(
                            size: type.baseSize,
                            height: type.baseHeight,
                            color: CustomColors.nightFg,
                          ),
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
    );
  }
}

/// `fmtNum`: groups of four.
String fmtCardNumber(String v) {
  final d = v.replaceAll(RegExp(r'\D'), '');
  final b = StringBuffer();
  for (var i = 0; i < d.length && i < 16; i++) {
    if (i > 0 && i % 4 == 0) b.write(' ');
    b.write(d[i]);
  }
  return b.toString();
}

class _CardFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = fmtCardNumber(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ExpFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    final capped = d.length > 4 ? d.substring(0, 4) : d;
    final text = capped.length > 2
        ? '${capped.substring(0, 2)}/${capped.substring(2)}'
        : capped;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
