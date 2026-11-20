import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'buttons.dart';
import 'icons.dart';

/// Chrome's `::placeholder` colour; the design doesn't set its own.
const _placeholder = Color(0xFF757575);

/// The prototype's `Field`: label, control, then the error or the hint.
class Field extends StatelessWidget {
  const Field({
    super.key,
    this.label,
    this.optional = false,
    this.required = false,
    this.error,
    this.hint,
    required this.child,
  });

  final String? label;
  final bool optional;

  /// Must be filled: a red `*` after the label.
  final bool required;
  final String? error;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null) ...[_label(context), const SizedBox(height: 7)],
      _body(context),
    ],
  );

  /// The label line: the name (wraps), its red `*`, and "Optional".
  Widget _label(BuildContext context) {
    final type = context.type;
    final style = type.bodyFont(
      size: 13,
      weight: 600,
      height: type.baseHeight,
      color: CustomColors.ink2,
    );
    final tagStyle = type.bodyFont(
      size: 13,
      weight: 500,
      height: type.baseHeight,
      color: CustomColors.ink4,
    );
    final star = [
      if (required)
        const TextSpan(
          text: ' *',
          style: TextStyle(color: CustomColors.err),
        ),
    ];
    if (!optional) {
      return Text.rich(
        TextSpan(text: label ?? '', children: star),
        style: style,
      );
    }
    final tag = context.l10n.optional;
    return LayoutBuilder(
      builder: (context, c) {
        // Room for the name beside the tag: the tag at the end.
        final tagW = (TextPainter(
          text: TextSpan(text: tag, style: tagStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout()).width;
        if (c.maxWidth - tagW >= c.maxWidth * 0.55) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text.rich(
                  TextSpan(text: label ?? '', children: star),
                  style: style,
                ),
              ),
              Gaps.x6,
              Text(tag, maxLines: 1, style: tagStyle),
            ],
          );
        }
        // A narrow column (side by side, a large font): the tag follows
        // the name and moves to the next line whole, never squeezing it.
        return Text.rich(
          TextSpan(
            text: label ?? '',
            children: [
              ...star,
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Text(
                    tag,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tagStyle,
                  ),
                ),
              ),
            ],
          ),
          style: style,
        );
      },
    );
  }

  /// The input, then its error (or hint) growing downward.
  Widget _body(BuildContext context) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        if (error != null) ...[
          const SizedBox(height: 7),
          _FadeUp(
            child: Row(
              children: [
                const Ic(AppIcon.warning, size: 13, color: CustomColors.err),
                Gaps.x6,
                Flexible(
                  child: Text(
                    error!,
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
        ] else if (hint != null) ...[
          const SizedBox(height: 7),
          Text(
            hint!,
            style: type.bodyFont(
              size: 12.5,
              height: type.baseHeight,
              color: CustomColors.ink3,
            ),
          ),
        ],
      ],
    );
  }
}

/// Fields side by side (two or three columns) that line up: the labels
/// share one row, bottom-aligned, so a label that wraps to two lines moves
/// every input down alike; the inputs share the next row, top-aligned, so
/// an error under one grows downward without moving the others.
class FieldRow extends StatelessWidget {
  const FieldRow({super.key, required this.fields, this.gap = 12});

  final List<Field> fields;
  final double gap;

  List<Widget> _spaced(List<Widget> xs) => [
    for (var i = 0; i < xs.length; i++) ...[
      if (i > 0) SizedBox(width: gap),
      Expanded(child: xs[i]),
    ],
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (fields.any((f) => f.label != null)) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: _spaced([
            for (final f in fields)
              f.label != null ? f._label(context) : const SizedBox.shrink(),
          ]),
        ),
        const SizedBox(height: 7),
      ],
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _spaced([for (final f in fields) f._body(context)]),
      ),
    ],
  );
}

/// `animation: fade-up .25s`.
class _FadeUp extends StatelessWidget {
  const _FadeUp({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 250),
    curve: Motion.ease,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child),
    ),
    child: child,
  );
}

/// The box around an input: rest, focus and error states of `.input`.
class _InputBox extends StatefulWidget {
  const _InputBox({
    required this.focusNode,
    required this.error,
    required this.height,
    required this.padding,
    required this.child,
    this.radius = 15,
    this.onTap,
  });

  final FocusNode focusNode;
  final bool error;

  /// A read-only field's own tap (a picker): the whole box opens it.
  final VoidCallback? onTap;
  final double radius;
  final double? height;
  final EdgeInsets padding;
  final Widget child;

  @override
  State<_InputBox> createState() => _InputBoxState();
}

