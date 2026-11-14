import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/storage/local_storage_keys.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../providers/legal_providers.dart';
import 'legal_sheet.dart';

/// Terms / Privacy versions the member still has to accept (API mode).
/// Wraps the app's frame.
///
/// - Right after a sign-in or sign-up (their screens say "By continuing you
///   agree to the Terms and Privacy Policy"), the pending versions are
///   accepted **without a sheet** (`GET /legal/status`, then
///   `POST /legal/accept` with each current version). If that fails it
///   doesn't block; it's tried again, quietly, at the next app start.
/// - A version published later, while the member is signed in (it shows in
///   the profile's `legalPending` later in the session or at a later
///   start), opens the "updated terms" sheet to read and accept.
class LegalPendingGate extends ConsumerStatefulWidget {
  const LegalPendingGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LegalPendingGate> createState() => _LegalPendingGateState();
}

/// The member whose silent acceptance failed: tried again at next start.
String legalRetryKey(String userId) => 'legal_accept_retry_$userId';

class _LegalPendingGateState extends ConsumerState<LegalPendingGate> {
  bool _showing = false;

  /// The silent acceptance of a sign-in is running (or failed this
  /// session): no sheet meanwhile.
  bool _silent = false;

  /// Accepts what's pending without a sheet; false when it failed (kept
  /// for the next start).
  Future<void> _acceptSilently(String userId) async {
    _silent = true;
    final repo = ref.read(legalRepositoryProvider);
    final hive = ref.read(hiveServiceProvider);
    final pending = await repo.pending();
    final list = pending.dataOrNull;
    final ok =
        list != null && (list.isEmpty || await acceptLegalSilently(repo, list));
    if (!mounted) return;
    if (ok) {
      await hive.delete(SettingsKeys.box, legalRetryKey(userId));
      _silent = false;
      await ref.read(currentUserProvider.notifier).refreshQuietly();
    } else {
      // Don't block: try again at the next app start (still no sheet).
      await hive.write(SettingsKeys.box, legalRetryKey(userId), true);
    }
  }

  Future<void> _onSession(bool? signedIn) async {
    final session = ref.read(authSessionProvider.notifier);
    if (signedIn != true || !session.justSignedIn) return;
    if (!ref.read(useApiProvider)) return;
    session.justSignedIn = false;
    _silent = true;
    final user = await ref.read(currentUserProvider.future);
    if (!mounted) return;
    if (user == null || user.id.isEmpty) {
      _silent = false;
      return;
    }
    await _acceptSilently(user.id);
  }

  Future<void> _check(UserEntity? user) async {
    if (_showing || _silent || user == null || user.legalPending.isEmpty) {
      return;
    }
    if (!ref.read(useApiProvider)) return;
    if (ref.read(authSessionProvider).value != true) return;
    if (ref.read(authSessionProvider.notifier).justSignedIn) return;
    // A silent acceptance that failed last time: again, still silently.
    final retry = await ref
        .read(hiveServiceProvider)
        .read<bool>(SettingsKeys.box, legalRetryKey(user.id));
    if (!mounted || _showing || _silent) return;
    if (retry == true) {
      await _acceptSilently(user.id);
      return;
    }
    _showing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showSheet<void>(
        context,
        locked: true,
        label: context.l10n.legalAcceptT,
        builder: (ctx, close) =>
            _PendingSheet(pending: user.legalPending, close: close),
      );
      _showing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_onSession(ref.read(authSessionProvider).value));
      unawaited(_check(ref.read(currentUserProvider).value));
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authSessionProvider, (prev, next) {
      if (next.value == false) _silent = false;
      if (prev?.value != true) unawaited(_onSession(next.value));
    });
    ref.listen(currentUserProvider, (_, next) => unawaited(_check(next.value)));
    return widget.child;
  }
}

class _PendingSheet extends ConsumerStatefulWidget {
  const _PendingSheet({required this.pending, required this.close});

  final List<PendingLegal> pending;
  final void Function([void]) close;

  @override
  ConsumerState<_PendingSheet> createState() => _PendingSheetState();
}

class _PendingSheetState extends ConsumerState<_PendingSheet> {
  late List<PendingLegal> _left = widget.pending;
  bool _busy = false;
  String? _err;

  /// Accepts every version still pending, the one shown in each.
  Future<void> _accept() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    final repo = ref.read(legalRepositoryProvider);
    for (final p in _left) {
      final r = await repo.accept(p.kind, p.version);
      if (!mounted) return;
      final failed = r.when(
        success: (left) {
          _left = left;
          return false;
        },
        error: (e) {
          // A newer version came out meanwhile: show it again.
          if (e.errorCode == 'LEGAL_VERSION_OUTDATED') {
            ref.invalidate(legalDocumentProvider(p.kind));
          }
          _err = localizedAppMessage(context, e.message);
          return true;
        },
      );
      if (failed) break;
    }
    if (!mounted) return;
    if (_left.isEmpty && _err == null) {
      widget.close();
      unawaited(ref.read(currentUserProvider.notifier).refreshQuietly());
      return;
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.legalAcceptT, sub: l.legalAcceptB),
        SheetBody(
          gap: 16,
          children: [
            AppGroup(
              children: [
                for (final p in widget.pending)
                  AppRow(
                    icon: p.kind == 'terms'
                        ? AppIcon.clipboard
                        : AppIcon.shield,
                    title: p.kind == 'terms' ? l.terms : l.privacy,
                    trail: Text(
                      l.legalRead,
                      style: type.small.copyWith(color: CustomColors.ink3),
                    ),
                    chevron: true,
                    onTap: () => showLegalDocument(context, p.kind),
                  ),
              ],
            ),
            if (_err != null) FormError(message: _err),
            AppButton(
              block: true,
              variant: ButtonVariant.ink,
              loading: _busy,
              label: l.legalAccept,
              onPressed: _accept,
            ),
          ],
        ),
      ],
    );
  }
}
