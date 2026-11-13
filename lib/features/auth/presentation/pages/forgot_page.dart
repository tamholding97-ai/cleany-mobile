import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/otp_input.dart';
import '../../../../core/widgets/toast.dart';
import '../viewmodels/forgot_password_viewmodel.dart';
import '../widgets/auth_layout.dart';
import '../widgets/identifier_field.dart';

/// The prototype's `Forgot`: the code goes by SMS or email, and setting the
/// new password signs in with it.
class ForgotPage extends ConsumerStatefulWidget {
  const ForgotPage({super.key, this.identifier});

  final String? identifier;

  @override
  ConsumerState<ForgotPage> createState() => _ForgotPageState();
}

class _ForgotPageState extends ConsumerState<ForgotPage> {
  late final _identifier = TextEditingController(text: widget.identifier ?? '');
  final _code = TextEditingController();
  final _password = TextEditingController();
  int _step = 1;
  String? _idError, _pwError;
  AppException? _err;
  bool _busy = false;

  @override
  void dispose() {
    _identifier.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final l = context.l10n;
    final id = _identifier.text;
    final idError = identifierError(l, id);
    if (idError != null) {
      setState(() {
        _idError = idError;
        _err = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
      _idError = null;
    });
    await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .sendCode(
          identifier: id,
          onSent: () {
            if (!mounted) return;
            setState(() {
              _identifier.text = displayIdentifier(id);
              _step = 2;
            });
          },
          onFailure: (e) {
            if (!mounted) return;
            setState(() {
              if (e is ValidationException) {
                _idError = identifierError(l, id) ?? l.errPhone;
              } else {
                _err = e;
              }
            });
          },
        );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _reset() async {
    if (_busy) return;
    final l = context.l10n;
    // The API's rule, before the round trip (`POST /auth/reset-password`).
    if (Validators.password(_password.text) != null) {
      setState(() {
        _pwError = l.errPassword;
        _err = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
      _pwError = null;
    });
    final updated = l.passwordUpdated;
    await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .resetPassword(
          identifier: _identifier.text,
          otp: _code.text,
          password: _password.text,
          onDone: () => AppToast.show(updated),
          onFailure: (e) {
            if (!mounted) return;
            setState(() {
              if (e is ValidationException) {
                _pwError = l.errPassword;
              } else {
                _err = e;
              }
            });
          },
        );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = _identifier.text;
    final err = authErrorText(context, _err, identifier: id);
    final sub = _step == 1
        ? l.resetSubIdentifier
        : isEmailIdentifier(id)
        ? l.resetSub2Email(id)
        : l.resetSub2(id);
    return AuthLayout(
      title: l.resetT,
      sub: sub,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: _step == 1
            ? [
                Field(
                  label: l.identifier,
                  required: true,
                  error: _idError,
                  child: IdentifierInput(
                    controller: _identifier,
                    error: _idError != null,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => unawaited(_send()),
                  ),
                ),
                if (err != null) FormError(message: err),
                AppButton(
                  block: true,
                  variant: ButtonVariant.ink,
                  loading: _busy,
                  label: l.sendCode,
                  onPressed: () => unawaited(_send()),
                ),
              ]
            : [
                Field(
                  label: l.code,
                  required: true,
                  child: OtpInput(
                    controller: _code,
                    error: _err?.errorCode == 'bad_code',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Field(
                  label: l.newPassword,
                  required: true,
                  error: _pwError,
                  hint: l.passwordHint,
                  child: PasswordInput(
                    controller: _password,
                    autofillHints: const [AutofillHints.newPassword],
                    error: _pwError != null,
                  ),
                ),
                if (err != null) FormError(message: err),
                AppButton(
                  block: true,
                  variant: ButtonVariant.ink,
                  loading: _busy,
                  label: l.updatePassword,
                  onPressed: _code.text.length == 6
                      ? () => unawaited(_reset())
                      : null,
                ),
              ],
      ),
    );
  }
}
