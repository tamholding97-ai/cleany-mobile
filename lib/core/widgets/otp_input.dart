import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import 'fields.dart';

/// The prototype's `OtpInput`.
///
/// One hidden text field drawn as boxes, not one field per box: the iOS
/// software keyboard sends no key event for backspace in an empty field,
/// so per-box fields can't step back reliably. A single field also gets
/// paste and SMS autofill for free.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    this.controller,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.autofocus = true,
    this.error = false,
  });

  /// Set its `text` to `''` to clear after a wrong code.
  final TextEditingController? controller;
  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;
  final bool error;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput>
    with SingleTickerProviderStateMixin {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());
  final _focus = FocusNode();
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _controller.addListener(_onText);
    // The prototype focuses after the page has slid in (380ms).
    if (widget.autofocus) {
      Future<void>.delayed(const Duration(milliseconds: 380), () {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  void _rebuild() => setState(() {});

  void _onText() {
    // Keep the caret at the end: an earlier box can't be typed into.
    final end = _controller.text.length;
    final selection = _controller.selection;
    if (!selection.isCollapsed || selection.baseOffset != end) {
      _controller.selection = TextSelection.collapsed(offset: end);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _own?.dispose();
    _focus.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _changed(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final focused = _focus.hasFocus;
    final active = code.length.clamp(0, widget.length - 1);
    final digitStyle = context.type
        .displayFont(size: 28, weight: 600)
        .copyWith(color: CustomColors.ink);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Shake(
        trigger: widget.error ? 'err${code.isEmpty}' : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Six boxes of 60 don't fit a phone: each box takes its share
            // of the width, up to 60, and the gaps narrow with it.
            LayoutBuilder(
              builder: (context, constraints) {
                final n = widget.length;
                final gap = n > 4 ? 8.0 : 12.0;
                final width = ((constraints.maxWidth - gap * (n - 1)) / n)
                    .clamp(36.0, 60.0);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < n; i++) ...[
                      if (i != 0) SizedBox(width: gap),
                      _Box(
                        width: width,
                        digit: i < code.length ? code[i] : null,
                        active: focused && i == active,
                        error: widget.error,
                        caret: focused && i == code.length,
                        blink: _blink,
                        style: digitStyle,
                      ),
                    ],
                  ],
                );
              },
            ),
            // The real input, invisible over the boxes so a tap anywhere
            // focuses it. Kept for screen readers.
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                alwaysIncludeSemantics: true,
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  onTapOutside: (_) {},
                  onTapUpOutside: (_) => _focus.unfocus(),
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  enableInteractiveSelection: false,
                  showCursor: false,
                  autocorrect: false,
                  enableSuggestions: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    filled: false,
                  ),
                  onChanged: _changed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.width,
    required this.digit,
    required this.active,
    required this.error,
    required this.caret,
    required this.blink,
    required this.style,
  });

  final double width;
  final String? digit;
  final bool active, error, caret;
  final Animation<double> blink;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => CssBox(
    width: width,
    height: 68,
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(18)),
    shadows: error
        ? const [CssShadow.line(CustomColors.err, 1.5)]
        : active
        ? const [
            CssShadow.line(CustomColors.gold, 1.5),
            CssShadow(spread: 4, color: Color(0x29C9A86A)),
          ]
        : const [CssShadow.line(CustomColors.line2)],
    alignment: Alignment.center,
    child: digit != null
        ? Text(digit!, style: style)
        : caret
        ? FadeTransition(
            opacity: blink.drive(
              TweenSequence([
                TweenSequenceItem(tween: ConstantTween(1.0), weight: 1),
                TweenSequenceItem(tween: ConstantTween(0.0), weight: 1),
              ]),
            ),
            child: Container(width: 1.5, height: 28, color: CustomColors.ink),
          )
        : null,
  );
}