class _InputBoxState extends State<_InputBox> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant _InputBox old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_changed);
      widget.focusNode.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  /// A tap on the box around the text: focus the field, or (focused, the
  /// keyboard closed with Back) bring its keyboard back.
  void _focusField() {
    if (widget.focusNode.hasFocus) {
      widget.focusNode.context
          ?.findAncestorStateOfType<EditableTextState>()
          ?.requestKeyboard();
    } else {
      widget.focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_changed);
    super.dispose();
  }

  static const _focus = [
    CssShadow.line(CustomColors.gold, 1.5),
    CssShadow(spread: 4, color: Color(0x29C9A86A)),
  ];
  static const _rest = [CssShadow.line(CustomColors.line2)];
  static const _err = [CssShadow.line(CustomColors.err, 1.5)];

  @override
  Widget build(BuildContext context) {
    final target = widget.focusNode.hasFocus
        ? _focus
        : (widget.error ? _err : _rest);
    final box = _AnimatedShadowBox(
      shadows: target,
      height: widget.height,
      radius: widget.radius,
      padding: widget.padding,
      child: widget.child,
    );
    // The whole box is the field (the text line is only ~24 px of the 54):
    // a tap anywhere on it, its padding included, focuses the field and
    // opens the keyboard. The text field's own taps (caret, selection)
    // still win on the text. Inside the text fields' tap region, so the
    // focusing tap's up-event is never "outside".
    return TextFieldTapRegion(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap ?? _focusField,
        child: box,
      ),
    );
  }
}

/// Animates a shadow list the way `transition: box-shadow .2s` does.
class _AnimatedShadowBox extends StatelessWidget {
  const _AnimatedShadowBox({
    required this.shadows,
    required this.height,
    required this.padding,
    required this.child,
    this.radius = 15,
  });

  final double radius;
  final List<CssShadow> shadows;
  final double? height;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<List<CssShadow>>(
    tween: _ShadowListTween(end: shadows),
    duration: const Duration(milliseconds: 200),
    curve: Motion.cssEase,
    builder: (context, s, child) => CssBox(
      height: height,
      color: CustomColors.card,
      radius: BorderRadius.all(Radius.circular(radius)),
      shadows: s,
      padding: padding,
      child: child,
    ),
    child: child,
  );
}

class _ShadowListTween extends Tween<List<CssShadow>> {
  _ShadowListTween({required super.end}) : super(begin: end);

  @override
  List<CssShadow> lerp(double t) {
    final a = begin ?? end!;
    final b = end!;
    final n = a.length > b.length ? a.length : b.length;
    CssShadow get(List<CssShadow> l, int i, CssShadow other) => i < l.length
        ? l[i]
        : CssShadow(
            x: other.x,
            y: other.y,
            blur: other.blur,
            spread: 0,
            color: other.color.withValues(alpha: 0),
            inset: other.inset,
          );
    return [
      for (var i = 0; i < n; i++)
        get(
          a,
          i,
          i < b.length ? b[i] : a[i],
        ).lerp(get(b, i, i < a.length ? a[i] : b[i]), t),
    ];
  }
}

/// The prototype's `TextInput`. Give a [controller], or read [onChanged].
class AppTextInput extends StatefulWidget {
  const AppTextInput({
    super.key,
    this.controller,
    this.focusNode,
    this.icon,
    this.prefix,
    this.placeholder,
    this.error = false,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.ltr = false,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
    this.maxLength,
    this.height = 54,
    this.radius = 15,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final AppIcon? icon;

  /// `.prefix`, for example `+974`.
  final String? prefix;
  final String? placeholder;
  final bool error;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;

  /// `input[type=tel]`, `.ltr-in`: left-to-right, right-aligned in Arabic.
  final bool ltr;
  final bool autofocus;
  final bool readOnly;
  final VoidCallback? onTap;
  final int? maxLength;

  /// `.input`'s height; `.search-box .input` is 52.
  final double height;

  /// `.input`'s radius; `.search-box .input` is 16.
  final double radius;

  @override
  State<AppTextInput> createState() => _AppTextInputState();
}

class _AppTextInputState extends State<AppTextInput> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  TextEditingController? _ownText;
  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());

  /// Without the page's own [AppTextInput.textInputAction]: Next while
  /// another text field follows on the page, Done on the last (QA A7: the
  /// booking form's first step showed Done everywhere).
  TextInputAction? _auto;

