import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/otp_input.dart';
import '../../../../core/widgets/toast.dart';
import '../../../profile/presentation/providers/account_providers.dart';
import '../../../profile/presentation/widgets/phone_verify_gate.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/current_user_viewmodel.dart';
import '../widgets/auth_layout.dart';

/// Sign-up's last step: the mobile typed on the sign-up form, verified with
/// its own code. The API signs up with the email alone, so the mobile is
/// added once the account exists (`POST /profile/phone` → `…/verify`).
/// There's no going back from here: Home only once the code is right
/// (or the member signs out).
class VerifyPhonePage extends ConsumerStatefulWidget {
  const VerifyPhonePage({super.key});

  @override
  ConsumerState<VerifyPhonePage> createState() => _VerifyPhonePageState();
}

class _VerifyPhonePageState extends ConsumerState<VerifyPhonePage> {
  late final _phone = TextEditingController(
    text: ref.read(pendingPhoneProvider) ?? '',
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Already has one (verified elsewhere): nothing to do here.
      if ((ref.read(currentUserProvider).value?.phone ?? '').isNotEmpty) {
        ref.read(pendingPhoneProvider.notifier).clear();
        context.go(AppRoutes.homeTab);
      } else if (_phone.text.isNotEmpty) {
        unawaited(_send());
      }
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(AppException e) => switch (e.errorCode) {
    'bad_code' => context.l10n.errBadCode,
    _ => localizedAppMessage(context, e.message),
  };

  Future<void> _send() async {
    if (_busy) return;
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) {
      setState(() => _err = context.l10n.errPhone);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .requestContactChange(email: false, value: _phone.text);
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
        .confirmContactChange(email: false, value: _phone.text, code: code);
    if (!mounted) return;
    r.when(
      success: (_) {
        ref.read(pendingPhoneProvider.notifier).clear();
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

  void _otherNumber() => setState(() {
    _sentTo = null;
    _err = null;
    _code.clear();
  });

  Future<void> _signOut() async {
    ref.read(pendingPhoneProvider.notifier).clear();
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
        title: l.verifyT,
        sub: sent == null ? l.phoneAddHint : l.codeSentToDest(sent),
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
                label: l.mobile,
                error: _err,
                child: AppTextInput(
                  controller: _phone,
                  prefix: '+974',
                  placeholder: '5566 7788',
                  ltr: true,
                  keyboardType: TextInputType.phone,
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
                    label: l.phoneUseOther,
                    onPressed: _busy ? null : _otherNumber,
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

