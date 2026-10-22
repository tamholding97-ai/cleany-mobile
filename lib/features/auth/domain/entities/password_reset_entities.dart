/// Result of [POST auth/send-otp] (forgot password).
class PasswordResetOtpResult {
  const PasswordResetOtpResult({required this.message});

  final String message;
}

/// Body for [POST auth/reset-password] (`x-www-form-urlencoded`).
class ResetPasswordParams {
  const ResetPasswordParams({
    required this.email,
    required this.password,
    required this.otp,
  });

  final String email;
  final String password;
  final String otp;
}