  void _findAction() {
    if (!mounted || widget.textInputAction != null) return;
    final scope = _focus.enclosingScope;
    var seen = false;
    var next = false;
    for (final n in scope?.traversalDescendants ?? const <FocusNode>[]) {
      if (identical(n, _focus)) {
        seen = true;
      } else if (seen &&
          n.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
        next = true;
        break;
      }
    }
    final action = next ? TextInputAction.next : TextInputAction.done;
    if (action != _auto) setState(() => _auto = action);
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_placeCaret);
    _focus.addListener(_onFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) => _findAction());
  }

  void _onFocus() {
    if (_focus.hasFocus) _findAction();
  }

  @override
  void didUpdateWidget(covariant AppTextInput old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)
        ?..removeListener(_placeCaret)
        ..removeListener(_onFocus);
      _focus
        ..addListener(_placeCaret)
        ..addListener(_onFocus);
    }
  }

  /// A field focused without a tap on its text (the box's padding, the
  /// keyboard re-request) has no caret position yet, and draws no caret
  /// until something is typed. It goes at the end, as a tap there puts it.
  void _placeCaret() {
    if (!_focus.hasFocus || widget.readOnly) return;
    final text = _text;
    if (!text.selection.isValid) {
      text.selection = TextSelection.collapsed(offset: text.text.length);
    }
  }

  /// A tap anywhere outside the field (the box counts as the field) closes
  /// the keyboard.
  /// A tap elsewhere closes the keyboard once the finger lifts: on the way
  /// down it moved the layout under a button's tap and swallowed it. Other
  /// fields share the tap group (`groupId`), so moving to one keeps the
  /// keyboard up.
  void _tapOutside(PointerUpEvent _) => _focus.unfocus();

  @override
  void dispose() {
    _focus
      ..removeListener(_placeCaret)
      ..removeListener(_onFocus);
    _ownFocus?.dispose();
    _ownText?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final rtl = context.isRtl;
    final style = type
        .bodyFont(size: 16, height: type.baseHeight)
        .copyWith(color: CustomColors.ink);
    final ltr = widget.ltr || widget.keyboardType == TextInputType.phone;
    return _InputBox(
      focusNode: _focus,
      error: widget.error,
      onTap: widget.readOnly ? widget.onTap : null,
      height: widget.height,
      radius: widget.radius,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (widget.icon != null) ...[
            Center(child: Ic(widget.icon!, size: 20, color: CustomColors.ink3)),
            Gaps.x10,
          ],
          if (widget.prefix != null) ...[
            Center(
              child: Container(
                height: 24,
                padding: const EdgeInsetsDirectional.only(end: 10),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  border: BorderDirectional(
                    end: BorderSide(color: CustomColors.line2),
                  ),
                ),
                child: Text(
                  widget.prefix!,
                  textDirection: TextDirection.ltr,
                  style: type.bodyFont(
                    size: type.baseSize,
                    weight: 600,
                    height: type.baseHeight,
                    color: CustomColors.ink2,
                  ),
                ),
              ),
            ),
            Gaps.x10,
          ],
          Expanded(
            child: TextField(
              controller: _text,
              focusNode: _focus,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: style,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction ?? _auto,
              autofillHints: widget.autofillHints,
              inputFormatters: widget.inputFormatters,
              obscureText: widget.obscureText,
              autofocus: widget.autofocus,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              maxLength: widget.maxLength,
              enableSuggestions: !widget.obscureText,
              onTapOutside: (_) {},
              onTapUpOutside: _tapOutside,
              autocorrect: false,
              textDirection: ltr ? TextDirection.ltr : null,
              textAlign: ltr && rtl ? TextAlign.right : TextAlign.start,
              cursorColor: CustomColors.ink,
              cursorWidth: 1.5,
              decoration:
                  InputDecoration.collapsed(
                    hintText: widget.placeholder,
                    hintStyle: style.copyWith(color: _placeholder),
                  ).copyWith(
                    counterText: '',
                    hintTextDirection: ltr ? TextDirection.ltr : null,
                  ),
            ),
          ),
          if (widget.trailing != null) ...[
            Gaps.x10,
            Center(child: widget.trailing!),
          ],
        ],
      ),
    );
  }
}

/// The prototype's `PasswordInput`.
class PasswordInput extends StatefulWidget {
  const PasswordInput({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.error = false,
    this.placeholder,
    this.autofillHints = const [AutofillHints.password],
    this.textInputAction,
    this.focusNode,
  });

  final FocusNode? focusNode;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool error;
  final String? placeholder;
  final Iterable<String> autofillHints;
  final TextInputAction? textInputAction;

  @override
  State<PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<PasswordInput> {
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppTextInput(
      focusNode: widget.focusNode,
      controller: widget.controller,
      icon: AppIcon.lock,
      obscureText: !_show,
      error: widget.error,
      placeholder: widget.placeholder,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      trailing: AppIconButton(
        icon: _show ? AppIcon.eyeOff : AppIcon.eye,
        label: _show ? l.hidePassword : l.showPassword,
        size: 34,
        iconSize: 19,
        color: CustomColors.ink3,
        onPressed: () => setState(() => _show = !_show),
      ),
    );
  }
}

