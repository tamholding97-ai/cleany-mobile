import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'contact_change_sheet.dart';

/// The mobile typed at sign-up, still to verify. The API signs up with one
/// contact (the email): the mobile is added afterwards, with its own code
/// (`POST /profile/phone` → `/profile/phone/verify`).
class PendingPhone extends Notifier<String?> {
  @override
  String? build() => null;

  void keep(String? phone) =>
      state = (phone == null || phone.trim().isEmpty) ? null : phone.trim();

  void clear() => state = null;
}

final pendingPhoneProvider = NotifierProvider<PendingPhone, String?>(
  PendingPhone.new,
);

/// Once a new member is signed in, verifies the mobile they gave at sign-up:
/// the code goes to that number and the sheet asks for it. API mode only.
/// Waits for any other sheet (the Terms) to close first.
class PhoneVerifyGate extends ConsumerStatefulWidget {
  const PhoneVerifyGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PhoneVerifyGate> createState() => _PhoneVerifyGateState();
}

class _PhoneVerifyGateState extends ConsumerState<PhoneVerifyGate> {
  bool _showing = false;

  void _check(UserEntity? user) {
    final phone = ref.read(pendingPhoneProvider);
    if (_showing || user == null || phone == null) return;
    if (!ref.read(useApiProvider)) return;
    if ((user.phone ?? '').isNotEmpty) {
      ref.read(pendingPhoneProvider.notifier).clear();
      return;
    }
    _showing = true;
    unawaited(_open(phone));
  }

  Future<void> _open(String phone) async {
    // One sheet at a time: the Terms come first.
    while (mounted && isSheetOpen(context)) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
    }
    if (!mounted) return;
    ref.read(pendingPhoneProvider.notifier).clear();
    await showContactChangeSheet(context, email: false, initial: phone);
    _showing = false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider, (_, next) => _check(next.value));
    ref.listen(pendingPhoneProvider, (_, _) {
      _check(ref.read(currentUserProvider).value);
    });
    _check(ref.read(currentUserProvider).value);
    return widget.child;
  }
}
