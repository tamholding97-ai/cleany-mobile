import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/widgets/toast.dart';
import '../providers/app_version_provider.dart';
import '../providers/server_notice_provider.dart';
import 'update/update_ui.dart';

/// `GET /app/version` at start (API mode): a build below the minimum gets
/// the full-screen "Update required" page that can't be closed
/// (`forcedUpdateProvider`, drawn by `ForceUpdateLayer` over everything);
/// a newer build only suggests itself in a sheet, Update / Later, at most
/// once a day per `latestVersion` (`updateAvailable`).
///
/// Any call can also answer (guide §2 "On any call"):
///
/// - `APP_UPDATE_REQUIRED`: the page opens with the error's `details`
///   (`storeUrl`, `minVersion`, `latestVersion`), completed from
///   `/app/version` when the store link is missing;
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
  AppVersionStatus? _seen;
  DateTime? _maintenanceAt;

  void _check(AppVersionStatus? status) {
    if (status == null || identical(status, _seen)) return;
    _seen = status;
    if (status.updateRequired) {
      ref.read(forcedUpdateProvider.notifier).force(status);
      return;
    }
    if (status.updateAvailable && status.storeUrl != null) {
      unawaited(_offer(status));
    }
  }

  Future<void> _offer(AppVersionStatus status) async {
    final ok = await ref
        .read(updateOfferMemoryProvider)
        .take(status.latestVersion);
    if (!ok || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(forcedUpdateProvider) != null) return;
      showOptionalUpdate(context, status);
    });
  }

  Future<void> _onNotice(ServerNotice? n) async {
    if (n == null || !mounted) return;
    if (n.updateRequired) {
      final forced = ref.read(forcedUpdateProvider.notifier);
      final status = AppVersionStatus.required(n.details, message: n.message);
      forced.force(status);
      if (status.storeUrl != null) return;
      // No store link with the error: `/app/version` has it.
      try {
        final v = await ref.refresh(appVersionProvider.future);
        if (v != null) forced.force(status.orWith(v));
      } catch (_) {
        // The page waits without a link.
      }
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
    _check(ref.read(appVersionProvider).value);
    return widget.child;
  }
}
