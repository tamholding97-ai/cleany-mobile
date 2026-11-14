import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/otp_input.dart';
import '../../../../core/widgets/toast.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/pending_email.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/current_user_viewmodel.dart';
import '../widgets/auth_layout.dart';

/// Sign-up's second step: the email typed on the sign-up form, verified
/// with its own code. The mobile was verified first (the account is
/// created with it, `POST /auth/register`); the API takes one contact at
/// sign-up, so the email is added now (`POST /profile/email` → `…/verify`).
/// There's no going back from here: Home only once the code is right
/// (or the member signs out).
class VerifyEmailStepPage extends ConsumerStatefulWidget {
  const VerifyEmailStepPage({super.key});

  @override
  ConsumerState<VerifyEmailStepPage> createState() =>
      _VerifyEmailStepPageState();
}

class _VerifyEmailStepPageState extends ConsumerState<VerifyEmailStepPage> {
  late final _email = TextEditingController(
    text: ref.read(pendingEmailProvider) ?? '',
  );
  final _code = TextEditingController();

  /// Where the code went (masked), once sent.
  String? _sentTo;
  bool _busy = false;
  String? _err;
  String _submitted = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_begin()));
  }

  /// Skips the step only when this account already has this very email,
  /// verified: read fresh from the server, never the profile cached from
  /// whoever was signed in before.
  Future<void> _begin() async {
    final typed = _email.text.trim().toLowerCase();
    await ref.read(currentUserProvider.notifier).refreshQuietly();
    if (!mounted) return;
    final user = ref.read(currentUserProvider).value;
    if (user != null &&
        user.isEmailVerified &&
        typed.isNotEmpty &&
        user.email.trim().toLowerCase() == typed) {
      ref.read(pendingEmailProvider.notifier).clear();
      context.go(AppRoutes.homeTab);
    } else if (typed.isNotEmpty) {
      unawaited(_send());
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(AppException e) => switch (e.errorCode) {
    'bad_code' => context.l10n.errBadCodeEmail,
    'code_expired' => context.l10n.errCodeExpired,
    _ => localizedAppMessage(context, e.message),
  };

  Future<void> _send() async {
    if (_busy) return;
    if (Validators.email(_email.text) != null) {
      setState(() => _err = context.l10n.errEmail);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .requestContactChange(email: true, value: _email.text.trim());
    if (!mounted) return;
    setState(() {
      _busy = false;
      r.when(
        success: (sent) {
          _sentTo = sent.destination;
          _code.clear();
          _submitted = '';
        },
        error: (e) => _err = _message(e),
      );
    });
  }

  Future<void> _confirm(String code) async {
    if (code.length != 6 || _busy) return;
    _submitted = code;
    final l = context.l10n;
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .confirmContactChange(
          email: true,
          value: _email.text.trim(),
          code: code,
        );
    if (!mounted) return;
    r.when(
      success: (_) {
        ref.read(pendingEmailProvider.notifier).clear();
        AppToast.show(l.welcomeToast);
        context.go(AppRoutes.homeTab);
      },
      error: (e) => setState(() {
        _busy = false;
        _code.clear();
        _err = _message(e);
      }),
    );
  }

  void _otherEmail() => setState(() {
    _sentTo = null;
    _err = null;
    _code.clear();
  });

  Future<void> _signOut() async {
    ref.read(pendingEmailProvider.notifier).clear();
    await ref.read(authViewModelProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sent = _sentTo;
    return PopScope(
      canPop: false,
      child: AuthLayout(
        back: false,
        title: l.verifyEmailT,
        sub: sent == null ? l.emailAddHint : l.codeSentToDest(sent),
        footer: Center(
          child: LinkButton(
            label: l.signOut,
            onPressed: _busy ? null : () => unawaited(_signOut()),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (sent == null) ...[
              Field(
                label: l.email,
                required: true,
                error: _err,
                child: AppTextInput(
                  controller: _email,
                  icon: AppIcon.mail,
                  placeholder: 'you@example.com',
                  ltr: true,
                  keyboardType: TextInputType.emailAddress,
                  error: _err != null,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => unawaited(_send()),
                ),
              ),
              AppButton(
                block: true,
                variant: ButtonVariant.ink,
                loading: _busy,
                label: l.sendCode,
                onPressed: () => unawaited(_send()),
              ),
            ] else ...[
              OtpInput(
                controller: _code,
                error: _err != null,
                onChanged: (v) {
                  setState(() {});
                  if (v.length == 6 && _submitted != v) {
                    unawaited(_confirm(v));
                  }
                },
              ),
              if (_err != null) FormError(message: _err),
              AppButton(
                block: true,
                variant: ButtonVariant.ink,
                loading: _busy,
                label: l.verify,
                onPressed: _code.text.length == 6
                    ? () => unawaited(_confirm(_code.text))
                    : null,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LinkButton(
                    label: l.emailUseOther,
                    onPressed: _busy ? null : _otherEmail,
                  ),
                  LinkButton(
                    label: l.resend,
                    onPressed: _busy ? null : () => unawaited(_send()),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
