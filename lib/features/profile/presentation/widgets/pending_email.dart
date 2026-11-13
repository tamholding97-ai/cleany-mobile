import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The email typed at sign-up, still to verify. The API signs up with one
/// contact: the mobile goes first (its code by SMS, `POST /auth/register`),
/// and the email is added afterwards with its own code
/// (`POST /profile/email` → `/profile/email/verify`). The router sends a
/// signed-in member with one here to `VerifyEmailStepPage` before Home.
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
