/// Every Cleany API path, relative to `API_BASE_URL`
/// (`https://app-api.cleany.qa/api/v1`, see `docs/api/app-api.openapi.json`).
/// Data sources use these instead of inline strings, so a path lives in
/// exactly one place.
abstract final class ApiEndpoints {
  // ---- auth (no Bearer, except change-password) ----
  /// Sign up, step 1: name, `email` or `phone`, password → a code.
  static const register = '/auth/register';

  /// Sign up, step 2: the code → tokens and the member.
  static const registerVerify = '/auth/register/verify';
  static const login = '/auth/login';

  /// Sign in with a code: send it, then verify it.
  static const otpSend = '/auth/otp/send';
  static const otpVerify = '/auth/otp/verify';
  static const google = '/auth/google';
  static const apple = '/auth/apple';

  /// After a sign-in answered `TWO_FACTOR_REQUIRED`.
  static const twoFactorVerify = '/auth/2fa/verify';

  /// Body `refreshToken`: new tokens; the old refresh token stops working.
  static const refresh = '/auth/refresh';

  /// Body `refreshToken`: ends this device's sign-in. Always succeeds.
  static const logout = '/auth/logout';

  /// Forgot password: send a code, check it, then set the new password.
  static const forgotPassword = '/auth/forgot-password';
  static const forgotPasswordVerify = '/auth/forgot-password/verify';
  static const resetPassword = '/auth/reset-password';

  /// Bearer: `currentPassword`, `newPassword`.
  static const changePassword = '/auth/change-password';

  // ---- device & app ----
  /// Bearer: `fcmToken` (needs `X-Device-Id` and `X-Platform`).
  static const devicesRegister = '/devices/register';

  /// Bearer: the member's devices that can receive notifications.
  static const devices = '/devices';
  static const appVersion = '/app/version';
  static const appErrors = '/app/errors';

  // ---- catalogue (public) ----
  static const catalog = '/catalog';
  static String catalogCategory(String key) => '/catalog/$key';
  static const companies = '/companies';
  static String company(String id) => '/companies/$id';

  /// Query: `company`, `types`, `hours`, `teamSize`, `from`, `days`.
  static const availability = '/availability';

  /// POST: the price of a visit with one company (sign-in optional).
  static const estimate = '/estimate';

  // ---- bookings ----
  /// POST: send the booking form; GET (Bearer): a page of the member's.
  static const bookings = '/bookings';
  static String booking(String id) => '/bookings/$id';
  static String bookingVisitApprove(String id) => '/bookings/$id/visit/approve';
  static String bookingVisitDecline(String id) => '/bookings/$id/visit/decline';
  static String bookingQuoteAccept(String id) => '/bookings/$id/quote/accept';
  static String bookingQuoteDecline(String id) => '/bookings/$id/quote/decline';
  static String bookingPolicy(String id) => '/bookings/$id/policy';
  static String bookingReschedule(String id) => '/bookings/$id/reschedule';
  static String bookingCancelRequest(String id) =>
      '/bookings/$id/cancel-request';

  // ---- help, notifications, profile, legal ----
  /// Public: the FAQs and the Contact Support screen.
  static const support = '/support';

  /// Bearer: `type` (issue / improvement / general) and `message`.
  static const feedback = '/feedback';

  /// Bearer: the inbox (`page`, `pageSize`, `unreadOnly`).
  static const notifications = '/notifications';
  static String notificationRead(String id) => '/notifications/$id/read';
  static const notificationsReadAll = '/notifications/read-all';

  /// GET the switches; PATCH `{key, enabled}` one of them.
  static const notificationSettings = '/notifications/settings';

  /// GET the member; PATCH the name; DELETE the account.
  static const profile = '/profile';
  static const profilePhone = '/profile/phone';
  static const profilePhoneVerify = '/profile/phone/verify';
  static const profileEmail = '/profile/email';
  static const profileEmailVerify = '/profile/email/verify';

  /// `terms` or `privacy`; public.
  static String legal(String kind) => '/legal/$kind';
  static const legalStatus = '/legal/status';
  static const legalAccept = '/legal/accept';
}
