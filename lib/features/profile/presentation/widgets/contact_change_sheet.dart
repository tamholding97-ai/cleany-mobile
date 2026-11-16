import 'package:flutter/material.dart';

import '../../../../core/utils/qatar_phone.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/otp_input.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../providers/account_providers.dart';

/// Adds or changes the member's email ([email]) or mobile against the API:
/// the new one first (`POST /profile/email|phone` sends it a 6-digit code),
/// then the code (`…/verify`). Nothing changes until the code is right.
/// [initial] skips straight to sending when the value is already known.
/// Answers true once it's saved.
Future<bool> showContactChangeSheet(
  BuildContext context, {
  required bool email,
  String? initial,
  bool sendNow = true,
}) async =>
    await showSheet<bool>(
      context,
      label: email ? context.l10n.changeEmailT : context.l10n.changePhoneT,
      builder: (ctx, close) => _ContactChange(
        email: email,
        initial: initial,
        sendNow: sendNow,
        close: close,
      ),
    ) ??
    false;

/// The account's email given at sign-up, not confirmed yet: the 6-digit
/// code from the confirmation email (`POST /profile/email/verify { code }`),
/// and "Resend" sends that email again (`POST /profile/email/resend`).
/// Answers true once it's confirmed.
Future<bool> showEmailConfirmSheet(BuildContext context, String email) async =>
    await showSheet<bool>(
      context,
      label: context.l10n.confirmEmailT,
      builder: (ctx, close) => _ContactChange(
        email: true,
        initial: email,
        sendNow: false,
        accountEmail: true,
        close: close,
      ),
    ) ??
    false;

class _ContactChange extends ConsumerStatefulWidget {
  const _ContactChange({
    required this.email,
    required this.initial,
    required this.sendNow,
    required this.close,
    this.accountEmail = false,
  });

  final bool email;
  final String? initial;

  /// The sign-up email already on the account ([showEmailConfirmSheet]).
  final bool accountEmail;

  /// False when the code was already sent ([initial] is where): the sheet
  /// opens on the code, with "Resend" there.
  final bool sendNow;
  final void Function([bool? result]) close;

  @override
  ConsumerState<_ContactChange> createState() => _ContactChangeState();
}

class _ContactChangeState extends ConsumerState<_ContactChange> {
  late final _value = TextEditingController(text: widget.initial ?? '');
  final _code = TextEditingController();

  /// Where the code went (masked), once sent.
  String? _sentTo;
  bool _busy = false;
  String? _err;

  @override
  void initState() {
    super.initState();
    if ((widget.initial ?? '').isNotEmpty) {
      if (widget.sendNow) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _send());
      } else {
        _sentTo = widget.initial;
      }
    }
  }

  @override
  void dispose() {
    _value.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(AppException e) {
    final l = context.l10n;
    return switch (e.errorCode) {
      'bad_code' => widget.email ? l.errBadCodeEmail : l.errBadCode,
      'code_expired' => l.errCodeExpired,
      _ => localizedAppMessage(context, e.message),
    };
  }

  Future<void> _send() async {
    if (_busy) return;
    if (widget.accountEmail) return _resendAccountEmail();
    if (_value.text.trim().isEmpty) return;
    // The format first, before any code is sent (QA r2).
    final l = context.l10n;
    final v = _value.text.trim();
    final bad = widget.email
        ? !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v)
        : !isQatarMobile(v);
    if (bad) {
      setState(() => _err = widget.email ? l.errEmail : l.errPhone);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .requestContactChange(
          email: widget.email,
          // The digits, as before (the field shows "5512 3456").
          value: widget.email ? _value.text : qatarLocalDigits(_value.text),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      r.when(
        success: (sent) => _sentTo = sent.destination,
        error: (e) => _err = _message(e),
      );
    });
  }

  /// "Resend" for the sign-up email: a new confirmation email, or how long
  /// to wait when asked again within a minute.
  Future<void> _resendAccountEmail() async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .resendEmailConfirmation();
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (sent) => AppToast.show(
        sent.sent
            ? l.emailSentAgain(
                sent.destination.isEmpty ? _value.text : sent.destination,
              )
            : l.emailResendWait(sent.resendAfterSeconds),
      ),
      error: (e) => setState(() => _err = _message(e)),
    );
  }

  Future<void> _confirm(String code) async {
    if (_busy) return;
    final l = context.l10n;
    setState(() {
      _busy = true;
      _err = null;
    });
    final store = ref.read(accountStoreProvider.notifier);
    final r = widget.accountEmail
        ? await store.confirmAccountEmail(code)
        : await store.confirmContactChange(
            email: widget.email,
            value: _value.text,
            code: code,
          );
    if (!mounted) return;
    r.when(
      success: (_) {
        AppToast.show(
          widget.accountEmail
              ? l.emailConfirmed
              : widget.email
              ? l.emailUpdated
              : l.phoneUpdated,
        );
        widget.close(true);
      },
      error: (e) => setState(() {
        _busy = false;
        _code.text = '';
        _err = _message(e);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final sent = _sentTo;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(
          title: widget.accountEmail
              ? l.confirmEmailT
              : widget.email
              ? ((ref.watch(currentUserProvider).value?.email ?? '').isEmpty
                    ? l.emailAdd
                    : l.changeEmailT)
              : (ref.watch(currentUserProvider).value?.phone ?? '').isEmpty
              ? l.phoneAdd
              : l.changePhoneT,
          sub: sent == null ? l.contactChangeHint : null,
          onClose: () => widget.close(false),
        ),
        SheetBody(
          gap: 16,
          children: [
            if (sent == null) ...[
              Field(
                label: widget.email ? l.newEmail : l.newMobile,
                required: true,
                child: AppTextInput(
                  controller: _value,
                  icon: widget.email ? AppIcon.mail : null,
                  prefix: widget.email ? null : '+974',
                  placeholder: widget.email ? null : context.l10n.mobilePh,
                  ltr: true,
                  keyboardType: widget.email
                      ? TextInputType.emailAddress
                      : TextInputType.phone,
                  // Digits only, 8 at most, as "5512 3456" (final QA #2).
                  inputFormatters: widget.email
                      ? null
                      : const [QatarMobileFormatter()],
                  error: _err != null,
                ),
              ),
              if (_err != null) FormError(message: _err),
              AppButton(
                block: true,
                variant: ButtonVariant.ink,
                loading: _busy,
                label: l.sendCode,
                onPressed: _send,
              ),
            ] else ...[
              Text(
                l.codeSentToDest(sent),
                style: type.body.copyWith(color: CustomColors.ink2),
              ),
              OtpInput(
                controller: _code,
                length: 6,
                error: _err != null,
                onCompleted: _busy ? null : _confirm,
              ),
              if (_err != null) FormError(message: _err),
              AppButton(
                block: true,
                variant: ButtonVariant.ink,
                loading: _busy,
                label: l.verify,
                onPressed: () => _confirm(_code.text),
              ),
              LinkButton(label: l.resend, onPressed: _busy ? null : _send),
            ],
          ],
        ),
      ],
    );
  }
}
