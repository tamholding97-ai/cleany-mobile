import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../l10n/app_localizations.dart';

/// Whether what's typed is an email rather than a mobile.
bool isEmailIdentifier(String value) =>
    value.contains('@') || RegExp(r'\p{L}', unicode: true).hasMatch(value);

/// Where a code goes, as written on the screen: `+974 5512 3456` or the
/// email.
String displayIdentifier(String value) {
  final v = value.trim();
  return isEmailIdentifier(v) ? v : formatPhone(v);
}

/// The client-side check for an email or a Qatar mobile, as the prototype's
/// `phone.replace(/\D/g, '').length < 8`. Null when it passes.
String? identifierError(AppLocalizations l, String value) {
  final v = value.trim();
  if (v.contains('@')) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v)
        ? null
        : l.errEmail;
  }
  if (isEmailIdentifier(v)) return l.errIdentifier;
  final digits = latinDigits(v).replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return l.errIdentifier;
  return digits.length < 8 ? l.errPhone : null;
}

/// The prototype's `errText`, with the wording that fits an email.
String? authErrorText(
  BuildContext context,
  AppException? e, {
  String? identifier,
}) {
  if (e == null) return null;
  final l = context.l10n;
  final email = identifier != null && isEmailIdentifier(identifier);
  return switch (e.errorCode) {
    'bad_credentials' => l.errBadCredentialsIdentifier,
    'bad_code' when email => l.errBadCodeEmail,
    'code_expired' => l.errCodeExpired,
    'no_account' when email => l.errNoAccountEmail,
    _ => localizedAppMessage(context, e.message),
  };
}

/// The email-or-mobile field: at rest it is the design's `+974` mobile
/// input, and it turns into an email input as soon as letters or `@` are
/// typed (the owner's decision, the design only has the mobile).
class IdentifierInput extends StatefulWidget {
  const IdentifierInput({
    super.key,
    required this.controller,
    this.error = false,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool error;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<IdentifierInput> createState() => _IdentifierInputState();
}

class _IdentifierInputState extends State<IdentifierInput> {
  void _changed() => setState(() {});

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant IdentifierInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text.trim();
    final email = isEmailIdentifier(text);
    return AppTextInput(
      controller: widget.controller,
      icon: email ? AppIcon.mail : null,
      prefix: email || text.startsWith('+') ? null : '+974',
      placeholder: '5512 3456',
      keyboardType: TextInputType.emailAddress,
      ltr: true,
      autofillHints: const [AutofillHints.username],
      error: widget.error,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
    );
  }
}
