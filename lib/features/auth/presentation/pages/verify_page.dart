import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/otp_input.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../viewmodels/forgot_password_viewmodel.dart';
import '../viewmodels/sign_up_viewmodel.dart';
import '../widgets/auth_layout.dart';
import '../../../../core/utils/i18n.dart';
import '../widgets/identifier_field.dart';

/// The prototype's `Verify`: for a new account (`mode=signup`) or a one-time
/// sign-in code (`mode=login`). [identifier] is the email or mobile the code
/// went to, as shown.
class VerifyPage extends ConsumerStatefulWidget {
  const VerifyPage({super.key, this.identifier, this.mode});

  final String? identifier;
  final String? mode;

  @override
  ConsumerState<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends ConsumerState<VerifyPage> {
  final _code = TextEditingController();
  AppException? _err;
  bool _busy = false;
  int _left = 30;
  Timer? _timer;
  String _submitted = '';

  String get _identifier => widget.identifier ?? '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _left -= 1);
      if (_left <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit(String c) async {
    if (c.length != 6 || _busy) return;
    _submitted = c;
    setState(() {
      _busy = true;
      _err = null;
    });
    final l = context.l10n;
    final toast = widget.mode == 'signup' ? l.welcomeToast : l.signedInToast;
    await ref
        .read(signUpViewModelProvider.notifier)
        .verifyEmail(
          identifier: _identifier,
          otp: c,
          onDone: () => AppToast.show(toast),
          onFailure: (e) {
            if (!mounted) return;
            setState(() => _err = e);
            _code.clear();
          },
        );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resend() async {
    final sent = context.l10n.codeResent;
    await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .sendCode(
          identifier: _identifier,
          onSent: () {
            if (mounted) {
              setState(() => _left = 30);
              _startTimer();
            }
            AppToast.show(sent);
          },
          onFailure: (e) {
            if (mounted) setState(() => _err = e);
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final err = authErrorText(context, _err);
    final pad = _left.toString().padLeft(2, '0');
    return AuthLayout(
      title: l.verifyT,
      sub: l.verifySub(
        _identifier.contains('@') ? _identifier : formatPhone(_identifier),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          OtpInput(
            controller: _code,
            error: _err != null,
            onChanged: (v) {
              setState(() {});
              if (v.length == 6 && _submitted != v) unawaited(_submit(v));
            },
          ),
          if (err != null) FormError(message: err),
          AppButton(
            block: true,
            variant: ButtonVariant.ink,
            loading: _busy,
            label: l.verify,
            onPressed: _code.text.length == 6
                ? () => unawaited(_submit(_code.text))
                : null,
          ),
          Center(
            child: _left > 0
                // Inline in the page's taller line box, as the `<span>` is.
                ? SizedBox(
                    height: type.baseSize * type.baseHeight,
                    child: Center(
                      child: Text(
                        l.resendIn('0:$pad'),
                        style: mono(
                          type.small.copyWith(color: CustomColors.ink3),
                        ),
                      ),
                    ),
                  )
                : LinkButton(
                    label: l.resend,
                    onPressed: () => unawaited(_resend()),
                  ),
          ),
        ],
      ),
    );
  }
}
