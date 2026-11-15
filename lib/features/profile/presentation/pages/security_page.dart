import 'package:flutter/material.dart';

import '../../../../core/network/network_exception.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../providers/account_providers.dart';
import '../widgets/profile_parts.dart';

/// The prototype's `Security`.
class SecurityPage extends ConsumerStatefulWidget {
  const SecurityPage({super.key});

  @override
  ConsumerState<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends ConsumerState<SecurityPage> {
  final _cur = TextEditingController();
  final _next = TextEditingController();
  String? _curErr, _nextErr;
  String? _err;
  bool _busy = false;

  @override
  void dispose() {
    _cur.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    final l = context.l10n;
    // Each check under the field it's about (QA r3), not in a box.
    final curErr = _cur.text.isEmpty ? l.errPasswordEmpty : null;
    final nextErr = Validators.password(_next.text) != null
        ? l.errPassword
        : _next.text == _cur.text
        ? l.errPasswordSame
        : null;
    if (curErr != null || nextErr != null) {
      setState(() {
        _curErr = curErr;
        _nextErr = nextErr;
        _err = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
      _curErr = _nextErr = null;
    });
    final r = await ref
        .read(accountStoreProvider.notifier)
        .changePassword(current: _cur.text, next: _next.text);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        _cur.clear();
        _next.clear();
        setState(() {});
        AppToast.show(l.passwordUpdated);
      },
      // The API's own message (in the app's language) says which rule
      // the new password misses.
      // Under the field it's about: a wrong current password, or the
      // rule the new one misses (WEAK_PASSWORD, in the API's words).
      error: (e) => setState(() {
        if (e.errorCode == 'bad_password') {
          _curErr = l.errBadPassword;
        } else if (e is ValidationException && e.errorCode == 'password') {
          _nextErr = ref.read(useApiProvider)
              ? localizedAppMessage(context, e.message)
              : l.errPassword;
        } else {
          _err = localizedAppMessage(context, e.message);
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final account = ref.watch(accountStoreProvider);
    final devices = account.value?.devices ?? const [];
    final devicesLoading = account.value == null && account.isLoading;
    // The API lists the devices but can't sign the others out (a new
    // password does).
    final api = ref.watch(useApiProvider);
    final canChange = _cur.text.isNotEmpty && _next.text.isNotEmpty;
    return Screen(
      children: [
        AppNavBar(title: l.security, titleAlways: true),
        AppScroll(
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                AppCard(
                  padding: 20,
                  child: GapColumn(
                    gap: 16,
                    children: [
                      Field(
                        label: l.currentPassword,
                        required: true,
                        error: _curErr,
                        child: PasswordInput(
                          controller: _cur,
                          error: _curErr != null,
                          onChanged: (_) => setState(() => _curErr = null),
                        ),
                      ),
                      Field(
                        label: l.newPassword,
                        required: true,
                        hint: api ? l.pwRulesHint : l.passwordHint,
                        error: _nextErr,
                        child: PasswordInput(
                          controller: _next,
                          error: _nextErr != null,
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (_) => setState(() => _nextErr = null),
                        ),
                      ),
                      if (_err != null) FormError(message: _err),
                      AppButton(
                        block: true,
                        variant: ButtonVariant.ink,
                        loading: _busy,
                        label: l.updatePassword,
                        onPressed: canChange ? _change : null,
                      ),
                    ],
                  ),
                ),
                if (devicesLoading)
                  SkeletonArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GroupLabel(l.signedInDevices),
                        const SkeletonGroup(rows: 2),
                      ],
                    ),
                  )
                else if (!api || devices.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GroupLabel(l.signedInDevices),
                      AppGroup(
                        children: [
                          for (final d in devices)
                            AppRow(
                              icon: AppIcon.device,
                              title: d.current
                                  ? '${d.name} · ${l.thisDevice}'
                                  : d.name,
                              sub: api
                                  ? [
                                      ?d.appVersion,
                                      if (d.lastSeenAt case final at?)
                                        d.current
                                            ? l.activeNow
                                            : l.lastSeenOn(
                                                context.fmt.dateYear(at),
                                              ),
                                    ].join(' · ')
                                  : '${d.city} · ${l.activeNow}',
                            ),
                        ],
                      ),
                      Gaps.y12,
                      if (api)
                        Note(icon: AppIcon.info, text: l.devicesNote)
                      else
                        AppButton(
                          block: true,
                          variant: ButtonVariant.ghost,
                          icon: AppIcon.signout,
                          label: l.signOutOthers,
                          onPressed: () async {
                            final done = l.othersSignedOut;
                            await ref
                                .read(accountStoreProvider.notifier)
                                .signOutOthers();
                            AppToast.show(done);
                          },
                        ),
                    ],
                  ),
                Note(icon: AppIcon.shield, text: l.securityNote),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
