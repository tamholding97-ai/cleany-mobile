import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/utils/safe_launch.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/sheets.dart';
import '../providers/app_version_provider.dart';

/// `GET /app/version` at start (API mode): a build below the minimum gets a
/// sheet it can't close, with the store link (`updateRequired`); a newer
/// build only suggests itself, once per launch (`updateAvailable`).
class AppUpdateGate extends ConsumerStatefulWidget {
  const AppUpdateGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppUpdateGate> createState() => _AppUpdateGateState();
}

class _AppUpdateGateState extends ConsumerState<AppUpdateGate> {
  bool _shown = false;

  void _check(AppVersionStatus? status) {
    if (_shown || status == null) return;
    if (!status.updateRequired && !status.updateAvailable) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = context.l10n;
      showSheet<void>(
        context,
        locked: status.updateRequired,
        label: l.updateT,
        builder: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHead(
              title: status.updateRequired ? l.updateRequiredT : l.updateT,
              sub: (status.message?.isNotEmpty ?? false)
                  ? status.message
                  : status.updateRequired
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
                  onPressed: () => safeLaunch(status.storeUrl),
                ),
                if (!status.updateRequired)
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

  @override
  Widget build(BuildContext context) {
    ref.listen(appVersionProvider, (_, next) => _check(next.value));
    _check(ref.read(appVersionProvider).value);
    return widget.child;
  }
}
