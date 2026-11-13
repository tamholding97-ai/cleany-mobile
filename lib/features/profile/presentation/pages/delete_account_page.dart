import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../providers/account_providers.dart';
import '../widgets/profile_parts.dart';

/// The prototype's `DeleteAccount`.
class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  bool _ok = false;
  bool _busy = false;

  Future<void> _go() async {
    final toasted = context.l10n.deletionRequestedToast;
    setState(() => _busy = true);
    await ref.read(accountStoreProvider.notifier).requestDeletion();
    if (!mounted) return;
    setState(() => _busy = false);
    AppToast.show(toasted);
    context.back();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(useApiProvider)) return const _DeleteNow();
    final l = context.l10n;
    final type = context.type;
    final due = ref.watch(accountStoreProvider).value?.deletionDueAt;
    return Screen(
      children: [
        AppNavBar(title: l.deleteAccount, titleAlways: true),
        AppScroll(
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CssBox(
                    width: 64,
                    height: 64,
                    color: CustomColors.errSoft,
                    radius: const BorderRadius.all(Radius.circular(20)),
                    alignment: Alignment.center,
                    child: const Ic(
                      AppIcon.trash,
                      size: 30,
                      color: CustomColors.err,
                    ),
                  ),
                ),
                BalancedText(l.deleteT, style: type.h1),
                Text(
                  l.deleteB,
                  style: type.body.copyWith(color: CustomColors.ink2),
                ),
                GapColumn(
                  gap: 12,
                  children: [
                    for (final t in [l.del1, l.del2, l.del3])
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Ic(
                              AppIcon.close,
                              size: 16,
                              color: CustomColors.ink4,
                            ),
                          ),
                          Gaps.x12,
                          Expanded(
                            child: Text(
                              t,
                              style: type.bodyFont(
                                size: 15,
                                height: 1.45,
                                color: CustomColors.ink2,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Note(icon: AppIcon.info, text: l.delKeep),
                if (due != null)
                  Note(
                    icon: AppIcon.checkCircle,
                    tone: NoteTone.ok,
                    text: l.deletionPending(context.fmt.dateYear(due)),
                  )
                else
                  _CheckRow(
                    on: _ok,
                    label: l.delConfirm,
                    onChanged: (v) => setState(() => _ok = v),
                  ),
              ],
            ),
          ],
        ),
        if (due == null)
          BottomBar(
            children: [
              Expanded(
                child: AppButton(
                  block: true,
                  variant: ButtonVariant.danger,
                  loading: _busy,
                  label: l.requestDeletion,
                  onPressed: _ok ? _go : null,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// `.check-row`: a 22px checkbox, filled with `--ink` when ticked.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.on,
    required this.label,
    required this.onChanged,
  });

  final bool on;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: on,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!on),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? CustomColors.ink : CustomColors.white,
              border: on ? null : Border.all(color: const Color(0xFF767676)),
              borderRadius: const BorderRadius.all(Radius.circular(3)),
            ),
            child: on
                ? const Ic(
                    AppIcon.checkBold,
                    size: 15,
                    color: CustomColors.white,
                  )
                : null,
          ),
          Gaps.x12,
          Expanded(
            child: Text(
              label,
              style: context.type.bodyFont(size: 14.5, color: CustomColors.ink),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Against the API: the account is deleted straight away
/// (`DELETE /profile`), with the password when the member has one. There's
/// no request to cancel later.
class _DeleteNow extends ConsumerStatefulWidget {
  const _DeleteNow();

  @override
  ConsumerState<_DeleteNow> createState() => _DeleteNowState();
}

class _DeleteNowState extends ConsumerState<_DeleteNow> {
  final _password = TextEditingController();
  final _reason = TextEditingController();
  bool _ok = false;
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _password.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _go(bool hasPassword) async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .deleteAccount(
          password: hasPassword ? _password.text : null,
          reason: _reason.text,
        );
    if (!mounted) return;
    r.when(
      // Signed out: the router leaves this page by itself.
      success: (_) => AppToast.show(l.accountDeleted),
      error: (e) => setState(() {
        _busy = false;
        _err = switch (e.errorCode) {
          'bad_password' => l.errBadPassword,
          'password_required' => l.delNowPasswordHint,
          _ => localizedAppMessage(context, e.message),
        };
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final hasPassword =
        ref.watch(currentUserProvider).value?.hasPassword ?? true;
    final ready = _ok && (!hasPassword || _password.text.isNotEmpty);
    return Screen(
      children: [
        AppNavBar(title: l.deleteAccount, titleAlways: true),
        AppScroll(
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CssBox(
                    width: 64,
                    height: 64,
                    color: CustomColors.errSoft,
                    radius: const BorderRadius.all(Radius.circular(20)),
                    alignment: Alignment.center,
                    child: const Ic(
                      AppIcon.trash,
                      size: 30,
                      color: CustomColors.err,
                    ),
                  ),
                ),
                BalancedText(l.deleteT, style: type.h1),
                Text(
                  l.delNowB,
                  style: type.body.copyWith(color: CustomColors.ink2),
                ),
                if (hasPassword)
                  Field(
                    label: l.currentPassword,
                    required: true,
                    hint: l.delNowPasswordHint,
                    child: PasswordInput(
                      controller: _password,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                Field(
                  label: l.delReasonLabel,
                  child: AppTextArea(controller: _reason, maxLength: 500),
                ),
                _CheckRow(
                  on: _ok,
                  label: l.delNowConfirm,
                  onChanged: (v) => setState(() => _ok = v),
                ),
                if (_err != null) FormError(message: _err),
              ],
            ),
          ],
        ),
        BottomBar(
          children: [
            Expanded(
              child: AppButton(
                block: true,
                variant: ButtonVariant.danger,
                loading: _busy,
                label: l.deleteNow,
                onPressed: ready ? () => _go(hasPassword) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
