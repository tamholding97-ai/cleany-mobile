import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/utils/safe_launch.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/sheets.dart';
import '../../core/widgets/toast.dart';
import '../providers/app_version_provider.dart';
import '../providers/server_notice_provider.dart';

/// `GET /app/version` at start (API mode): a build below the minimum gets a
/// sheet it can't close, with the store link (`updateRequired`); a newer
/// build only suggests itself, once per launch (`updateAvailable`).
///
/// Any call can also answer (guide §2 "On any call"):
///
/// - `APP_UPDATE_REQUIRED`: `/app/version` is read again for its
///   `storeUrl` and the locked update sheet opens;
/// - `MAINTENANCE`: the team's `message` shows as a notice at the top
///   (at most once a minute; the screens keep their own error states and
///   pull to refresh retries).
class AppUpdateGate extends ConsumerStatefulWidget {
  const AppUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends ConsumerState<AppUpdateGate> {
  bool _shown = false;
  bool _shownRequired = false;
  DateTime? _maintenanceAt;

  void _check(AppVersionStatus? status) {
    if (status == null) return;
    if (status.updateRequired) return _show(status, required: true);
    if (status.updateAvailable) _show(status, required: false);
  }

  void _show(AppVersionStatus? status, {required bool required}) {
    if (required ? _shownRequired : (_shown || _shownRequired)) return;
    _shown = true;
    if (required) _shownRequired = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = context.l10n;
      final message = status?.message;
      showSheet<void>(
        context,
        locked: required,
        label: l.updateT,
        builder: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHead(
              title: required ? l.updateRequiredT : l.updateT,
              sub: (message?.isNotEmpty ?? false)
                  ? message
                  : required
                  ? l.updateRequiredB
                  : l.updateAvailableB,
            ),
            SheetBody(
              gap: 10,
              children: [
                AppButton(
                  block: true,
                  variant: ButtonVariant.ink,
                  label: l.updateNow,
                  onPressed: () => safeLaunch(status?.storeUrl),
                ),
                if (!required)
                  AppButton(
                    block: true,
                    variant: ButtonVariant.ghost,
                    label: l.bfNotNow,
                    onPressed: close,
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Future<void> _onNotice(ServerNotice? n) async {
    if (n == null || !mounted) return;
    if (n.updateRequired) {
      if (_shownRequired) return;
      // The store link is `/app/version`'s (it never answers the code).
      AppVersionStatus? status;
      try {
        status = await ref.refresh(appVersionProvider.future);
      } catch (_) {
        status = null;
      }
      if (mounted) _show(status, required: true);
      return;
    }
    if (n.maintenance) {
      final now = DateTime.now();
      final last = _maintenanceAt;
      if (last != null && now.difference(last).inSeconds < 60) return;
      _maintenanceAt = now;
      final l = context.l10n;
      AppBanner.show(
        title: l.maintenanceT,
        body: (n.message?.isNotEmpty ?? false) ? n.message! : l.errGeneric,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appVersionProvider, (_, next) => _check(next.value));
    ref.listen(serverNoticeProvider, (_, next) => unawaited(_onNotice(next)));
    if (!_shown) _check(ref.read(appVersionProvider).value);
    return widget.child;
  }
}
