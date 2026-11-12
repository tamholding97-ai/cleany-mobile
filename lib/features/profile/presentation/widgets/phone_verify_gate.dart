import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The mobile typed at sign-up, still to verify. The API signs up with one
/// contact (the email): the mobile is added afterwards, with its own code
/// (`POST /profile/phone` → `/profile/phone/verify`): the router sends a
/// signed-in member with one here to `VerifyPhonePage` before Home.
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
