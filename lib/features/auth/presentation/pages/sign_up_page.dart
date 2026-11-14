import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../legal/presentation/providers/legal_providers.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../legal/presentation/widgets/legal_sheet.dart';
import '../../../profile/presentation/widgets/pending_email.dart';
import '../viewmodels/sign_up_viewmodel.dart';
import '../widgets/auth_layout.dart';
import '../widgets/identifier_field.dart';

/// The prototype's `SignUp`.
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Map<String, String> _fe = const {};
  AppException? _err;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Checked here, with the API's rules (`POST /auth/register`), before
  /// anything is sent: each field says what's wrong under itself.
  Map<String, String> _check() {
    final l = context.l10n;
    final digits = latinDigits(_phone.text).replaceAll(RegExp(r'\D'), '');
    return {
      if (Validators.name(_name.text) != null) 'name': l.errName,
      if (digits.length != 8) 'phone': l.errPhone,
      if (Validators.email(_email.text) != null) 'email': l.errEmail,
      if (Validators.password(_password.text) != null)
        'password': l.errPassword,
    };
  }

  Future<void> _submit() async {
    if (_busy) return;
    final errors = _check();
    if (errors.isNotEmpty) {
      setState(() {
        _fe = errors;
        _err = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
      _fe = const {};
    });
    // The API signs up with one contact: the mobile first (its code by
    // SMS); the email gets its own code right after, confirmed later from
    // Personal details (`PendingEmailSender`, backend.md C7).
    ref.read(pendingEmailProvider.notifier).keep(_email.text);
    final legal = await _legalShown();
    if (!mounted) return;
    await ref
        .read(signUpViewModelProvider.notifier)
        .createAccount(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          phone: _phone.text,
          acceptedLegal: legal,
          onCodeNeeded: (sentTo) {
            if (!mounted) return;
            context.pushTo(
              Uri(
                path: AppRoutes.verify,
                queryParameters: {'identifier': sentTo, 'mode': 'signup'},
              ).toString(),
            );
          },
          onFailure: (e) {
            if (!mounted) return;
            ref.read(pendingEmailProvider.notifier).clear();
            setState(() {
              if (e is ValidationException) {
                _fe = {
                  for (final f in e.fieldErrors.entries)
                    if (f.value.isNotEmpty)
                      f.key: localizedAppMessage(context, f.value.first),
                };
              } else {
                _err = e;
              }
            });
          },
        );
    if (mounted) setState(() => _busy = false);
  }

  /// The Terms / Privacy versions this screen's links show, accepted by
  /// signing up (sent with `POST /auth/register`, so the new member isn't
  /// asked again). Null when they can't be read: the accept sheet asks.
  Future<LegalAccepted?> _legalShown() async {
    if (!ref.read(useApiProvider)) return null;
    final repo = ref.read(legalRepositoryProvider);
    final (terms, privacy) = await (
      repo.document('terms'),
      repo.document('privacy'),
    ).wait;
    final t = terms.dataOrNull, p = privacy.dataOrNull;
    if (t == null || p == null) return null;
    return (terms: t.version, privacy: p.version);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final err = authErrorText(context, _err);
    return AuthLayout(
      title: l.createAccountT,
      sub: l.createAccountSub,
      footer: AuthFoot(
        text: l.haveAccount,
        link: l.signIn,
        onPressed: () => context.replaceTo(AppRoutes.signIn),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Field(
              label: l.fullName,
              required: true,
              error: _fe['name'],
              child: AppTextInput(
                controller: _name,
                icon: AppIcon.user,
                autofillHints: const [AutofillHints.name],
                placeholder: l.fullNamePh,
                error: _fe['name'] != null,
                textInputAction: TextInputAction.next,
              ),
            ),
            Field(
              label: l.mobile,
              required: true,
              error: _fe['phone'],
              hint: l.mobileHint,
              child: AppTextInput(
                controller: _phone,
                prefix: '+974',
                placeholder: '5566 7788',
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                error: _fe['phone'] != null,
                textInputAction: TextInputAction.next,
              ),
            ),
            Field(
              label: l.email,
              required: true,
              error: _fe['email'],
              hint: l.emailAfterMobileHint,
              child: AppTextInput(
                controller: _email,
                icon: AppIcon.mail,
                placeholder: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                ltr: true,
                error: _fe['email'] != null,
                textInputAction: TextInputAction.next,
              ),
            ),
            Field(
              label: l.password,
              required: true,
              error: _fe['password'],
              hint: l.passwordHint,
              child: PasswordInput(
                controller: _password,
                autofillHints: const [AutofillHints.newPassword],
                error: _fe['password'] != null,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_submit()),
              ),
            ),
            if (err != null) FormError(message: err),
            AppButton(
              block: true,
              loading: _busy,
              label: l.createAccount,
              iconEnd: AppIcon.arrow,
              onPressed: () => unawaited(_submit()),
            ),
            const _LegalLine(),
          ],
        ),
      ),
    );
  }
}

class _LegalLine extends StatefulWidget {
  const _LegalLine();

  @override
  State<_LegalLine> createState() => _LegalLineState();
}

class _LegalLineState extends State<_LegalLine> {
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
