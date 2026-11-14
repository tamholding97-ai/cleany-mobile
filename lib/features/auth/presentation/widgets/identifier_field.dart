import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../l10n/app_localizations.dart';

/// Customers sign in with their **mobile number only** (the owner's
/// decision, 15 November): `+974` and 8 digits. Sign-up still asks for the
/// email, confirmed later in Personal details.

/// The 8 digits typed (Arabic digits, spaces and a leading +974 allowed).
String mobileDigits(String value) {
  var d = latinDigits(value).replaceAll(RegExp(r'\D'), '');
  if (d.length > 8 && d.startsWith('974')) d = d.substring(3);
  return d;
}

/// The check for a Qatar mobile: 8 digits. Null when it passes.
String? mobileError(AppLocalizations l, String value) =>
    mobileDigits(value).length == 8 ? null : l.errPhone;

/// The prototype's `errText` for the sign-in screens.
String? authErrorText(BuildContext context, AppException? e) {
  if (e == null) return null;
  final l = context.l10n;
  return switch (e.errorCode) {
    'bad_credentials' => l.errBadCredentials,
    'code_expired' => l.errCodeExpired,
    _ => localizedAppMessage(context, e.message),
  };
}

/// The mobile number field: `+974`, digits only (8), the phone keyboard.
/// It never turns into an email input.
class MobileInput extends StatelessWidget {
  const MobileInput({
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
  Widget build(BuildContext context) => AppTextInput(
    controller: controller,
    prefix: '+974',
    placeholder: '5512 3456',
    keyboardType: TextInputType.phone,
    // Western or Arabic digits, 8 of them.
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        RegExp('[0-9\u0660-\u0669\u06F0-\u06F9]'),
      ),
      LengthLimitingTextInputFormatter(8),
    ],
    ltr: true,
    autofillHints: const [AutofillHints.telephoneNumberNational],
    error: error,
    textInputAction: textInputAction,
    onSubmitted: onSubmitted,
  );
}
