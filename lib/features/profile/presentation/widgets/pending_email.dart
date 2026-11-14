import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/app_providers.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../../core/storage/local_storage_keys.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../providers/account_providers.dart';

/// The email typed at sign-up, still to confirm. Sign-up verifies the
/// mobile (the account is created with it); the email isn't a blocking
/// step: a confirmation code is sent to it right after, and the member
/// confirms whenever they like from Profile → Personal details
/// (backend.md C7 asks the API to keep it as an unverified email).
///
/// In memory from the sign-up form until the sign-in; then
/// [PendingEmailSender] keeps it on this device for that account.
class PendingEmail extends Notifier<String?> {
  @override
  String? build() => null;

  void keep(String? email) =>
      state = (email == null || email.trim().isEmpty) ? null : email.trim();

  void clear() => state = null;
}

final pendingEmailProvider = NotifierProvider<PendingEmail, String?>(
  PendingEmail.new,
);

/// The unconfirmed email kept on this device, per account (the API only
/// stores an email once it's confirmed).
abstract final class UnverifiedEmailStore {
  static String _key(String userId) => 'unverified_email_$userId';

  static Future<String?> read(HiveService hive, String userId) =>
      hive.read<String>(SettingsKeys.box, _key(userId));

  static Future<void> save(HiveService hive, String userId, String email) =>
      hive.write(SettingsKeys.box, _key(userId), email);

  static Future<void> remove(HiveService hive, String userId) =>
      hive.delete(SettingsKeys.box, _key(userId));
}

/// The signed-in member's email still to confirm: null once they have a
/// confirmed one (or never gave one).
final unverifiedEmailProvider = FutureProvider<String?>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null || user.id.isEmpty) return null;
  if (user.email.trim().isNotEmpty && user.isEmailVerified) return null;
  return UnverifiedEmailStore.read(ref.read(hiveServiceProvider), user.id);
});

/// Right after a sign-up's sign-in (API mode): keeps the typed email for
/// that account and sends its confirmation code, in the background. The
/// member goes on to Home.
class PendingEmailSender extends ConsumerStatefulWidget {
  const PendingEmailSender({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PendingEmailSender> createState() =>
      _PendingEmailSenderState();
}

class _PendingEmailSenderState extends ConsumerState<PendingEmailSender> {
  bool _sending = false;

  Future<void> _check() async {
    final email = ref.read(pendingEmailProvider);
    final user = ref.read(currentUserProvider).value;
    if (_sending || email == null || user == null || user.id.isEmpty) return;
    if (!ref.read(useApiProvider)) {
      ref.read(pendingEmailProvider.notifier).clear();
      return;
    }
    _sending = true;
    ref.read(pendingEmailProvider.notifier).clear();
    await UnverifiedEmailStore.save(
      ref.read(hiveServiceProvider),
      user.id,
      email,
    );
    ref.invalidate(unverifiedEmailProvider);
    // The code goes to the email; a failure (taken, offline) leaves it to
    // "Send email again" in Personal details.
    await ref
        .read(accountStoreProvider.notifier)
        .requestContactChange(email: true, value: email);
    _sending = false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider, (_, _) => unawaited(_check()));
    ref.listen(pendingEmailProvider, (_, _) => unawaited(_check()));
    return widget.child;
  }
}
