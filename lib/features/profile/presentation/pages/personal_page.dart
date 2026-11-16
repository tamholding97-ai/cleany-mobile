import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../widgets/contact_change_sheet.dart';
import '../widgets/profile_parts.dart';
import '../../../../core/widgets/pills.dart';
import '../providers/account_providers.dart';

/// The prototype's `Personal`.
class PersonalPage extends ConsumerStatefulWidget {
  const PersonalPage({super.key});

  @override
  ConsumerState<PersonalPage> createState() => _PersonalPageState();
}

class _PersonalPageState extends ConsumerState<PersonalPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _filled = false;
  Map<String, String> _fe = const {};
  bool _busy = false;

  /// The email may have been confirmed with the email's button (a page on
  /// the API): `GET /profile` again when the page opens and each time the
  /// app comes back to the front.
  late final AppLifecycleListener _life = AppLifecycleListener(
    onResume: _reread,
  );

  @override
  void initState() {
    super.initState();
    _life;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reread());
  }

  Future<void> _reread() async {
    if (!mounted || !ref.read(useApiProvider)) return;
    await ref.read(currentUserProvider.notifier).refreshQuietly();
  }

  @override
  void dispose() {
    _life.dispose();
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final saved = context.l10n.saved;
    // Against the API only the name saves here; a new email is confirmed
    // with a code first (the sheet below).
    final api = ref.read(useApiProvider);
    final newEmail = _email.text.trim();
    final emailChanged = api && !user.isEmailVerified && newEmail != user.email;
    final l = context.l10n;
    final errors = {
      if (Validators.name(_name.text) != null) 'name': l.errName,
      if (newEmail.isNotEmpty && Validators.email(newEmail) != null)
        'email': l.errEmail,
    };
    if (errors.isNotEmpty) {
      setState(() => _fe = errors);
      return;
    }
    setState(() {
      _busy = true;
      _fe = const {};
    });
    final r = await ref
        .read(updateAccountUseCaseProvider)
        .call(
          name: _name.text,
          email: api ? user.email : _email.text,
          phone: user.phone ?? '',
        );
    if (!mounted) return;
    await r.when<Future<void>>(
      success: (_) async {
        await ref.read(currentUserProvider.notifier).refreshQuietly();
        if (!mounted) return;
        setState(() => _busy = false);
        if (emailChanged && newEmail.isNotEmpty) {
          final ok = await showContactChangeSheet(
            context,
            email: true,
            initial: newEmail,
          );
          if (!mounted || !ok) return;
        }
        AppToast.show(saved);
        context.back();
      },
      error: (e) async {
        setState(() {
          _busy = false;
          if (e is ValidationException && e.fieldErrors.isNotEmpty) {
            _fe = {
              for (final x in e.fieldErrors.entries)
                x.key: localizedAppMessage(context, x.value.first),
            };
          }
        });
        // Anything else: the server's reason, not silence (QA r2).
        if (e is! ValidationException || e.fieldErrors.isEmpty) {
          AppToast.show(
            localizedAppMessage(context, e.message),
            icon: AppIcon.warning,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider).value;
    if (!_filled && user != null) {
      _filled = true;
      _name.text = user.name;
      _email.text = user.email;
    }
    final phone = user?.phone ?? '';
    final api = ref.watch(useApiProvider);
    // Verified contacts show their seal; with the API each one changes
    // with a code to the new one (`POST /profile/phone|email` + `/verify`).
    final phoneLocked = phone.isNotEmpty && (user?.isPhoneVerified ?? false);
    final email = (user?.email ?? '').trim();
    final emailLocked = email.isNotEmpty && (user?.isEmailVerified ?? false);
    return Screen(
      children: [
        AppNavBar(title: l.personalDetails, titleAlways: true),
        AppScroll(
          // Reads the profile again (an email confirmed by its button).
          onRefresh: _reread,
          children: [
            GapColumn(
              gap: 16,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                Field(
                  label: l.fullName,
                  required: true,
                  error: _fe['name'],
                  child: AppTextInput(
                    controller: _name,
                    icon: AppIcon.user,
                    error: _fe['name'] != null,
                    autofillHints: const [AutofillHints.name],
                  ),
                ),
                // No mobile yet (signed up with the email): add one, with
                // its own code. Never a "verified" seal on an empty number.
                if (phone.isEmpty && api)
                  Field(
                    label: l.mobile,
                    hint: l.phoneAddHint,
                    child: AppButton(
                      block: true,
                      variant: ButtonVariant.ghost,
                      icon: AppIcon.phone,
                      label: l.phoneAdd,
                      onPressed: () =>
                          showContactChangeSheet(context, email: false),
                    ),
                  )
                else ...[
                  Field(
                    label: l.mobile,
                    hint: api
                        ? l.contactChangeHint
                        : phoneLocked
                        ? l.contactLockedHint
                        : l.phoneChangeHint,
                    child: _VerifiedPhone(
                      phone: formatPhone(phone),
                      locked: phoneLocked,
                    ),
                  ),
                  if (api)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LinkButton(
                        label: l.change,
                        onPressed: () =>
                            showContactChangeSheet(context, email: false),
                      ),
                    ),
                ],
                // The sign-up email, still to confirm (`emailVerified`
                // false): the server emailed a button and a code to it.
                if (email.isNotEmpty && api && !emailLocked)
                  Field(
                    label: l.email,
                    hint: l.emailVerifyHint,
                    child: _UnverifiedEmail(email: email),
                  )
                // No email yet: add one, with its own code.
                else if (email.isEmpty && api)
                  Field(
                    label: l.email,
                    hint: l.emailAddProfileHint,
                    child: AppButton(
                      block: true,
                      variant: ButtonVariant.ghost,
                      icon: AppIcon.mail,
                      label: l.emailAdd,
                      onPressed: () =>
                          showContactChangeSheet(context, email: true),
                    ),
                  )
                else if (emailLocked) ...[
                  Field(
                    label: l.email,
                    hint: api ? l.contactChangeHint : l.contactLockedHint,
                    child: _VerifiedPhone(phone: user!.email, locked: true),
                  ),
                  if (api)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LinkButton(
                        label: l.change,
                        onPressed: () =>
                            showContactChangeSheet(context, email: true),
                      ),
                    ),
                ]
                else
                  Field(
                    label: l.email,
                    error: _fe['email'],
                    child: AppTextInput(
                      controller: _email,
                      icon: AppIcon.mail,
                      ltr: true,
                      keyboardType: TextInputType.emailAddress,
                      error: _fe['email'] != null,
                      autofillHints: const [AutofillHints.email],
                    ),
                  ),
              ],
            ),
          ],
        ),
        BottomBar(
          children: [
            Expanded(
              child: AppButton(
                block: true,
                variant: ButtonVariant.ink,
                loading: _busy,
                label: l.saveChanges,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A read-only contact: `.input` with the verified seal as its `.prefix`.
/// [locked]: verified, so it can't be changed — dimmed, with a lock.
class _VerifiedPhone extends StatelessWidget {
  const _VerifiedPhone({required this.phone, this.locked = false});

  final String phone;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return CssBox(
      height: 54,
      color: locked ? CustomColors.paper2 : CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(15)),
      shadows: const [CssShadow.line(CustomColors.line2)],
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            height: 24,
            padding: const EdgeInsetsDirectional.only(end: 10),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              border: BorderDirectional(
                end: BorderSide(color: CustomColors.line2),
              ),
            ),
            child: const Ic(
              AppIcon.sealFill,
              size: 20,
              color: CustomColors.gold,
            ),
          ),
          Gaps.x10,
          Expanded(
            child: Text(
              phone,
              textDirection: TextDirection.ltr,
              textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
              style: type
                  .bodyFont(size: 16, height: type.baseHeight)
                  .copyWith(
                    color: locked ? CustomColors.ink3 : CustomColors.ink,
                  ),
            ),
          ),
          if (locked) ...[
            Gaps.x10,
            const Ic(AppIcon.lock, size: 18, color: CustomColors.ink3),
          ],
        ],
      ),
    );
  }
}

/// The sign-up email not confirmed yet: shown with "Not verified", the
/// code to enter, and the code to send again.
class _UnverifiedEmail extends ConsumerStatefulWidget {
  const _UnverifiedEmail({required this.email});

  final String email;

  @override
  ConsumerState<_UnverifiedEmail> createState() => _UnverifiedEmailState();
}

class _UnverifiedEmailState extends ConsumerState<_UnverifiedEmail> {
  bool _sending = false;

  /// `POST /profile/email/resend`: a new email with the button and the
  /// code; asked again within a minute, nothing goes and the wait is shown.
  Future<void> _sendAgain() async {
    if (_sending) return;
    final l = context.l10n;
    setState(() => _sending = true);
    final r = await ref
        .read(accountStoreProvider.notifier)
        .resendEmailConfirmation();
    if (!mounted) return;
    setState(() => _sending = false);
    r.when(
      success: (sent) => AppToast.show(
        sent.sent
            ? l.emailSentAgain(
                sent.destination.isEmpty ? widget.email : sent.destination,
              )
            : l.emailResendWait(sent.resendAfterSeconds),
      ),
      error: (e) => AppToast.show(
        localizedAppMessage(context, e.message),
        icon: AppIcon.warning,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        CssBox(
          height: 54,
          color: CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(15)),
          shadows: const [CssShadow.line(CustomColors.line2)],
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 10,
            children: [
              const Ic(AppIcon.mail, size: 20, color: CustomColors.ink3),
              Expanded(
                child: Text(
                  widget.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
                  style: type
                      .bodyFont(size: 16, height: type.baseHeight)
                      .copyWith(color: CustomColors.ink),
                ),
              ),
              AppPill(
                label: l.emailNotVerified,
                background: CustomColors.warnSoft,
                foreground: CustomColors.warn,
              ),
            ],
          ),
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: AppButton(
                block: true,
                size: ButtonSize.sm,
                variant: ButtonVariant.ink,
                label: l.emailEnterCode,
                onPressed: _sending
                    ? null
                    : () => showEmailConfirmSheet(context, widget.email),
              ),
            ),
            Expanded(
              child: AppButton(
                block: true,
                size: ButtonSize.sm,
                variant: ButtonVariant.soft,
                loading: _sending,
                label: l.emailSendAgain,
                onPressed: _sendAgain,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
