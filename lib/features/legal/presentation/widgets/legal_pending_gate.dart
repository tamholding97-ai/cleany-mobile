import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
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

/// After sign-in, when the profile's `legalPending` isn't empty, the member
/// reads and accepts those Terms / Privacy versions before anything else
/// (`POST /legal/accept` each). API mode only. Wraps the app's frame.
class LegalPendingGate extends ConsumerStatefulWidget {
  const LegalPendingGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LegalPendingGate> createState() => _LegalPendingGateState();
}

class _LegalPendingGateState extends ConsumerState<LegalPendingGate> {
  bool _showing = false;

  void _check(UserEntity? user) {
    if (_showing || user == null || user.legalPending.isEmpty) return;
    if (!ref.read(useApiProvider)) return;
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
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider, (_, next) => _check(next.value));
    _check(ref.read(currentUserProvider).value);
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
