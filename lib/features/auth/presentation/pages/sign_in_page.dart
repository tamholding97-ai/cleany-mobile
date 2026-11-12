import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/toast.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/forgot_password_viewmodel.dart';
import '../widgets/auth_layout.dart';
import '../widgets/identifier_field.dart';

/// The prototype's `SignIn`, with an email or a Qatar mobile.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  String? _idError, _pwError;
  AppException? _err;
  bool _busy = false;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _endBusy() {
    if (mounted) setState(() => _busy = false);
  }

  void _toVerify(String identifier, String mode) => context.pushTo(
    Uri(
      path: AppRoutes.verify,
      queryParameters: {'identifier': identifier, 'mode': mode},
    ).toString(),
  );

  Future<void> _submit() async {
    if (_busy) return;
    final l = context.l10n;
    final id = _identifier.text;
    setState(() {
      _idError = identifierError(l, id);
      _pwError = _password.text.isEmpty ? l.errPasswordEmpty : null;
    });
    if (_idError != null || _pwError != null) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    final signedIn = l.signedInToast;
    await ref
        .read(authViewModelProvider.notifier)
        .login(
          identifier: id,
          password: _password.text,
          onDone: () => AppToast.show(signedIn),
          onFailure: (e) {
            if (!mounted) return;
            if (e.errorCode == 'not_verified') {
              _toVerify(id, 'signup');
            } else {
              setState(() => _err = e);
            }
          },
        );
    _endBusy();
  }

  Future<void> _useCode() async {
    final l = context.l10n;
    final id = _identifier.text;
    final error = identifierError(l, id);
    if (error != null) {
      setState(() => _idError = error);
      return;
    }
    setState(() => _busy = true);
    await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .requestLoginCode(
          identifier: id,
          onSent: () {
            if (mounted) _toVerify(displayIdentifier(id), 'login');
          },
          onFailure: (e) {
            if (mounted) setState(() => _err = e);
          },
        );
    _endBusy();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final err = authErrorText(context, _err, identifier: _identifier.text);
    return AuthLayout(
      title: l.welcomeBack,
      sub: l.signInSubIdentifier,
      footer: AuthFoot(
        text: l.newHere,
        link: l.createAccount,
        onPressed: () => context.replaceTo(AppRoutes.signUp),
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Field(
              label: l.identifier,
              error: _idError,
              child: IdentifierInput(
                controller: _identifier,
                error: _idError != null,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: 16),
            Field(
              label: l.password,
              error: _pwError,
              child: PasswordInput(
                controller: _password,
                error: _pwError != null,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_submit()),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                LinkButton(
                  label: l.forgotPassword,
                  onPressed: () => context.pushTo(
                    Uri(
                      path: AppRoutes.forgot,
                      queryParameters: {'identifier': _identifier.text},
                    ).toString(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (err != null) ...[
              FormError(message: err),
              const SizedBox(height: 16),
            ],
            AppButton(
              block: true,
              variant: ButtonVariant.ink,
              loading: _busy,
              label: l.signIn,
              onPressed: () => unawaited(_submit()),
            ),
            const SizedBox(height: 16),
            OrDivider(label: l.or),
            const SizedBox(height: 16),
            AppButton(
              block: true,
              variant: ButtonVariant.ghost,
              icon: AppIcon.device,
              label: l.signInCode,
              onPressed: _busy ? null : () => unawaited(_useCode()),
            ),
          ],
        ),
      ),
    );
  }
}
