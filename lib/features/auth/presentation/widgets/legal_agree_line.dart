import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../legal/presentation/widgets/legal_sheet.dart';

/// "By continuing you agree to the Terms of Service and Privacy Policy.",
/// each a link that opens the text: on Welcome, sign-up and sign-in,
/// where continuing is the acceptance.
class LegalAgreeLine extends StatefulWidget {
  const LegalAgreeLine({super.key});

  @override
  State<LegalAgreeLine> createState() => _LegalAgreeLineState();
}

class _LegalAgreeLineState extends State<LegalAgreeLine> {
  late final _terms = TapGestureRecognizer()
    ..onTap = () => showLegalDocument(context, 'terms');
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => showLegalDocument(context, 'privacy');

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final base = context.type.tiny.copyWith(color: CustomColors.ink3);
    final link = base.copyWith(
      color: CustomColors.ink2,
      decoration: TextDecoration.underline,
      decorationColor: CustomColors.ink2,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: '${l.agreePre} '),
          // Each link is a `<button>`: it never breaks across lines.
          TextSpan(
            text: l.terms.replaceAll(' ', '\u00a0'),
            style: link,
            recognizer: _terms,
          ),
          TextSpan(text: l.andJoin),
          TextSpan(
            text: l.privacy.replaceAll(' ', '\u00a0'),
            style: link,
            recognizer: _privacy,
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
