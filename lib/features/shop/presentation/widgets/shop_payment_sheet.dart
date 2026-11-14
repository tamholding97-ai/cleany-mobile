import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';

import 'package:flutter/services.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../domain/entities/shop_entities.dart';
import 'shop_text.dart';

/// The prototype's `PaymentSheet` on sample data, for an order: the card
/// form, then the three steps while it charges and places the order.
class ShopPaymentSheet extends StatefulWidget {
  const ShopPaymentSheet({
    super.key,
    required this.total,
    required this.count,
    required this.customerName,
    required this.charge,
    required this.onDone,
    required this.onFail,
    required this.setLocked,
    required this.close,
  });

  final num total;
  final int count;
  final String customerName;
  final Future<AppException?> Function(ShopCard card) charge;
  final VoidCallback onDone;

  /// A failure the sheet doesn't handle itself (a `failCodes` code).
  final void Function(AppException error) onFail;
  final void Function(bool locked) setLocked;
  final VoidCallback close;

  static const _failCodes = {
    'out_of_stock',
    'price_changed',
    'window_closed',
    'visit_unavailable',
    'cart_empty',
    'shop_closed',
    'no_address',
    'outside_area',
  };

  @override
  State<ShopPaymentSheet> createState() => _ShopPaymentSheetState();
}

class _ShopPaymentSheetState extends State<ShopPaymentSheet> {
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
      c.addListener(() {
        if (mounted) setState(() {});
      });
    }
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

  void _demo(String number) {
    _num.text = _fmtNum(number);
    _exp.text = '12/28';
    _cvc.text = '123';
  }

  static String _fmtNum(String v) {
    final d = v.replaceAll(RegExp(r'\D'), '');
    final b = StringBuffer();
    for (var i = 0; i < d.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    return b.toString();
  }

  Future<void> _pay() async {
    setState(() {
      _err = null;
      _stage = 'auth';
    });
    widget.setLocked(true);
    final tick = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _stage = 'verify');
    });
    final error = await widget.charge(ShopCard(number: _digits));
    tick.cancel();
    if (!mounted) return;
    if (error != null) {
      widget.setLocked(false);
      setState(() {
        _stage = 'form';
        _err = context.shopError(error);
      });
      Haptics.tap();
      if (ShopPaymentSheet._failCodes.contains(error.errorCode)) {
        widget.onFail(error);
      }
      return;
    }
    setState(() => _stage = 'book');
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _stage = 'done');
    widget.close();
    widget.onDone();
  }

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
      ('book', l.spPayStep),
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
          title: l.spPayT,
          sub: l.spPaySub(context.productsLabel(widget.count)),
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
class _CardFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = _ShopPaymentSheetState._fmtNum(newValue.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// `fmtExp`: MM/YY.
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