/// The prototype's `TextArea`.
class AppTextArea extends StatefulWidget {
  const AppTextArea({
    super.key,
    this.controller,
    this.onChanged,
    this.placeholder,
    this.rows = 3,
    this.maxLength = 400,
    this.error = false,
    this.textDirection,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? placeholder;
  final int rows;

  /// Null: no limit of the app's own (the server checks it).
  final int? maxLength;
  final bool error;
  final TextDirection? textDirection;

  @override
  State<AppTextArea> createState() => _AppTextAreaState();
}

class _AppTextAreaState extends State<AppTextArea> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final style = type
        .bodyFont(size: 16, height: 1.5)
        .copyWith(color: CustomColors.ink);
    return _InputBox(
      focusNode: _focus,
      error: widget.error,
      height: null,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: TextField(
          onTapOutside: (_) {},
          onTapUpOutside: (_) => _focus.unfocus(),
          controller: widget.controller,
          focusNode: _focus,
          onChanged: widget.onChanged,
          style: style,
          minLines: widget.rows,
          maxLines: null,
          maxLength: widget.maxLength,
          textDirection: widget.textDirection,
          keyboardType: TextInputType.multiline,
          cursorColor: CustomColors.ink,
          cursorWidth: 1.5,
          decoration: InputDecoration.collapsed(
            hintText: widget.placeholder,
            hintStyle: style.copyWith(color: _placeholder),
          ).copyWith(counterText: ''),
        ),
      ),
    );
  }
}

/// Shakes when [trigger] changes: `@keyframes shake`.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});

  final Object? trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void didUpdateWidget(covariant Shake old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger && widget.trigger != null) {
      _c.forward(from: 0);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.trigger != null) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // 20%: -5  40%: 5  60%: -3  80%: 2; eased over each span.
  static const _keys = <double>[0, -5, 5, -3, 2, 0];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      final t = _c.value * 5;
      final i = t.floor().clamp(0, 4);
      final p = Motion.ease.transform(t - i);
      final x = _keys[i] + (_keys[i + 1] - _keys[i]) * p;
      return Transform.translate(offset: Offset(x, 0), child: child);
    },
    child: widget.child,
  );
}

/// The prototype's `FormError`: null shows nothing. A new message scrolls
/// itself into view: below a long form it went unseen and the screen
/// looked unchanged (QA B #3).
class FormError extends StatefulWidget {
  const FormError({super.key, this.message});

  final String? message;

  @override
  State<FormError> createState() => _FormErrorState();
}

class _FormErrorState extends State<FormError> {
  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(FormError old) {
    super.didUpdateWidget(old);
    if (old.message != widget.message) _reveal();
  }

  void _reveal() {
    if ((widget.message ?? '').isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || Scrollable.maybeOf(context) == null) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    if (msg == null || msg.isEmpty) return const SizedBox.shrink();
    return Shake(
      trigger: msg,
      child: CssBox(
        color: CustomColors.errSoft,
        radius: const BorderRadius.all(Radius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Ic(AppIcon.warning, size: 20, color: CustomColors.err),
            Gaps.x10,
            Expanded(
              child: Text(
                msg,
                style: context.type.bodyFont(
                  size: 14,
                  weight: 500,
                  height: context.type.baseHeight,
                  color: CustomColors.err,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum NoteTone { plain, gold, ok, warn, err }

/// The prototype's `Note`.
class Note extends StatelessWidget {
  const Note({
    super.key,
    this.icon = AppIcon.info,
    this.tone = NoteTone.plain,
    this.text,
    this.child,
  }) : assert((text == null) != (child == null));

  final AppIcon icon;
  final NoteTone tone;
  final String? text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      NoteTone.plain => (CustomColors.paper2, CustomColors.ink2),
      NoteTone.gold => (CustomColors.goldSoft, const Color(0xFF5D461F)),
      NoteTone.ok => (CustomColors.okSoft, const Color(0xFF1F5A3D)),
      NoteTone.warn => (CustomColors.warnSoft, const Color(0xFF6E480B)),
      NoteTone.err => (CustomColors.errSoft, CustomColors.err),
    };
    return CssBox(
      color: bg,
      radius: const BorderRadius.all(Radius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Ic(icon, size: 18, color: fg),
          ),
          Gaps.x10,
          Expanded(
            child: DefaultTextStyle(
              style: context.type.bodyFont(size: 13.5, height: 1.5, color: fg),
              child: child ?? Text(text!),
            ),
          ),
        ],
      ),
    );
  }
}
